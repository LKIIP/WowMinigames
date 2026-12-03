local _, ns = ...

local Uno = {
    id = "UNO",
    name = "UNO",
    description = "Classic UNO card game for 2 to 5 players with toggleable house rules.",
    minPlayers = 2,
    maxPlayers = 5,
}
ns.Uno = Uno

-- Card Helpers
-- Card codes:
-- Colors: R (Red), G (Green), B (Blue), Y (Yellow), W (Wild)
-- Values: 0-9, S (Skip), V (Reverse), D2 (+2), W (Wild), D4 (Wild +4)
local COLORS = { "R", "G", "B", "Y" }
local VALID_COLORS = { R = true, G = true, B = true, Y = true }

Uno.COLOR_NAMES = {
    R = "Red",
    G = "Green",
    B = "Blue",
    Y = "Yellow",
    W = "Wild",
}

function Uno.ParseCard(code)
    if not code or #code < 2 then
        return nil, nil
    end
    local color = string.sub(code, 1, 1)
    local value = string.sub(code, 2)
    return color, value
end

function Uno.FormatCardName(code)
    local c, v = Uno.ParseCard(code)
    if not c then return "?" end
    if code == "WW" then return "Wild" end
    if code == "WD4" then return "Wild +4" end
    local cname = Uno.COLOR_NAMES[c] or c
    local vname = v
    if v == "S" then vname = "Skip"
    elseif v == "V" then vname = "Reverse"
    elseif v == "D2" then vname = "+2"
    end
    return cname .. " " .. vname
end

function Uno.BuildDeck()
    local deck = {}
    for _, c in ipairs(COLORS) do
        table.insert(deck, c .. "0")
        for n = 1, 9 do
            table.insert(deck, c .. tostring(n))
            table.insert(deck, c .. tostring(n))
        end
        for _ = 1, 2 do
            table.insert(deck, c .. "S")
            table.insert(deck, c .. "V")
            table.insert(deck, c .. "D2")
        end
    end
    for _ = 1, 4 do
        table.insert(deck, "WW")
        table.insert(deck, "WD4")
    end
    return deck
end

function Uno.Shuffle(list)
    for i = #list, 2, -1 do
        local j = math.random(1, i)
        list[i], list[j] = list[j], list[i]
    end
end

-- Pure rule check usable by both Host and Client UI (to highlight playable cards)
function Uno.CanPlayCard(cardCode, topCard, activeColor, pendingDraw, pendingDrawType, rules, handSize)
    local c, v = Uno.ParseCard(cardCode)
    if not c then return false end

    -- No Wild Last Card house rule
    if rules and rules.noWildFinish and handSize == 1 and c == "W" then
        return false
    end

    -- If a draw stack is pending, only valid stack cards can be played
    if pendingDraw and pendingDraw > 0 then
        if pendingDrawType == "D2" then
            if rules and rules.stackDraw2 and v == "D2" then
                return true
            end
            if rules and rules.stackDraw2 and rules.stackDraw4 and v == "D4" then
                return true
            end
            return false
        elseif pendingDrawType == "D4" then
            if rules and rules.stackDraw4 and v == "D4" then
                return true
            end
            return false
        end
        return false
    end

    -- Normal play
    if c == "W" then
        return true
    end
    if c == activeColor then
        return true
    end
    local _, topV = Uno.ParseCard(topCard)
    if v == topV then
        return true
    end
    return false
end

function Uno.CanJumpIn(cardCode, topCard, pendingDraw, awaitingSwap, rules, handSize)
    if not (rules and rules.jumpIn) then
        return false
    end
    if (pendingDraw and pendingDraw > 0) or awaitingSwap then
        return false
    end
    local c, _ = Uno.ParseCard(cardCode)
    if not c or c == "W" then
        return false
    end
    if rules.noWildFinish and handSize == 1 and c == "W" then
        return false
    end
    return cardCode == topCard
end

-- ============================================================================
-- Host-Authoritative State & Client View State
-- ============================================================================

-- Host state (only populated on the host)
Uno.hostState = nil

-- Client view state (populated on every player, including host)
Uno.view = {
    active = false,
    host = nil,
    players = {},       -- ordered list of { name, count, unoCalled, unoVulnerable }
    rules = {},
    topCard = nil,
    activeColor = "R",
    turnIndex = 1,
    direction = 1,
    pendingDraw = 0,
    pendingDrawType = "",
    awaitingSwap = nil, -- player name who must pick a 7-swap target
    hasDrawnThisTurn = false,
    winner = nil,
    lastAction = "",
    myHand = {},        -- array of card codes
}

function Uno:GetDefaultRules()
    return ns.UnoRules:GetDefaults()
end

-- ============================================================================
-- Host Engine Logic
-- ============================================================================

local function AdvanceIndex(idx, dir, count, steps)
    steps = steps or 1
    local nextIdx = ((idx - 1 + dir * steps) % count) + 1
    return nextIdx
end

function Uno:HostReshuffleIfNeeded()
    local s = self.hostState
    if #s.deck > 0 then
        return true
    end
    if #s.discard <= 1 then
        return false
    end
    local top = table.remove(s.discard)
    for i = 1, #s.discard do
        table.insert(s.deck, s.discard[i])
    end
    s.discard = { top }
    Uno.Shuffle(s.deck)
    return #s.deck > 0
end

function Uno:HostDrawCards(playerName, count)
    local s = self.hostState
    local hand = s.hands[playerName]
    if not hand then return 0 end
    local drawn = 0
    for _ = 1, count do
        if not self:HostReshuffleIfNeeded() then
            break
        end
        local card = table.remove(s.deck)
        if card then
            table.insert(hand, card)
            drawn = drawn + 1
        end
    end
    if #hand > 1 then
        s.unoCalled[playerName] = false
        s.unoVulnerable[playerName] = false
    end
    return drawn
end

function Uno:HostSendHand(playerName)
    local s = self.hostState
    local hand = s.hands[playerName] or {}
    local cardsCsv = table.concat(hand, ",")
    -- Prefer private WHISPER; fall back to target-addressed PARTY packet if WHISPER fails on WoW Forever
    local ok = ns.Comm:SendWhisper(playerName, "UNO", "HAND|" .. cardsCsv)
    if not ok then
        ns.Comm:SendGroup("UNO", "THAND|" .. playerName .. "|" .. cardsCsv)
    end
end

function Uno:HostSendAllHands()
    local s = self.hostState
    for _, p in ipairs(s.players) do
        self:HostSendHand(p)
    end
end

function Uno:HostBroadcastState()
    local s = self.hostState
    if not s then return end
    local topCard = s.discard[#s.discard] or "R0"
    local pEntries = {}
    for _, p in ipairs(s.players) do
        local count = s.hands[p] and #s.hands[p] or 0
        local uCalled = s.unoCalled[p] and "1" or "0"
        local uVuln = s.unoVulnerable[p] and "1" or "0"
        table.insert(pEntries, p .. ":" .. count .. ":" .. uCalled .. ":" .. uVuln)
    end
    -- Sanitize lastAction so it never contains pipe characters
    local safeAction = (s.lastAction or ""):gsub("|", "/")
    local body = table.concat({
        "STATE",
        topCard,
        s.activeColor or "R",
        tostring(s.turnIndex),
        tostring(s.direction),
        tostring(s.pendingDraw or 0),
        s.pendingDrawType or "",
        s.awaitingSwap or "",
        s.hasDrawnThisTurn and "1" or "0",
        s.winner or "",
        table.concat(pEntries, ","),
        safeAction,
    }, "|")
    ns.Comm:SendGroup("UNO", body)
end

function Uno:HostStart(players, rules)
    local pCopy = {}
    for _, p in ipairs(players) do
        table.insert(pCopy, p)
    end

    local deck = Uno.BuildDeck()
    Uno.Shuffle(deck)

    local hands = {}
    local unoCalled = {}
    local unoVulnerable = {}
    for _, p in ipairs(pCopy) do
        hands[p] = {}
        unoCalled[p] = false
        unoVulnerable[p] = false
        for _ = 1, 7 do
            table.insert(hands[p], table.remove(deck))
        end
    end

    -- Flip a numbered card (0-9) as the opening discard so round 1 starts cleanly
    local openingCard
    for i = #deck, 1, -1 do
        local c, v = Uno.ParseCard(deck[i])
        if c ~= "W" and tonumber(v) ~= nil then
            openingCard = table.remove(deck, i)
            break
        end
    end
    if not openingCard then
        openingCard = table.remove(deck)
    end
    local openColor = Uno.ParseCard(openingCard)
    if not VALID_COLORS[openColor] then
        openColor = COLORS[math.random(1, 4)]
    end

    local startIdx = math.random(1, #pCopy)
    self.hostState = {
        players = pCopy,
        rules = rules or self:GetDefaultRules(),
        deck = deck,
        discard = { openingCard },
        hands = hands,
        unoCalled = unoCalled,
        unoVulnerable = unoVulnerable,
        turnIndex = startIdx,
        direction = 1,
        activeColor = openColor,
        pendingDraw = 0,
        pendingDrawType = "",
        awaitingSwap = nil,
        hasDrawnThisTurn = false,
        winner = nil,
        lastAction = "Game started! " .. ns:ShortName(pCopy[startIdx]) .. " goes first.",
    }

    -- Also initialize host's own client view
    self:ClientJoin(ns:GetPlayerFullName(), pCopy, self.hostState.rules)
    self:HostSendAllHands()
    self:HostBroadcastState()
end

function Uno:HostFindPlayerIndex(playerName)
    local s = self.hostState
    if not s then return nil end
    for i, p in ipairs(s.players) do
        if ns:SamePlayer(p, playerName) then
            return i, p
        end
    end
    return nil, nil
end

function Uno:HostResolveCardPlay(playerIdx, cardIdx, chosenColor, isJumpIn)
    local s = self.hostState
    local playerName = s.players[playerIdx]
    local hand = s.hands[playerName]
    local cardCode = table.remove(hand, cardIdx)
    table.insert(s.discard, cardCode)

    -- Clear any previous UNO vulnerability once a new card is played
    for _, p in ipairs(s.players) do
        if p ~= playerName then
            s.unoVulnerable[p] = false
        end
    end

    s.hasDrawnThisTurn = false
    local c, v = Uno.ParseCard(cardCode)
    if c == "W" then
        if not VALID_COLORS[chosenColor] then
            chosenColor = "R"
        end
        s.activeColor = chosenColor
    else
        s.activeColor = c
    end

    local prefix = isJumpIn and (ns:ShortName(playerName) .. " JUMPED IN with ") or (ns:ShortName(playerName) .. " played ")
    local cardLabel = Uno.FormatCardName(cardCode)
    if c == "W" then
        cardLabel = cardLabel .. " (" .. (Uno.COLOR_NAMES[s.activeColor] or s.activeColor) .. ")"
    end
    s.lastAction = prefix .. cardLabel .. "!"

    -- Check UNO status (dropped to 1 card)
    if #hand == 1 then
        if s.rules.unoPenalty then
            if not s.unoCalled[playerName] then
                s.unoVulnerable[playerName] = true
            end
        else
            s.unoCalled[playerName] = true
        end
    elseif #hand > 1 then
        s.unoCalled[playerName] = false
        s.unoVulnerable[playerName] = false
    end

    -- Check for victory (0 cards left)
    if #hand == 0 then
        s.winner = playerName
        s.pendingDraw = 0
        s.pendingDrawType = ""
        s.awaitingSwap = nil
        s.lastAction = ns:ShortName(playerName) .. " played " .. cardLabel .. " and WON THE GAME!"
        self:HostSendHand(playerName)
        self:HostBroadcastState()
        return
    end

    local numPlayers = #s.players
    s.turnIndex = playerIdx

    -- Special card effects
    if v == "S" then
        local skippedIdx = AdvanceIndex(s.turnIndex, s.direction, numPlayers, 1)
        s.lastAction = s.lastAction .. " " .. ns:ShortName(s.players[skippedIdx]) .. " is skipped!"
        s.turnIndex = AdvanceIndex(s.turnIndex, s.direction, numPlayers, 2)

    elseif v == "V" then
        if numPlayers == 2 then
            -- Official 2-player rule: Reverse acts as Skip
            s.lastAction = s.lastAction .. " (2-player Reverse = Skip!)"
            s.turnIndex = playerIdx
        else
            s.direction = -s.direction
            s.turnIndex = AdvanceIndex(s.turnIndex, s.direction, numPlayers, 1)
        end

    elseif v == "D2" then
        local nextIdx = AdvanceIndex(s.turnIndex, s.direction, numPlayers, 1)
        if s.rules.stackDraw2 then
            s.pendingDraw = (s.pendingDraw or 0) + 2
            s.pendingDrawType = "D2"
            s.turnIndex = nextIdx
            s.lastAction = s.lastAction .. " (Stack: +" .. s.pendingDraw .. ")"
        else
            local victim = s.players[nextIdx]
            self:HostDrawCards(victim, 2)
            self:HostSendHand(victim)
            s.lastAction = s.lastAction .. " " .. ns:ShortName(victim) .. " draws 2 and loses their turn!"
            s.turnIndex = AdvanceIndex(s.turnIndex, s.direction, numPlayers, 2)
        end

    elseif v == "D4" then
        local nextIdx = AdvanceIndex(s.turnIndex, s.direction, numPlayers, 1)
        if s.rules.stackDraw4 then
            s.pendingDraw = (s.pendingDraw or 0) + 4
            s.pendingDrawType = "D4"
            s.turnIndex = nextIdx
            s.lastAction = s.lastAction .. " (Stack: +" .. s.pendingDraw .. ")"
        else
            local victim = s.players[nextIdx]
            self:HostDrawCards(victim, 4)
            self:HostSendHand(victim)
            s.lastAction = s.lastAction .. " " .. ns:ShortName(victim) .. " draws 4 and loses their turn!"
            s.turnIndex = AdvanceIndex(s.turnIndex, s.direction, numPlayers, 2)
        end

    elseif v == "0" and s.rules.sevenZero then
        -- Rotate all hands in the direction of play
        local newHands = {}
        for i, p in ipairs(s.players) do
            local targetIdx = AdvanceIndex(i, s.direction, numPlayers, 1)
            local targetPlayer = s.players[targetIdx]
            newHands[targetPlayer] = s.hands[p]
        end
        s.hands = newHands
        for _, p in ipairs(s.players) do
            s.unoCalled[p] = (#s.hands[p] == 1)
            s.unoVulnerable[p] = false
        end
        s.lastAction = s.lastAction .. " Everyone's hands rotated!"
        s.turnIndex = AdvanceIndex(s.turnIndex, s.direction, numPlayers, 1)
        self:HostSendAllHands()
        self:HostBroadcastState()
        return

    elseif v == "7" and s.rules.sevenZero then
        if numPlayers == 2 then
            -- Auto-swap with the only other player
            local otherIdx = AdvanceIndex(playerIdx, 1, 2, 1)
            local otherPlayer = s.players[otherIdx]
            s.hands[playerName], s.hands[otherPlayer] = s.hands[otherPlayer], s.hands[playerName]
            s.unoCalled[playerName] = (#s.hands[playerName] == 1)
            s.unoCalled[otherPlayer] = (#s.hands[otherPlayer] == 1)
            s.unoVulnerable[playerName] = false
            s.unoVulnerable[otherPlayer] = false
            s.lastAction = s.lastAction .. " Swapped hands with " .. ns:ShortName(otherPlayer) .. "!"
            s.turnIndex = otherIdx
            self:HostSendHand(playerName)
            self:HostSendHand(otherPlayer)
            self:HostBroadcastState()
            return
        else
            -- Wait for player to pick swap target
            s.awaitingSwap = playerName
            s.lastAction = s.lastAction .. " Waiting for " .. ns:ShortName(playerName) .. " to pick a hand to swap with..."
            self:HostSendHand(playerName)
            self:HostBroadcastState()
            return
        end

    else
        s.turnIndex = AdvanceIndex(s.turnIndex, s.direction, numPlayers, 1)
    end

    self:HostSendHand(playerName)
    self:HostBroadcastState()
end

function Uno:HostHandleAction(sender, subType, args)
    local s = self.hostState
    if not s or s.winner then
        return
    end

    local pIdx, canonical = self:HostFindPlayerIndex(sender)
    if not pIdx then
        return
    end
    sender = canonical

    if subType == "UNO" then
        local hand = s.hands[sender]
        if hand and #hand <= 2 then
            s.unoCalled[sender] = true
            s.unoVulnerable[sender] = false
            s.lastAction = ns:ShortName(sender) .. " called UNO!"
            self:HostBroadcastState()
        end
        return
    end

    if subType == "CATCH" then
        if not s.rules.unoPenalty then return end
        local _, target = self:HostFindPlayerIndex(args[1])
        if target and not ns:SamePlayer(target, sender) and s.unoVulnerable[target] then
            s.unoVulnerable[target] = false
            s.unoCalled[target] = false
            self:HostDrawCards(target, 2)
            s.lastAction = ns:ShortName(sender) .. " caught " .. ns:ShortName(target) .. " not saying UNO! (+2 cards)"
            self:HostSendHand(target)
            self:HostBroadcastState()
        end
        return
    end

    if subType == "SWAP" then
        if not ns:SamePlayer(s.awaitingSwap, sender) then return end
        local _, target = self:HostFindPlayerIndex(args[1])
        if not target or ns:SamePlayer(target, sender) or not s.hands[target] then return end
        s.hands[sender], s.hands[target] = s.hands[target], s.hands[sender]
        s.unoCalled[sender] = (#s.hands[sender] == 1)
        s.unoCalled[target] = (#s.hands[target] == 1)
        s.unoVulnerable[sender] = false
        s.unoVulnerable[target] = false
        s.awaitingSwap = nil
        s.lastAction = ns:ShortName(sender) .. " swapped hands with " .. ns:ShortName(target) .. "!"
        s.turnIndex = AdvanceIndex(pIdx, s.direction, #s.players, 1)
        self:HostSendHand(sender)
        self:HostSendHand(target)
        self:HostBroadcastState()
        return
    end

    -- Block other actions while awaiting a 7-swap target
    if s.awaitingSwap then
        return
    end

    local topCard = s.discard[#s.discard]

    if subType == "JUMPIN" then
        local cardCode = args[1]
        local hand = s.hands[sender]
        if not Uno.CanJumpIn(cardCode, topCard, s.pendingDraw, s.awaitingSwap, s.rules, #hand) then
            return
        end
        local cardIdx
        for i, code in ipairs(hand) do
            if code == cardCode then
                cardIdx = i
                break
            end
        end
        if not cardIdx then return end
        self:HostResolveCardPlay(pIdx, cardIdx, nil, true)
        return
    end

    -- Turn-restricted actions below
    if pIdx ~= s.turnIndex then
        return
    end

    if subType == "PLAY" then
        local cardCode = args[1]
        local chosenColor = args[2]
        local hand = s.hands[sender]
        if not Uno.CanPlayCard(cardCode, topCard, s.activeColor, s.pendingDraw, s.pendingDrawType, s.rules, #hand) then
            return
        end
        local cardIdx
        for i, code in ipairs(hand) do
            if code == cardCode then
                cardIdx = i
                break
            end
        end
        if not cardIdx then return end
        self:HostResolveCardPlay(pIdx, cardIdx, chosenColor, false)
        return
    end

    if subType == "DRAW" then
        -- If there is a pending draw stack, accept the penalty and end turn
        if s.pendingDraw and s.pendingDraw > 0 then
            local amount = s.pendingDraw
            local drawn = self:HostDrawCards(sender, amount)
            s.pendingDraw = 0
            s.pendingDrawType = ""
            s.hasDrawnThisTurn = false
            s.lastAction = ns:ShortName(sender) .. " drew " .. drawn .. " cards from the stack!"
            s.turnIndex = AdvanceIndex(s.turnIndex, s.direction, #s.players, 1)
            self:HostSendHand(sender)
            self:HostBroadcastState()
            return
        end

        if s.hasDrawnThisTurn then
            return
        end

        local hand = s.hands[sender]
        if s.rules.drawUntilPlayable then
            local drawnCount = 0
            local foundPlayable = false
            while true do
                local d = self:HostDrawCards(sender, 1)
                if d == 0 then
                    break
                end
                drawnCount = drawnCount + 1
                local newest = hand[#hand]
                if Uno.CanPlayCard(newest, topCard, s.activeColor, 0, "", s.rules, #hand) then
                    foundPlayable = true
                    break
                end
            end
            if foundPlayable then
                s.hasDrawnThisTurn = true
                s.lastAction = ns:ShortName(sender) .. " drew " .. drawnCount .. " card(s) until playable."
            else
                s.hasDrawnThisTurn = false
                s.lastAction = ns:ShortName(sender) .. " drew " .. drawnCount .. " card(s) (deck empty) and passed."
                s.turnIndex = AdvanceIndex(s.turnIndex, s.direction, #s.players, 1)
            end
        else
            local d = self:HostDrawCards(sender, 1)
            if d == 1 then
                local newest = hand[#hand]
                if Uno.CanPlayCard(newest, topCard, s.activeColor, 0, "", s.rules, #hand) then
                    s.hasDrawnThisTurn = true
                    s.lastAction = ns:ShortName(sender) .. " drew 1 card (may play or pass)."
                else
                    s.hasDrawnThisTurn = false
                    s.lastAction = ns:ShortName(sender) .. " drew 1 card and passed."
                    s.turnIndex = AdvanceIndex(s.turnIndex, s.direction, #s.players, 1)
                end
            else
                s.hasDrawnThisTurn = false
                s.lastAction = "Deck empty! " .. ns:ShortName(sender) .. " passed."
                s.turnIndex = AdvanceIndex(s.turnIndex, s.direction, #s.players, 1)
            end
        end

        self:HostSendHand(sender)
        self:HostBroadcastState()
        return
    end

    if subType == "PASS" then
        if not s.hasDrawnThisTurn then
            return
        end
        s.hasDrawnThisTurn = false
        s.lastAction = ns:ShortName(sender) .. " passed their turn."
        s.turnIndex = AdvanceIndex(s.turnIndex, s.direction, #s.players, 1)
        self:HostBroadcastState()
        return
    end
end

function Uno:OnPlayerLeft(playerName)
    local s = self.hostState
    if not s or s.winner then return end
    local idx = self:HostFindPlayerIndex(playerName)
    if not idx then return end

    -- Return their hand to the deck
    local hand = s.hands[playerName]
    if hand then
        for _, card in ipairs(hand) do
            table.insert(s.deck, card)
        end
        Uno.Shuffle(s.deck)
    end
    s.hands[playerName] = nil
    table.remove(s.players, idx)

    if s.awaitingSwap == playerName then
        s.awaitingSwap = nil
    end

    if #s.players <= 1 then
        s.winner = s.players[1] or ""
        s.lastAction = ns:ShortName(playerName) .. " left. " .. ns:ShortName(s.winner) .. " wins by default!"
        self:HostBroadcastState()
        return
    end

    if idx < s.turnIndex then
        s.turnIndex = s.turnIndex - 1
    elseif idx == s.turnIndex then
        if s.turnIndex > #s.players then
            s.turnIndex = 1
        end
        s.hasDrawnThisTurn = false
    end

    s.lastAction = ns:ShortName(playerName) .. " left the game. Their cards were shuffled back in."
    self:HostBroadcastState()
end

-- ============================================================================
-- Client Lifecycle & Actions
-- ============================================================================

function Uno:ClientJoin(host, players, rules)
    self.view.active = true
    self.view.host = host
    self.view.rules = rules or self:GetDefaultRules()
    self.view.players = {}
    for _, p in ipairs(players) do
        table.insert(self.view.players, { name = p, count = 7, unoCalled = false, unoVulnerable = false })
    end
    self.view.winner = nil
    self.view.myHand = {}
    self.view.awaitingSwap = nil
    self.view.hasDrawnThisTurn = false
    self.view.pendingDraw = 0
    self.view.pendingDrawType = ""
    self.view.lastAction = "Starting UNO..."

    if ns.UnoUI and ns.UnoUI.Show then
        ns.UnoUI:Show()
        ns.UnoUI:Refresh()
    end
end

function Uno:OnClose()
    self.hostState = nil
    self.view.active = false
    self.view.myHand = {}
    if ns.UnoUI and ns.UnoUI.Hide then
        ns.UnoUI:Hide()
    end
end

function Uno:SendPlay(cardCode, chosenColor)
    if not self.view.active or not self.view.host then return end
    local payload = chosenColor and ("PLAY|" .. cardCode .. "|" .. chosenColor) or ("PLAY|" .. cardCode)
    ns.Comm:SendGroup("UNO", payload)
end

function Uno:SendJumpIn(cardCode)
    if not self.view.active or not self.view.host then return end
    ns.Comm:SendGroup("UNO", "JUMPIN|" .. cardCode)
end

function Uno:SendDraw()
    if not self.view.active or not self.view.host then return end
    ns.Comm:SendGroup("UNO", "DRAW")
end

function Uno:SendPass()
    if not self.view.active or not self.view.host then return end
    ns.Comm:SendGroup("UNO", "PASS")
end

function Uno:SendUno()
    if not self.view.active or not self.view.host then return end
    ns.Comm:SendGroup("UNO", "UNO")
end

function Uno:SendCatch(targetName)
    if not self.view.active or not self.view.host then return end
    ns.Comm:SendGroup("UNO", "CATCH|" .. targetName)
end

function Uno:SendSwap(targetName)
    if not self.view.active or not self.view.host then return end
    ns.Comm:SendGroup("UNO", "SWAP|" .. targetName)
end

-- ============================================================================
-- Network Message Dispatcher
-- ============================================================================

local function ApplyHandCsv(handStr)
    if not handStr or handStr == "" then
        Uno.view.myHand = {}
    else
        Uno.view.myHand = ns:Split(handStr, ",")
    end
    local colorOrder = { R = 1, Y = 2, G = 3, B = 4, W = 5 }
    table.sort(Uno.view.myHand, function(a, b)
        local ca, va = Uno.ParseCard(a)
        local cb, vb = Uno.ParseCard(b)
        if colorOrder[ca] ~= colorOrder[cb] then
            return (colorOrder[ca] or 9) < (colorOrder[cb] or 9)
        end
        return (va or "") < (vb or "")
    end)
    if ns.UnoUI and ns.UnoUI.Refresh then
        ns.UnoUI:Refresh()
    end
end

local function OnUnoMessage(sender, body)
    local parts = ns:Split(body, "|")
    local subType = parts[1]
    if not subType then return end

    if subType == "STATE" then
        if not Uno.view.active or not ns:SamePlayer(sender, Uno.view.host) then
            return
        end
        Uno.view.topCard = parts[2]
        Uno.view.activeColor = parts[3] or "R"
        Uno.view.turnIndex = tonumber(parts[4]) or 1
        Uno.view.direction = tonumber(parts[5]) or 1
        Uno.view.pendingDraw = tonumber(parts[6]) or 0
        Uno.view.pendingDrawType = parts[7] or ""
        Uno.view.awaitingSwap = (parts[8] and parts[8] ~= "") and parts[8] or nil
        Uno.view.hasDrawnThisTurn = (parts[9] == "1")
        Uno.view.winner = (parts[10] and parts[10] ~= "") and parts[10] or nil

        local pList = {}
        if parts[11] and parts[11] ~= "" then
            for _, entry in ipairs(ns:Split(parts[11], ",")) do
                local ep = ns:Split(entry, ":")
                if ep[1] and ep[1] ~= "" then
                    table.insert(pList, {
                        name = ep[1],
                        count = tonumber(ep[2]) or 0,
                        unoCalled = (ep[3] == "1"),
                        unoVulnerable = (ep[4] == "1"),
                    })
                end
            end
        end
        Uno.view.players = pList
        Uno.view.lastAction = parts[12] or ""

        if ns.UnoUI and ns.UnoUI.Refresh then
            ns.UnoUI:Refresh()
        end
        return
    end

    if subType == "HAND" then
        if not Uno.view.active or not ns:SamePlayer(sender, Uno.view.host) then
            return
        end
        ApplyHandCsv(parts[2] or "")
        return
    end

    if subType == "THAND" then
        if not Uno.view.active or not ns:SamePlayer(sender, Uno.view.host) then
            return
        end
        local target = parts[2]
        if target and ns:SamePlayer(target, ns:GetPlayerFullName()) then
            ApplyHandCsv(parts[3] or "")
        end
        return
    end

    -- Host-only incoming actions
    if Uno.hostState then
        local args = {}
        for i = 2, #parts do
            table.insert(args, parts[i])
        end
        Uno:HostHandleAction(sender, subType, args)
    end
end

-- Register UNO with the core framework & comm handler
ns:RegisterGame("UNO", Uno)
ns.Comm:RegisterHandler("UNO", OnUnoMessage)

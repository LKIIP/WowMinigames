local _, ns = ...

local Lobby = {}
ns.Lobby = Lobby

Lobby.state = {
    host = nil,
    gameId = "UNO",
    players = {},       -- ordered array of normalized full names (max 5)
    rules = {},         -- key -> boolean
    inGame = false,
}

-- Party members known to have the addon: [fullName] = version
Lobby.discovered = {}

local rosterFrame = CreateFrame("Frame")
local listeners = {}

function Lobby:OnChange(callback)
    table.insert(listeners, callback)
end

function Lobby:NotifyChange()
    for _, cb in ipairs(listeners) do
        cb(self.state)
    end
end

function Lobby:IsHost()
    return self.state.host ~= nil and ns:SamePlayer(self.state.host, ns:GetPlayerFullName())
end

function Lobby:IsInLobby(player)
    player = player or ns:GetPlayerFullName()
    for _, p in ipairs(self.state.players) do
        if ns:SamePlayer(p, player) then
            return true
        end
    end
    return false
end

function Lobby:HasPlayer(player)
    return self:IsInLobby(player)
end

function Lobby:LoadDefaultRules(gameId)
    local game = ns:GetGame(gameId)
    local rules = {}
    if game and game.GetDefaultRules then
        local defaults = game:GetDefaultRules()
        for k, v in pairs(defaults) do
            if gameId == "UNO" and WowMinigamesDB and WowMinigamesDB.unoRules and WowMinigamesDB.unoRules[k] ~= nil then
                rules[k] = WowMinigamesDB.unoRules[k]
            else
                rules[k] = v
            end
        end
    end
    return rules
end

local function SerializeRules(rules)
    local parts = {}
    for k, v in pairs(rules) do
        table.insert(parts, k .. "=" .. (v and "1" or "0"))
    end
    table.sort(parts)
    return table.concat(parts, ",")
end

local function DeserializeRules(str)
    local rules = {}
    if not str or str == "" then
        return rules
    end
    for _, pair in ipairs(ns:Split(str, ",")) do
        local k, v = pair:match("^([^=]+)=([01])$")
        if k then
            rules[k] = (v == "1")
        end
    end
    return rules
end

function Lobby:BroadcastLobby()
    if not self:IsHost() then
        return
    end
    local s = self.state
    local playersStr = table.concat(s.players, ",")
    local rulesStr = SerializeRules(s.rules)
    local inGameStr = s.inGame and "1" or "0"
    -- LOBBY_SYNC|host|gameId|inGame|playersCSV|rulesCSV
    local body = table.concat({ s.host, s.gameId, inGameStr, playersStr, rulesStr }, "|")
    ns.Comm:SendGroup("LOBBY_SYNC", body)
end

function Lobby:ScanParty()
    local me = ns:GetPlayerFullName()
    self.discovered = {}
    self.discovered[ns:NameKey(me)] = ns.VERSION
    if ns:GetGroupChannel() then
        ns.Comm:SendGroup("PING", ns.VERSION)
    end
    self:NotifyChange()
end

function Lobby:CreateLobby(gameId)
    if not ns:GetGroupChannel() then
        ns:Print("You must be in a party to host a minigame lobby.")
        return false
    end
    gameId = gameId or "UNO"
    local me = ns:GetPlayerFullName()
    self.state.host = me
    self.state.gameId = gameId
    self.state.players = { me }
    self.state.rules = self:LoadDefaultRules(gameId)
    self.state.inGame = false
    self.discovered[ns:NameKey(me)] = ns.VERSION

    self:BroadcastLobby()
    ns.Comm:SendGroup("PING", ns.VERSION)
    ns:Print("Created " .. gameId .. " lobby. Party members with the addon can now join!")
    self:NotifyChange()
    return true
end

function Lobby:JoinLobby()
    if not self.state.host then
        ns:Print("No active lobby to join.")
        return
    end
    if self.state.inGame then
        ns:Print("That game is already in progress.")
        return
    end
    ns.Comm:SendGroup("LOBBY_JOIN", self.state.host .. "|" .. ns.VERSION)
end

function Lobby:LeaveLobby()
    if not self.state.host then
        return
    end
    if self:IsHost() then
        self:DisbandLobby()
        return
    end
    ns.Comm:SendGroup("LOBBY_LEAVE", self.state.host)
    self:ResetLocal()
end

function Lobby:DisbandLobby()
    if self:IsHost() then
        ns.Comm:SendGroup("LOBBY_CLOSE", self.state.host)
    end
    self:ResetLocal()
end

function Lobby:ResetLocal()
    local prevGame = self.state.inGame and ns:GetGame(self.state.gameId) or nil
    self.state.host = nil
    self.state.players = {}
    self.state.inGame = false
    if prevGame and prevGame.OnClose then
        prevGame:OnClose()
    end
    ns.ActiveGame = nil
    self:NotifyChange()
end

function Lobby:SetRule(key, value)
    if not self:IsHost() or self.state.inGame then
        return
    end
    self.state.rules[key] = value and true or false
    if self.state.gameId == "UNO" and WowMinigamesDB and WowMinigamesDB.unoRules then
        WowMinigamesDB.unoRules[key] = self.state.rules[key]
    end
    self:BroadcastLobby()
    self:NotifyChange()
end

function Lobby:KickPlayer(targetName)
    if not self:IsHost() or self.state.inGame then
        return
    end
    if targetName == self.state.host then
        return
    end
    for i = #self.state.players, 1, -1 do
        if self.state.players[i] == targetName then
            table.remove(self.state.players, i)
            break
        end
    end
    self:BroadcastLobby()
    self:NotifyChange()
end

function Lobby:StartGame()
    if not self:IsHost() then
        return false
    end
    local game = ns:GetGame(self.state.gameId)
    if not game then
        ns:Print("Unknown game: " .. tostring(self.state.gameId))
        return false
    end
    local minP = game.minPlayers or 2
    local maxP = game.maxPlayers or ns.MAX_PLAYERS
    if #self.state.players < minP then
        ns:Print("Need at least " .. minP .. " players to start " .. game.name .. ".")
        return false
    end
    if #self.state.players > maxP then
        ns:Print("Maximum " .. maxP .. " players allowed for " .. game.name .. ".")
        return false
    end

    self.state.inGame = true
    self:BroadcastLobby()

    local playersStr = table.concat(self.state.players, ",")
    local rulesStr = SerializeRules(self.state.rules)
    ns.Comm:SendGroup("GAME_START", table.concat({ self.state.gameId, self.state.host, playersStr, rulesStr }, "|"))

    ns.ActiveGame = game
    if game.HostStart then
        game:HostStart(self.state.players, self.state.rules)
    end
    self:NotifyChange()
    return true
end

function Lobby:EndGameToLobby()
    if not self:IsHost() then
        return
    end
    self.state.inGame = false
    ns.Comm:SendGroup("GAME_END", self.state.host)
    local game = ns:GetGame(self.state.gameId)
    if game and game.OnClose then
        game:OnClose()
    end
    ns.ActiveGame = nil
    self:BroadcastLobby()
    self:NotifyChange()
end

function Lobby:Init()
    -- Discovery (all over PARTY/INSTANCE_CHAT for 100% reliability on WoW Forever)
    ns.Comm:RegisterHandler("PING", function(sender, version)
        Lobby.discovered[ns:NameKey(sender)] = version or "?"
        if not ns:SamePlayer(sender, ns:GetPlayerFullName()) then
            ns.Comm:SendGroup("PONG", ns.VERSION)
            if Lobby:IsHost() then
                Lobby:BroadcastLobby()
            end
        end
        Lobby:NotifyChange()
    end)

    ns.Comm:RegisterHandler("PONG", function(sender, version)
        Lobby.discovered[ns:NameKey(sender)] = version or "?"
        Lobby:NotifyChange()
    end)

    -- Lobby sync from host
    ns.Comm:RegisterHandler("LOBBY_SYNC", function(sender, body)
        local parts = ns:Split(body, "|")
        local host = ns:NormalizeName(parts[1])
        if not host or not ns:SamePlayer(sender, host) then
            return
        end
        local gameId = parts[2] or "UNO"
        local inGame = (parts[3] == "1")
        local players = parts[4] and parts[4] ~= "" and ns:Split(parts[4], ",") or {}
        local rules = DeserializeRules(parts[5])

        Lobby.state.host = host
        Lobby.state.gameId = gameId
        Lobby.state.inGame = inGame
        Lobby.state.players = players
        Lobby.state.rules = rules
        Lobby.discovered[ns:NameKey(host)] = Lobby.discovered[ns:NameKey(host)] or "?"

        Lobby:NotifyChange()
    end)

    ns.Comm:RegisterHandler("LOBBY_JOIN", function(sender, body)
        if not Lobby:IsHost() then
            return
        end
        local parts = ns:Split(body, "|")
        local targetHost = parts[1]
        local version = parts[2] or parts[1] or "?"
        if targetHost and targetHost ~= "" and not ns:SamePlayer(targetHost, ns:GetPlayerFullName()) then
            return
        end
        Lobby.discovered[ns:NameKey(sender)] = version
        if Lobby.state.inGame then
            ns.Comm:SendGroup("LOBBY_ERR", sender .. "|Game already in progress.")
            return
        end
        local game = ns:GetGame(Lobby.state.gameId)
        local maxP = (game and game.maxPlayers) or ns.MAX_PLAYERS
        if not Lobby:HasPlayer(sender) then
            if #Lobby.state.players >= maxP then
                ns.Comm:SendGroup("LOBBY_ERR", sender .. "|Lobby is full (" .. maxP .. "/" .. maxP .. ").")
                return
            end
            table.insert(Lobby.state.players, sender)
            ns:Print(ns:ShortName(sender) .. " joined the lobby.")
        end
        Lobby:BroadcastLobby()
        Lobby:NotifyChange()
    end)

    ns.Comm:RegisterHandler("LOBBY_LEAVE", function(sender, body)
        if not Lobby:IsHost() then
            return
        end
        if body and body ~= "" and not ns:SamePlayer(body, ns:GetPlayerFullName()) then
            return
        end
        for i = #Lobby.state.players, 1, -1 do
            if ns:SamePlayer(Lobby.state.players[i], sender) then
                table.remove(Lobby.state.players, i)
                ns:Print(ns:ShortName(sender) .. " left the lobby.")
                break
            end
        end
        if Lobby.state.inGame and ns.ActiveGame and ns.ActiveGame.OnPlayerLeft then
            ns.ActiveGame:OnPlayerLeft(sender)
        end
        Lobby:BroadcastLobby()
        Lobby:NotifyChange()
    end)

    ns.Comm:RegisterHandler("LOBBY_CLOSE", function(sender)
        if Lobby.state.host and ns:SamePlayer(sender, Lobby.state.host) then
            ns:Print(ns:ShortName(sender) .. " closed the lobby.")
            Lobby:ResetLocal()
        end
    end)

    ns.Comm:RegisterHandler("LOBBY_ERR", function(_, body)
        local parts = ns:Split(body, "|")
        if #parts >= 2 then
            if ns:SamePlayer(parts[1], ns:GetPlayerFullName()) then
                ns:Print("|cffff5555" .. tostring(parts[2]) .. "|r")
            end
        else
            ns:Print("|cffff5555" .. tostring(body) .. "|r")
        end
    end)

    ns.Comm:RegisterHandler("GAME_START", function(sender, body)
        local parts = ns:Split(body, "|")
        local gameId = parts[1]
        local host = ns:NormalizeName(parts[2])
        if not host or not ns:SamePlayer(sender, host) then
            return
        end
        local players = parts[3] and parts[3] ~= "" and ns:Split(parts[3], ",") or {}
        local rules = DeserializeRules(parts[4])

        -- Only open game for players who actually joined
        local me = ns:GetPlayerFullName()
        local amPlaying = false
        for _, p in ipairs(players) do
            if ns:SamePlayer(p, me) then
                amPlaying = true
                break
            end
        end
        if not amPlaying then
            return
        end

        Lobby.state.host = host
        Lobby.state.gameId = gameId
        Lobby.state.players = players
        Lobby.state.rules = rules
        Lobby.state.inGame = true

        local game = ns:GetGame(gameId)
        if game then
            ns.ActiveGame = game
            if game.ClientJoin then
                game:ClientJoin(host, players, rules)
            end
        end
        Lobby:NotifyChange()
    end)

    ns.Comm:RegisterHandler("GAME_END", function(sender)
        if Lobby.state.host and ns:SamePlayer(sender, Lobby.state.host) then
            Lobby.state.inGame = false
            local game = ns:GetGame(Lobby.state.gameId)
            if game and game.OnClose then
                game:OnClose()
            end
            ns.ActiveGame = nil
            Lobby:NotifyChange()
        end
    end)

    -- Track party departures cleanly
    rosterFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
    rosterFrame:SetScript("OnEvent", function()
        if not ns:GetGroupChannel() then
            if Lobby.state.host then
                Lobby:ResetLocal()
            end
            Lobby.discovered = {}
            Lobby:NotifyChange()
            return
        end

        local currentMembers = {}
        for _, m in ipairs(ns:GetPartyMembers()) do
            currentMembers[ns:NameKey(m)] = true
        end

        if Lobby:IsHost() then
            local changed = false
            for i = #Lobby.state.players, 1, -1 do
                local p = Lobby.state.players[i]
                if not currentMembers[ns:NameKey(p)] then
                    table.remove(Lobby.state.players, i)
                    changed = true
                    ns:Print(ns:ShortName(p) .. " left the party and was removed.")
                    if Lobby.state.inGame and ns.ActiveGame and ns.ActiveGame.OnPlayerLeft then
                        ns.ActiveGame:OnPlayerLeft(p)
                    end
                end
            end
            if changed then
                Lobby:BroadcastLobby()
                Lobby:NotifyChange()
            end
        elseif Lobby.state.host and not currentMembers[ns:NameKey(Lobby.state.host)] then
            ns:Print("Lobby host left the party.")
            Lobby:ResetLocal()
        end
    end)
end

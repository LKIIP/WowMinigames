local _, ns = ...

local UI = {}
ns.UI = UI

local BACKDROP_DARK = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true,
    tileSize = 32,
    edgeSize = 24,
    insets = { left = 6, right = 6, top = 6, bottom = 6 },
}

local BACKDROP_PANEL = {
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true,
    tileSize = 16,
    edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
}

UI.BACKDROP_DARK = BACKDROP_DARK
UI.BACKDROP_PANEL = BACKDROP_PANEL

local hubFrame
local seatRows = {}
local ruleCheckboxes = {}
local statusText, discoveredText
local btnHost, btnJoin, btnLeave, btnStart, btnCloseLobby, btnOpenGame
local combatHiddenHub = false
local combatHiddenUno = false

local MINIMAP_SHAPES = {
    ["ROUND"]                 = { true,  true,  true,  true  },
    ["SQUARE"]                = { false, false, false, false },
    ["CORNER-TOPLEFT"]        = { false, false, false, true  },
    ["CORNER-TOPRIGHT"]       = { false, false, true,  false },
    ["CORNER-BOTTOMLEFT"]     = { false, true,  false, false },
    ["CORNER-BOTTOMRIGHT"]    = { true,  false, false, false },
    ["SIDE-LEFT"]             = { false, true,  false, true  },
    ["SIDE-RIGHT"]            = { true,  false, true,  false },
    ["SIDE-TOP"]              = { false, false, true,  true  },
    ["SIDE-BOTTOM"]           = { true,  true,  false, false },
    ["TRICORNER-TOPLEFT"]     = { false, true,  true,  true  },
    ["TRICORNER-TOPRIGHT"]    = { true,  false, true,  true  },
    ["TRICORNER-BOTTOMLEFT"]  = { true,  true,  false, true  },
    ["TRICORNER-BOTTOMRIGHT"] = { true,  true,  true,  false },
}

local function CreateMinimapButton()
    local btn = CreateFrame("Button", "WowMinigamesMinimapButton", Minimap)
    btn:SetSize(32, 32)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(8)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")
    btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(22, 22)
    bg:SetPoint("CENTER")
    bg:SetColorTexture(0.08, 0.12, 0.2, 0.95)

    local label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("CENTER", 0, 0)
    label:SetText("|cff00ccffMG|r")

    local border = btn:CreateTexture(nil, "OVERLAY")
    border:SetSize(54, 54)
    border:SetPoint("TOPLEFT", -1, 1)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    local function UpdatePosition()
        btn:ClearAllPoints()
        if WowMinigamesDB and WowMinigamesDB.minimapFreePos then
            local pos = WowMinigamesDB.minimapFreePos
            btn:SetPoint("CENTER", Minimap, "CENTER", pos.x or -80, pos.y or -80)
            return
        end

        local angle = math.rad((WowMinigamesDB and WowMinigamesDB.minimapAngle) or 220)
        local x, y = math.cos(angle), math.sin(angle)
        local q = 1
        if x < 0 then q = q + 1 end
        if y > 0 then q = q + 2 end

        local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
        local quadTable = MINIMAP_SHAPES[shape] or MINIMAP_SHAPES["ROUND"]
        local w = (Minimap:GetWidth() / 2) + 5
        local h = (Minimap:GetHeight() / 2) + 5

        if quadTable[q] then
            x, y = x * w, y * h
        else
            local diagW = math.sqrt(2 * (w * w)) - 10
            local diagH = math.sqrt(2 * (h * h)) - 10
            x = math.max(-w, math.min(x * diagW, w))
            y = math.max(-h, math.min(y * diagH, h))
        end

        btn:SetPoint("CENTER", Minimap, "CENTER", x, y)
    end

    btn:SetScript("OnDragStart", function(self)
        local freeDrag = IsShiftKeyDown() or (WowMinigamesDB and WowMinigamesDB.minimapFreePos ~= nil)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            if not mx or not my then return end
            local cx, cy = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            cx, cy = cx / scale, cy / scale
            local dx, dy = cx - mx, cy - my

            if freeDrag or IsShiftKeyDown() then
                freeDrag = true
                if WowMinigamesDB then
                    WowMinigamesDB.minimapFreePos = { x = dx, y = dy }
                end
            else
                local angle = math.deg(math.atan2(dy, dx))
                if WowMinigamesDB then
                    WowMinigamesDB.minimapAngle = angle
                    WowMinigamesDB.minimapFreePos = nil
                end
            end
            UpdatePosition()
        end)
    end)

    btn:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)

    btn:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
            if WowMinigamesDB and WowMinigamesDB.minimapFreePos then
                local pos = WowMinigamesDB.minimapFreePos
                WowMinigamesDB.minimapAngle = math.deg(math.atan2(pos.y or -1, pos.x or -1))
                WowMinigamesDB.minimapFreePos = nil
                UpdatePosition()
                ns:Print("Minimap button snapped back to minimap edge.")
            end
            return
        end
        UI:ToggleMain()
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("WoW Minigames", 0, 0.8, 1)
        GameTooltip:AddLine("Left-click: Open Lobby / Active Game", 1, 1, 1)
        GameTooltip:AddLine("Drag: Move around minimap (round & square)", 0.7, 0.7, 0.7)
        GameTooltip:AddLine("Shift + Drag: Move freely anywhere", 0.7, 0.7, 0.7)
        if WowMinigamesDB and WowMinigamesDB.minimapFreePos then
            GameTooltip:AddLine("Right-click: Snap back to minimap edge", 0.4, 0.9, 1)
        end
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    -- Re-adjust automatically if another addon resizes or reshapes the minimap after login
    C_Timer.After(1, UpdatePosition)
    UpdatePosition()
    UI.minimapButton = btn
end

function UI:BuildHub()
    local f = CreateFrame("Frame", "WowMinigamesHubFrame", UIParent, "BackdropTemplate")
    f:SetSize(540, 470)
    f:SetPoint("CENTER")
    f:SetBackdrop(BACKDROP_DARK)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetClampedToScreen(true)
    f:SetFrameStrata("HIGH")
    f:Hide()

    if UISpecialFrames then
        table.insert(UISpecialFrames, "WowMinigamesHubFrame")
    end

    -- Title
    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 18, -16)
    title:SetText("|cff00ccffWoW Minigames|r  |cffaaaaaaUNO Lobby|r")

    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", -6, -6)

    -- Scan Party Button
    local scanBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    scanBtn:SetSize(96, 22)
    scanBtn:SetPoint("TOPRIGHT", closeBtn, "TOPLEFT", -4, -4)
    scanBtn:SetText("Scan Party")
    scanBtn:SetScript("OnClick", function()
        ns.Lobby:ScanParty()
    end)

    -- Status line
    statusText = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    statusText:SetPoint("TOPLEFT", 18, -44)
    statusText:SetWidth(504)
    statusText:SetJustifyH("LEFT")
    statusText:SetText("No active lobby. Click Host UNO Lobby to start!")

    -- Left Panel: Lobby Seats & Party Discovery
    local leftPanel = CreateFrame("Frame", nil, f, "BackdropTemplate")
    leftPanel:SetSize(248, 330)
    leftPanel:SetPoint("TOPLEFT", 16, -68)
    leftPanel:SetBackdrop(BACKDROP_PANEL)
    leftPanel:SetBackdropColor(0.08, 0.08, 0.11, 0.9)
    leftPanel:SetBackdropBorderColor(0.35, 0.35, 0.45, 0.9)

    local seatsTitle = leftPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    seatsTitle:SetPoint("TOPLEFT", 10, -10)
    seatsTitle:SetText("Lobby Seats (Max 5 Players)")

    for i = 1, ns.MAX_PLAYERS do
        local row = CreateFrame("Frame", nil, leftPanel, "BackdropTemplate")
        row:SetSize(228, 30)
        row:SetPoint("TOPLEFT", 10, -32 - (i - 1) * 34)
        row:SetBackdrop(BACKDROP_PANEL)
        row:SetBackdropColor(0.14, 0.14, 0.18, 0.85)
        row:SetBackdropBorderColor(0.28, 0.28, 0.35, 0.8)

        local txt = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        txt:SetPoint("LEFT", 10, 0)
        txt:SetWidth(170)
        txt:SetJustifyH("LEFT")
        row.text = txt

        local kick = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
        kick:SetSize(38, 20)
        kick:SetPoint("RIGHT", -6, 0)
        kick:SetText("Kick")
        kick:Hide()
        row.kickBtn = kick

        seatRows[i] = row
    end

    local discTitle = leftPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    discTitle:SetPoint("TOPLEFT", 10, -210)
    discTitle:SetText("Party Members with Addon:")

    discoveredText = leftPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    discoveredText:SetPoint("TOPLEFT", 10, -226)
    discoveredText:SetSize(228, 92)
    discoveredText:SetJustifyH("LEFT")
    discoveredText:SetJustifyV("TOP")
    discoveredText:SetText("Click 'Scan Party' to check who has WoW Minigames.")

    -- Right Panel: UNO House Rules
    local rightPanel = CreateFrame("Frame", nil, f, "BackdropTemplate")
    rightPanel:SetSize(252, 330)
    rightPanel:SetPoint("TOPRIGHT", -16, -68)
    rightPanel:SetBackdrop(BACKDROP_PANEL)
    rightPanel:SetBackdropColor(0.08, 0.08, 0.11, 0.9)
    rightPanel:SetBackdropBorderColor(0.35, 0.35, 0.45, 0.9)

    local rulesTitle = rightPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    rulesTitle:SetPoint("TOPLEFT", 10, -10)
    rulesTitle:SetText("UNO House Rules")

    local rulesHint = rightPanel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    rulesHint:SetPoint("TOPLEFT", 10, -26)
    rulesHint:SetText("Hover each rule for details (Host toggles)")

    for idx, ruleDef in ipairs(ns.UnoRules.LIST) do
        local cb = CreateFrame("CheckButton", nil, rightPanel, "UICheckButtonTemplate")
        cb:SetSize(24, 24)
        cb:SetPoint("TOPLEFT", 8, -46 - (idx - 1) * 32)
        cb.ruleKey = ruleDef.key

        local lbl = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        lbl:SetPoint("LEFT", cb, "RIGHT", 4, 0)
        lbl:SetText(ruleDef.label)
        cb.label = lbl

        cb:SetScript("OnClick", function(self)
            local checked = self:GetChecked() and true or false
            if ns.Lobby:IsHost() and not ns.Lobby.state.inGame then
                ns.Lobby:SetRule(self.ruleKey, checked)
            elseif not ns.Lobby.state.host then
                -- Save preference before hosting
                if WowMinigamesDB and WowMinigamesDB.unoRules then
                    WowMinigamesDB.unoRules[self.ruleKey] = checked
                end
            else
                -- Guest cannot edit; revert checkbox
                UI:RefreshHub()
            end
        end)

        cb:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(ruleDef.label, 1, 0.85, 0)
            GameTooltip:AddLine(ruleDef.tooltip, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        cb:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)

        ruleCheckboxes[ruleDef.key] = cb
    end

    -- Auto-hide in combat toggle at bottom of right panel
    local combatCB = CreateFrame("CheckButton", nil, rightPanel, "UICheckButtonTemplate")
    combatCB:SetSize(22, 22)
    combatCB:SetPoint("BOTTOMLEFT", 8, 8)
    local combatLbl = combatCB:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    combatLbl:SetPoint("LEFT", combatCB, "RIGHT", 4, 0)
    combatLbl:SetText("Auto-hide windows in combat")
    combatCB:SetChecked(WowMinigamesDB and WowMinigamesDB.hideInCombat or false)
    combatCB:SetScript("OnClick", function(self)
        if WowMinigamesDB then
            WowMinigamesDB.hideInCombat = self:GetChecked() and true or false
        end
    end)

    -- Bottom Action Buttons
    btnHost = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    btnHost:SetSize(140, 28)
    btnHost:SetPoint("BOTTOMLEFT", 16, 18)
    btnHost:SetText("Host UNO Lobby")
    btnHost:SetScript("OnClick", function()
        ns.Lobby:CreateLobby("UNO")
    end)

    btnJoin = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    btnJoin:SetSize(120, 28)
    btnJoin:SetPoint("BOTTOMLEFT", 16, 18)
    btnJoin:SetText("Join Lobby")
    btnJoin:SetScript("OnClick", function()
        ns.Lobby:JoinLobby()
    end)

    btnLeave = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    btnLeave:SetSize(120, 28)
    btnLeave:SetPoint("BOTTOMLEFT", 16, 18)
    btnLeave:SetText("Leave Lobby")
    btnLeave:SetScript("OnClick", function()
        ns.Lobby:LeaveLobby()
    end)

    btnStart = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    btnStart:SetSize(130, 28)
    btnStart:SetPoint("BOTTOMLEFT", 16, 18)
    btnStart:SetText("Start UNO!")
    btnStart:SetScript("OnClick", function()
        ns.Lobby:StartGame()
    end)

    btnCloseLobby = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    btnCloseLobby:SetSize(120, 28)
    btnCloseLobby:SetPoint("LEFT", btnStart, "RIGHT", 10, 0)
    btnCloseLobby:SetText("Close Lobby")
    btnCloseLobby:SetScript("OnClick", function()
        ns.Lobby:DisbandLobby()
    end)

    btnOpenGame = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    btnOpenGame:SetSize(140, 28)
    btnOpenGame:SetPoint("BOTTOMRIGHT", -16, 18)
    btnOpenGame:SetText("Open UNO Table")
    btnOpenGame:SetScript("OnClick", function()
        if ns.UnoUI and ns.UnoUI.Show then
            ns.UnoUI:Show()
        end
    end)

    hubFrame = f
    UI.hubFrame = f
end

function UI:RefreshHub()
    if not hubFrame then return end

    local s = ns.Lobby.state
    local isHost = ns.Lobby:IsHost()
    local inLobby = ns.Lobby:IsInLobby()
    local inGroup = ns:GetGroupChannel() ~= nil

    -- Status banner
    if not inGroup then
        statusText:SetText("|cffffaa33Join a party (2-5 players) to host or join a minigame.|r")
    elseif not s.host then
        statusText:SetText("|cff88ff88In party.|r Click |cffffff00Host UNO Lobby|r or wait for a party member to host.")
    elseif s.inGame then
        statusText:SetText("|cff00ff88UNO game in progress!|r Host: " .. ns:ShortName(s.host) .. " (" .. #s.players .. "/5)")
    elseif isHost then
        statusText:SetText("|cff00ccffYou are hosting UNO|r (" .. #s.players .. "/5 players). Need at least 2 to start.")
    else
        statusText:SetText("|cff00ccff" .. ns:ShortName(s.host) .. " is hosting UNO|r (" .. #s.players .. "/5 players).")
    end

    -- Seats
    for i = 1, ns.MAX_PLAYERS do
        local row = seatRows[i]
        local pName = s.players[i]
        if pName then
            local tag = ns:SamePlayer(pName, s.host) and " |cffffd100[Host]|r" or ""
            row.text:SetText(i .. ". " .. ns:ShortName(pName) .. tag)
            row:SetBackdropColor(0.14, 0.22, 0.30, 0.9)
            if isHost and not s.inGame and not ns:SamePlayer(pName, s.host) then
                row.kickBtn:Show()
                row.kickBtn:SetScript("OnClick", function()
                    ns.Lobby:KickPlayer(pName)
                end)
            else
                row.kickBtn:Hide()
            end
        else
            row.text:SetText("|cff666666" .. i .. ". Empty Seat|r")
            row:SetBackdropColor(0.11, 0.11, 0.14, 0.7)
            row.kickBtn:Hide()
        end
    end

    -- Discovered party members
    local discLines = {}
    for _, member in ipairs(ns:GetPartyMembers()) do
        local ver = ns.Lobby.discovered[ns:NameKey(member)]
        if ver then
            table.insert(discLines, "|cff55ff55•|r " .. ns:ShortName(member) .. " |cff888888(v" .. ver .. ")|r")
        else
            table.insert(discLines, "|cff777777• " .. ns:ShortName(member) .. " (not detected)|r")
        end
    end
    discoveredText:SetText(table.concat(discLines, "\n"))

    -- House rule checkboxes
    local canEditRules = (not s.host) or (isHost and not s.inGame)
    local activeRules = s.host and s.rules or ns.Lobby:LoadDefaultRules("UNO")
    for _, ruleDef in ipairs(ns.UnoRules.LIST) do
        local cb = ruleCheckboxes[ruleDef.key]
        if cb then
            cb:SetChecked(activeRules[ruleDef.key] and true or false)
            if canEditRules then
                cb:Enable()
                cb.label:SetTextColor(1, 1, 1)
            else
                cb:Disable()
                cb.label:SetTextColor(0.6, 0.6, 0.6)
            end
        end
    end

    -- Buttons visibility
    btnHost:Hide()
    btnJoin:Hide()
    btnLeave:Hide()
    btnStart:Hide()
    btnCloseLobby:Hide()
    btnOpenGame:Hide()

    if not s.host then
        btnHost:Show()
        if inGroup then
            btnHost:Enable()
        else
            btnHost:Disable()
        end
    elseif isHost then
        btnStart:Show()
        btnCloseLobby:Show()
        if not s.inGame and #s.players >= 2 then
            btnStart:Enable()
        else
            btnStart:Disable()
        end
    else
        if inLobby then
            btnLeave:Show()
        elseif not s.inGame and #s.players < ns.MAX_PLAYERS then
            btnJoin:Show()
        end
    end

    if s.inGame and ns.Uno and ns.Uno.view.active then
        btnOpenGame:Show()
    end
end

function UI:ToggleHub()
    if not hubFrame then return end
    if hubFrame:IsShown() then
        hubFrame:Hide()
    else
        hubFrame:Show()
        ns.Lobby:ScanParty()
        self:RefreshHub()
    end
end

function UI:ToggleMain()
    if ns.Uno and ns.Uno.view.active and ns.UnoUI and ns.UnoUI.frame then
        if ns.UnoUI.frame:IsShown() then
            ns.UnoUI:Hide()
        else
            ns.UnoUI:Show()
        end
    else
        self:ToggleHub()
    end
end

function UI:Init()
    self:BuildHub()
    CreateMinimapButton()

    ns.Lobby:OnChange(function()
        UI:RefreshHub()
    end)

    -- Slash commands
    SLASH_WOWMINIGAMES1 = "/mg"
    SLASH_WOWMINIGAMES2 = "/minigames"
    SLASH_WOWMINIGAMES3 = "/uno"
    SlashCmdList["WOWMINIGAMES"] = function(msg)
        msg = (msg or ""):lower():match("^%s*(.-)%s*$")
        if msg == "lobby" then
            UI:ToggleHub()
        elseif msg == "scan" then
            ns.Lobby:ScanParty()
            ns:Print("Scanning party for WoW Minigames...")
        elseif msg == "debug" then
            ns.debugMode = not ns.debugMode
            ns:Print("Debug mode: " .. (ns.debugMode and "|cff55ff55ON|r" or "|cffff5555OFF|r") .. " (Me: " .. tostring(ns:GetPlayerFullName()) .. ", Channel: " .. tostring(ns:GetGroupChannel()) .. ")")
        else
            UI:ToggleMain()
        end
    end

    -- Optional auto-hide in combat
    local combatFrame = CreateFrame("Frame")
    combatFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
    combatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    combatFrame:SetScript("OnEvent", function(_, event)
        if not (WowMinigamesDB and WowMinigamesDB.hideInCombat) then
            return
        end
        if event == "PLAYER_REGEN_DISABLED" then
            if hubFrame and hubFrame:IsShown() then
                combatHiddenHub = true
                hubFrame:Hide()
            end
            if ns.UnoUI and ns.UnoUI.frame and ns.UnoUI.frame:IsShown() then
                combatHiddenUno = true
                ns.UnoUI:Hide()
            end
        elseif event == "PLAYER_REGEN_ENABLED" then
            if combatHiddenHub and hubFrame then
                combatHiddenHub = false
                hubFrame:Show()
            end
            if combatHiddenUno and ns.UnoUI and ns.Uno and ns.Uno.view.active then
                combatHiddenUno = false
                ns.UnoUI:Show()
            end
        end
    end)
end

local _, ns = ...

local UnoUI = {}
ns.UnoUI = UnoUI

local MEDIA = "Interface\\AddOns\\" .. ns.ADDON_NAME .. "\\Media\\"
local CARD_FONT = "Fonts\\FRIZQT__.TTF"

local CARD_TEXTURES = {
    R = MEDIA .. "card_red.tga",
    Y = MEDIA .. "card_yellow.tga",
    G = MEDIA .. "card_green.tga",
    B = MEDIA .. "card_blue.tga",
    W = MEDIA .. "card_wild.tga",
    BACK = MEDIA .. "card_back.tga",
}

local COLOR_RGB = {
    R = { 0.77, 0.16, 0.22 }, -- Warrior / Crimson Red
    Y = { 0.91, 0.77, 0.22 }, -- Rogue Yellow
    G = { 0.37, 0.64, 0.29 }, -- Hunter Green
    B = { 0.11, 0.43, 0.82 }, -- Shaman Blue
    W = { 0.46, 0.38, 0.78 }, -- Wild / Arcane-Warlock
}

local CLASS_INFO = {
    R = { name = "Warrior", color = "Red",    icon = "Interface\\Icons\\ClassIcon_Warrior" },
    Y = { name = "Rogue",   color = "Yellow", icon = "Interface\\Icons\\ClassIcon_Rogue" },
    G = { name = "Hunter",  color = "Green",  icon = "Interface\\Icons\\ClassIcon_Hunter" },
    B = { name = "Shaman",  color = "Blue",   icon = "Interface\\Icons\\ClassIcon_Shaman" },
    W = { name = "Arcane",  color = "Wild",   icon = "Interface\\Icons\\Spell_Nature_AstralRecal" },
}

-- Iconic Blizzard WoW ability pictography for every class color & card value
local CARD_ICONS = {
    R = { -- Warrior (Crimson Red)
        ["0"]  = { icon = "Interface\\Icons\\Ability_Warrior_Charge",        name = "Charge" },
        ["1"]  = { icon = "Interface\\Icons\\Ability_Warrior_Cleave",        name = "Cleave" },
        ["2"]  = { icon = "Interface\\Icons\\Ability_Warrior_BattleShout",   name = "Battle Shout" },
        ["3"]  = { icon = "Interface\\Icons\\Ability_Warrior_Sunder",        name = "Sunder Armor" },
        ["4"]  = { icon = "Interface\\Icons\\Ability_Whirlwind",             name = "Whirlwind" },
        ["5"]  = { icon = "Interface\\Icons\\Ability_Warrior_ShieldWall",    name = "Shield Wall" },
        ["6"]  = { icon = "Interface\\Icons\\Ability_Warrior_SavageBlow",    name = "Mortal Strike" },
        ["7"]  = { icon = "Interface\\Icons\\INV_Sword_48",                  name = "Execute" },
        ["8"]  = { icon = "Interface\\Icons\\Ability_Warrior_Revenge",       name = "Revenge" },
        ["9"]  = { icon = "Interface\\Icons\\Ability_CriticalStrike",        name = "Recklessness" },
        ["S"]  = { icon = "Interface\\Icons\\Ability_Warrior_ShieldBash",    name = "Shield Bash" },
        ["V"]  = { icon = "Interface\\Icons\\Ability_Warrior_Disarm",        name = "Disarm" },
        ["D2"] = { icon = "Interface\\Icons\\Ability_Warrior_PunishingBlow", name = "Overpower" },
    },
    Y = { -- Rogue (Rogue Yellow)
        ["0"]  = { icon = "Interface\\Icons\\Ability_Stealth",                  name = "Stealth" },
        ["1"]  = { icon = "Interface\\Icons\\Spell_Shadow_RitualOfSacrifice",   name = "Sinister Strike" },
        ["2"]  = { icon = "Interface\\Icons\\Ability_BackStab",                 name = "Backstab" },
        ["3"]  = { icon = "Interface\\Icons\\Ability_Rogue_Eviscerate",         name = "Eviscerate" },
        ["4"]  = { icon = "Interface\\Icons\\Ability_Rogue_SliceDice",          name = "Slice & Dice" },
        ["5"]  = { icon = "Interface\\Icons\\Ability_Rogue_Sprint",             name = "Sprint" },
        ["6"]  = { icon = "Interface\\Icons\\Ability_Vanish",                   name = "Vanish" },
        ["7"]  = { icon = "Interface\\Icons\\Ability_Rogue_Ambush",             name = "Ambush" },
        ["8"]  = { icon = "Interface\\Icons\\Spell_Shadow_ShadowWard",          name = "Evasion" },
        ["9"]  = { icon = "Interface\\Icons\\Ability_CheapShot",                name = "Cheap Shot" },
        ["S"]  = { icon = "Interface\\Icons\\Ability_Sap",                      name = "Sap" },
        ["V"]  = { icon = "Interface\\Icons\\Ability_Kick",                     name = "Kick" },
        ["D2"] = { icon = "Interface\\Icons\\Ability_Rogue_KidneyShot",         name = "Kidney Shot" },
    },
    G = { -- Hunter (Hunter Green)
        ["0"]  = { icon = "Interface\\Icons\\Ability_Hunter_SniperShot",    name = "Hunter's Mark" },
        ["1"]  = { icon = "Interface\\Icons\\Ability_ImpalingBolt",         name = "Arcane Shot" },
        ["2"]  = { icon = "Interface\\Icons\\Ability_Hunter_Quickshot",     name = "Serpent Sting" },
        ["3"]  = { icon = "Interface\\Icons\\Ability_UpgradeGlaive",        name = "Multi-Shot" },
        ["4"]  = { icon = "Interface\\Icons\\INV_Spear_07",                 name = "Aimed Shot" },
        ["5"]  = { icon = "Interface\\Icons\\Ability_Rogue_FeignDeath",     name = "Feign Death" },
        ["6"]  = { icon = "Interface\\Icons\\Ability_Mount_JungleTiger",    name = "Cheetah" },
        ["7"]  = { icon = "Interface\\Icons\\Ability_Hunter_BeastTaming",   name = "Tame Beast" },
        ["8"]  = { icon = "Interface\\Icons\\Ability_Hunter_RunningShot",   name = "Rapid Fire" },
        ["9"]  = { icon = "Interface\\Icons\\Ability_Hunter_MendPet",       name = "Mend Pet" },
        ["S"]  = { icon = "Interface\\Icons\\Spell_Frost_ChainsOfIce",      name = "Freezing Trap" },
        ["V"]  = { icon = "Interface\\Icons\\Ability_Rogue_Trip",           name = "Wing Clip" },
        ["D2"] = { icon = "Interface\\Icons\\Ability_Marksmanship",         name = "Volley" },
    },
    B = { -- Shaman (Shaman Blue)
        ["0"]  = { icon = "Interface\\Icons\\Spell_Nature_Lightning",       name = "Lightning Bolt" },
        ["1"]  = { icon = "Interface\\Icons\\Spell_Nature_EarthShock",      name = "Earth Shock" },
        ["2"]  = { icon = "Interface\\Icons\\Spell_Fire_FlameShock",        name = "Flame Shock" },
        ["3"]  = { icon = "Interface\\Icons\\Spell_Frost_FrostShock",       name = "Frost Shock" },
        ["4"]  = { icon = "Interface\\Icons\\Spell_Nature_ChainLightning",  name = "Chain Lightning" },
        ["5"]  = { icon = "Interface\\Icons\\Spell_Nature_MagicImmunity",   name = "Healing Wave" },
        ["6"]  = { icon = "Interface\\Icons\\Spell_Nature_SpiritWolf",      name = "Ghost Wolf" },
        ["7"]  = { icon = "Interface\\Icons\\Spell_Nature_Windfury",        name = "Windfury" },
        ["8"]  = { icon = "Interface\\Icons\\Spell_Nature_Reincarnation",   name = "Reincarnation" },
        ["9"]  = { icon = "Interface\\Icons\\Spell_Fire_SearingTotem",      name = "Searing Totem" },
        ["S"]  = { icon = "Interface\\Icons\\Spell_Nature_GroundingTotem",  name = "Grounding" },
        ["V"]  = { icon = "Interface\\Icons\\Spell_Nature_Purge",           name = "Purge" },
        ["D2"] = { icon = "Interface\\Icons\\Spell_Nature_BloodLust",       name = "Bloodlust" },
    },
    W = { -- Wild Cards
        ["W"]  = { icon = "Interface\\Icons\\Spell_Nature_AstralRecal",     name = "Astral Shift" },
        ["D4"] = { icon = "Interface\\Icons\\Spell_Shadow_RainOfFire",      name = "Rain of Fire" },
    },
}

local CARD_W, CARD_H = 88, 128
local CARD_GAP = 8

local frame
local oppSeats = {}
local handButtons = {}
local handContent, handScroll
local drawBtn, discardCard, activeColorBadge, activeColorText
local dirText, turnBanner, actionText
local unoBtn, unoGlow, unoPulseAnim, passBtn, endBtn, lobbyBtn
local dirRingTex, dirSpinAnim, dirSpinRot, dirFlashAnim
local stackBurstTex, stackPulseAnim, stackCountText
local discardPopAnim
local toastFrame, toastText, toastAnim
local wildOverlay, swapOverlay, swapButtons, victoryOverlay, victoryText, playAgainBtn

local pendingWildCard = nil
local prevDirection = nil
local prevTopCard = nil
local prevLastAction = nil
local prevPendingDraw = 0

local function GetCardSymbol(code)
    local _, v = ns.Uno.ParseCard(code)
    if code == "WW" then return "W" end
    if code == "WD4" then return "+4" end
    if v == "S" then return "SKIP" end
    if v == "V" then return "REV" end
    if v == "D2" then return "+2" end
    return v or "?"
end

local function GetCardEffectText(code)
    local c, v = ns.Uno.ParseCard(code)
    if code == "WW" then return "Pick any class" end
    if code == "WD4" then return "Pick class & +4" end
    if v == "S" then return "Skip next turn" end
    if v == "V" then return "Reverse order" end
    if v == "D2" then return "Next draws +2" end
    local cls = CLASS_INFO[c]
    return cls and cls.name or ""
end

local function GetCardAbility(code)
    local c, v = ns.Uno.ParseCard(code)
    if c and v and CARD_ICONS[c] and CARD_ICONS[c][v] then
        return CARD_ICONS[c][v]
    end
    return nil
end

-- Hearthstone-inspired, WoW-native Card Frame:
--  * Class-colored sculpted outer body with classic WoW gold/stone trim
--  * Top-left Mana-Gem-style Value Medallion (0-9, +2, +4, SKIP, REV, W)
--  * Upper Portrait Frame displaying the Blizzard WoW Class Ability Icon
--  * Mid-card Stone/Iron Nameplate Ribbon showing the ability name
--  * Lower Warm Parchment Text Plate showing Class / Card Effect
--  * Bottom-right Class Crest Medallion
local function CreateCardWidget(parent, w, h, isDeckBack)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(w, h)

    -- Outer class-colored card body
    local art = btn:CreateTexture(nil, "BACKGROUND")
    art:SetPoint("TOPLEFT", 2, -2)
    art:SetPoint("BOTTOMRIGHT", -2, 2)
    art:SetTexture(CARD_TEXTURES.BACK)
    btn.art = art

    -- Classic WoW subtle vertical lighting gradient (adds depth without glossy AI shine)
    local shade = btn:CreateTexture(nil, "BORDER")
    shade:SetPoint("TOPLEFT", 3, -3)
    shade:SetPoint("BOTTOMRIGHT", -3, 3)
    shade:SetColorTexture(1, 1, 1, 1)
    if shade.SetGradient and CreateColor then
        shade:SetGradient("VERTICAL", CreateColor(0, 0, 0, 0.36), CreateColor(1, 1, 1, 0.08))
    else
        shade:SetColorTexture(0, 0, 0, 0.14)
    end
    btn.shade = shade

    -- Classic WoW gilded frame border
    btn:SetBackdrop({
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 14,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    btn:SetBackdropBorderColor(0.86, 0.74, 0.44, 0.98)

    -- Playable / Jump-In outer glow
    local glow = btn:CreateTexture(nil, "OVERLAY")
    glow:SetPoint("TOPLEFT", -6, 6)
    glow:SetPoint("BOTTOMRIGHT", 6, -6)
    glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    glow:SetBlendMode("ADD")
    glow:Hide()
    btn.glow = glow

    if isDeckBack then
        local mid = btn:CreateFontString(nil, "OVERLAY")
        mid:SetFont(CARD_FONT, math.max(15, math.floor(w * 0.22)), "THICKOUTLINE")
        mid:SetPoint("CENTER", 0, 0)
        mid:SetShadowOffset(2, -2)
        mid:SetShadowColor(0, 0, 0, 0.95)
        btn.centerText = mid
        return btn
    end

    -- 1. Upper Portrait Frame (Blizzard Ability Icon)
    local portraitSize = math.floor(w * 0.58)
    local portraitFrame = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    portraitFrame:SetSize(portraitSize + 6, portraitSize + 6)
    portraitFrame:SetPoint("TOP", 0, -9)
    portraitFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    portraitFrame:SetBackdropColor(0.05, 0.05, 0.07, 1)
    portraitFrame:SetBackdropBorderColor(0.88, 0.76, 0.44, 1)
    portraitFrame:EnableMouse(false)
    btn.portraitFrame = portraitFrame

    local portraitTex = portraitFrame:CreateTexture(nil, "ARTWORK")
    portraitTex:SetSize(portraitSize, portraitSize)
    portraitTex:SetPoint("CENTER")
    portraitTex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    btn.portraitTex = portraitTex

    -- 2. Mid-card Nameplate Ribbon (Hearthstone-style title bar)
    local ribbon = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    ribbon:SetSize(w - 10, 17)
    ribbon:SetPoint("TOP", portraitFrame, "BOTTOM", 0, 3)
    ribbon:SetFrameLevel(btn:GetFrameLevel() + 2)
    ribbon:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 8,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    ribbon:SetBackdropColor(0.11, 0.09, 0.08, 0.96)
    ribbon:SetBackdropBorderColor(0.75, 0.64, 0.38, 0.95)
    ribbon:EnableMouse(false)
    btn.ribbon = ribbon

    local abilityText = ribbon:CreateFontString(nil, "OVERLAY")
    abilityText:SetFont(CARD_FONT, math.max(8, math.floor(w * 0.10)), "OUTLINE")
    abilityText:SetPoint("CENTER", 0, 0)
    abilityText:SetWidth(w - 16)
    abilityText:SetWordWrap(false)
    abilityText:SetTextColor(1, 0.95, 0.80)
    btn.abilityText = abilityText

    -- 3. Lower Warm WoW Parchment Text Box
    local parchH = math.max(26, h - (9 + portraitSize + 6 + 15 + 9))
    local parch = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    parch:SetSize(w - 14, parchH)
    parch:SetPoint("BOTTOM", 0, 7)
    parch:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 8,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    parch:SetBackdropColor(0.86, 0.78, 0.60, 0.95)
    parch:SetBackdropBorderColor(0.45, 0.35, 0.22, 0.95)
    parch:EnableMouse(false)
    btn.parch = parch

    local effectText = parch:CreateFontString(nil, "OVERLAY")
    effectText:SetFont(CARD_FONT, math.max(8, math.floor(w * 0.10)), "")
    effectText:SetPoint("CENTER", -4, 0)
    effectText:SetWidth(w - 28)
    effectText:SetTextColor(0.14, 0.10, 0.06)
    btn.effectText = effectText

    -- 4. Top-Left Value Medallion (Mana-Gem style badge overlapping corner)
    local gemSize = math.max(24, math.floor(w * 0.30))
    local gem = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    gem:SetSize(gemSize, gemSize)
    gem:SetPoint("TOPLEFT", -3, 3)
    gem:SetFrameLevel(btn:GetFrameLevel() + 4)
    gem:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    gem:SetBackdropColor(0.10, 0.24, 0.52, 1)
    gem:SetBackdropBorderColor(0.95, 0.84, 0.48, 1)
    gem:EnableMouse(false)
    btn.gem = gem
    btn.baseGemSize = gemSize

    local gemText = gem:CreateFontString(nil, "OVERLAY")
    gemText:SetFont(CARD_FONT, math.max(11, math.floor(gemSize * 0.52)), "THICKOUTLINE")
    gemText:SetPoint("CENTER", 0, 0)
    gemText:SetShadowOffset(1, -1)
    gemText:SetShadowColor(0, 0, 0, 1)
    btn.gemText = gemText

    -- 5. Bottom-Right Class Crest Medallion
    local crestSize = math.max(18, math.floor(w * 0.23))
    local crest = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    crest:SetSize(crestSize + 4, crestSize + 4)
    crest:SetPoint("BOTTOMRIGHT", 2, -2)
    crest:SetFrameLevel(btn:GetFrameLevel() + 4)
    crest:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 8,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    crest:SetBackdropColor(0.08, 0.08, 0.10, 1)
    crest:SetBackdropBorderColor(0.90, 0.78, 0.45, 1)
    crest:EnableMouse(false)
    btn.crest = crest

    local crestTex = crest:CreateTexture(nil, "ARTWORK")
    crestTex:SetSize(crestSize, crestSize)
    crestTex:SetPoint("CENTER")
    crestTex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    btn.crestTex = crestTex

    return btn
end

local function StyleCardFrame(btn, cardCode, highlightMode)
    local c = ns.Uno.ParseCard(cardCode)
    local rgb = COLOR_RGB[c] or COLOR_RGB.W
    local cls = CLASS_INFO[c] or CLASS_INFO.W

    btn.art:SetTexture(CARD_TEXTURES[c] or CARD_TEXTURES.W)

    -- Portrait ability icon + ribbon name
    local ability = GetCardAbility(cardCode)
    if ability then
        btn.portraitTex:SetTexture(ability.icon)
        btn.abilityText:SetText(ability.name)
    else
        btn.portraitTex:SetTexture(cls.icon)
        btn.abilityText:SetText(cls.name)
    end

    -- Lower parchment effect / suit label
    btn.effectText:SetText(GetCardEffectText(cardCode))

    -- Top-left Value Gem (tinted to class color for instant scanning)
    local sym = GetCardSymbol(cardCode)
    local gemSize = btn.baseGemSize or 26
    local isWord = (#sym >= 3)
    btn.gem:SetSize(isWord and math.floor(gemSize * 1.34) or gemSize, gemSize)
    btn.gem:SetBackdropColor(rgb[1] * 0.75, rgb[2] * 0.75, rgb[3] * 0.75, 1)
    btn.gemText:SetFont(CARD_FONT, isWord and math.max(8, math.floor(gemSize * 0.34)) or math.max(12, math.floor(gemSize * 0.56)), "THICKOUTLINE")
    btn.gemText:SetText(sym)
    btn.gemText:SetTextColor(1, 0.98, 0.88)

    -- Bottom-right Class Crest
    btn.crestTex:SetTexture(cls.icon)

    -- Highlighting state
    if highlightMode == "PLAYABLE" then
        btn.glow:SetVertexColor(1, 0.88, 0.25, 0.95)
        btn.glow:Show()
        btn:SetBackdropBorderColor(1, 0.88, 0.32, 1)
        btn:SetAlpha(1)
    elseif highlightMode == "JUMPIN" then
        btn.glow:SetVertexColor(0.2, 0.95, 1, 1)
        btn.glow:Show()
        btn:SetBackdropBorderColor(0.25, 0.95, 1, 1)
        btn:SetAlpha(1)
    elseif highlightMode == "DISCARD" then
        btn.glow:Hide()
        btn:SetBackdropBorderColor(0.95, 0.84, 0.50, 1)
        btn:SetAlpha(1)
    else
        btn.glow:Hide()
        btn:SetBackdropBorderColor(0.50, 0.44, 0.34, 0.85)
        btn:SetAlpha(0.55)
    end
end

local function ShowToast(msg, r, g, b)
    if not toastFrame or not toastAnim then return end
    toastText:SetText(msg)
    toastText:SetTextColor(r or 1, g or 0.88, b or 0.2)
    toastFrame:Show()
    toastAnim:Stop()
    toastAnim:Play()
end

local function UpdateDirectionAnimation(direction, didFlip)
    if not dirRingTex or not dirSpinAnim then return end

    if direction == 1 then
        dirRingTex:SetTexCoord(0, 1, 0, 1)
        dirSpinRot:SetDegrees(-360)
    else
        dirRingTex:SetTexCoord(1, 0, 0, 1)
        dirSpinRot:SetDegrees(360)
    end

    if not dirSpinAnim:IsPlaying() then
        dirSpinAnim:Play()
    end

    if didFlip and dirFlashAnim then
        dirFlashAnim:Stop()
        dirFlashAnim:Play()
        ShowToast(direction == 1 and "DIRECTION: CLOCKWISE!" or "DIRECTION: COUNTER-CLOCKWISE!", 1, 0.82, 0.25)
    end
end

function UnoUI:Build()
    if frame then return end

    local f = CreateFrame("Frame", "WowMinigamesUnoFrame", UIParent, "BackdropTemplate")
    f:SetSize(840, 610)
    f:SetPoint("CENTER")
    f:SetBackdrop(ns.UI.BACKDROP_DARK)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetClampedToScreen(true)
    f:SetFrameStrata("HIGH")
    f:Hide()

    -- Tabletop background texture
    local bgTex = f:CreateTexture(nil, "BACKGROUND")
    bgTex:SetPoint("TOPLEFT", 6, -6)
    bgTex:SetPoint("BOTTOMRIGHT", -6, 6)
    bgTex:SetTexture(MEDIA .. "table_bg.tga")

    local topStrip = f:CreateTexture(nil, "BORDER")
    topStrip:SetPoint("TOPLEFT", 8, -8)
    topStrip:SetPoint("TOPRIGHT", -8, -8)
    topStrip:SetHeight(34)
    topStrip:SetColorTexture(0, 0, 0, 0.55)

    local title = f:CreateFontString(nil, "OVERLAY")
    title:SetFont(CARD_FONT, 15, "OUTLINE")
    title:SetPoint("TOPLEFT", 18, -16)
    title:SetText("|cff00ccffWoW Minigames|r  |cffffd100UNO|r")

    dirText = f:CreateFontString(nil, "OVERLAY")
    dirText:SetFont(CARD_FONT, 12, "OUTLINE")
    dirText:SetPoint("TOP", 0, -18)
    dirText:SetText(">> Clockwise >>")

    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", -6, -6)

    lobbyBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    lobbyBtn:SetSize(66, 22)
    lobbyBtn:SetPoint("TOPRIGHT", closeBtn, "TOPLEFT", -4, -4)
    lobbyBtn:SetText("Lobby")
    lobbyBtn:SetScript("OnClick", function()
        ns.UI:ToggleHub()
    end)

    endBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    endBtn:SetSize(82, 22)
    endBtn:SetPoint("RIGHT", lobbyBtn, "LEFT", -6, 0)
    endBtn:SetText("End Game")
    endBtn:SetScript("OnClick", function()
        if ns.Lobby:IsHost() then
            ns.Lobby:EndGameToLobby()
        else
            ns.Lobby:LeaveLobby()
        end
    end)

    local rulesBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    rulesBtn:SetSize(62, 22)
    rulesBtn:SetPoint("RIGHT", endBtn, "LEFT", -6, 0)
    rulesBtn:SetText("Rules")
    rulesBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText("Active UNO House Rules", 1, 0.85, 0)
        local rules = ns.Uno.view.rules or {}
        local any = false
        for _, r in ipairs(ns.UnoRules.LIST) do
            if rules[r.key] then
                GameTooltip:AddLine("• " .. r.label, 0.4, 1, 0.4)
                any = true
            end
        end
        if not any then
            GameTooltip:AddLine("Standard Official UNO Rules", 0.9, 0.9, 0.9)
        end
        GameTooltip:Show()
    end)
    rulesBtn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    -- Opponents Row (up to 4 opponents)
    for i = 1, 4 do
        local seat = CreateFrame("Frame", nil, f, "BackdropTemplate")
        seat:SetSize(184, 76)
        seat:SetBackdrop(ns.UI.BACKDROP_PANEL)
        seat:SetBackdropColor(0.06, 0.06, 0.09, 0.88)
        seat:SetBackdropBorderColor(0.55, 0.45, 0.25, 0.9)
        seat:Hide()

        local miniCard = seat:CreateTexture(nil, "ARTWORK")
        miniCard:SetSize(28, 42)
        miniCard:SetPoint("LEFT", 10, 0)
        miniCard:SetTexture(CARD_TEXTURES.BACK)
        seat.miniCard = miniCard

        local nameTxt = seat:CreateFontString(nil, "OVERLAY")
        nameTxt:SetFont(CARD_FONT, 12, "OUTLINE")
        nameTxt:SetPoint("TOPLEFT", miniCard, "TOPRIGHT", 8, 6)
        nameTxt:SetWidth(130)
        nameTxt:SetJustifyH("LEFT")
        seat.nameText = nameTxt

        local countTxt = seat:CreateFontString(nil, "OVERLAY")
        countTxt:SetFont(CARD_FONT, 11, "OUTLINE")
        countTxt:SetPoint("LEFT", miniCard, "RIGHT", 8, -2)
        seat.countText = countTxt

        local badgeTxt = seat:CreateFontString(nil, "OVERLAY")
        badgeTxt:SetFont(CARD_FONT, 11, "THICKOUTLINE")
        badgeTxt:SetPoint("BOTTOMLEFT", miniCard, "BOTTOMRIGHT", 8, -6)
        seat.badgeText = badgeTxt

        local catchBtn = CreateFrame("Button", nil, seat, "UIPanelButtonTemplate")
        catchBtn:SetSize(74, 20)
        catchBtn:SetPoint("BOTTOMRIGHT", -8, 6)
        catchBtn:SetText("|cffff4444Catch!|r")
        catchBtn:Hide()
        seat.catchBtn = catchBtn

        oppSeats[i] = seat
    end

    -- Center Table Play Area
    local tableArea = CreateFrame("Frame", nil, f)
    tableArea:SetSize(800, 232)
    tableArea:SetPoint("TOP", 0, -132)

    -- Rotating Play Direction Ring behind center piles
    dirRingTex = tableArea:CreateTexture(nil, "ARTWORK")
    dirRingTex:SetSize(256, 256)
    dirRingTex:SetPoint("CENTER", -28, 16)
    dirRingTex:SetTexture(MEDIA .. "direction_ring.tga")
    dirRingTex:SetBlendMode("ADD")
    dirRingTex:SetAlpha(0.52)

    dirSpinAnim = dirRingTex:CreateAnimationGroup()
    dirSpinAnim:SetLooping("REPEAT")
    dirSpinRot = dirSpinAnim:CreateAnimation("Rotation")
    dirSpinRot:SetDegrees(-360)
    dirSpinRot:SetDuration(14)
    dirSpinRot:SetOrigin("CENTER", 0, 0)

    dirFlashAnim = dirRingTex:CreateAnimationGroup()
    local flashScaleUp = dirFlashAnim:CreateAnimation("Scale")
    flashScaleUp:SetScaleFrom(1.0, 1.0)
    flashScaleUp:SetScaleTo(1.24, 1.24)
    flashScaleUp:SetDuration(0.18)
    flashScaleUp:SetOrder(1)
    local flashScaleDown = dirFlashAnim:CreateAnimation("Scale")
    flashScaleDown:SetScaleFrom(1.24, 1.24)
    flashScaleDown:SetScaleTo(1.0, 1.0)
    flashScaleDown:SetDuration(0.28)
    flashScaleDown:SetOrder(2)

    -- Pulsing Stack Burst behind Draw Pile
    stackBurstTex = tableArea:CreateTexture(nil, "ARTWORK")
    stackBurstTex:SetSize(184, 184)
    stackBurstTex:SetPoint("CENTER", -96, 16)
    stackBurstTex:SetTexture(MEDIA .. "stack_burst.tga")
    stackBurstTex:SetBlendMode("ADD")
    stackBurstTex:Hide()

    stackPulseAnim = stackBurstTex:CreateAnimationGroup()
    stackPulseAnim:SetLooping("REPEAT")
    local sRot = stackPulseAnim:CreateAnimation("Rotation")
    sRot:SetDegrees(360)
    sRot:SetDuration(6)
    sRot:SetOrigin("CENTER", 0, 0)
    local sUp = stackPulseAnim:CreateAnimation("Scale")
    sUp:SetScaleFrom(0.92, 0.92)
    sUp:SetScaleTo(1.12, 1.12)
    sUp:SetDuration(0.6)
    sUp:SetOrder(1)
    local sDown = stackPulseAnim:CreateAnimation("Scale")
    sDown:SetScaleFrom(1.12, 1.12)
    sDown:SetScaleTo(0.92, 0.92)
    sDown:SetDuration(0.6)
    sDown:SetOrder(2)

    -- Draw Pile Button
    drawBtn = CreateCardWidget(tableArea, 94, 138, true)
    drawBtn:SetPoint("CENTER", -96, 16)
    drawBtn.art:SetTexture(CARD_TEXTURES.BACK)
    drawBtn.centerText:SetText("DRAW")
    drawBtn:SetScript("OnClick", function()
        ns.Uno:SendDraw()
    end)

    stackCountText = tableArea:CreateFontString(nil, "OVERLAY")
    stackCountText:SetFont(CARD_FONT, 20, "THICKOUTLINE")
    stackCountText:SetPoint("BOTTOM", drawBtn, "TOP", 0, 4)
    stackCountText:SetTextColor(1, 0.45, 0.2)
    stackCountText:Hide()

    -- Discard Pile Display (Hearthstone-WoW Card!)
    discardCard = CreateCardWidget(tableArea, 94, 138, false)
    discardCard:SetPoint("CENTER", 32, 16)
    discardCard:EnableMouse(true)
    discardCard:SetScript("OnEnter", function(self)
        local top = ns.Uno.view.topCard
        if not top then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(ns.Uno.FormatCardName(top), 1, 1, 1)
        local ab = GetCardAbility(top)
        local c = ns.Uno.ParseCard(top)
        local cls = CLASS_INFO[c]
        if ab and cls then
            GameTooltip:AddLine(cls.name .. " Ability: " .. ab.name, 1, 0.85, 0.3)
        end
        GameTooltip:Show()
    end)
    discardCard:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    discardPopAnim = discardCard:CreateAnimationGroup()
    local popIn = discardPopAnim:CreateAnimation("Scale")
    popIn:SetScaleFrom(1.26, 1.26)
    popIn:SetScaleTo(1.0, 1.0)
    popIn:SetDuration(0.22)
    popIn:SetSmoothing("OUT")

    -- Right-side control cluster
    activeColorBadge = CreateFrame("Frame", nil, tableArea, "BackdropTemplate")
    activeColorBadge:SetSize(142, 28)
    activeColorBadge:SetPoint("LEFT", discardCard, "RIGHT", 36, 36)
    activeColorBadge:SetBackdrop(ns.UI.BACKDROP_PANEL)
    activeColorText = activeColorBadge:CreateFontString(nil, "OVERLAY")
    activeColorText:SetFont(CARD_FONT, 11, "THICKOUTLINE")
    activeColorText:SetPoint("CENTER")

    unoBtn = CreateFrame("Button", nil, tableArea, "UIPanelButtonTemplate")
    unoBtn:SetSize(142, 32)
    unoBtn:SetPoint("LEFT", discardCard, "RIGHT", 36, -4)
    unoBtn:SetText("UNO!")
    unoBtn:SetScript("OnClick", function()
        ns.Uno:SendUno()
    end)

    unoGlow = unoBtn:CreateTexture(nil, "OVERLAY")
    unoGlow:SetPoint("TOPLEFT", -6, 6)
    unoGlow:SetPoint("BOTTOMRIGHT", 6, -6)
    unoGlow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    unoGlow:SetBlendMode("ADD")
    unoGlow:SetVertexColor(1, 0.85, 0.15, 0.95)
    unoGlow:Hide()

    unoPulseAnim = unoGlow:CreateAnimationGroup()
    unoPulseAnim:SetLooping("REPEAT")
    local uFadeOut = unoPulseAnim:CreateAnimation("Alpha")
    uFadeOut:SetFromAlpha(1.0)
    uFadeOut:SetToAlpha(0.25)
    uFadeOut:SetDuration(0.45)
    uFadeOut:SetOrder(1)
    local uFadeIn = unoPulseAnim:CreateAnimation("Alpha")
    uFadeIn:SetFromAlpha(0.25)
    uFadeIn:SetToAlpha(1.0)
    uFadeIn:SetDuration(0.45)
    uFadeIn:SetOrder(2)

    passBtn = CreateFrame("Button", nil, tableArea, "UIPanelButtonTemplate")
    passBtn:SetSize(142, 26)
    passBtn:SetPoint("LEFT", discardCard, "RIGHT", 36, -40)
    passBtn:SetText("Pass Turn")
    passBtn:Hide()
    passBtn:SetScript("OnClick", function()
        ns.Uno:SendPass()
    end)

    local bannerBg = tableArea:CreateTexture(nil, "BORDER")
    bannerBg:SetSize(680, 44)
    bannerBg:SetPoint("BOTTOM", 0, 2)
    bannerBg:SetColorTexture(0, 0, 0, 0.58)

    turnBanner = tableArea:CreateFontString(nil, "OVERLAY")
    turnBanner:SetFont(CARD_FONT, 15, "THICKOUTLINE")
    turnBanner:SetPoint("BOTTOM", 0, 24)
    turnBanner:SetText("Waiting for game state...")

    actionText = tableArea:CreateFontString(nil, "OVERLAY")
    actionText:SetFont(CARD_FONT, 11, "OUTLINE")
    actionText:SetPoint("BOTTOM", 0, 7)
    actionText:SetWidth(660)
    actionText:SetTextColor(0.92, 0.92, 0.92)
    actionText:SetText("")

    -- Floating Center Toast Banner
    toastFrame = CreateFrame("Frame", nil, f)
    toastFrame:SetSize(440, 48)
    toastFrame:SetPoint("CENTER", 0, 32)
    toastFrame:SetFrameLevel(f:GetFrameLevel() + 15)
    toastFrame:Hide()

    local toastBg = toastFrame:CreateTexture(nil, "BACKGROUND")
    toastBg:SetAllPoints()
    toastBg:SetColorTexture(0, 0, 0, 0.72)

    toastText = toastFrame:CreateFontString(nil, "OVERLAY")
    toastText:SetFont(CARD_FONT, 22, "THICKOUTLINE")
    toastText:SetPoint("CENTER")

    toastAnim = toastFrame:CreateAnimationGroup()
    local tIn = toastAnim:CreateAnimation("Alpha")
    tIn:SetFromAlpha(0)
    tIn:SetToAlpha(1)
    tIn:SetDuration(0.15)
    tIn:SetOrder(1)
    local tScale = toastAnim:CreateAnimation("Scale")
    tScale:SetScaleFrom(0.75, 0.75)
    tScale:SetScaleTo(1.05, 1.05)
    tScale:SetDuration(0.18)
    tScale:SetOrder(1)
    local tHold = toastAnim:CreateAnimation("Alpha")
    tHold:SetFromAlpha(1)
    tHold:SetToAlpha(1)
    tHold:SetDuration(1.0)
    tHold:SetOrder(2)
    local tOut = toastAnim:CreateAnimation("Alpha")
    tOut:SetFromAlpha(1)
    tOut:SetToAlpha(0)
    tOut:SetDuration(0.35)
    tOut:SetOrder(3)
    toastAnim:SetScript("OnFinished", function()
        toastFrame:Hide()
    end)

    -- Player's Hand Area
    local handPanel = CreateFrame("Frame", nil, f, "BackdropTemplate")
    handPanel:SetSize(804, 212)
    handPanel:SetPoint("BOTTOM", 0, 14)
    handPanel:SetBackdrop(ns.UI.BACKDROP_PANEL)
    handPanel:SetBackdropColor(0.05, 0.05, 0.07, 0.84)
    handPanel:SetBackdropBorderColor(0.60, 0.48, 0.28, 0.95)

    local handLabel = handPanel:CreateFontString(nil, "OVERLAY")
    handLabel:SetFont(CARD_FONT, 11, "OUTLINE")
    handLabel:SetPoint("TOPLEFT", 12, -8)
    handLabel:SetTextColor(1, 0.88, 0.55)
    handLabel:SetText("Your Hand  |cffaaaaaa(Mouse wheel or < > buttons to scroll)|r")

    handScroll = CreateFrame("ScrollFrame", nil, handPanel)
    handScroll:SetPoint("TOPLEFT", 30, -24)
    handScroll:SetPoint("BOTTOMRIGHT", -30, 8)
    handScroll:EnableMouseWheel(true)
    handScroll:SetScript("OnMouseWheel", function(self, delta)
        local cur = self:GetHorizontalScroll()
        local maxScroll = math.max(0, handContent:GetWidth() - self:GetWidth())
        local nextVal = math.max(0, math.min(maxScroll, cur - delta * 96))
        self:SetHorizontalScroll(nextVal)
    end)

    handContent = CreateFrame("Frame", nil, handScroll)
    handContent:SetSize(740, 174)
    handScroll:SetScrollChild(handContent)

    local scrollLeft = CreateFrame("Button", nil, handPanel, "UIPanelButtonTemplate")
    scrollLeft:SetSize(22, 82)
    scrollLeft:SetPoint("LEFT", 4, -8)
    scrollLeft:SetText("<")
    scrollLeft:SetScript("OnClick", function()
        local cur = handScroll:GetHorizontalScroll()
        handScroll:SetHorizontalScroll(math.max(0, cur - 190))
    end)

    local scrollRight = CreateFrame("Button", nil, handPanel, "UIPanelButtonTemplate")
    scrollRight:SetSize(22, 82)
    scrollRight:SetPoint("RIGHT", -4, -8)
    scrollRight:SetText(">")
    scrollRight:SetScript("OnClick", function()
        local cur = handScroll:GetHorizontalScroll()
        local maxScroll = math.max(0, handContent:GetWidth() - handScroll:GetWidth())
        handScroll:SetHorizontalScroll(math.min(maxScroll, cur + 190))
    end)

    -- Wild Color Picker Overlay (with Class Icons!)
    wildOverlay = CreateFrame("Frame", nil, f, "BackdropTemplate")
    wildOverlay:SetSize(324, 178)
    wildOverlay:SetPoint("CENTER")
    wildOverlay:SetFrameLevel(f:GetFrameLevel() + 20)
    wildOverlay:SetBackdrop(ns.UI.BACKDROP_DARK)
    wildOverlay:Hide()

    local wildTitle = wildOverlay:CreateFontString(nil, "OVERLAY")
    wildTitle:SetFont(CARD_FONT, 15, "THICKOUTLINE")
    wildTitle:SetPoint("TOP", 0, -16)
    wildTitle:SetTextColor(1, 0.88, 0.3)
    wildTitle:SetText("Choose Class Color")

    local colorChoices = {
        { code = "R", label = "Warrior (Red)",    x = -74, y = 14 },
        { code = "Y", label = "Rogue (Yellow)",   x = 74,  y = 14 },
        { code = "G", label = "Hunter (Green)",   x = -74, y = -28 },
        { code = "B", label = "Shaman (Blue)",    x = 74,  y = -28 },
    }
    for _, ch in ipairs(colorChoices) do
        local cbtn = CreateFrame("Button", nil, wildOverlay, "BackdropTemplate")
        cbtn:SetSize(136, 34)
        cbtn:SetPoint("CENTER", ch.x, ch.y)
        cbtn:SetBackdrop(ns.UI.BACKDROP_PANEL)
        local rgb = COLOR_RGB[ch.code]
        cbtn:SetBackdropColor(rgb[1], rgb[2], rgb[3], 0.95)
        cbtn:SetBackdropBorderColor(0.95, 0.85, 0.55, 0.95)

        local cicon = cbtn:CreateTexture(nil, "ARTWORK")
        cicon:SetSize(20, 20)
        cicon:SetPoint("LEFT", 7, 0)
        cicon:SetTexture(CLASS_INFO[ch.code].icon)
        cicon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        local t = cbtn:CreateFontString(nil, "OVERLAY")
        t:SetFont(CARD_FONT, 11, "THICKOUTLINE")
        t:SetPoint("LEFT", cicon, "RIGHT", 6, 0)
        t:SetText(ch.label)
        t:SetTextColor(1, 1, 1)

        cbtn:SetScript("OnClick", function()
            if pendingWildCard then
                local card = pendingWildCard
                pendingWildCard = nil
                wildOverlay:Hide()
                ns.Uno:SendPlay(card, ch.code)
            end
        end)
    end

    local wildCancel = CreateFrame("Button", nil, wildOverlay, "UIPanelButtonTemplate")
    wildCancel:SetSize(84, 22)
    wildCancel:SetPoint("BOTTOM", 0, 12)
    wildCancel:SetText("Cancel")
    wildCancel:SetScript("OnClick", function()
        pendingWildCard = nil
        wildOverlay:Hide()
    end)

    -- 7-Swap Target Picker Overlay
    swapOverlay = CreateFrame("Frame", nil, f, "BackdropTemplate")
    swapOverlay:SetSize(290, 224)
    swapOverlay:SetPoint("CENTER")
    swapOverlay:SetFrameLevel(f:GetFrameLevel() + 20)
    swapOverlay:SetBackdrop(ns.UI.BACKDROP_DARK)
    swapOverlay:Hide()

    local swapTitle = swapOverlay:CreateFontString(nil, "OVERLAY")
    swapTitle:SetFont(CARD_FONT, 14, "THICKOUTLINE")
    swapTitle:SetPoint("TOP", 0, -16)
    swapTitle:SetTextColor(0.3, 0.95, 1)
    swapTitle:SetText("7 Played! Swap Hands With:")

    swapButtons = {}
    for i = 1, 4 do
        local sb = CreateFrame("Button", nil, swapOverlay, "UIPanelButtonTemplate")
        sb:SetSize(226, 30)
        sb:SetPoint("TOP", 0, -48 - (i - 1) * 38)
        sb:Hide()
        swapButtons[i] = sb
    end

    -- Victory Overlay
    victoryOverlay = CreateFrame("Frame", nil, f, "BackdropTemplate")
    victoryOverlay:SetSize(350, 174)
    victoryOverlay:SetPoint("CENTER")
    victoryOverlay:SetFrameLevel(f:GetFrameLevel() + 25)
    victoryOverlay:SetBackdrop(ns.UI.BACKDROP_DARK)
    victoryOverlay:Hide()

    victoryText = victoryOverlay:CreateFontString(nil, "OVERLAY")
    victoryText:SetFont(CARD_FONT, 18, "THICKOUTLINE")
    victoryText:SetPoint("TOP", 0, -28)
    victoryText:SetWidth(310)
    victoryText:SetText("Winner!")

    playAgainBtn = CreateFrame("Button", nil, victoryOverlay, "UIPanelButtonTemplate")
    playAgainBtn:SetSize(124, 28)
    playAgainBtn:SetPoint("BOTTOMLEFT", 32, 22)
    playAgainBtn:SetText("Play Again")
    playAgainBtn:SetScript("OnClick", function()
        if ns.Lobby:IsHost() then
            ns.Lobby:StartGame()
        end
    end)

    local backBtn = CreateFrame("Button", nil, victoryOverlay, "UIPanelButtonTemplate")
    backBtn:SetSize(124, 28)
    backBtn:SetPoint("BOTTOMRIGHT", -32, 22)
    backBtn:SetText("Back to Lobby")
    backBtn:SetScript("OnClick", function()
        if ns.Lobby:IsHost() then
            ns.Lobby:EndGameToLobby()
        else
            UnoUI:Hide()
            ns.UI:ToggleHub()
        end
    end)

    frame = f
    UnoUI.frame = f
end

function UnoUI:Show()
    self:Build()
    prevDirection = nil
    prevTopCard = nil
    prevLastAction = nil
    prevPendingDraw = 0
    frame:Show()
    self:Refresh()
end

function UnoUI:Hide()
    if frame then
        frame:Hide()
    end
end

function UnoUI:Refresh()
    if not frame or not frame:IsShown() then
        return
    end

    local v = ns.Uno.view
    local me = ns:GetPlayerFullName()
    local currentPlayer = v.players[v.turnIndex] and v.players[v.turnIndex].name or nil
    local isMyTurn = ns:SamePlayer(currentPlayer, me) and (not v.winner) and (not v.awaitingSwap)

    dirText:SetText(v.direction == 1 and "|cff88ff88>> Clockwise >>|r" or "|cffffaa44<< Counter-Clockwise <<|r")
    local dirFlipped = (prevDirection ~= nil and prevDirection ~= v.direction)
    UpdateDirectionAnimation(v.direction, dirFlipped)
    prevDirection = v.direction

    endBtn:SetText(ns.Lobby:IsHost() and "End Game" or "Leave")

    local actionChanged = (prevLastAction ~= nil and v.lastAction ~= prevLastAction)
    if actionChanged then
        if v.topCard and (v.topCard ~= prevTopCard or v.lastAction:find("played", 1, true) or v.lastAction:find("JUMPED IN", 1, true)) then
            discardPopAnim:Stop()
            discardPopAnim:Play()
        end
        if v.lastAction:find("JUMPED IN", 1, true) then
            ShowToast("JUMP-IN!", 0.25, 0.95, 1)
        elseif v.lastAction:find("rotated", 1, true) then
            ShowToast("0 PLAYED! HANDS ROTATED!", 0.4, 1, 0.6)
        elseif v.lastAction:find("swapped hands", 1, true) then
            ShowToast("7 PLAYED! HANDS SWAPPED!", 0.35, 0.9, 1)
        elseif v.lastAction:find("called UNO!", 1, true) then
            ShowToast("UNO!", 1, 0.85, 0.15)
        elseif v.lastAction:find("caught", 1, true) then
            ShowToast("CAUGHT! +2 PENALTY!", 1, 0.3, 0.25)
        elseif v.lastAction:find("is skipped!", 1, true) then
            ShowToast("SKIPPED!", 1, 0.55, 0.2)
        elseif v.pendingDraw and v.pendingDraw > prevPendingDraw then
            ShowToast("DRAW STACK: +" .. v.pendingDraw .. "!", 1, 0.35, 0.15)
        end
    end
    prevTopCard = v.topCard
    prevLastAction = v.lastAction
    prevPendingDraw = v.pendingDraw or 0

    -- Render Opponents
    local opponents = {}
    for _, p in ipairs(v.players) do
        if not ns:SamePlayer(p.name, me) then
            table.insert(opponents, p)
        end
    end

    local oppCount = #opponents
    local totalW = oppCount * 184 + math.max(0, oppCount - 1) * 14
    local startX = -totalW / 2 + 92

    for i = 1, 4 do
        local seat = oppSeats[i]
        local opp = opponents[i]
        if opp then
            seat:ClearAllPoints()
            seat:SetPoint("TOP", frame, "TOP", startX + (i - 1) * 198, -48)
            seat:Show()
            seat.nameText:SetText(ns:ShortName(opp.name))
            seat.countText:SetText(opp.count .. (opp.count == 1 and " card" or " cards"))

            if ns:SamePlayer(opp.name, currentPlayer) and not v.winner then
                seat:SetBackdropBorderColor(1, 0.85, 0.15, 1)
                seat:SetBackdropColor(0.24, 0.19, 0.06, 0.94)
            else
                seat:SetBackdropBorderColor(0.55, 0.45, 0.25, 0.85)
                seat:SetBackdropColor(0.06, 0.06, 0.09, 0.88)
            end

            if opp.unoVulnerable and v.rules.unoPenalty and not v.winner then
                seat.badgeText:SetText("")
                seat.catchBtn:Show()
                seat.catchBtn:SetScript("OnClick", function()
                    ns.Uno:SendCatch(opp.name)
                end)
            elseif opp.unoCalled and opp.count == 1 then
                seat.catchBtn:Hide()
                seat.badgeText:SetText("|cffffd100UNO!|r")
            else
                seat.catchBtn:Hide()
                seat.badgeText:SetText("")
            end
        else
            seat:Hide()
        end
    end

    -- Discard & Active Color
    if v.topCard then
        StyleCardFrame(discardCard, v.topCard, "DISCARD")
    end
    local acRGB = COLOR_RGB[v.activeColor] or COLOR_RGB.R
    local acCls = CLASS_INFO[v.activeColor]
    activeColorBadge:SetBackdropColor(acRGB[1], acRGB[2], acRGB[3], 0.95)
    activeColorBadge:SetBackdropBorderColor(0.95, 0.85, 0.55, 0.95)
    if acCls then
        activeColorText:SetText(acCls.name .. " (" .. acCls.color .. ")")
    else
        activeColorText:SetText("Color: " .. (ns.Uno.COLOR_NAMES[v.activeColor] or v.activeColor))
    end

    -- Draw Pile & Stack Burst FX
    if v.pendingDraw and v.pendingDraw > 0 then
        drawBtn.centerText:SetText("|cffff5533+" .. v.pendingDraw .. "|r")
        drawBtn.glow:SetVertexColor(1, 0.3, 0.15, 1)
        drawBtn.glow:Show()
        stackBurstTex:Show()
        if not stackPulseAnim:IsPlaying() then
            stackPulseAnim:Play()
        end
        stackCountText:SetText("STACK +" .. v.pendingDraw)
        stackCountText:Show()
    else
        drawBtn.centerText:SetText("DRAW")
        if isMyTurn and not v.hasDrawnThisTurn then
            drawBtn.glow:SetVertexColor(1, 0.88, 0.3, 0.8)
            drawBtn.glow:Show()
        else
            drawBtn.glow:Hide()
        end
        stackBurstTex:Hide()
        stackPulseAnim:Stop()
        stackCountText:Hide()
    end

    if isMyTurn and not v.hasDrawnThisTurn then
        drawBtn:Enable()
        drawBtn:SetAlpha(1)
    else
        drawBtn:Disable()
        drawBtn:SetAlpha(0.75)
    end

    if isMyTurn and v.hasDrawnThisTurn then
        passBtn:Show()
    else
        passBtn:Hide()
    end

    -- UNO! button + Golden Pulse
    local myCount = #v.myHand
    local meEntry
    for _, p in ipairs(v.players) do
        if ns:SamePlayer(p.name, me) then
            meEntry = p
            break
        end
    end
    local alreadyCalledUno = meEntry and meEntry.unoCalled
    local canCallUno = (not v.winner) and (not alreadyCalledUno) and (myCount == 1 or (myCount == 2 and isMyTurn))
    local shouldPulseUno = (not v.winner) and (not alreadyCalledUno) and (myCount == 1)
    if canCallUno then
        unoBtn:Enable()
        unoBtn:SetText(myCount == 1 and "|cffffd100UNO!|r" or "Pre-UNO")
    else
        unoBtn:Disable()
        unoBtn:SetText(alreadyCalledUno and "|cff55ff55UNO!|r" or "UNO!")
    end
    if shouldPulseUno then
        unoGlow:Show()
        if not unoPulseAnim:IsPlaying() then
            unoPulseAnim:Play()
        end
    else
        unoGlow:Hide()
        unoPulseAnim:Stop()
    end

    -- Status banners
    if v.winner then
        turnBanner:SetText("|cffffd100" .. ns:ShortName(v.winner) .. " WINS!|r")
    elseif ns:SamePlayer(v.awaitingSwap, me) then
        turnBanner:SetText("|cff00ffffChoose a player to swap hands with!|r")
    elseif v.awaitingSwap then
        turnBanner:SetText(ns:ShortName(v.awaitingSwap) .. " is choosing a hand to swap...")
    elseif isMyTurn then
        if v.pendingDraw and v.pendingDraw > 0 then
            turnBanner:SetText("|cffff5555YOUR TURN! Stack a draw card or click DRAW +" .. v.pendingDraw .. "!|r")
        elseif v.hasDrawnThisTurn then
            turnBanner:SetText("|cff55ff55YOUR TURN! Play a card or click Pass Turn.|r")
        else
            turnBanner:SetText("|cff55ff55YOUR TURN!|r")
        end
    else
        turnBanner:SetText("Waiting for |cffffd100" .. ns:ShortName(currentPlayer or "...") .. "|r")
    end
    actionText:SetText(v.lastAction or "")

    -- Render My Hand
    local numCards = #v.myHand
    local contentW = math.max(handScroll:GetWidth(), numCards * (CARD_W + CARD_GAP) + 20)
    handContent:SetWidth(contentW)

    for i = 1, numCards do
        local btn = handButtons[i]
        if not btn then
            btn = CreateCardWidget(handContent, CARD_W, CARD_H, false)
            handButtons[i] = btn
        end

        local cardCode = v.myHand[i]
        local canPlay = isMyTurn and ns.Uno.CanPlayCard(
            cardCode, v.topCard, v.activeColor, v.pendingDraw, v.pendingDrawType, v.rules, numCards
        )
        local canJump = (not isMyTurn) and (not v.winner) and ns.Uno.CanJumpIn(
            cardCode, v.topCard, v.pendingDraw, v.awaitingSwap, v.rules, numCards
        )

        local mode = nil
        local yOffset = 10
        if canPlay then
            mode = "PLAYABLE"
            yOffset = 26
        elseif canJump then
            mode = "JUMPIN"
            yOffset = 26
        end

        btn:ClearAllPoints()
        btn:SetPoint("BOTTOMLEFT", handContent, "BOTTOMLEFT", 10 + (i - 1) * (CARD_W + CARD_GAP), yOffset)
        StyleCardFrame(btn, cardCode, mode)
        btn:Show()

        btn:SetScript("OnClick", function()
            if canPlay then
                local c = ns.Uno.ParseCard(cardCode)
                if c == "W" then
                    pendingWildCard = cardCode
                    wildOverlay:Show()
                else
                    ns.Uno:SendPlay(cardCode)
                end
            elseif canJump then
                ns.Uno:SendJumpIn(cardCode)
            end
        end)

        btn:SetScript("OnEnter", function(self)
            if canPlay or canJump then
                self:ClearAllPoints()
                self:SetPoint("BOTTOMLEFT", handContent, "BOTTOMLEFT", 10 + (i - 1) * (CARD_W + CARD_GAP), yOffset + 8)
            end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(ns.Uno.FormatCardName(cardCode), 1, 1, 1)
            local ab = GetCardAbility(cardCode)
            local c = ns.Uno.ParseCard(cardCode)
            local cls = CLASS_INFO[c]
            if ab and cls then
                GameTooltip:AddLine(cls.name .. " Ability: " .. ab.name, 1, 0.85, 0.3)
            end
            if canPlay then
                GameTooltip:AddLine("Click to play", 0.4, 1, 0.4)
            elseif canJump then
                GameTooltip:AddLine("Click to JUMP IN out of turn!", 0.2, 0.95, 1)
            end
            GameTooltip:Show()
        end)
        btn:SetScript("OnLeave", function(self)
            if canPlay or canJump then
                self:ClearAllPoints()
                self:SetPoint("BOTTOMLEFT", handContent, "BOTTOMLEFT", 10 + (i - 1) * (CARD_W + CARD_GAP), yOffset)
            end
            GameTooltip:Hide()
        end)
    end

    for i = numCards + 1, #handButtons do
        handButtons[i]:Hide()
    end

    -- 7-Swap Overlay
    if ns:SamePlayer(v.awaitingSwap, me) and not v.winner then
        swapOverlay:Show()
        for i = 1, 4 do
            local sb = swapButtons[i]
            local opp = opponents[i]
            if opp then
                sb:SetText(ns:ShortName(opp.name) .. " (" .. opp.count .. " cards)")
                sb:Show()
                sb:SetScript("OnClick", function()
                    swapOverlay:Hide()
                    ns.Uno:SendSwap(opp.name)
                end)
            else
                sb:Hide()
            end
        end
    else
        swapOverlay:Hide()
    end

    -- Victory Overlay
    if v.winner then
        victoryText:SetText("|cffffd100" .. ns:ShortName(v.winner) .. "|r won the UNO game!")
        if ns.Lobby:IsHost() then
            playAgainBtn:Show()
        else
            playAgainBtn:Hide()
        end
        victoryOverlay:Show()
    else
        victoryOverlay:Hide()
    end
end

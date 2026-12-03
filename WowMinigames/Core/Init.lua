local addonName, ns = ...

ns.ADDON_NAME = addonName
ns.VERSION = "1.0.0"
ns.PREFIX = "WOWMG1"
ns.MAX_PLAYERS = 5

ns.Games = {}
ns.GameOrder = {}
ns.ActiveGame = nil

local eventFrame = CreateFrame("Frame")
ns.EventFrame = eventFrame

function ns:RegisterGame(id, def)
    assert(type(id) == "string" and type(def) == "table", "Invalid game registration")
    def.id = id
    self.Games[id] = def
    table.insert(self.GameOrder, id)
end

function ns:GetGame(id)
    return self.Games[id]
end

function ns:Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff00ccff[WoW Minigames]|r " .. tostring(msg))
end

function ns:GetUnitFullName(unit)
    local name, realm = UnitFullName(unit)
    if not name or name == "" then
        name = UnitName(unit)
    end
    if not name or name == "" then
        return nil
    end
    -- WoW: Forever uses regional "First Last" names (containing a space) and
    -- may return the last name in the `realm` slot. Never append `-realm` to
    -- a two-part Forever name.
    if realm and realm ~= "" and not name:find(" ", 1, true) then
        local cleanRealm = realm:gsub("%s+", "")
        if cleanRealm ~= "" then
            return name .. "-" .. cleanRealm
        end
    end
    return self:NormalizeName(name)
end

function ns:GetPlayerFullName()
    return self:GetUnitFullName("player") or "Unknown"
end

function ns:NormalizeName(name)
    if not name or name == "" then
        return nil
    end
    name = name:match("^%s*(.-)%s*$")
    -- Strip any redundant "-LastName" suffix if attached to a "First Last" Forever name
    local firstLast = name:match("^(.+%s+.+)%-.+$")
    if firstLast then
        return firstLast:match("^%s*(.-)%s*$")
    end
    if name:find("-", 1, true) then
        local n, r = name:match("^([^%-]+)%-(.+)$")
        if n and r then
            return n:match("^%s*(.-)%s*$") .. "-" .. r:gsub("%s+", "")
        end
    end
    return name
end

function ns:NameKey(name)
    local norm = self:NormalizeName(name)
    if not norm then
        return ""
    end
    return norm:lower():gsub("[%s%-]+", "")
end

function ns:SamePlayer(a, b)
    if not a or not b then
        return false
    end
    return self:NameKey(a) == self:NameKey(b)
end

function ns:ShortName(fullName)
    if not fullName then
        return ""
    end
    return (fullName:match("^([^%-]+)")) or fullName
end

function ns:GetGroupChannel()
    if IsInGroup and LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
        return "INSTANCE_CHAT"
    end
    if IsInRaid and IsInRaid() then
        return "RAID"
    end
    if IsInGroup and IsInGroup() then
        return "PARTY"
    end
    return nil
end

function ns:GetPartyMembers()
    local members = {}
    local seen = {}

    local me = self:GetPlayerFullName()
    table.insert(members, me)
    seen[me] = true

    if IsInGroup and IsInGroup() then
        local num = GetNumGroupMembers and GetNumGroupMembers() or 0
        local prefix = (IsInRaid and IsInRaid()) and "raid" or "party"
        local maxUnits = (prefix == "raid") and num or (num - 1)
        for i = 1, maxUnits do
            local unit = prefix .. i
            if UnitExists(unit) then
                local full = self:GetUnitFullName(unit)
                if full and not seen[full] then
                    table.insert(members, full)
                    seen[full] = true
                end
            end
        end
    end

    return members
end

function ns:Split(str, sep)
    local result = {}
    if not str or str == "" then
        return result
    end
    sep = sep or "|"
    local startIdx = 1
    local sepLen = #sep
    while true do
        local foundIdx = string.find(str, sep, startIdx, true)
        if not foundIdx then
            table.insert(result, string.sub(str, startIdx))
            break
        end
        table.insert(result, string.sub(str, startIdx, foundIdx - 1))
        startIdx = foundIdx + sepLen
    end
    return result
end

function ns:InitDB()
    if type(WowMinigamesDB) ~= "table" then
        WowMinigamesDB = {}
    end
    if type(WowMinigamesDB.minimapAngle) ~= "number" then
        WowMinigamesDB.minimapAngle = 220
    end
    if type(WowMinigamesDB.unoRules) ~= "table" then
        WowMinigamesDB.unoRules = {}
    end
    if WowMinigamesDB.hideInCombat == nil then
        WowMinigamesDB.hideInCombat = false
    end
end

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        ns:InitDB()
        if ns.Comm and ns.Comm.Init then
            ns.Comm:Init()
        end
        if ns.Lobby and ns.Lobby.Init then
            ns.Lobby:Init()
        end
        if ns.UI and ns.UI.Init then
            ns.UI:Init()
        end
        ns:Print("v" .. ns.VERSION .. " loaded. Type |cffffff00/mg|r or |cffffff00/uno|r to open.")
    end
end)

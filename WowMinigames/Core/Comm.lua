local _, ns = ...

local Comm = {}
ns.Comm = Comm

local MAX_CHUNK_SIZE = 220
local handlers = {}
local chunkBuffers = {}
local nextMsgId = 0

local commFrame = CreateFrame("Frame")

local function IsSecret(val)
    return issecretvalue and issecretvalue(val)
end

function Comm:Init()
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
        C_ChatInfo.RegisterAddonMessagePrefix(ns.PREFIX)
    elseif RegisterAddonMessagePrefix then
        RegisterAddonMessagePrefix(ns.PREFIX)
    end

    commFrame:RegisterEvent("CHAT_MSG_ADDON")
    commFrame:SetScript("OnEvent", function(_, event, prefix, text, channel, sender)
        if event ~= "CHAT_MSG_ADDON" then
            return
        end
        if IsSecret(prefix) or IsSecret(text) or IsSecret(sender) then
            return
        end
        if prefix ~= ns.PREFIX then
            return
        end
        Comm:OnRawMessage(sender, text, channel)
    end)
end

function Comm:RegisterHandler(msgType, callback)
    handlers[msgType] = callback
end

local function SendRaw(payload, channel, target)
    local res
    if C_ChatInfo and C_ChatInfo.SendAddonMessage then
        res = C_ChatInfo.SendAddonMessage(ns.PREFIX, payload, channel, target)
    elseif SendAddonMessage then
        res = SendAddonMessage(ns.PREFIX, payload, channel, target)
    end
    if ns.debugMode then
        ns:Print(string.format("[TX %s -> %s] res=%s %s", tostring(channel), tostring(target or "ALL"), tostring(res), tostring(payload)))
    end
    -- Modern WoW returns Enum.SendAddonMessageResult (0 = Success); legacy returns boolean true
    if res == false or (type(res) == "number" and res ~= 0) then
        return false, res
    end
    return true, res
end

function Comm:Dispatch(sender, fullMsg, channel)
    local sepIdx = string.find(fullMsg, "|", 1, true)
    local msgType, body
    if sepIdx then
        msgType = string.sub(fullMsg, 1, sepIdx - 1)
        body = string.sub(fullMsg, sepIdx + 1)
    else
        msgType = fullMsg
        body = ""
    end

    local fn = handlers[msgType]
    if ns.debugMode then
        ns:Print(string.format("[RX %s from %s] %s", tostring(channel), tostring(sender), tostring(fullMsg)))
    end
    if fn then
        local normSender = ns:NormalizeName(sender)
        fn(normSender, body, channel)
    end
end

function Comm:OnRawMessage(sender, text, channel)
    local mode = string.sub(text, 1, 2)
    if mode == "M|" then
        self:Dispatch(sender, string.sub(text, 3), channel)
        return
    end

    if mode == "C|" then
        -- Format: C|<msgId>|<idx>|<total>|<part>
        local p1 = string.find(text, "|", 3, true)
        if not p1 then return end
        local p2 = string.find(text, "|", p1 + 1, true)
        if not p2 then return end
        local p3 = string.find(text, "|", p2 + 1, true)
        if not p3 then return end

        local msgId = string.sub(text, 3, p1 - 1)
        local idx = tonumber(string.sub(text, p1 + 1, p2 - 1))
        local total = tonumber(string.sub(text, p2 + 1, p3 - 1))
        local part = string.sub(text, p3 + 1)
        if not idx or not total or total < 1 or idx < 1 or idx > total then
            return
        end

        local key = tostring(sender) .. ":" .. msgId
        local buf = chunkBuffers[key]
        if not buf then
            buf = { parts = {}, count = 0, total = total, created = GetTime() }
            chunkBuffers[key] = buf
        end
        if not buf.parts[idx] then
            buf.parts[idx] = part
            buf.count = buf.count + 1
        end
        if buf.count >= buf.total then
            chunkBuffers[key] = nil
            local fullMsg = table.concat(buf.parts)
            self:Dispatch(sender, fullMsg, channel)
        end

        -- Clean up stale partial buffers (> 30s)
        local now = GetTime()
        for k, b in pairs(chunkBuffers) do
            if now - b.created > 30 then
                chunkBuffers[k] = nil
            end
        end
    end
end

function Comm:SendFramed(fullMsg, channel, target)
    if #fullMsg <= MAX_CHUNK_SIZE then
        return SendRaw("M|" .. fullMsg, channel, target)
    end

    nextMsgId = (nextMsgId + 1) % 100000
    local msgId = tostring(nextMsgId)
    local total = math.ceil(#fullMsg / MAX_CHUNK_SIZE)
    local allOk = true
    for i = 1, total do
        local startPos = (i - 1) * MAX_CHUNK_SIZE + 1
        local endPos = math.min(i * MAX_CHUNK_SIZE, #fullMsg)
        local part = string.sub(fullMsg, startPos, endPos)
        local packet = "C|" .. msgId .. "|" .. i .. "|" .. total .. "|" .. part
        local ok = SendRaw(packet, channel, target)
        if not ok then
            allOk = false
        end
    end
    return allOk
end

function Comm:SendGroup(msgType, body)
    local channel = ns:GetGroupChannel()
    local fullMsg = body and body ~= "" and (msgType .. "|" .. body) or msgType
    if not channel then
        -- Not in a group: deliver locally for solo UI feedback if needed
        local me = ns:GetPlayerFullName()
        C_Timer.After(0, function()
            Comm:Dispatch(me, fullMsg, "LOCAL")
        end)
        return false
    end
    return self:SendFramed(fullMsg, channel, nil)
end

function Comm:SendWhisper(target, msgType, body)
    local normTarget = ns:NormalizeName(target)
    if not normTarget then
        return false
    end
    local fullMsg = body and body ~= "" and (msgType .. "|" .. body) or msgType
    local me = ns:GetPlayerFullName()
    if ns:SamePlayer(normTarget, me) then
        C_Timer.After(0, function()
            Comm:Dispatch(me, fullMsg, "WHISPER")
        end)
        return true
    end
    return self:SendFramed(fullMsg, "WHISPER", normTarget)
end

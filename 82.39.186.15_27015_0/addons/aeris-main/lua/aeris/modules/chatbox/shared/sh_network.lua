-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/chatbox/shared/sh_network.lua
function Aeris.Chatbox:IsColorDef(vPart)
    return istable(vPart) and isnumber(vPart[1]) and isnumber(vPart[2]) and isnumber(vPart[3])
end

function Aeris.Chatbox:WriteColorDef(tDef)
    net.WriteUInt(tDef[1], 8)
    net.WriteUInt(tDef[2], 8)
    net.WriteUInt(tDef[3], 8)
    net.WriteUInt(tDef[4] or 255, 8)
end

function Aeris.Chatbox:ReadColorDef()
    return Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
end

function Aeris.Chatbox:WriteMessage(tMessage)
    net.WriteUInt(#tMessage, 16)

    for _, vPart in ipairs(tMessage) do
        if IsColor(vPart) or self:IsColorDef(vPart) then
            net.WriteUInt(0, 2)

            if IsColor(vPart) then
                net.WriteUInt(vPart.r, 8)
                net.WriteUInt(vPart.g, 8)
                net.WriteUInt(vPart.b, 8)
                net.WriteUInt(vPart.a or 255, 8)
            else
                self:WriteColorDef(vPart)
            end
        elseif isstring(vPart) then
            net.WriteUInt(1, 2)
            net.WriteString(vPart)
        else
            net.WriteUInt(2, 2)
            net.WritePlayer(vPart)
        end
    end
end

function Aeris.Chatbox:ReadMessage()
    local tMessage = {}
    local iCount = net.ReadUInt(16)

    for _ = 1, iCount do
        local iType = net.ReadUInt(2)

        if iType == 0 then
            tMessage[#tMessage + 1] = self:ReadColorDef()
        elseif iType == 2 then
            local pAuthor = net.ReadPlayer()
            tMessage[#tMessage + 1] = IsValid(pAuthor) and pAuthor:Nick() or "Inconnu"
        else
            tMessage[#tMessage + 1] = net.ReadString()
        end
    end

    return tMessage
end

function Aeris.Chatbox:MessageToString(tMessage)
    local sText = ""

    for _, vPart in ipairs(tMessage) do
        if isstring(vPart) then
            sText = sText .. vPart
        end
    end

    return sText
end


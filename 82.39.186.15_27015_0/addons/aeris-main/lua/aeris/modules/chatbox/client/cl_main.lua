-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/chatbox/client/cl_main.lua
function Aeris.Chatbox:BuildTags(bHRP, vAuthorPos)
    local tTags = {}

    if bHRP then
        tTags[#tTags + 1] = "hrp"
    end

    if not bHRP and vAuthorPos and LocalPlayer():GetPos():DistToSqr(vAuthorPos) <= Aeris.Chatbox.Config.LocalRadiusSqr then
        tTags[#tTags + 1] = "local"
    end

    return tTags
end

function Aeris.Chatbox:ParseAddTextArgs(...)
    local tMessage = {}

    for _, vPart in ipairs({...}) do
        if IsColor(vPart) then
            tMessage[#tMessage + 1] = vPart
        elseif istable(vPart) and self:IsColorDef(vPart) then
            tMessage[#tMessage + 1] = Color(vPart[1], vPart[2], vPart[3], vPart[4] or 255)
        elseif isstring(vPart) then
            tMessage[#tMessage + 1] = vPart
        elseif IsValid(vPart) and vPart:IsPlayer() then
            local cTeam = IsValid(GAMEMODE) and GAMEMODE.GetTeamColor and GAMEMODE:GetTeamColor(vPart) or team.GetColor(vPart:Team())

            tMessage[#tMessage + 1] = cTeam
            tMessage[#tMessage + 1] = vPart:Nick()
        end
    end

    return tMessage
end

function Aeris.Chatbox:ShouldHandleChatText(sType)
    local tTypes = self.Config.ChatTextTypes

    if not tTypes then
        return sType == "joinleave" or sType == "none"
    end

    return tTypes[sType] == true
end

function Aeris.Chatbox:AddSystemMessage(tMessage)
    if not tMessage or #tMessage == 0 then return end

    self:AddMessage({
        time = os.time(),
        message = tMessage,
        tags = {},
    })
end

function Aeris.Chatbox:AddSystemText(sText)
    if not isstring(sText) or sText == "" then return end

    local tTag = self.Config.Colors.tagServer
    local tColor = self.Config.Colors.content

    self:AddSystemMessage({
        Color(tTag[1], tTag[2], tTag[3]),
        "[Serveur] ",
        Color(tColor[1], tColor[2], tColor[3]),
        sText,
    })
end

function Aeris.Chatbox:AddAddTextMessage(...)
    local tMessage = self:ParseAddTextArgs(...)

    self:AddSystemMessage(tMessage)
end

Aeris.Chatbox.oldAddText = Aeris.Chatbox.oldAddText or chat.AddText

function chat.AddText(...)
    Aeris.Chatbox:AddAddTextMessage(...)

    Aeris.Chatbox.oldAddText(...)
end

net.Receive("Aeris:Chatbox:Message", function()
    local vAuthorPos = net.ReadVector()
    local bHRP = net.ReadBool()
    local fDelay = net.ReadFloat()
    local tMessage = Aeris.Chatbox:ReadMessage()
    local tTags = Aeris.Chatbox:BuildTags(bHRP, vAuthorPos)

    local function show()
        Aeris.Chatbox:AddMessage({
            time = os.time(),
            message = tMessage,
            tags = tTags,
        })
    end

    if fDelay <= 0 then return show() end

    timer.Simple(fDelay, show)
end)

hook.Add("PlayerBindPress", "Aeris:Chatbox:PlayerBindPress", function(_, bind, bPressed)
    if not bPressed then return end

    if bind == "messagemode" or bind == "messagemode2" then
        Aeris.Chatbox:OpenInterface()
        return true
    end
end)

hook.Add("HUDShouldDraw", "Aeris:Chatbox:HUDShouldDraw", function(sName)
    if sName == "CHudChat" then
        return false
    end
end)

hook.Add("ChatText", "Aeris:Chatbox:ChatText", function(iIndex, _, sText, sType)
    if not isstring(sText) or sText == "" then return true end

    if sType == "joinleave" then return true end

    if sType == "chat" then
        local pPlayer = Entity(iIndex or 0)

        if IsValid(pPlayer) and pPlayer:IsPlayer() then
            return true
        end

        Aeris.Chatbox:AddSystemText(sText)
        return true
    end

    if not Aeris.Chatbox:ShouldHandleChatText(sType) then return end

    Aeris.Chatbox:AddSystemText(sText)

    return true
end)

hook.Add("OnPauseMenuShow", "Aeris:Chatbox:OnPauseMenuShow", function()
    if not IsValid(Aeris.Chatbox.vFrame) then return end

    Aeris.Chatbox:CloseInterface()
    return false
end)


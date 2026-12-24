-- oink.industries
-- lua source: addons/sreport/lua/s_report/ui/cl_sit_tools.lua
local slib = _G.slib
local LDUI
local chatFrame, chatLog, privateFrame, resumeFrame

function sReport.SitText(key, ...)
    return slib.getLang("sreport", sReport.config.language, key, ...)
end

local function button(parent, key, callback)
    local control = LDUI.Button(parent, sReport.SitText(key), "secondary", callback)
    control:Dock(TOP)
    control:DockMargin(0, 0, 0, LDUI.S(6))
    control:SetTall(LDUI.S(32))
    return control
end

function sReport.SendSitTool(action, value)
    net.Start("sReport:SitTools")
    net.WriteUInt(action, 3)
    net.WriteUInt(sReport.IsSitActive or 0, 16)
    if action == 0 then net.WriteString(value)
    elseif action == 3 then net.WriteBool(value == true)
    elseif action == 1 or action == 2 or action == 5 then net.WriteEntity(value) end
    net.SendToServer()
end

local function frame(title)
    return LDUI.Frame({title = title, overline = "SReport", menuIdle = false,
        minW = 420, maxW = 650, minH = 230, maxH = 490, wFrac = .42, hFrac = .45})
end

function sReport.CloseSitTools()
    if IsValid(chatFrame) then chatFrame:Remove() end
    if IsValid(privateFrame) then privateFrame:Remove() end
end

function sReport.OpenSitTools()
    LDUI = _G.LDUI
    local id = sReport.IsSitActive
    if !id or !LDUI then return end
    if IsValid(chatFrame) then chatFrame:MakePopup() return end
    chatFrame = frame(sReport.SitText("sit_tools"))
    local body = chatFrame._content
    if sReport.hasSitPerms(LocalPlayer(), id) then
        button(body, "sit_end_all", function()
            Derma_Query(sReport.SitText("sit_confirm_end"), sReport.SitText("sit_end_all"),
                sReport.SitText("sit_confirm"), function()
                    if sReport.IsSitActive == id then sReport.SendSitTool(4) end
                end, sReport.SitText("sit_cancel"))
        end)
    elseif sReport.HasPermission(LocalPlayer(), "sReport_Sit") then
        button(body, "sit_leave", function()
            if sReport.IsSitActive != id then return end
            local sit = sReport.sits[id]
            if sit and #sit <= 2 then
                Derma_Query(sReport.SitText("sit_confirm_leave"), sReport.SitText("sit_leave"),
                    sReport.SitText("sit_confirm"), function()
                        if sReport.IsSitActive == id then sReport.SendSitTool(3, true) end
                    end, sReport.SitText("sit_cancel"))
            else
                sReport.SendSitTool(3, false)
            end
        end)
    end
    local input = LDUI.Input(body, sReport.SitText("sit_chat_input"))
    input:Dock(BOTTOM)
    input:SetTall(LDUI.S(38))
    local nextSend = 0
    input.Entry.OnEnter = function(self)
        local text = string.Trim(self:GetValue()):sub(1, 250)
        if sReport.IsSitActive != id or text == "" or CurTime() < nextSend then return end
        nextSend = CurTime() + .3
        sReport.SendSitTool(0, text)
        self:SetText("")
    end
    chatLog = vgui.Create("RichText", body)
    chatLog:Dock(FILL)
    chatLog.PerformLayout = function(self) self:SetFontInternal("LD.Body") end
end

net.Receive("sReport:SitTools", function()
    LDUI = _G.LDUI
    local action = net.ReadUInt(2)
    if action == 2 then
        local target, name = net.ReadEntity(), net.ReadString()
        if !IsValid(target) or !LDUI then return end
        if IsValid(resumeFrame) then resumeFrame:Remove() end
        resumeFrame = frame(sReport.SitText("sit_resume_title"))
        local body = resumeFrame._content
        local label = vgui.Create("DLabel", body)
        label:Dock(TOP)
        label:SetTall(LDUI.S(48))
        label:SetWrap(true)
        label:SetText(sReport.SitText("sit_resume_notice", name))
        button(body, "sit_resume_title", function()
            if IsValid(target) and !sReport.IsSitActive then
                sReport.SendSitTool(5, target)
                resumeFrame:Close()
            end
        end)
        return
    end
    local id = net.ReadUInt(16)
    if id != sReport.IsSitActive then return end
    local name = net.ReadString()
    if action == 0 then
        local message = net.ReadString()
        local prefix = "["..sReport.SitText("sit_chat").."] "..name
        chat.AddText(color_white, prefix, " — ", message)
        if IsValid(chatLog) then chatLog:AppendText(prefix.." — "..message.."\n") end
    elseif action == 1 and LDUI then
        local weapons, pocketAvailable, pocket = net.ReadString(), net.ReadBool(), net.ReadString()
        if IsValid(privateFrame) then privateFrame:Remove() end
        privateFrame = frame(sReport.SitText("sit_inspect").." — "..name)
        local output = vgui.Create("RichText", privateFrame._content)
        output:Dock(FILL)
        output.PerformLayout = function(self) self:SetFontInternal("LD.Body") end
        local empty = sReport.SitText("sit_empty")
        output:AppendText(sReport.SitText("sit_weapons").."\n"..(weapons == "" and empty or weapons).."\n\n")
        output:AppendText(sReport.SitText("sit_pocket").."\n"..(pocketAvailable and (pocket == "" and empty or pocket) or sReport.SitText("not_applicable")))
    end
end)


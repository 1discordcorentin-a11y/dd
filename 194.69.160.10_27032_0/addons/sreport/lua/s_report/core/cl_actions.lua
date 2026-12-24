-- oink.industries
-- lua source: addons/sreport/lua/s_report/core/cl_actions.lua
local slib = _G.slib
sReport = sReport or {}

local gap, maincol_7 = slib.getTheme("margin"), slib.getTheme("maincolor", 7)

local function CreatePopupMenu(title)
    local frame = vgui.Create("SFrame")
    :SetWide(slib.getScaledSize(300, "x"))
    :Center()
    :MakePopup()
    :setTitle(title)
    :addCloseButton()

    local button_container = vgui.Create("EditablePanel", frame.frame)
    button_container:Dock(BOTTOM)
    button_container:SetTall(slib.getScaledSize(25, "y"))

    local cancel = vgui.Create("SButton", button_container)
    cancel:setTitle(sReport.SitText("sit_cancel"))
    cancel:SetPos(gap, 0)
    cancel:SetSize(math.ceil(frame:GetWide() * .5) - gap * 1.5, button_container:GetTall() - gap)
    cancel.DoClick = function()
        frame:Remove()
    end

    cancel.bg = maincol_7

    local submit = vgui.Create("SButton", button_container)
    submit:setTitle(sReport.SitText("submit"))
    submit:SetSize(math.ceil(frame:GetWide() * .5) - gap * 1.5, button_container:GetTall() - gap)
    submit:SetPos(submit:GetWide() + gap * 2, 0)
    submit.DoClick = function()
        frame.OnSubmit()

        frame:Remove()
    end

    submit.bg = maincol_7

    frame.input_count = 0
    
    frame.Resize = function()
        local h = frame.topbar:GetTall() + ((slib.getScaledSize(25, "y") + gap) * frame.input_count) + button_container:GetTall()

        frame:SetTall(h + gap)
    end

    frame.addInput = function(placeholder)
        local inpt = vgui.Create("STextEntry", frame.frame)
        :SetPlaceholder(placeholder)

        inpt:Dock(TOP)
        inpt:DockMargin(gap,gap,gap,0)

        inpt.bg = maincol_7

        frame.input_count = frame.input_count + 1
        
        frame.Resize()

        return inpt
    end

    return frame
end

sReport.ban = function(target, sid64)
    local ply = IsValid(target) and target or slib.sid64ToPly[sid64]
    if IsValid(ply) and ply:IsPlayer() then sid64 = ply:SteamID64() end
    if !isstring(sid64) then return end

    local popup = CreatePopupMenu(slib.getLang("sreport", sReport.config.language, "ban_request_title", IsValid(ply) and ply:Nick() or sid64))
    local reason_input = popup.addInput(slib.getLang("sreport", sReport.config.language, "reason"))
    local time_input = popup.addInput(slib.getLang("sreport", sReport.config.language, "time"))

    popup.OnSubmit = function()
        local reason = reason_input:GetValue()
        local time = time_input:GetValue()

        if sAdmin then
            RunConsoleCommand("sa", IsValid(ply) and "ban" or "banid", IsValid(ply) and (ply:IsBot() and ply:Nick() or ply:SteamID64()) or sid64, time, reason)
        elseif ulx then
            RunConsoleCommand("ulx", IsValid(ply) and "ban" or "banid", IsValid(ply) and ply:Nick() or util.SteamIDFrom64(sid64), time, reason)
        elseif SAM_LOADED then
            RunConsoleCommand("sam", IsValid(ply) and "ban" or "banid", IsValid(ply) and ply:Nick() or sid64, time, reason)
        elseif xAdmin and xAdmin.Config then
            if xAdmin.Config.MajorVersion == 1 then
                RunConsoleCommand("xadmin_"..(IsValid(ply) and "ban" or "banid"), IsValid(ply) and ply:Nick() or sid64, time, reason)
            else
                RunConsoleCommand("xadmin", IsValid(ply) and "ban" or "banid", IsValid(ply) and ply:Nick() or sid64, time, reason)
            end
        elseif SERVERGUARD then
            RunConsoleCommand("serverguard", IsValid(ply) and "ban" or "banid", IsValid(ply) and ply:Nick() or sid64, time, reason)
        end
    end
end

sReport.kick = function(ply)
    if !IsValid(ply) then return end
    local popup = CreatePopupMenu(sReport.SitText("kick_request_title", ply:Nick()))
    local reason_input = popup.addInput(sReport.SitText("reason"))

    popup.OnSubmit = function()
        if !IsValid(ply) then return end
        local reason = reason_input:GetValue()

        if sAdmin then
            RunConsoleCommand("sa", "kick", ply:IsBot() and ply:Nick() or ply:SteamID64(), reason)
        elseif ulx then
            RunConsoleCommand("ulx", "kick", ply:Nick(), reason)
        elseif SAM_LOADED then
            RunConsoleCommand("sam", "kick", ply:Nick(), reason)
        elseif xAdmin and xAdmin.Config then
            if xAdmin.Config.MajorVersion == 1 then
                RunConsoleCommand("xadmin_kick", ply:Nick(), reason)
            else
                RunConsoleCommand("xadmin", "kick", ply:Nick(), reason)
            end
        elseif SERVERGUARD then
            RunConsoleCommand("serverguard", "kick", ply:Nick(), reason)
        end
    end
end

sReport.bring = function(ply)
    if sAdmin then
        RunConsoleCommand("sa", "bring", ply:IsBot() and ply:Nick() or ply:SteamID64())
    elseif ulx then
        RunConsoleCommand("ulx", "bring", ply:Nick())
    elseif SAM_LOADED then
        RunConsoleCommand("sam", "bring", ply:Nick())
    elseif xAdmin and xAdmin.Config then
        if xAdmin.Config.MajorVersion == 1 then
            RunConsoleCommand("xadmin_bring", ply:Nick())
        else
            RunConsoleCommand("xadmin", "bring", ply:Nick())
        end
    elseif SERVERGUARD then
        RunConsoleCommand("serverguard", "bring", ply:Nick())
    end
end

sReport["goto"] = function(ply)
    if sAdmin then
        RunConsoleCommand("sa", "goto", ply:IsBot() and ply:Nick() or ply:SteamID64())
    elseif ulx then
        RunConsoleCommand("ulx", "goto", ply:Nick())
    elseif SAM_LOADED then
        RunConsoleCommand("sam", "goto", ply:Nick())
    elseif xAdmin and xAdmin.Config then
        if xAdmin.Config.MajorVersion == 1 then
            RunConsoleCommand("xadmin_goto", ply:Nick())
        else
            RunConsoleCommand("xadmin", "goto", ply:Nick())
        end
    elseif SERVERGUARD then
        RunConsoleCommand("serverguard", "goto", ply:Nick())
    end
end

sReport.toggleFreeze = function(ply)    
    local frozen = ply:IsFlagSet(FL_FROZEN)

    if sAdmin then
        RunConsoleCommand("sa", (frozen and "un" or "").."freeze", ply:Nick())
    elseif ulx then
        RunConsoleCommand("ulx", (frozen and "un" or "").."freeze", ply:Nick())
    elseif SAM_LOADED then
        RunConsoleCommand("sam", (frozen and "un" or "").."freeze", ply:Nick())
    elseif xAdmin and xAdmin.Config then
        if xAdmin.Config.MajorVersion == 1 then
            RunConsoleCommand("xadmin_"..((frozen and "un" or "").."freeze"), ply:Nick())
        else
            RunConsoleCommand("xadmin", (frozen and "un" or "").."freeze", ply:Nick())
        end
    elseif SERVERGUARD then
        RunConsoleCommand("serverguard", (frozen and "un" or "").."freeze", ply:Nick())
    end
end

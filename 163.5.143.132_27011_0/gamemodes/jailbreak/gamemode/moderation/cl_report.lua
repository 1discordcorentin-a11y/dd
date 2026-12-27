-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/moderation/cl_report.lua
-- Report window for the players: TAB > right click > Signaler. Sends a staff ticket (sv_tickets.lua).
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local panel

function JailBreak:CloseReport()
    if IsValid(panel) then panel:Remove() end
    panel = nil
end

function JailBreak:OpenReport(ply)
    self:CloseReport()
    if not IsValid(ply) then return end
    local uid = ply:UserID()
    local data = { n = ply:Nick(), role = self:TeamThemeKey(ply:Team()), reasons = self.DutyConfig.ticketReasons, max = self.DutyConfig.ticketTextMax }
    panel = vgui.Create("DHTML")
    self.UI:Track("report", panel, function() JailBreak:CloseReport() end)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    panel:MakePopup()
    panel.OnDocumentReady = function(s)
        s:AddFunction("jb", "close", function() JailBreak:CloseReport() end)
        s:AddFunction("jb", "send", function(reason, text)
            net.Start("JailBreak:TicketNew")
            net.WriteUInt(uid, 16)
            net.WriteString(string.sub(tostring(reason or ""), 1, 80))
            net.WriteString(string.sub(tostring(text or ""), 1, 600))
            net.SendToServer()
            JailBreak:CloseReport()
        end)
        JailBreak.UI:Push(s, "report", data)
    end
    local m = self.ReportMarkup
    panel:SetHTML(self.UI:Document(m.body, m.css, m.js))
end

JailBreak.AddHook("OnPauseMenuShow", function(self)
    if not IsValid(panel) then return end
    self:CloseReport()
    return false
end, "Report_Escape")


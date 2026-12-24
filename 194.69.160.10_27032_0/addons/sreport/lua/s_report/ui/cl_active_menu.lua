-- oink.industries
-- lua source: addons/sreport/lua/s_report/ui/cl_active_menu.lua
local slib = _G.slib
sReport = sReport or {}

local gap, maincol_10, textcol, textcol_min50, whitecol_150, white_transparacy_col = slib.getTheme("margin"), slib.getTheme("maincolor", 10), slib.getTheme("textcolor"), slib.getTheme("textcolor", -50), Color(255,255,255,150), Color(255,255,255,100)
local overlineFont, underlineFont, emptyFont = slib.createFont("Roboto", 13), slib.createFont("Roboto", 15), slib.createFont("Roboto", 22)
local disappointed_ico, check_ico, claim_ico = Material("sreport/disappointed.png", "smooth noclamp"), Material("sReport/check.png", "smooth"), Material("sReport/claim.png", "smooth")

local active_menu

local addMultibox = function(parent, data)
    local refbttn_width = 0

    local panel = vgui.Create("EditablePanel", parent)
    panel:DockMargin(gap,gap,gap,0)
    panel:SetTall(slib.getScaledSize(33, "y"))
    panel:Dock(TOP)
    panel.name = isfunction(data[1].val) and data[1].val() or data[1].val
    
    local dataCount = #data

    panel.Paint = function(s,w,h)
        local icosize = h * .6
        surface.SetDrawColor(maincol_10)
        surface.DrawRect(0,0,w,h)

        for k,v in ipairs(data) do
            panel.name = isfunction(v.val) and v.val() or v.val
            draw.SimpleText(v.title, overlineFont, gap + (w * v.offset), gap, textcol_min50, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(panel.name, underlineFont, gap + (w * v.offset), h - gap, textcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        end
    end

    return panel
end

local function addScrollframe(parent)
    local scrollframe = vgui.Create("SScrollPanel", parent)
    scrollframe:Dock(FILL)
    scrollframe.PaintOver = function(s,w,h)
        if #s:GetCanvas():GetChildren() > 0 then return end

        local ico_size = slib.getScaledSize(72, "x")
        
        surface.SetDrawColor(whitecol_150)
        surface.SetMaterial(disappointed_ico)
        surface.DrawTexturedRect(w * .5 - ico_size * .5, h * .15, ico_size, ico_size)

        draw.SimpleText(slib.getLang("sreport", sReport.config.language, "this_looks_empty"), emptyFont, w * .5, h * .15 + ico_size + gap * 5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    return scrollframe
end

local function requestSits()
    net.Start("sReport:AdminMenu")
    net.WriteUInt(2, 2)
    net.SendToServer()
end

sReport.openActiveMenu = function()
    active_menu = vgui.Create("SFrame")
    :SetSize(math.min(ScrW() - gap * 4, math.max(440, slib.getScaledSize(600, "x"))), math.min(ScrH() - gap * 4, math.max(290, slib.getScaledSize(450, "y"))))
    :setTitle(slib.getLang("sreport", sReport.config.language, "active_menu_title"))
    :addCloseButton()
    :Center()
    :MakePopup()
    :addTab(slib.getLang("sreport", sReport.config.language, "active_reports"), "sreport/tabs/report.png")
    :addTab(slib.getLang("sreport", sReport.config.language, "active_sits"), "sreport/tabs/sit.png")
    :setActiveTab(slib.getLang("sreport", sReport.config.language, "active_reports"))

    local reports_scrollframe = addScrollframe(active_menu.tab[slib.getLang("sreport", sReport.config.language, "active_reports")])
    local sits_scrollframe = addScrollframe(active_menu.tab[slib.getLang("sreport", sReport.config.language, "active_sits")])

    active_menu.refreshActiveReports = function()
        reports_scrollframe:Clear()

        for k, v in pairs(sReport.reports) do

            
            local report = addMultibox(reports_scrollframe, {
                [1] = {
                    title = slib.getLang("sreport", sReport.config.language, "reporter"),
                    val = IsValid(v.reporter) and v.reporter:Nick() or v.reporterName,
                    offset = 0
                },
                [2] = {
                    title = slib.getLang("sreport", sReport.config.language, "offender"),
                    val = IsValid(v.offender) and v.offender:Nick() or slib.getLang("sreport", sReport.config.language, "no_offender"),
                    offset = 0.3
                },
                [3] = {
                    title = slib.getLang("sreport", sReport.config.language, "claimed"),
                    val = function() local admin = sReport.reports[k] and sReport.reports[k].claimed return IsValid(admin) and admin:Nick() or (isstring(admin) and admin or sReport.SitText("not_applicable")) end,
                    offset = 0.6
                }
            })

            if sReport.reports[k].claimed and sReport.reports[k].claimed != LocalPlayer() or !sReport.HasPermission(LocalPlayer(), "sReport_Popup") then continue end

            local button_size = report:GetTall() * .4

            local handlebutton = vgui.Create("SButton", report)
            handlebutton:Dock(RIGHT)
            handlebutton:SetSize(report:GetTall(), report:GetTall())
            handlebutton:SetPos(report:GetWide() - gap, 0)
            handlebutton.Paint = function(s, w, h)
                if !sReport.reports[k] then return end
        
                surface.SetDrawColor(slib.lerpColor(s, s:IsHovered() and color_white or white_transparacy_col, 2))
                surface.SetMaterial(sReport.reports[k].claimed == LocalPlayer() and check_ico or claim_ico)
                surface.DrawTexturedRect(w * .5 - button_size * .5,h * .5 - button_size * .5,button_size,button_size)
            end
        
            handlebutton.DoClick = function()
                net.Start("sReport:Networking")
                net.WriteUInt(1, 3)
                net.WriteUInt(k, 16)
                net.WriteBool(true)
                net.SendToServer()
            end
        end
    end

    active_menu.refreshActiveSits = function()
        sits_scrollframe:Clear()

        for k, v in pairs(sReport.data.activeSits or {}) do
            local admin

            for _, sit_ply in ipairs(v) do
                if sit_ply.creator then admin = sit_ply.nick break end
                local ply = slib.sid64ToPly[sit_ply.sid64] or (sit_ply.entIndex and Entity(sit_ply.entIndex))
                
                if IsValid(ply) and sReport.hasSitPerms(ply, k) then admin = sit_ply.nick break end
            end

            local sit = addMultibox(sits_scrollframe, {
                [1] = {
                    title = slib.getLang("sreport", sReport.config.language, "admin"),
                    val = admin and admin or slib.getLang("sreport", sReport.config.language, "not_applicable"),
                    offset = 0
                },
                [2] = {
                    title = slib.getLang("sreport", sReport.config.language, "particiants"),
                    val = #v,
                    offset = 0.3
                },
                [3] = {
                    title = slib.getLang("sreport", sReport.config.language, "duration"),
                    val = function() return sReport.getDuration(v.created, os.time()) end,
                    offset = 0.6
                }
            })

            local lp = LocalPlayer()

            if sReport.IsSitActive == k or !sReport.HasPermission(lp, "sReport_ForceJoinSit") or !sReport.HasPermission(lp, "sReport_Sit") then continue end

            local button_size = sit:GetTall() * .4

            local handlebutton = vgui.Create("SButton", sit)
            handlebutton:Dock(RIGHT)
            handlebutton:SetSize(sit:GetTall(), sit:GetTall())
            handlebutton:SetPos(sit:GetWide() - gap, 0)
            handlebutton.Paint = function(s, w, h)
                surface.SetDrawColor(slib.lerpColor(s, s:IsHovered() and color_white or white_transparacy_col, 2))
                surface.SetMaterial(claim_ico)
                surface.DrawTexturedRect(w * .5 - button_size * .5,h * .5 - button_size * .5,button_size,button_size)
            end

            handlebutton.DoClick = function()
                net.Start("sReport:Networking")
                net.WriteUInt(6, 3)
                net.WriteUInt(k, 16)
                net.SendToServer()
            end
        end
    end

    requestSits()

    active_menu.refreshActiveReports()
end

hook.Add("sR:ChangedNWVar", "sR:UpdateSits", function(_, var)
    if var == "sit" and IsValid(active_menu) then
        timer.Create("sR:UpdateSits", .5, 1, function()
            requestSits()
        end)
    end
end)

hook.Add("sR:NetworkedAdminMenu", "sR:UpdateSits", function(dataType)
    if dataType != "activeSits" then return end

    if IsValid(active_menu) then active_menu.refreshActiveSits() end
end)

hook.Add("sR:ReportNetworked", "sR:UpdateReports", function()
    if IsValid(active_menu) then active_menu.refreshActiveReports() end
end)

concommand.Add("sreport_activemenu", function()
    if !sReport.HasPermission(LocalPlayer(), "sReport_ActiveMenu") then return end

    sReport.openActiveMenu()
end)

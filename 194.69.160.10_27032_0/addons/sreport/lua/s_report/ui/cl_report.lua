-- oink.industries
-- lua source: addons/sreport/lua/s_report/ui/cl_report.lua
local slib = _G.slib
sReport = sReport or {} 
sReport.logs = sReport.logs or {}
sReport.reports = sReport.reports or {}
sReport.report_panels = sReport.report_panels or {}

-- Keep the configured codes stable for networking and history.
local frenchReasons = {
    RDM = "Meurtre sans raison RP (RDM)",
    FailRP = "Non-respect du rôle (FailRP)",
    NLR = "Non-respect de la règle de nouvelle vie (NLR)",
    RDA = "Arrestation abusive (RDA)",
    Other = "Autre"
}
sReport.reasonTypes = {}

for k, v in ipairs(sReport.config.reasons) do
    sReport.reasonTypes[k] = sReport.config.language == "fr" and frenchReasons[v] or v
end

local sReport_menu

local gap, titlecol, maincol, maincol_8, maincol_12, textcol, textcol_30, textcol_60, accentcol = slib.getTheme("margin"), slib.getTheme("textcolor", -50), slib.getTheme("maincolor"), slib.getTheme("maincolor", 8), slib.getTheme("maincolor", 12), slib.getTheme("textcolor"), slib.getTheme("textcolor", -30), slib.getTheme("textcolor", -60), slib.getTheme("accentcolor")
local maincol_12_240, maincol_0_240 = table.Copy(maincol_12), table.Copy(maincol)
maincol_12_240.a = 240
maincol_0_240.a = 240

local whitecol_150, redcol, greencol = Color(255,255,255,150), Color(200,40,40), Color(40,200,40)

local checked_ico, thumbs_ico = Material("sReport/checked.png", "smooth"), Material("sReport/rating.png", "smooth")

local function addLabel(parent, title, font)
    surface.SetFont(font)

    local label = vgui.Create("EditablePanel", parent.frame)
    label:SetTall(select(2, surface.GetTextSize(title)) + gap)
    label:Dock(TOP)
    label.Paint = function(s,w,h)
        draw.SimpleText(title, font, 0, h * .5, titlecol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    return label
end

local function sendRating(report_id, good)
    net.Start("sReport:Networking")
    net.WriteUInt(0, 3)
    net.WriteBit(1)
    net.WriteUInt(report_id, 32)
    net.WriteBool(good)
    net.SendToServer()
end

sReport.RequestRating = function(report_id)
    local rating_font = slib.createFont("Roboto", 18)

    local rate_menu = vgui.Create("SFrame")
    :setTitle(slib.getLang("sreport", sReport.config.language, "rate_report_title"))
    :SetSize(slib.getScaledSize(((220 - 30) * 2) - 60, "x"), slib.getScaledSize(220, "y"))
    :addCloseButton()
    :MakePopup()
    :Center()
    
    local txtbox_h = slib.getScaledSize(40, "y")
    rate_menu.frame.PaintOver = function(s,w,h)
        draw.SimpleText(slib.getLang("sreport", sReport.config.language, "how_was_report_handled"), rating_font, w * .5, txtbox_h * .5, textcolor_30, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local button_gap = slib.getScaledSize(20, "x")
    local half_gap = math.Round(button_gap * .5)
    local buttons_container = vgui.Create("EditablePanel", rate_menu.frame)
    buttons_container:SetPos(button_gap, txtbox_h)
    buttons_container:SetSize(rate_menu.frame:GetWide() - button_gap * 2, rate_menu.frame:GetTall() - txtbox_h - button_gap)

    local button_size = math.Round(buttons_container:GetWide() * .5)

    local thumbs_down = vgui.Create("SButton", buttons_container)
    thumbs_down:SetPos(0, 0)
    thumbs_down:SetSize(button_size - half_gap, button_size)
    thumbs_down.Paint = function(s,w,h)
        surface.SetDrawColor(maincol_12_240)
        surface.DrawRect(0,0,w,h)

        local ico_size = math.Round(w * .6)
        local half_ico_size = math.Round(ico_size * .5)

        local wanted_col = s:IsHovered() and redcol or whitecol_150

        surface.SetDrawColor(slib.lerpColor(s, wanted_col, 5))
        surface.SetMaterial(thumbs_ico)
        surface.DrawTexturedRectRotated(w * .5, w * .5,  ico_size, ico_size, 180)
    end

    thumbs_down.DoClick = function()
        sendRating(report_id, false)

        rate_menu:Remove()
    end

    local thumbs_up = vgui.Create("SButton", buttons_container)
    thumbs_up:SetPos(thumbs_down:GetWide() + button_gap, 0)
    thumbs_up:SetSize(button_size - half_gap, button_size)
    thumbs_up.Paint = function(s,w,h)
        surface.SetDrawColor(maincol_12_240)
        surface.DrawRect(0,0,w,h)

        local ico_size = math.Round(w * .6)
        local half_ico_size = math.Round(ico_size * .5)

        local wanted_col = s:IsHovered() and greencol or whitecol_150

        surface.SetDrawColor(slib.lerpColor(s, wanted_col, 5))
        surface.SetMaterial(thumbs_ico)
        surface.DrawTexturedRect(w * .5 - half_ico_size, w * .5 - half_ico_size,  ico_size, ico_size)
    end

    thumbs_up.DoClick = function()
        sendRating(report_id, true)

        rate_menu:Remove()
    end
end

sReport.openReportMenu = function(text_fill)
    local title_font, comment_font, close_font = slib.createFont("Roboto", 15), slib.createFont("Roboto", 14), slib.createFont("Roboto", 23)

    if IsValid(sReport_menu) then sReport_menu:Remove() end

    sReport_menu = vgui.Create("SFrame")
    :setTitle(slib.getLang("sreport", sReport.config.language, "create_ticket"))
    :SetSize(slib.getScaledSize(400, "x"), slib.getScaledSize(300, "y"))
    :addCloseButton()
    :MakePopup()
    :Center()

    sReport.report_menu = sReport_menu

    sReport_menu.frame.PaintOver = function(s,w,h)
        if !sReport_menu.closing then return end

        local ico_size = h * .3

        s.bg_col = s.bg_col or Color(maincol.r, maincol.g, maincol.b, 100)
        s.bg_col.a = Lerp((SysTime() - sReport_menu.closing) / .3, s.bg_col.a, 255)

        s.ico_col = s.ico_col or Color(0,0,0,0)
        s.ico_col.a = Lerp((SysTime() - sReport_menu.closing) / .3, s.ico_col.a, 255)
        
        surface.SetDrawColor(s.bg_col)
        surface.DrawRect(0,0,w,h)

        surface.SetDrawColor(s.ico_col)
        surface.SetMaterial(checked_ico)
        surface.DrawTexturedRect(w * .5 - ico_size * .5,h * .5 - ico_size * .5,ico_size,ico_size)

        draw.SimpleText(slib.getLang("sreport", sReport.config.language, "you_submitted_report"), close_font, w * .5, h * .2, s.ico_col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(slib.getLang("sreport", sReport.config.language, "closing_in", math.Round(sReport.config.close_after_report - (SysTime() - sReport_menu.closing))), close_font, w * .5, h * .8, s.ico_col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        if math.Round(sReport.config.close_after_report - (SysTime() - sReport_menu.closing)) <= 0 then
            sReport_menu:Remove()
        end
    end
    
    sReport_menu.frame:DockPadding(gap * 2, gap, gap * 2, gap)
    
    addLabel(sReport_menu, slib.getLang("sreport", sReport.config.language, "reason"), title_font)

    local reason_dropdown = vgui.Create("SDropDown", sReport_menu.frame)
    reason_dropdown.bg = maincol_8
    reason_dropdown:Dock(TOP)
    reason_dropdown.SetPlaceholder(reason_dropdown, sReport.SitText("reason"))
    reason_dropdown.onValueChange = function()
        if !sReport_menu.offender_dropdown then return end
        
        sReport_menu.offender_dropdown:ShowNoPlayer(sReport.config.no_player_reasons[sReport.config.reasons[reason_dropdown.sel_int]])
    end

    for _, label in ipairs(sReport.reasonTypes) do
        reason_dropdown:addOption(label)
    end

    addLabel(sReport_menu, slib.getLang("sreport", sReport.config.language, "offender"), title_font):DockMargin(0,gap * 2,0,0)

    local offender_dropdown = vgui.Create("SPlayerSelector", sReport_menu.frame)
    offender_dropdown.bg = maincol_8
    offender_dropdown:Dock(TOP)
    offender_dropdown:SetScrollBG(maincol_12)
    offender_dropdown.filter = function(ply)
        if !IsValid(ply) or ply == LocalPlayer() or ply:IsBot() then return false end
    end

    local playerPlaceholder = sReport.SitText("player_placeholder")
    local noPlayerLabel = sReport.SitText("no_offender")
    offender_dropdown.SetPlaceholder(offender_dropdown, playerPlaceholder)
    if IsValid(offender_dropdown.search) then
        offender_dropdown.search.SetPlaceholder(offender_dropdown.search, sReport.SitText("search_placeholder"))
    end

    local closePicker = offender_dropdown.close.DoClick
    offender_dropdown.close.DoClick = function(self)
        closePicker(self)
        if !IsValid(offender_dropdown.ply) then
            local label = offender_dropdown.titl == noPlayerLabel and noPlayerLabel or playerPlaceholder
            offender_dropdown.SetPlaceholder(offender_dropdown, label)
        end
    end

    local noPlayer = offender_dropdown.no_player
    if IsValid(noPlayer) then
        local selectNoPlayer = noPlayer.DoClick
        noPlayer.Paint = function(self, w, h)
            surface.SetDrawColor(self:IsHovered() and maincol_8 or maincol_12)
            surface.DrawRect(0, 0, w, h)
            draw.SimpleText(noPlayerLabel, comment_font, gap, h * .5, textcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        noPlayer.DoClick = function(self)
            selectNoPlayer(self)
            offender_dropdown.titl = noPlayerLabel
            offender_dropdown.SetPlaceholder(offender_dropdown, noPlayerLabel)
        end
    end

    sReport_menu.offender_dropdown = offender_dropdown

    addLabel(sReport_menu, slib.getLang("sreport", sReport.config.language, "comment"), title_font):DockMargin(0,gap * 2,0,0)

    local comment_textbox_container = vgui.Create("EditablePanel", sReport_menu.frame)
    comment_textbox_container:Dock(FILL)
    comment_textbox_container:DockMargin(0,0,0,gap)
    comment_textbox_container:DockPadding(gap,gap,gap,gap)
    comment_textbox_container.Paint = function(s,w,h)
        surface.SetDrawColor(maincol_8)
        surface.DrawRect(0,0,w,h)
    end

    local comment_textbox = vgui.Create("DTextEntry", comment_textbox_container)
    comment_textbox:Dock(FILL)
    comment_textbox:SetFont(comment_font)
    comment_textbox:SetMultiline(true)
    comment_textbox:SetDrawLanguageID(false)
    if text_fill then comment_textbox:SetValue(text_fill) end
    comment_textbox.Paint = function(s,w,h)
        local txt = s:GetValue()

        if #txt > sReport.config.char_limit.max then
            s:SetText(string.sub(txt, 1, sReport.config.char_limit.max))
            surface.PlaySound("garrysmod/ui_return.wav")
            comment_textbox_container:RequestFocus()
        end

        surface.SetDrawColor(maincol_8)
        surface.DrawRect(0,0,w,h)

        s:DrawTextEntryText(textcol, accentcol, textcol)
        draw.SimpleText(#txt.."/"..sReport.config.char_limit.max, comment_font, w - gap * .5, h - gap * .5, textcol_60, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end

    local submit = vgui.Create("SButton", sReport_menu.frame)
    submit:Dock(BOTTOM)
    submit:DockMargin(0,gap,0,gap)
    submit:SetTall(slib.getScaledSize(25, "y"))
    submit:setTitle(slib.getLang("sreport", sReport.config.language, "submit"))
    submit.bg = maincol_8
    submit.font = title_font

    submit.DoClick = function()
        if !reason_dropdown.sel_int then return end
        if !IsValid(offender_dropdown.ply) and !sReport.config.no_player_reasons[sReport.config.reasons[reason_dropdown.sel_int]] then slib.notify(sReport.config.prefix..slib.getLang("sreport", sReport.config.language, "select_a_player")) return end

        local myReportCount = 0

        for k,v in pairs(sReport.reports) do
            if v.reporter != LocalPlayer() then continue end

            myReportCount = myReportCount + 1
        end

        if myReportCount >= sReport.config.max_reports then slib.notify(sReport.config.prefix..slib.getLang("sreport", sReport.config.language, "reached_max_reports_limit", sReport.config.max_reports)) return end
        local charCount = #comment_textbox:GetValue() or 0

        if charCount < sReport.config.char_limit.min then
            slib.notify(sReport.config.prefix..slib.getLang("sreport", sReport.config.language, "min_comment_reached", sReport.config.char_limit.min))
        return end

        if charCount > sReport.config.char_limit.max then
            slib.notify(sReport.config.prefix..slib.getLang("sreport", sReport.config.language, "max_comment_reached", sReport.config.char_limit.max))
        return end

        net.Start("sReport:Networking")
        net.WriteUInt(0, 3)
        net.WriteBit(0) 
        net.WriteEntity(offender_dropdown.ply or Entity(0))
        net.WriteUInt(reason_dropdown.sel_int, 5)
        net.WriteString(string.Trim(comment_textbox:GetValue()))
        net.SendToServer()
    end

    local lastAction = !table.IsEmpty(sReport.logs) and sReport.logs[#sReport.logs]

    if lastAction then
        offender_dropdown:FindSelectPlayer(lastAction.attacker)

        for k,v in ipairs(reason_dropdown:GetChildren()) do
            if v.title == sReport.reasonTypes[lastAction.type] then
                v.DoClick()

                break
            end
        end
    end
end


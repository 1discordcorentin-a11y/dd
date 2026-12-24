-- oink.industries
-- lua source: addons/sreport/lua/s_report/ui/cl_report_popup.lua
local slib = _G.slib
sReport = sReport or {} 

local report_w = slib.getScaledSize(250, "x")
local gap = slib.getTheme("margin")
local textcol, maincol, maincol_12, textcolor_60, white_transparacy_col = slib.getTheme("textcolor"), slib.getTheme("maincolor"), slib.getTheme("maincolor", 12), slib.getTheme("textcolor", -60), Color(255,255,255,100)
local maincol_12_200, maincol_0_240 = table.Copy(maincol_12), table.Copy(maincol)
local green_col, red_col, warning_col, border_offender_col = Color(0,200,0), Color(200,0,0), Color(200,0,0,70), Color(200,0,0)
local open_lock_ico, closed_lock_ico, warning_ico, unclaim_ico, check_ico, claim_ico, info_ico, staff_ico = Material("sReport/open-lock.png", "smooth"), Material("sReport/closed-lock.png", "smooth"), Material("sReport/warning64.png", "smooth"), Material("sReport/unclaim.png", "smooth"), Material("sReport/check.png", "smooth"), Material("sReport/claim.png", "smooth"), Material("sReport/information.png", "smooth"), Material("sReport/shield32.png")
maincol_12_200.a = 200
maincol_0_240.a = 240

local function isWithinBounds(pnl)
    local x, y = gui.MouseX(), gui.MouseY()
    local pnl_x, pnl_y = pnl:LocalToScreen(0, 0)
    local pnl_w, pnl_h = pnl:GetSize()
    return (x > pnl_x and x < (pnl_x + pnl_w)) and (y > pnl_y and y < (pnl_y + pnl_h))
end

if IsValid(sReport.reports_list) then sReport.reports_list:Remove() end

local list, scroll, cursorPanel
local popupCursor, cursorKeyDown, cursorBindCaptured = false, false, false

local function getCursorParent()
    if IsValid(list) and list:IsVisible() then return list end
    if IsValid(sReport.sit_menu) and sReport.sit_menu:IsVisible() then return sReport.sit_menu end
end

-- Give the report list mouse focus on demand without taking keyboard focus.
local function setPopupCursor(enabled)
    if !enabled then
        popupCursor = false
        if IsValid(cursorPanel) then cursorPanel:Remove() end
        cursorPanel = nil
        if IsValid(list) then list:SetMouseInputEnabled(false) end
        return
    end
    local parent = getCursorParent()
    if !IsValid(parent) or popupCursor then return end
    cursorPanel = vgui.Create("EditablePanel", parent)
    if !IsValid(cursorPanel) then return end
    cursorPanel:SetSize(1, 1)
    cursorPanel:SetPos(-1, -1)
    cursorPanel:MakePopup()
    cursorPanel:SetKeyboardInputEnabled(false)
    parent:MoveToFront()
    if IsValid(list) then list:SetMouseInputEnabled(true) end
    popupCursor = true
end

-- Release both cursor modes when entering a sit.
function sReport.ReleaseSitCursor()
    setPopupCursor(false)
    cursorKeyDown = input.IsKeyDown(KEY_F3)
    gui.EnableScreenClicker(false)
end
local pendingTickets = {}

-- Keep the default F3 menu from taking focus during a report cursor toggle.
hook.Add("PlayerBindPress", "sReport.PopupCursorBind", function(_, bind, pressed, key)
    if key != KEY_F3 and (key != nil or bind:lower() != "gm_showspare1") then return end
    if !pressed then
        local captured = cursorBindCaptured
        cursorBindCaptured = false
        if captured then return true end
        return
    end
    cursorBindCaptured = IsValid(getCursorParent()) and !gui.IsGameUIVisible() and !gui.IsConsoleVisible()
    if cursorBindCaptured then return true end
end)

-- Keep F3 available even when entering a sit hides the report list.
hook.Add("Think", "sReport.PopupCursorToggle", function()
    local keyDown = input.IsKeyDown(KEY_F3)
    local toggle = keyDown and !cursorKeyDown and !gui.IsGameUIVisible() and !gui.IsConsoleVisible()
    cursorKeyDown = keyDown
    if popupCursor and (!IsValid(cursorPanel) or !cursorPanel:GetParent():IsVisible() or toggle or input.IsKeyDown(KEY_ESCAPE)) then
        setPopupCursor(false)
        return
    end
    if !toggle or !IsValid(getCursorParent()) then return end
    if vgui.CursorVisible() then
        gui.EnableScreenClicker(false)
        return
    end
    setPopupCursor(true)
end)

-- Autorun may run before Derma and slib register their controls.
local function createReportList()
    if IsValid(list) and IsValid(scroll) then return true end
    for _, control in ipairs({"DLabel", "DScrollPanel", "DVScrollBar", "DButton", "DPanel", "SButton"}) do
        if !vgui.GetControlTable(control) then return false end
    end
    list = vgui.Create("EditablePanel")
    if !IsValid(list) then return false end
    sReport.reports_list = list
    local summary = vgui.Create("DLabel", list)
    if !IsValid(summary) then list:Remove() return false end
    summary:Dock(BOTTOM)
    summary:SetContentAlignment(5)
    scroll = vgui.Create("DScrollPanel", list)
    if !IsValid(scroll) then list:Remove() return false end
    scroll:Dock(FILL)
    list:SetVisible(false)
    list:SetMouseInputEnabled(false)
    list:SetZPos(32000)

    -- Fit the HUD to its cards, including animated height changes.
    list.Think = function()
        local count, claimed, height = 0, 0, 0
        local width = slib.getScaledSize(250, "x")
        for id, panel in pairs(sReport.report_panels) do
            if !IsValid(panel) then continue end
            count = count + 1
            if sReport.reports[id] and sReport.reports[id].claimed then claimed = claimed + 1 end
            width = math.max(width, panel.desiredWidth or 0)
            height = height + panel:GetTall() + gap * 2
        end
        if count == 0 then
            if IsValid(cursorPanel) and cursorPanel:GetParent() == list then setPopupCursor(false) end
            list:Hide()
            return
        end
        local cursor = vgui.CursorVisible()
        list:SetMouseInputEnabled(popupCursor or cursor)
        local settings = sReport.config.reports_ui
        summary:SetVisible(cursor or settings.show_details_no_cursor)
        local text = sReport.SitText("reports").." "..count.."   "..sReport.SitText("claimed").." "..claimed
            .."   "..sReport.SitText("reports_cursor_hint")
        summary:SetText(text)
        if summary:IsVisible() then
            surface.SetFont(summary:GetFont())
            width = math.max(width, surface.GetTextSize(text) + gap * 2)
        end
        scroll:GetVBar():SetWide((cursor or settings.show_scroll_no_cursor) and 15 or 0)
        report_w = math.min(ScrW() - gap * 4, width + scroll:GetVBar():GetWide())
        list:SetSize(report_w, math.min(ScrH() * .65, height + (summary:IsVisible() and summary:GetTall() or 0)))
        list:SetPos(sReport.config.move_popups_to_right and ScrW() - report_w - gap * 2 or gap * 2, gap * 2)
    end
    return true
end

sReport.AddTicket = function(report_id, quiet)
    local ticket_data = sReport.reports[report_id]
    if !ticket_data then return end
    if !createReportList() then
        pendingTickets[report_id] = quiet == true
        return
    end
    pendingTickets[report_id] = nil
    list:Show()
    list:MoveToFront()
    if IsValid(sReport.report_panels[report_id]) then sReport.report_panels[report_id]:Remove() end
    

    
    local offender_nick, reporter_nick, offender_sid64, reporter_sid64 = IsValid(ticket_data.offender) and ticket_data.offender:Nick() or (ticket_data.offenderName != "" and ticket_data.offenderName or slib.getLang("sreport", sReport.config.language, "no_offender")), (IsValid(ticket_data.reporter) and ticket_data.reporter:Nick() or ticket_data.reporterName or ticket_data.reporterID), ticket_data.offenderID != "" and ticket_data.offenderID or nil, ticket_data.reporterID
    local title_font, sid_font, comment_font = slib.createFont("Roboto", 17), slib.createFont("Roboto", 12), slib.createFont("Roboto", 13)

    surface.SetFont(title_font)
    local _, offender_nick_h = surface.GetTextSize(offender_nick)

    local top_bar = slib.getScaledSize(22, "y")
    local avatar_size = slib.getScaledSize(45, "y")
    local ico_size = top_bar * .7
    local bodyHeight = top_bar + avatar_size + gap * 4
    local buttonHeight = math.max(20, top_bar)



    surface.SetFont(title_font)
    local reasonLabel = (sReport.reasonTypes or {})[ticket_data.reason] or sReport.SitText("not_applicable")
    local title = reporter_nick.." - "..reasonLabel
    local normal_w = surface.GetTextSize(title)

    local report = scroll:Add("EditablePanel")
    report.desiredWidth = normal_w + gap * 6 + ico_size * 2
    report:Dock(TOP)
    report:DockMargin(0,0,0,gap * 2)
    report:SetTall(bodyHeight)
    report.Paint = function(s,w,h)
        local isHovered = isWithinBounds(s)
        surface.SetDrawColor(isHovered and maincol or maincol_0_240)
        surface.DrawRect(0,0,w,h)

        surface.SetDrawColor(isHovered and maincol_12 or maincol_12_200)
        surface.DrawRect(0,0,w,top_bar)

        draw.SimpleText(title, title_font, gap * 2 + ico_size, top_bar * .5, textcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local claimed = ticket_data.claimed

        if IsValid(claimed) and claimed != LocalPlayer() then
            surface.SetDrawColor(color_white)
            surface.SetMaterial(staff_ico)
            surface.DrawTexturedRect(gap, top_bar * 1.5 - ico_size * .5, ico_size, ico_size)

            draw.SimpleText(claimed:Nick(), title_font, gap * 2 + ico_size, top_bar * 1.5, textcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        surface.SetDrawColor(color_white)
        surface.SetMaterial(!claimed and open_lock_ico or closed_lock_ico)
        surface.DrawTexturedRect(gap, top_bar * .5 - ico_size * .5, ico_size, ico_size)

        if IsValid(claimed) and claimed != LocalPlayer() then return end

        draw.SimpleText(offender_nick, title_font, gap * 4 + avatar_size, top_bar + gap * 5, textcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local avatar = vgui.Create(IsValid(ticket_data.offender) and "AvatarImage" or "EditablePanel", report)
    avatar:SetPos(gap * 2, top_bar + gap * 2)
    avatar:SetSize(avatar_size, avatar_size)
    if IsValid(ticket_data.offender) then
        avatar:SetPlayer(ticket_data.offender, 64)
        avatar.PaintOver = function(s,w,h)
            surface.SetDrawColor(warning_col)
            surface.DrawRect(0,0,2,h)
            surface.DrawRect(w - 2,0,2,h)
            surface.DrawRect(2,0,w-4,2)
            surface.DrawRect(2,h -2,w-4,2)
        end
    else
        avatar.PaintOver = function(s,w,h)
            local ico_size = h * .7

            surface.SetDrawColor(maincol_12_200)
            surface.DrawRect(0,0,w,h)

            surface.SetDrawColor(color_white)
            surface.SetMaterial(info_ico)
            surface.DrawTexturedRect(w * .5 - ico_size * .5, h * .5 - ico_size * .5, ico_size, ico_size)
        end
    end

    report.avatar = avatar

    local parsed_comment

    local comment_container = vgui.Create("EditablePanel", report)
    comment_container:SetSize(math.max(1, report_w - avatar_size - gap * 6), math.max(1, avatar_size - offender_nick_h))
    comment_container:SetPos(gap * 4 + avatar_size, top_bar + gap * 2 + offender_nick_h)
    comment_container.Paint = function(s,w,h)

        parsed_comment:Draw(0, 0, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    parsed_comment = markup.Parse("<colour=255,255,255><font="..comment_font..">"..ticket_data.comment.."</font></colour>", comment_container:GetWide())

    local button_container = vgui.Create("EditablePanel", report)
    button_container:SetPos(0, bodyHeight)
    button_container.Paint = function(_, w, h)
        surface.SetDrawColor(isWithinBounds(report) and maincol_12 or maincol_12_200)
        surface.DrawRect(0, 0, w, h)
    end

    local buttons = {}

    local function getTarget()
        local target = offender_sid64 and ticket_data.offender or nil
        if !offender_sid64 then target = ticket_data.reporter end
        if IsValid(target) then return target end
        local sid = offender_sid64 or reporter_sid64
        if sid and sid != "" then return player.GetBySteamID64(sid) end
    end

    local function addButton(label, action, needsTarget, alternateLabel)
        local button = vgui.Create("SButton", button_container)
        button.setTitle(button, label, TEXT_ALIGN_CENTER, true)
        surface.SetFont(button.font or comment_font)
        local width = surface.GetTextSize(label)
        if alternateLabel then width = math.max(width, surface.GetTextSize(alternateLabel)) end
        button.actionWidth = width + gap * 2
        buttons[#buttons + 1] = button
        button.DoClick = function()
            if ticket_data.claimed != LocalPlayer() then return end
            local target = getTarget()
            if needsTarget and !IsValid(target) then return end
            action(target, offender_sid64 or reporter_sid64)
        end
        if needsTarget then
            button.Think = function(self) self:SetEnabled(IsValid(getTarget())) end
        end
        return button
    end

    local sitButton = addButton(slib.getLang("sreport", sReport.config.language, "sit"), function()
        if sReport.IsSitActive or !GetGlobalBool("sReport.CanOpenTicketSit", false) or report.sitRequest then return end
        report.sitRequest = true
        sReport.ReleaseSitCursor()
        net.Start("sReport:Networking")
        net.WriteUInt(2, 3)
        net.WriteUInt(0, 2)
        net.WriteUInt(report_id, 16)
        net.SendToServer()
        timer.Simple(1.5, function() if IsValid(report) then report.sitRequest = nil end end)
    end)
    sitButton.Think = function(self)
        local enabled = GetGlobalBool("sReport.CanOpenTicketSit", false)
        local permitted = sReport.HasPermission(LocalPlayer(), "sReport_Sit")
        self:SetEnabled(enabled and permitted and !sReport.IsSitActive and !report.sitRequest)
        local hint = !permitted and sReport.SitText("sit_ticket_permission")
            or (!enabled and sReport.SitText("sit_creation_disabled") or "")
        self:SetTooltip(hint)
    end
    
    if offender_sid64 then
        local freezeLabel, unfreezeLabel = sReport.SitText("freeze"), sReport.SitText("unfreeze")
        local freeze = addButton(freezeLabel, sReport.toggleFreeze, true, unfreezeLabel)
        freeze.Think = function(self)
            local target = getTarget()
            self:SetEnabled(IsValid(target))
            local label = IsValid(target) and target:IsFlagSet(FL_FROZEN) and unfreezeLabel or freezeLabel
            self.setTitle(self, label, TEXT_ALIGN_CENTER, true)
        end
        addButton(sReport.SitText("ban"), function(target, sid64)
            setPopupCursor(false)
            sReport.ban(target, sid64)
        end, false)
        addButton(sReport.SitText("kick"), function(target)
            setPopupCursor(false)
            sReport.kick(target)
        end, true)
    end

    addButton(sReport.SitText("bring"), sReport.bring, true)
    addButton(sReport.SitText("goto"), sReport["goto"], true)

    local button_size = top_bar * .6

    report.claimbutton = vgui.Create("SButton", report)
    report.claimbutton:SetSize(top_bar, top_bar)
    report.claimbutton:SetPos(report_w - top_bar, 0)
    report.claimbutton.Paint = function(s, w, h)
        surface.SetDrawColor(slib.lerpColor(s, s:IsHovered() and color_white or white_transparacy_col, 2))
        surface.SetMaterial(ticket_data.claimed == LocalPlayer() and check_ico or claim_ico)
        surface.DrawTexturedRect(w * .5 - button_size * .5,h * .5 - button_size * .5,button_size,button_size)
    end

    report.claimbutton.DoClick = function()
        net.Start("sReport:Networking")
        net.WriteUInt(1, 3)
        net.WriteUInt(report_id, 16)
        net.SendToServer()
    end

    function report:UpdateClaim()
        local claimed = ticket_data.claimed
        local mine = claimed == LocalPlayer()
        local detail = !claimed or mine
        self:InvalidateLayout()
        self.avatar:SetVisible(detail)
        self.claimbutton:SetVisible(detail)
        comment_container:SetVisible(detail)
        button_container:SetVisible(mine)
    end

    -- Wrap using the card's actual width, which excludes the active scrollbar.
    report.PerformLayout = function(self, width)
        local x, y = gap, gap
        local bodyWidth = math.max(1, width - gap * 2)
        for _, button in ipairs(buttons) do
            local buttonWidth = math.min(bodyWidth, button.actionWidth)
            if x > gap and x + buttonWidth > width - gap then
                x, y = gap, y + buttonHeight + gap
            end
            button:SetPos(x, y)
            button:SetSize(buttonWidth, buttonHeight)
            x = x + buttonWidth + gap
        end

        local textWidth = math.max(1, width - avatar_size - gap * 6)
        if comment_container:GetWide() != textWidth then
            comment_container:SetWide(textWidth)
            parsed_comment = markup.Parse("<font="..comment_font..">"..ticket_data.comment.."</font>", textWidth)
        end
        local commentHeight = math.max(1, avatar_size - offender_nick_h, parsed_comment:GetHeight())
        comment_container:SetTall(commentHeight)
        local contentHeight = math.max(bodyHeight, top_bar + gap * 4 + offender_nick_h + commentHeight)

        local actionsHeight = y + buttonHeight + gap
        button_container:SetPos(0, contentHeight)
        button_container:SetSize(width, actionsHeight)
        local claimed = ticket_data.claimed
        local desiredHeight = claimed == LocalPlayer() and contentHeight + actionsHeight
            or (claimed and top_bar * 2 or contentHeight)
        if self:GetTall() != desiredHeight then self:SetTall(desiredHeight) end
        self.claimbutton:SetPos(width - top_bar, 0)
    end

    sReport.report_panels[report_id] = report

    report:UpdateClaim()
    if !quiet then surface.PlaySound("ui/hint.wav") end

    return report
end
-- A ticket may be added, claimed or closed before the client creates its HUD.
hook.Add("Think", "sReport.WaitForReportVGUI", function()
    if !createReportList() then return end
    hook.Remove("Think", "sReport.WaitForReportVGUI")
    for id, quiet in pairs(pendingTickets) do sReport.AddTicket(id, quiet) end
    for id in pairs(sReport.reports) do
        if !IsValid(sReport.report_panels[id]) then sReport.AddTicket(id, true) end
    end
end)


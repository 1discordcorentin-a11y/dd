-- oink.industries
-- lua source: addons/ark_staff/lua/ark_tickets/cl_ticket_ui.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local RNDX = include("rndx.lua")
local RNDX_Draw = RNDX.Draw
local RNDX_NO_TL = RNDX.NO_TL
local RNDX_NO_TR = RNDX.NO_TR
local RNDX_NO_BL = RNDX.NO_BL
local RNDX_NO_BR = RNDX.NO_BR

ARK_TICKET = ARK_TICKET or {}
ARK_TICKET.CurrentTickets = ARK_TICKET.CurrentTickets or {}

local COL_BG        = Color(12, 15, 20)
local COL_CARD      = Color(22, 28, 38)
local COL_CARD_HVR  = Color(30, 38, 52)
local COL_CARD_SEL  = Color(28, 40, 65)
local COL_HEADER    = Color(18, 22, 32)
local COL_SURFACE   = Color(16, 20, 28)
local COL_BORDER    = Color(255, 255, 255, 12)
local COL_TEXT      = Color(240, 240, 245)
local COL_SUB       = Color(160, 168, 185)
local COL_DIM       = Color(90, 95, 110)
local COL_ACCENT    = Color(100, 150, 255)
local COL_BTN_HVR   = Color(255, 255, 255, 15)
local COL_SCROLL    = Color(55, 65, 85)
local COL_SCROLL_BG = Color(18, 22, 30)
local COL_GREEN     = Color(60, 185, 100)
local COL_ORANGE    = Color(240, 170, 50)
local COL_RED       = Color(230, 65, 65)
local COL_BLUE      = Color(80, 170, 240)
local COL_PURPLE    = Color(145, 90, 220)
local COL_TEAL      = Color(50, 190, 175)

local function CreateTicketScaledFonts()
    local S = ScrH() / 1080
    surface.CreateFont("ARK_Ticket_Title", {
        font = "Poppins SemiBold", size = math.Round(26 * S), weight = 700, antialias = true
    })
    surface.CreateFont("ARK_Ticket_Subtitle", {
        font = "Poppins SemiBold", size = math.Round(18 * S), weight = 600, antialias = true
    })
    surface.CreateFont("ARK_Ticket_Text", {
        font = "Poppins", size = math.Round(15 * S), weight = 500, antialias = true
    })
    surface.CreateFont("ARK_Ticket_Small", {
        font = "Poppins", size = math.Round(13 * S), weight = 400, antialias = true
    })
    surface.CreateFont("ARK_Ticket_Button", {
        font = "Poppins SemiBold", size = math.Round(14 * S), weight = 600, antialias = true
    })
    surface.CreateFont("ARK_Ticket_Badge", {
        font = "Poppins SemiBold", size = math.Round(11 * S), weight = 700, antialias = true
    })
    surface.CreateFont("ARK_Ticket_CardID", {
        font = "Poppins SemiBold", size = math.Round(17 * S), weight = 700, antialias = true
    })
    surface.CreateFont("ARK_Ticket_DetailTitle", {
        font = "Poppins SemiBold", size = math.Round(22 * S), weight = 700, antialias = true
    })
    surface.CreateFont("ARK_Ticket_Message", {
        font = "Poppins", size = math.Round(14 * S), weight = 400, antialias = true
    })
    surface.CreateFont("ARK_Ticket_NotifTitle", {
        font = "Poppins SemiBold", size = 20, weight = 600, antialias = true
    })
    surface.CreateFont("ARK_Ticket_NotifText", {
        font = "Poppins", size = 16, weight = 400, antialias = true
    })
end
CreateTicketScaledFonts()

local function StyleScrollbar(scroll)
    local vbar = scroll:GetVBar()
    vbar:SetWide(4)
    vbar.Paint = function(_, w, h) RNDX_Draw(2, 0, 0, w, h, COL_SCROLL_BG) end
    vbar.btnGrip.Paint = function(_, w, h) RNDX_Draw(2, 0, 0, w, h, COL_SCROLL) end
    vbar.btnUp.Paint = function() end
    vbar.btnDown.Paint = function() end
end

local function CreateStyledButton(parent, text, color, onClick)
    local btn = vgui.Create("DButton", parent)
    btn:SetText("")

    btn.Paint = function(self, w, h)
        local bg = self:IsHovered() and color or ColorAlpha(color, 170)
        RNDX_Draw(6, 0, 0, w, h, bg)
        if self:IsHovered() then
            RNDX_Draw(6, 0, 0, w, h, COL_BTN_HVR)
        end
        draw.SimpleText(text, "ARK_Ticket_Button", w / 2, h / 2, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    btn.OnCursorEntered = function() surface.PlaySound("ui/buttonrollover.wav") end
    btn.DoClick = function(self)
        surface.PlaySound("ui/buttonclick.wav")
        if onClick then onClick(self) end
    end

    return btn
end

local function GetStatusLabel(status)
    if status == ARK_TICKET.STATUS.OPEN then return "OUVERT", COL_ORANGE
    elseif status == ARK_TICKET.STATUS.CLAIMED then return "PRIS EN CHARGE", COL_BLUE
    elseif status == ARK_TICKET.STATUS.IN_PROGRESS then return "EN COURS", COL_BLUE
    elseif status == ARK_TICKET.STATUS.CLOSED then return "FERME", COL_GREEN
    end
    return "INCONNU", COL_DIM
end

local function GetPriorityLabel(priority)
    if priority == ARK_TICKET.PRIORITY.URGENT then return "URGENT", COL_RED
    elseif priority == ARK_TICKET.PRIORITY.HIGH then return "HAUTE", COL_ORANGE
    elseif priority == ARK_TICKET.PRIORITY.NORMAL then return "NORMAL", COL_BLUE
    end
    return "FAIBLE", COL_DIM
end

local function CountTickets()
    local c = { all = 0, open = 0, progress = 0, closed = 0 }
    for _, t in pairs(ARK_TICKET.CurrentTickets) do
        c.all = c.all + 1
        if t.status == ARK_TICKET.STATUS.OPEN then c.open = c.open + 1
        elseif t.status == ARK_TICKET.STATUS.CLAIMED or t.status == ARK_TICKET.STATUS.IN_PROGRESS then c.progress = c.progress + 1
        elseif t.status == ARK_TICKET.STATUS.CLOSED then c.closed = c.closed + 1
        end
    end
    return c
end

local function CreateButtonRow(parent, btn1, btn2, h)
    local row = vgui.Create("EditablePanel", parent)
    row:Dock(TOP)
    row:SetTall(h)
    row:DockMargin(0, 0, 0, 4)

    btn1:SetParent(row)
    if btn2 and IsValid(btn2) then
        btn2:SetParent(row)
    end

    row.PerformLayout = function(self, w)
        if btn2 and IsValid(btn2) then
            local half = math.floor((w - 4) / 2)
            btn1:SetPos(0, 0)
            btn1:SetSize(half, h)
            btn2:SetPos(half + 4, 0)
            btn2:SetSize(half, h)
        else
            btn1:SetPos(0, 0)
            btn1:SetSize(w, h)
        end
    end

    return row
end

function ARK_TICKET.UI.CreateTicketPanel(parent)
    local panel = vgui.Create("EditablePanel", parent)
    panel:Dock(FILL)

    local S = ScrH() / 1080

    local titleBar = vgui.Create("EditablePanel", panel)
    titleBar:Dock(TOP)
    titleBar:SetTall(math.Round(55 * S))
    titleBar.Paint = function(self, w, h)
        RNDX_Draw(8, 0, 0, w, h, COL_HEADER, RNDX_NO_BL + RNDX_NO_BR)
        draw.SimpleText("Systeme de Tickets", "ARK_Ticket_Title", w / 2, h / 2, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        if ARK_TICKET.IsMuted and ARK_TICKET.IsMuted() then
            local timeLeft = ARK_TICKET.GetMuteTimeRemaining and ARK_TICKET.GetMuteTimeRemaining() or 0
            local timeStr = ARK_TICKET.FormatMuteTime and ARK_TICKET.FormatMuteTime(timeLeft) or ""
            if timeStr ~= "" then
                draw.SimpleText("Muet: " .. timeStr, "ARK_Ticket_Small", w - math.Round(55 * S), h / 2, COL_ORANGE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end

        surface.SetDrawColor(COL_BORDER)
        surface.DrawLine(0, h - 1, w, h - 1)
    end

    local closeBtn = vgui.Create("DButton", titleBar)
    closeBtn:SetText("")
    closeBtn:SetSize(math.Round(32 * S), math.Round(32 * S))
    closeBtn.Paint = function(self, w, h)
        if self:IsHovered() then
            RNDX_Draw(6, 0, 0, w, h, COL_RED)
        end
        draw.SimpleText("X", "ARK_Ticket_Button", w / 2, h / 2, self:IsHovered() and COL_TEXT or COL_SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function()
        if IsValid(staffMenuFrame) then staffMenuFrame:Close() end
    end
    closeBtn.PerformLayout = function(self)
        local p = self:GetParent()
        if IsValid(p) then
            self:SetPos(p:GetWide() - math.Round(42 * S), math.Round(12 * S))
        end
    end

    local muteBtn = vgui.Create("DButton", titleBar)
    muteBtn:SetText("")
    muteBtn:SetSize(math.Round(110 * S), math.Round(30 * S))
    muteBtn:SetPos(math.Round(12 * S), math.Round(13 * S))
    muteBtn.Paint = function(self, w, h)
        local isMuted = ARK_TICKET.IsMuted and ARK_TICKET.IsMuted()
        local col = isMuted and COL_GREEN or COL_ORANGE
        if self:IsHovered() then col = ColorAlpha(col, 220) end
        RNDX_Draw(6, 0, 0, w, h, ColorAlpha(col, 140))
        local text = isMuted and "Reactiver" or "Sourdine"
        draw.SimpleText(text, "ARK_Ticket_Small", w / 2, h / 2, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    muteBtn.DoClick = function()
        if ARK_TICKET.IsMuted and ARK_TICKET.IsMuted() then
            ARK_TICKET.DisableMute()
        elseif ARK_TICKET.EnableMute then
            ARK_TICKET.EnableMute()
        end
    end

    local tabBar = vgui.Create("EditablePanel", panel)
    tabBar:Dock(TOP)
    tabBar:SetTall(math.Round(40 * S))
    tabBar:DockMargin(math.Round(12 * S), math.Round(6 * S), math.Round(12 * S), math.Round(4 * S))

    local selectedTab = "Tickets"
    local tabs = { "Tickets", "Leaderboard" }

    for _, tabName in ipairs(tabs) do
        local tab = vgui.Create("DButton", tabBar)
        tab:SetText("")
        tab:Dock(LEFT)
        tab:SetWide(math.Round(140 * S))
        tab:DockMargin(0, 0, math.Round(4 * S), 0)

        tab.Paint = function(self, w, h)
            local sel = (selectedTab == tabName)
            local bg = sel and COL_ACCENT or COL_CARD
            if self:IsHovered() and not sel then bg = COL_CARD_HVR end
            RNDX_Draw(6, 0, 0, w, h, bg)

            local label = tabName
            if tabName == "Tickets" then
                local c = CountTickets()
                if c.open > 0 then label = tabName .. " (" .. c.open .. ")" end
            end
            draw.SimpleText(label, "ARK_Ticket_Button", w / 2, h / 2, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        tab.DoClick = function()
            selectedTab = tabName
            panel:SwitchTab(tabName)
        end
    end

    local contentContainer = vgui.Create("EditablePanel", panel)
    contentContainer:Dock(FILL)
    contentContainer:DockMargin(math.Round(8 * S), 0, math.Round(8 * S), math.Round(8 * S))

    local ticketPanel = vgui.Create("EditablePanel", contentContainer)
    ticketPanel:Dock(FILL)

    local leaderboardPanel = ARK_TICKET.UI.CreateLeaderboardPanel(contentContainer)
    leaderboardPanel:Dock(FILL)
    leaderboardPanel:SetVisible(false)

    local content = vgui.Create("DHorizontalDivider", ticketPanel)
    content:Dock(FILL)
    content:SetDividerWidth(math.Round(6 * S))
    content:SetLeftMin(math.Round(380 * S))
    content:SetRightMin(math.Round(450 * S))
    content:SetLeftWidth(math.Round(420 * S))
    content.Paint = function() end
    content.m_DragBar.Paint = function(self, w, h)
        RNDX_Draw(2, w / 2 - 1, math.Round(20 * S), 2, h - math.Round(40 * S), COL_BORDER)
    end

    local ticketList = ARK_TICKET.UI.CreateTicketList(content)
    content:SetLeft(ticketList)

    local ticketDetails = ARK_TICKET.UI.CreateTicketDetails(content)
    content:SetRight(ticketDetails)

    panel.TicketList = ticketList
    panel.TicketDetails = ticketDetails
    panel.TicketPanel = ticketPanel
    panel.LeaderboardPanel = leaderboardPanel

    panel.SwitchTab = function(self, tabName)
        ticketPanel:SetVisible(tabName == "Tickets")
        leaderboardPanel:SetVisible(tabName == "Leaderboard")
        if tabName == "Leaderboard" then
            if leaderboardPanel.LeaderboardList and leaderboardPanel.LeaderboardList.RefreshLeaderboard then
                net.Start("ARK_Ticket_RequestLeaderboard")
                net.SendToServer()
            end
        end
    end

    timer.Simple(0.1, function()
        if not IsValid(panel) then return end
        local age = ARK_TICKET._lastListUpdate and (SysTime() - ARK_TICKET._lastListUpdate) or 999
        if not ARK_TICKET.CurrentTickets or not next(ARK_TICKET.CurrentTickets) or age > 120 then
            net.Start("ARK_Ticket_RequestList")
            net.SendToServer()
        end
    end)

    timer.Create("ARK_Ticket_AutoRefresh", 300, 0, function()
        if not IsValid(panel) then
            timer.Remove("ARK_Ticket_AutoRefresh")
            return
        end
        if not panel:IsVisible() then return end
        net.Start("ARK_Ticket_RequestList")
        net.SendToServer()
    end)

    return panel
end

function ARK_TICKET.UI.SelectTicket(ticketID)
    local ticket = nil
    for _, t in pairs(ARK_TICKET.CurrentTickets or {}) do
        if t.id == ticketID then ticket = t break end
    end
    if not ticket then return end
    if not IsValid(staffMenuFrame) then return end

    local function FindTicketPanel(parent)
        for _, child in ipairs(parent:GetChildren()) do
            if child.TicketList and child.TicketDetails then return child end
            local found = FindTicketPanel(child)
            if found then return found end
        end
    end

    local tp = FindTicketPanel(staffMenuFrame)
    if not tp then return end
    if tp.SwitchTab then tp:SwitchTab("Tickets") end

    if tp.TicketList and ARK_TICKET.UI.ShowTicketDetails then
        ARK_TICKET.UI.SelectedTicketID = ticketID
        ARK_TICKET.UI.ShowTicketDetails(ticket, tp.TicketList)
    end
end

function ARK_TICKET.UI.CreateTicketList(parent)
    local S = ScrH() / 1080
    local listPanel = vgui.Create("EditablePanel", parent)
    listPanel.Paint = function(self, w, h)
        RNDX_Draw(8, 0, 0, w, h, COL_SURFACE)
    end

    local header = vgui.Create("EditablePanel", listPanel)
    header:Dock(TOP)
    header:SetTall(math.Round(45 * S))
    header.Paint = function(self, w, h)
        RNDX_Draw(8, 0, 0, w, h, COL_HEADER, RNDX_NO_BL + RNDX_NO_BR)
        draw.SimpleText("Tickets Actifs", "ARK_Ticket_Subtitle", math.Round(14 * S), h / 2, COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local c = CountTickets()
        if c.open > 0 then
            local badge = tostring(c.open)
            surface.SetFont("ARK_Ticket_Badge")
            local tw = surface.GetTextSize(badge)
            local bw = math.max(tw + math.Round(12 * S), math.Round(22 * S))
            local bx = math.Round(130 * S)
            local by = h / 2 - math.Round(10 * S)
            RNDX_Draw(10, bx, by, bw, math.Round(20 * S), COL_ORANGE)
            draw.SimpleText(badge, "ARK_Ticket_Badge", bx + bw / 2, h / 2, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        surface.SetDrawColor(COL_BORDER)
        surface.DrawLine(0, h - 1, w, h - 1)
    end

    local filterBar = vgui.Create("EditablePanel", listPanel)
    filterBar:Dock(TOP)
    filterBar:SetTall(math.Round(36 * S))
    filterBar:DockMargin(math.Round(8 * S), math.Round(6 * S), math.Round(8 * S), math.Round(4 * S))

    local selectedFilter = "Ouverts"
    local filters = {
        { name = "Tous",     key = "all" },
        { name = "Ouverts",  key = "open" },
        { name = "En cours", key = "progress" },
        { name = "Fermes",   key = "closed" },
    }

    for _, f in ipairs(filters) do
        local btn = vgui.Create("DButton", filterBar)
        btn:SetText("")
        btn:Dock(LEFT)
        btn:SetWide(math.Round(85 * S))
        btn:DockMargin(0, 0, math.Round(4 * S), 0)

        btn.Paint = function(self, w, h)
            local sel = (selectedFilter == f.name)
            local bg = sel and COL_ACCENT or COL_CARD
            if self:IsHovered() and not sel then bg = COL_CARD_HVR end
            RNDX_Draw(6, 0, 0, w, h, bg)

            local c = CountTickets()
            local count = c[f.key] or 0
            local label = f.name
            if count > 0 and not sel then label = f.name .. " " .. count end
            draw.SimpleText(label, "ARK_Ticket_Small", w / 2, h / 2, sel and COL_TEXT or COL_SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        btn.DoClick = function()
            selectedFilter = f.name
            listPanel:RefreshTickets()
        end
    end

    local scroll = vgui.Create("DScrollPanel", listPanel)
    scroll:Dock(FILL)
    scroll:DockMargin(math.Round(8 * S), math.Round(4 * S), math.Round(8 * S), math.Round(8 * S))
    StyleScrollbar(scroll)

    function listPanel:RefreshTickets()
        scroll:Clear()

        local tickets = {}
        for _, t in pairs(ARK_TICKET.CurrentTickets) do table.insert(tickets, t) end

        if selectedFilter == "Ouverts" then
            local filtered = {}
            for _, t in ipairs(tickets) do
                if t.status == ARK_TICKET.STATUS.OPEN then table.insert(filtered, t) end
            end
            tickets = filtered
        elseif selectedFilter == "En cours" then
            local filtered = {}
            for _, t in ipairs(tickets) do
                if t.status == ARK_TICKET.STATUS.CLAIMED or t.status == ARK_TICKET.STATUS.IN_PROGRESS then table.insert(filtered, t) end
            end
            tickets = filtered
        elseif selectedFilter == "Fermes" then
            local filtered = {}
            for _, t in ipairs(tickets) do
                if t.status == ARK_TICKET.STATUS.CLOSED then table.insert(filtered, t) end
            end
            tickets = filtered
        end

        table.sort(tickets, function(a, b)
            if (a.priority or 0) == (b.priority or 0) then
                return (a.created_at or 0) > (b.created_at or 0)
            end
            return (a.priority or 0) > (b.priority or 0)
        end)

        for _, ticket in ipairs(tickets) do
            local card = ARK_TICKET.UI.CreateTicketCard(scroll, ticket, listPanel)
            scroll:AddItem(card)
        end

        if #tickets == 0 then
            local empty = vgui.Create("EditablePanel", scroll)
            empty:Dock(TOP)
            empty:SetTall(math.Round(120 * S))
            empty.Paint = function(self, w, h)
                draw.SimpleText("Aucun ticket", "ARK_Ticket_Subtitle", w / 2, h / 2 - math.Round(10 * S), COL_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("dans cette categorie", "ARK_Ticket_Small", w / 2, h / 2 + math.Round(14 * S), COL_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end

    listPanel:RefreshTickets()

    ARK_TICKET.UI.RefreshCurrentList = function()
        if IsValid(listPanel) then listPanel:RefreshTickets() end
    end

    return listPanel
end

function ARK_TICKET.UI.CreateTicketCard(parent, ticket, listPanel)
    local S = ScrH() / 1080
    local card = vgui.Create("DButton")
    card:SetText("")
    card:SetTall(math.Round(104 * S))
    card:Dock(TOP)
    card:DockMargin(0, 0, 0, math.Round(4 * S))

    local _, priorityCol = GetPriorityLabel(ticket.priority)
    local statusLabel, statusCol = GetStatusLabel(ticket.status)

    card.Paint = function(self, w, h)
        local isSelected = ARK_TICKET.UI.SelectedTicketID == ticket.id
        local bg = isSelected and COL_CARD_SEL or (self:IsHovered() and COL_CARD_HVR or COL_CARD)
        RNDX_Draw(6, 0, 0, w, h, bg)

        RNDX_Draw(6, 0, 0, math.Round(4 * S), h, priorityCol, RNDX_NO_TR + RNDX_NO_BR)

        if isSelected then
            RNDX_Draw(6, 0, 0, w, h, Color(COL_ACCENT.r, COL_ACCENT.g, COL_ACCENT.b, 12))
            surface.SetDrawColor(ColorAlpha(COL_ACCENT, 60))
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end

        local px = math.Round(14 * S)

        draw.SimpleText("#" .. ticket.id, "ARK_Ticket_CardID", px, math.Round(10 * S), COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local timeAgo = ARK_TICKET.FormatTimeAgo(ticket.created_at)
        draw.SimpleText(timeAgo, "ARK_Ticket_Small", w - math.Round(10 * S), math.Round(12 * S), COL_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

        local rp = string.Trim(ticket.player_rp_name or "")
        if rp == "" then rp = "—" end
        draw.SimpleText("Pseudo RP : " .. rp, "ARK_Ticket_Text", px, math.Round(30 * S), COL_SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Steam : " .. (ticket.player_name or "Inconnu"), "ARK_Ticket_Text", px, math.Round(48 * S), COL_SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local msg = ticket.message or ""
        local maxLen = math.floor(w / (7 * S))
        local preview = string.sub(msg, 1, maxLen)
        if #msg > maxLen then preview = preview .. "..." end
        draw.SimpleText(preview, "ARK_Ticket_Small", px, math.Round(66 * S), COL_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local bottomY = h - math.Round(14 * S)
        if ticket.assigned_staff_name then
            draw.SimpleText(ticket.assigned_staff_name, "ARK_Ticket_Small", px, bottomY, COL_GREEN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        surface.SetFont("ARK_Ticket_Badge")
        local tw = surface.GetTextSize(statusLabel)
        local bw = tw + math.Round(14 * S)
        local bh = math.Round(18 * S)
        local bx = w - bw - math.Round(8 * S)
        local by = bottomY - bh / 2
        RNDX_Draw(4, bx, by, bw, bh, ColorAlpha(statusCol, 40))
        draw.SimpleText(statusLabel, "ARK_Ticket_Badge", bx + bw / 2, by + bh / 2, statusCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    card.OnCursorEntered = function() surface.PlaySound("ui/buttonrollover.wav") end
    card.DoClick = function()
        surface.PlaySound("ui/buttonclick.wav")
        ARK_TICKET.UI.SelectedTicketID = ticket.id
        ARK_TICKET.UI.ShowTicketDetails(ticket, listPanel)
    end

    return card
end

function ARK_TICKET.UI.CreateTicketDetails(parent)
    local detailsPanel = vgui.Create("EditablePanel", parent)
    detailsPanel.Paint = function(self, w, h)
        RNDX_Draw(8, 0, 0, w, h, COL_SURFACE)
        if #self:GetChildren() == 0 then
            draw.SimpleText("Selectionnez un ticket", "ARK_Ticket_Subtitle", w / 2, h / 2 - 10, COL_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("dans la liste a gauche", "ARK_Ticket_Small", w / 2, h / 2 + 14, COL_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    return detailsPanel
end

function ARK_TICKET.UI.ShowTicketDetails(ticket, listPanel)
    local detailsPanel = listPanel:GetParent():GetRight()
    detailsPanel:Clear()

    local S = ScrH() / 1080
    local pad = math.Round(12 * S)

    local scroll = vgui.Create("DScrollPanel", detailsPanel)
    scroll:Dock(FILL)
    scroll:DockMargin(pad, pad, pad, pad)
    StyleScrollbar(scroll)

    local statusLabel, statusCol = GetStatusLabel(ticket.status)
    local priorityLabel, priorityCol = GetPriorityLabel(ticket.priority)

    local header = vgui.Create("EditablePanel", scroll)
    header:Dock(TOP)
    header:SetTall(math.Round(100 * S))
    header:DockMargin(0, 0, 0, math.Round(8 * S))
    header.Paint = function(self, w, h)
        RNDX_Draw(8, 0, 0, w, h, COL_CARD)
        RNDX_Draw(8, 0, 0, math.Round(5 * S), h, priorityCol, RNDX_NO_TR + RNDX_NO_BR)

        local px = math.Round(18 * S)

        draw.SimpleText("Ticket #" .. ticket.id, "ARK_Ticket_DetailTitle", px, math.Round(12 * S), COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        surface.SetFont("ARK_Ticket_DetailTitle")
        local idW = surface.GetTextSize("Ticket #" .. ticket.id)
        surface.SetFont("ARK_Ticket_Badge")
        local ptw = surface.GetTextSize(priorityLabel)
        local pbw = ptw + math.Round(12 * S)
        local pbh = math.Round(18 * S)
        local pbx = px + idW + math.Round(12 * S)
        local pby = math.Round(15 * S)
        RNDX_Draw(4, pbx, pby, pbw, pbh, ColorAlpha(priorityCol, 40))
        draw.SimpleText(priorityLabel, "ARK_Ticket_Badge", pbx + pbw / 2, pby + pbh / 2, priorityCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local rp = string.Trim(ticket.player_rp_name or "")
        if rp == "" then rp = "—" end
        draw.SimpleText("Pseudo RP : " .. rp, "ARK_Ticket_Text", px, math.Round(38 * S), COL_SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Steam : " .. (ticket.player_name or "Inconnu"), "ARK_Ticket_Text", px, math.Round(56 * S), COL_SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local timeAgo = ARK_TICKET.FormatTimeAgo(ticket.created_at)
        draw.SimpleText("Cree " .. timeAgo, "ARK_Ticket_Small", px, math.Round(76 * S), COL_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        surface.SetFont("ARK_Ticket_Badge")
        local stw = surface.GetTextSize(statusLabel)
        local sbw = stw + math.Round(14 * S)
        local sbh = math.Round(20 * S)
        local sbx = w - sbw - math.Round(12 * S)
        local sby = math.Round(14 * S)
        RNDX_Draw(4, sbx, sby, sbw, sbh, ColorAlpha(statusCol, 40))
        draw.SimpleText(statusLabel, "ARK_Ticket_Badge", sbx + sbw / 2, sby + sbh / 2, statusCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local msgCard = vgui.Create("EditablePanel", scroll)
    msgCard:Dock(TOP)
    msgCard:DockMargin(0, 0, 0, math.Round(8 * S))
    msgCard.Paint = function(self, w, h)
        RNDX_Draw(8, 0, 0, w, h, COL_CARD)
        draw.SimpleText("Message", "ARK_Ticket_Text", math.Round(14 * S), math.Round(10 * S), COL_SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(COL_BORDER)
        surface.DrawLine(math.Round(14 * S), math.Round(30 * S), w - math.Round(14 * S), math.Round(30 * S))
    end

    local msgLabel = vgui.Create("DLabel", msgCard)
    msgLabel:SetText(ticket.message or "")
    msgLabel:SetFont("ARK_Ticket_Message")
    msgLabel:SetTextColor(COL_TEXT)
    msgLabel:SetWrap(true)
    msgLabel:SetAutoStretchVertical(true)
    msgLabel:Dock(TOP)
    msgLabel:DockMargin(math.Round(14 * S), math.Round(36 * S), math.Round(14 * S), math.Round(12 * S))

    timer.Simple(0, function()
        if IsValid(msgCard) and IsValid(msgLabel) then
            msgCard:SetTall(msgLabel:GetTall() + math.Round(50 * S))
        end
    end)

    local infoLines = {}
    table.insert(infoLines, { label = "Statut", value = statusLabel, color = statusCol })
    table.insert(infoLines, { label = "Categorie", value = ticket.category or "N/A", color = COL_SUB })
    table.insert(infoLines, { label = "Cree le", value = os.date("%d/%m/%Y %H:%M", ticket.created_at or 0), color = COL_SUB })

    if ticket.assigned_staff_name then
        table.insert(infoLines, { label = "Staff", value = ticket.assigned_staff_name, color = COL_GREEN })
    end

    if ticket.claimed_at and tonumber(ticket.claimed_at) > 0 then
        local elapsed = math.max(0, os.time() - tonumber(ticket.claimed_at))
        local timeStr = ARK_TICKET.FormatDuration(elapsed)
        local timeColor = elapsed > 600 and COL_RED or COL_BLUE
        table.insert(infoLines, { label = "Temps ecoule", value = timeStr, color = timeColor })
    end

    local lineH = math.Round(28 * S)
    local infoCard = vgui.Create("EditablePanel", scroll)
    infoCard:Dock(TOP)
    infoCard:SetTall(#infoLines * lineH + math.Round(12 * S))
    infoCard:DockMargin(0, 0, 0, math.Round(8 * S))
    infoCard.Paint = function(self, w, h)
        RNDX_Draw(8, 0, 0, w, h, COL_CARD)
        for i, info in ipairs(infoLines) do
            local y = math.Round(6 * S) + (i - 1) * lineH
            draw.SimpleText(info.label, "ARK_Ticket_Small", math.Round(14 * S), y + lineH / 2, COL_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(info.value, "ARK_Ticket_Text", math.Round(140 * S), y + lineH / 2, info.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if i < #infoLines then
                surface.SetDrawColor(COL_BORDER)
                surface.DrawLine(math.Round(14 * S), y + lineH, w - math.Round(14 * S), y + lineH)
            end
        end
    end

    if ARK_TICKET.IsStaff(LocalPlayer()) then
        local actionsHeader = vgui.Create("EditablePanel", scroll)
        actionsHeader:Dock(TOP)
        actionsHeader:SetTall(math.Round(24 * S))
        actionsHeader:DockMargin(0, math.Round(4 * S), 0, math.Round(4 * S))
        actionsHeader.Paint = function(self, w, h)
            draw.SimpleText("Actions", "ARK_Ticket_Text", 0, h / 2, COL_SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        ARK_TICKET.UI.CreateActionButtons(scroll, ticket, listPanel)
    end
end

function ARK_TICKET.UI.CreateActionButtons(parent, ticket, listPanel)
    local S = ScrH() / 1080
    local btnH = math.Round(38 * S)

    if ticket.status == ARK_TICKET.STATUS.OPEN then
        local claimBtn = CreateStyledButton(parent, "Prendre en charge", COL_GREEN, function()
            net.Start("ARK_Ticket_Claim")
                net.WriteUInt(ticket.id, 32)
            net.SendToServer()
        end)
        claimBtn:Dock(TOP)
        claimBtn:SetTall(btnH)
        claimBtn:DockMargin(0, 0, 0, math.Round(4 * S))
    end

    local row1left = CreateStyledButton(nil, "Aller au joueur", COL_BLUE, function()
        net.Start("ARK_Ticket_GoTo")
            net.WriteUInt(ticket.id, 32)
        net.SendToServer()
    end)
    local row1right = CreateStyledButton(nil, "Teleporter ici", COL_ORANGE, function()
        net.Start("ARK_Ticket_Bring")
            net.WriteUInt(ticket.id, 32)
        net.SendToServer()
    end)
    CreateButtonRow(parent, row1left, row1right, btnH)

    local row2left = CreateStyledButton(nil, "Zone Staff", COL_TEAL, function()
        net.Start("ARK_Ticket_BringToZone")
            net.WriteUInt(ticket.id, 32)
        net.SendToServer()
    end)
    local row2right = CreateStyledButton(nil, "Retourner joueur", COL_PURPLE, function()
        net.Start("ARK_Ticket_ReturnPlayer")
            net.WriteUInt(ticket.id, 32)
        net.SendToServer()
    end)
    CreateButtonRow(parent, row2left, row2right, btnH)

    if ticket.assigned_staff_steamid == LocalPlayer():SteamID() then
        local transferBtn = CreateStyledButton(parent, "Transferer le ticket", COL_ACCENT, function()
            local menu = DermaMenu()
            local hasStaff = false
            for _, ply in ipairs(player.GetAll()) do
                if ARK_TICKET.IsStaff(ply) and ply ~= LocalPlayer() then
                    hasStaff = true
                    menu:AddOption(ply:Nick(), function()
                        net.Start("ARK_Ticket_Transfer")
                            net.WriteUInt(ticket.id, 32)
                            net.WriteEntity(ply)
                        net.SendToServer()
                    end)
                end
            end
            if not hasStaff then
                menu:AddOption("Aucun autre staff en ligne"):SetDisabled(true)
            end
            menu:Open()
        end)
        transferBtn:Dock(TOP)
        transferBtn:SetTall(btnH)
        transferBtn:DockMargin(0, 0, 0, math.Round(4 * S))
    end

    if ticket.status ~= ARK_TICKET.STATUS.CLOSED then
        local closeTicketBtn = CreateStyledButton(parent, "Fermer le ticket", COL_RED, function()
            Derma_Query(
                "Fermer ce ticket et envoyer l'enquete de satisfaction au joueur ?",
                "Confirmation",
                "Oui", function()
                    net.Start("ARK_Ticket_Close")
                        net.WriteUInt(ticket.id, 32)
                    net.SendToServer()
                end,
                "Non"
            )
        end)
        closeTicketBtn:Dock(TOP)
        closeTicketBtn:SetTall(btnH)
        closeTicketBtn:DockMargin(0, math.Round(4 * S), 0, 0)
    end
end

function ARK_TICKET.UI.UpdateTicket(ticketID)
    if ARK_TICKET.UI.RefreshCurrentList then
        ARK_TICKET.UI.RefreshCurrentList()
    end

    if ARK_TICKET.UI.SelectedTicketID == ticketID or not ticketID then
        local selectedID = ARK_TICKET.UI.SelectedTicketID
        if not selectedID then return end

        local selectedTicket = ARK_TICKET.CurrentTickets[selectedID]
        if selectedTicket and ARK_TICKET.UI.ShowTicketDetails then
            if IsValid(staffMenuFrame) then
                local function FindListPanel(parent)
                    if parent.TicketList then return parent.TicketList end
                    for _, child in ipairs(parent:GetChildren()) do
                        local found = FindListPanel(child)
                        if found then return found end
                    end
                end
                local lp = FindListPanel(staffMenuFrame)
                if lp then ARK_TICKET.UI.ShowTicketDetails(selectedTicket, lp) end
            end
        end
    end
end

net.Receive("ARK_Ticket_List", function()

    local tickets = {}
    local count = net.ReadUInt(16)
    for i = 1, count do
        local id = net.ReadUInt(32)
        tickets[id] = {
            id = id,
            player_steamid = net.ReadString(),
            player_name = net.ReadString(),
            player_rp_name = net.ReadString(),
            message = net.ReadString(),
            category = net.ReadString(),
            priority = net.ReadUInt(3),
            status = net.ReadString(),
            assigned_staff_steamid = net.ReadString(),
            assigned_staff_name = net.ReadString(),
            created_at = net.ReadUInt(32),
            claimed_at = net.ReadUInt(32),
            closed_at = net.ReadUInt(32),
            player_pos = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat()),
            player_map = net.ReadString(),
            transferred_from = net.ReadString(),
            transferred_at = net.ReadUInt(32),
            reopened = net.ReadBool(),
            reopen_reason = net.ReadString()
        }

        local t = tickets[id]
        if t.assigned_staff_steamid == "" then t.assigned_staff_steamid = nil end
        if t.assigned_staff_name == "" then t.assigned_staff_name = nil end
        if t.claimed_at == 0 then t.claimed_at = nil end
        if t.closed_at == 0 then t.closed_at = nil end
        if t.transferred_from == "" then t.transferred_from = nil end
        if t.transferred_at == 0 then t.transferred_at = nil end
        if t.reopen_reason == "" then t.reopen_reason = nil end
    end
    ARK_TICKET.CurrentTickets = tickets
    ARK_TICKET._lastListUpdate = SysTime()
    ARK_TICKET.UI.UpdateTicket()
end)

function ARK_TICKET.IsStaff(ply)
    if not IsValid(ply) then return false end
    local group = string.lower(ply:GetUserGroup() or "user")

    if ARK_STAFF and ARK_STAFF.Ranks then
        return ARK_STAFF.Ranks[group] ~= nil
    end

    local staffGroups = {
        ["superadmin"] = true, ["admin"] = true, ["moderateur"] = true,
        ["fondateur"] = true, ["helpeur"] = true, ["responsable"] = true,
        ["administrateur"] = true, ["moderator"] = true, ["helper"] = true,
        ["gerant_serveur"] = true
    }
    return staffGroups[group] or false
end

print("[ARK TICKET] Client UI loaded")


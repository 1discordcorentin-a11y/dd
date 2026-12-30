-- oink.industries
-- lua source: addons/ark_staff/lua/ark_tickets/cl_ticket_a_leaderboard.lua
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

if SERVER then return end

ARK_TICKET.Leaderboard = ARK_TICKET.Leaderboard or {}
ARK_TICKET.Leaderboard.Data = {}
ARK_TICKET.Leaderboard.WeekStart = 0
ARK_TICKET.Leaderboard.WeekEnd = 0

function ARK_TICKET.UI.CreateLeaderboardPanel(parent)
    local panel = vgui.Create("EditablePanel", parent)
    panel:Dock(FILL)

    local header = vgui.Create("EditablePanel", panel)
    header:Dock(TOP)
    header:SetTall(80)
    header:DockMargin(15, 15, 15, 10)
    header.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, ARK_TICKET.Colors.DarkLight)

        draw.SimpleText("Leaderboard Hebdomadaire", "ARK_Ticket_Title", 15, 20, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        if ARK_TICKET.Leaderboard.WeekStart > 0 then
            local weekStr = string.format("Semaine du %s au %s",
                os.date("%d/%m/%Y", ARK_TICKET.Leaderboard.WeekStart),
                os.date("%d/%m/%Y", ARK_TICKET.Leaderboard.WeekEnd)
            )
            draw.SimpleText(weekStr, "ARK_Ticket_Text", 15, 50, ARK_TICKET.Colors.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    local content = vgui.Create("DHorizontalDivider", panel)
    content:Dock(FILL)
    content:SetDividerWidth(8)
    content:SetLeftMin(400)
    content:SetRightMin(300)
    content:SetLeftWidth(500)

    local leaderboardList = ARK_TICKET.UI.CreateLeaderboardList(content)
    content:SetLeft(leaderboardList)

    local staffDetails = ARK_TICKET.UI.CreateStaffDetails(content)
    content:SetRight(staffDetails)

    panel.LeaderboardList = leaderboardList
    panel.StaffDetails = staffDetails

    timer.Simple(0.1, function()
        if IsValid(panel) then
            net.Start("ARK_Ticket_RequestLeaderboard")
            net.SendToServer()
        end
    end)

    ARK_TICKET.UI.LeaderboardPanel = panel
    ARK_TICKET.UI.RefreshLeaderboard = function()
        if IsValid(panel) and IsValid(panel.LeaderboardList) then
            panel.LeaderboardList:RefreshLeaderboard()
        end
    end

    return panel
end

function ARK_TICKET.UI.CreateLeaderboardList(parent)
    local listPanel = vgui.Create("EditablePanel", parent)
    listPanel.Paint = function(self, w, h)
        draw.RoundedBox(12, 0, 0, w, h, ARK_TICKET.Colors.Dark)
    end

    local scroll = vgui.Create("DScrollPanel", listPanel)
    scroll:Dock(FILL)
    scroll:DockMargin(10, 10, 10, 60)

    if LocalPlayer():IsSuperAdmin() then
        local payBtn = vgui.Create("DButton", listPanel)
        payBtn:SetText("")
        payBtn:Dock(BOTTOM)
        payBtn:SetTall(45)
        payBtn:DockMargin(10, 0, 10, 10)
        payBtn.Paint = function(self, w, h)
            local bgColor = self:IsHovered() and ARK_TICKET.Colors.Success or ColorAlpha(ARK_TICKET.Colors.Success, 200)
            draw.RoundedBox(8, 0, 0, w, h, bgColor)
            draw.SimpleText("Payer les staffs", "ARK_Ticket_Button", w/2, h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        payBtn.DoClick = function()
            Derma_Query(
                "Payer tous les staffs et réinitialiser le leaderboard ?\\nCette action est irréversible !",
                "Confirmation de paie",
                "Oui, payer", function()
                    net.Start("ARK_Ticket_PayStaff")
                    net.SendToServer()
                end,
                "Annuler"
            )
        end
    end

    listPanel.RefreshLeaderboard = function()
        scroll:Clear()

        if not ARK_TICKET.Leaderboard.Data or table.Count(ARK_TICKET.Leaderboard.Data) == 0 then
            local empty = vgui.Create("DLabel", scroll)
            empty:SetText("Aucune donnée")
            empty:SetFont("ARK_Ticket_Text")
            empty:SetTextColor(ARK_TICKET.Colors.TextMuted)
            empty:SetContentAlignment(5)
            empty:SetTall(100)
            empty:Dock(TOP)
            return
        end

        local sorted = {}
        for steamid, data in pairs(ARK_TICKET.Leaderboard.Data) do
            table.insert(sorted, data)
        end
        table.sort(sorted, function(a, b)
            return a.total_tickets > b.total_tickets
        end)

        for rank, data in ipairs(sorted) do
            local card = ARK_TICKET.UI.CreateLeaderboardCard(scroll, data, rank, listPanel)
            scroll:AddItem(card)
        end
    end

    listPanel:RefreshLeaderboard()

    return listPanel
end

function ARK_TICKET.UI.CreateLeaderboardCard(parent, data, rank, listPanel)
    local card = vgui.Create("DButton")
    card:SetText("")
    card:SetTall(70)
    card:Dock(TOP)
    card:DockMargin(0, 0, 0, 8)

    card.Paint = function(self, w, h)
        local bgColor = self:IsHovered() and ARK_TICKET.Colors.DarkHover or ARK_TICKET.Colors.DarkLight
        draw.RoundedBox(8, 0, 0, w, h, bgColor)

        local rankColor = ARK_TICKET.Colors.TextMuted
        if rank == 1 then rankColor = Color(255, 215, 0)
        elseif rank == 2 then rankColor = Color(192, 192, 192)
        elseif rank == 3 then rankColor = Color(205, 127, 50) end

        draw.SimpleText("#" .. rank, "ARK_Ticket_Subtitle", 20, h/2, rankColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        draw.SimpleText(data.staff_name, "ARK_Ticket_Text", 60, 20, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local statsText = string.format("%d tickets  |  Note: %.1f/5  |  %d %s",
            data.total_tickets,
            data.average_rating or 0,
            data.total_rewards or 0,
            ARK_TICKET.Config.Rewards.Currency or "gems"
        )
        draw.SimpleText(statsText, "ARK_Ticket_Small", 60, 45, ARK_TICKET.Colors.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    card.DoClick = function()
        ARK_TICKET.UI.ShowStaffDetails(data, listPanel)
    end

    return card
end

function ARK_TICKET.UI.CreateStaffDetails(parent)
    local detailsPanel = vgui.Create("EditablePanel", parent)
    detailsPanel.Paint = function(self, w, h)
        draw.RoundedBox(12, 0, 0, w, h, ARK_TICKET.Colors.Dark)
    end

    local emptyLabel = vgui.Create("DLabel", detailsPanel)
    emptyLabel:SetText("Sélectionnez un staff")
    emptyLabel:SetFont("ARK_Ticket_Subtitle")
    emptyLabel:SetTextColor(ARK_TICKET.Colors.TextMuted)
    emptyLabel:Dock(FILL)
    emptyLabel:SetContentAlignment(5)

    detailsPanel.EmptyLabel = emptyLabel

    return detailsPanel
end

function ARK_TICKET.UI.ShowStaffDetails(staffData, listPanel)
    local detailsPanel = listPanel:GetParent():GetRight()
    detailsPanel:Clear()

    local header = vgui.Create("EditablePanel", detailsPanel)
    header:Dock(TOP)
    header:SetTall(100)
    header:DockMargin(15, 15, 15, 10)
    header.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, ARK_TICKET.Colors.DarkLight)

        draw.SimpleText("Détails - " .. staffData.staff_name, "ARK_Ticket_Subtitle", 15, 15, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local y = 45
        draw.SimpleText("Tickets résolus: " .. staffData.total_tickets, "ARK_Ticket_Small", 15, y, ARK_TICKET.Colors.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + 18
        draw.SimpleText(string.format("Note moyenne: %.1f/5", staffData.average_rating or 0), "ARK_Ticket_Small", 15, y, ARK_TICKET.Colors.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + 18
        draw.SimpleText("Récompense totale: " .. (staffData.total_rewards or 0) .. " " .. (ARK_TICKET.Config.Rewards.Currency or "gems"), "ARK_Ticket_Small", 15, y, ARK_TICKET.Colors.Success, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    net.Start("ARK_Ticket_RequestStaffDetails")
        net.WriteString(staffData.staff_steamid)
    net.SendToServer()
end

net.Receive("ARK_Ticket_SendLeaderboard", function()
    ARK_TICKET.Leaderboard.Data = net.ReadTable()
    ARK_TICKET.Leaderboard.WeekStart = net.ReadUInt(32)
    ARK_TICKET.Leaderboard.WeekEnd = net.ReadUInt(32)

    if ARK_TICKET.UI and ARK_TICKET.UI.RefreshLeaderboard then
        ARK_TICKET.UI.RefreshLeaderboard()
    end
end)

net.Receive("ARK_Ticket_SendStaffDetails", function()
    local tickets = net.ReadTable()

    ARK_TICKET.Leaderboard.CurrentStaffTickets = tickets
end)

print("[ARK TICKET] Leaderboard UI loaded")


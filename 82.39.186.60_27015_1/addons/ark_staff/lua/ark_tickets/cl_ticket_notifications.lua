-- oink.industries
-- lua source: addons/ark_staff/lua/ark_tickets/cl_ticket_notifications.lua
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

local RNDX     = include("rndx.lua")
local RNDX_Draw = RNDX.Draw
local RNDX_NO_TL = RNDX.NO_TL
local RNDX_NO_TR = RNDX.NO_TR
local RNDX_NO_BL = RNDX.NO_BL
local RNDX_NO_BR = RNDX.NO_BR

ARK_TICKET = ARK_TICKET or {}
ARK_TICKET.Notifications     = ARK_TICKET.Notifications     or {}
ARK_TICKET.ActiveNotifications = ARK_TICKET.ActiveNotifications or {}

local C_BG       = Color(13,  15,  21,  252) 
local C_SHADOW   = Color(0,   0,   0,   65)  
local C_TITLE    = Color(228, 233, 244)        
local C_BODY     = Color(118, 126, 148)     
local C_DIM      = Color(64,  70,  88)        
local C_BTN      = Color(50,  80,  155)      
local C_BTN_TXT  = Color(210, 220, 242)       

local function CreateNotifFonts()
    surface.CreateFont("ARK_Notif_Title", {
        font = "Poppins SemiBold", size = 15, weight = 650, antialias = true
    })
    surface.CreateFont("ARK_Notif_Body", {
        font = "Poppins", size = 13, weight = 400, antialias = true
    })
    surface.CreateFont("ARK_Notif_Dim", {
        font = "Poppins", size = 12, weight = 400, antialias = true
    })
    surface.CreateFont("ARK_Notif_Btn", {
        font = "Poppins SemiBold", size = 12, weight = 600, antialias = true
    })
end
CreateNotifFonts()
hook.Add("OnScreenSizeChanged", "ARK_NotifFonts_Refresh", CreateNotifFonts)

local notifQueue   = {}
local currentNotif = nil
local notifStart   = 0

function ARK_TICKET.ShowNotification(title, message, _, color, duration)
    table.insert(notifQueue, {
        title    = title    or "Notification",
        message  = message  or "",
        color    = color    or ARK_TICKET.Colors.Info,
        duration = duration or 5,
    })
    surface.PlaySound(ARK_TICKET.Sounds.NewTicket)
end

hook.Add("HUDPaint", "ARK_TICKET_DrawNotifications", function()
    if not currentNotif and #notifQueue > 0 then
        currentNotif = table.remove(notifQueue, 1)
        notifStart   = CurTime()
    end
    if not currentNotif then return end

    local elapsed  = CurTime() - notifStart
    local duration = currentNotif.duration
    if elapsed > duration then currentNotif = nil; return end

    local progress = elapsed / duration

    local slide = 1
    if elapsed < 0.25 then
        slide = math.ease.InOutQuad(elapsed / 0.25)
    elseif progress > 0.80 then
        slide = math.ease.InOutQuad(1 - ((progress - 0.80) / 0.20))
    end

    local W, H   = 348, 66
    local X      = ScrW() - W - 18
    local Y      = 18 + (1 - slide) * -(H + 22)
    local accent = currentNotif.color

    RNDX_Draw(12, X + 2, Y + 5, W, H, C_SHADOW)
    RNDX_Draw(12, X, Y, W, H, C_BG)
    RNDX_Draw(12, X, Y, 3, H, ColorAlpha(accent, 210), RNDX_NO_TR + RNDX_NO_BR)

    local cx = X + 18 

    draw.SimpleText(
        currentNotif.title,
        "ARK_Notif_Title",
        cx, Y + 14,
        C_TITLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
    )
    draw.SimpleText(
        currentNotif.message,
        "ARK_Notif_Body",
        cx, Y + 34,
        C_BODY, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
    )

    local bX, bY, bW = X + 3, Y + H - 2, W - 3
    RNDX_Draw(2, bX, bY, bW, 2, ColorAlpha(accent, 22))
    RNDX_Draw(2, bX, bY, bW * (1 - progress), 2, ColorAlpha(accent, 110))
end)

local function ReadOneBinary()
    local t = {}
    t.id                     = net.ReadUInt(32)
    t.player_steamid         = net.ReadString()
    t.player_name            = net.ReadString()
    t.player_rp_name         = net.ReadString()
    t.message                = net.ReadString()
    t.category               = net.ReadString()
    t.priority               = net.ReadUInt(3)
    t.status                 = net.ReadString()
    t.assigned_staff_steamid = net.ReadString()
    t.assigned_staff_name    = net.ReadString()
    t.created_at             = net.ReadUInt(32)
    t.claimed_at             = net.ReadUInt(32)
    t.closed_at              = net.ReadUInt(32)
    t.player_pos             = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat())
    t.player_map             = net.ReadString()
    t.transferred_from       = net.ReadString()
    t.transferred_at         = net.ReadUInt(32)
    t.reopened               = net.ReadBool()
    t.reopen_reason          = net.ReadString()
    return t
end

net.Receive("ARK_Ticket_Notify", function()
    local ticket = ReadOneBinary()
    if ARK_TICKET.CurrentTickets then ARK_TICKET.CurrentTickets[ticket.id] = ticket end
    if ARK_TICKET.UI and ARK_TICKET.UI.UpdateTicket then ARK_TICKET.UI.UpdateTicket(ticket.id) end

    if ARK_TICKET.IsStaff(LocalPlayer()) and not ARK_TICKET.IsMuted() then
        ARK_TICKET.ShowHUDNotification(ticket)
    end

    local msg = ticket.player_name .. " : " .. string.sub(ticket.message, 1, 46)
    if #ticket.message > 46 then msg = msg .. "…" end
    ARK_TICKET.ShowNotification(
        "Ticket #" .. ticket.id .. "  —  Nouveau",
        msg, nil, ARK_TICKET.Colors.Warning, 7
    )
    ARK_TICKET.ActiveNotifications[ticket.id] = ticket
end)

net.Receive("ARK_Ticket_Update", function()
    local ticket = ReadOneBinary()
    if ARK_TICKET.CurrentTickets then ARK_TICKET.CurrentTickets[ticket.id] = ticket end
    if ARK_TICKET.ActiveNotifications[ticket.id] then ARK_TICKET.ActiveNotifications[ticket.id] = ticket end
    if ARK_TICKET.UI and ARK_TICKET.UI.UpdateTicket then ARK_TICKET.UI.UpdateTicket(ticket.id) end

    if ticket.status == ARK_TICKET.STATUS.CLAIMED or ticket.status == ARK_TICKET.STATUS.IN_PROGRESS then
        ARK_TICKET.ShowNotification(
            "Ticket #" .. ticket.id .. " pris en charge",
            "Par " .. (ticket.assigned_staff_name or "Staff"),
            nil, ARK_TICKET.Colors.Info, 3
        )
    elseif ticket.status == ARK_TICKET.STATUS.CLOSED then
        ARK_TICKET.ShowNotification(
            "Ticket #" .. ticket.id .. " fermé",
            "Par " .. (ticket.assigned_staff_name or "Staff"),
            nil, ARK_TICKET.Colors.Success, 3
        )
    end
end)

net.Receive("ARK_Ticket_Created", function()
    local ticketID = net.ReadUInt(32)
    ARK_TICKET.ShowNotification(
        "Ticket #" .. ticketID .. " créé",
        "Un membre du staff va vous répondre.",
        nil, ARK_TICKET.Colors.Success, 5
    )
end)

net.Receive("ARK_Ticket_Error", function()
    ARK_TICKET.ShowNotification(
        "Erreur ticket",
        net.ReadString(),
        nil, ARK_TICKET.Colors.Danger, 5
    )
end)

net.Receive("ARK_Ticket_PlaySound", function()
    surface.PlaySound(net.ReadString())
end)

net.Receive("ARK_Ticket_RewardNotify", function()
    local ticketID = net.ReadUInt(32)
    local rating   = net.ReadUInt(8)
    local reward   = net.ReadUInt(32)
    ARK_TICKET.ShowNotification(
        "Récompense — Ticket #" .. ticketID,
        string.rep("★", rating) .. "  +" .. reward .. " " .. ARK_TICKET.Config.Rewards.Currency,
        nil, ARK_TICKET.Colors.Success, 6
    )
    surface.PlaySound(ARK_TICKET.Sounds.Reward)
end)


ARK_TICKET.HUDNotifications = ARK_TICKET.HUDNotifications or {}

function ARK_TICKET.ShowHUDNotification(ticket)
    if not ARK_TICKET.IsStaff(LocalPlayer()) then return end
    table.insert(ARK_TICKET.HUDNotifications, {
        ticket = ticket,
        time   = CurTime(),
        slide  = 0,
    })
end

hook.Add("HUDPaint", "ARK_TICKET_DrawHUDNotifications", function()
    -- 18/12 : liste vide (presque toujours, et toujours chez un joueur) = rien a dessiner ni a retirer.
    if #ARK_TICKET.HUDNotifications == 0 then return end
    if not ARK_TICKET.IsStaff(LocalPlayer()) then return end

    local W, H   = 270, 90
    local GAP    = 8
    local startY = 96
    local ft     = FrameTime()

    local toRemove = {}
    for i = 1, #ARK_TICKET.HUDNotifications do
        local notif   = ARK_TICKET.HUDNotifications[i]
        local elapsed = CurTime() - notif.time

        local target = elapsed < 30 and 1 or 0
        notif.slide  = Lerp(ft * 9, notif.slide, target)

        if target == 0 and notif.slide < 0.005 then
            table.insert(toRemove, i)
            continue
        end

        local slideOff = (1 - notif.slide) * -(W + 24)
        local X = 16 + slideOff
        local Y = startY + (i - 1) * (H + GAP)
        local a = math.Clamp(math.Round(notif.slide * 255), 0, 255)

        local priCol = ARK_TICKET.GetPriorityColor(notif.ticket.priority) or Color(80, 130, 210)

        RNDX_Draw(10, X + 2, Y + 4, W, H, ColorAlpha(C_SHADOW, math.Round(a * 0.4)))
        RNDX_Draw(10, X, Y, W, H, ColorAlpha(C_BG, a))
        RNDX_Draw(10, X, Y, 3, H, ColorAlpha(priCol, math.Round(a * 0.9)), RNDX_NO_TR + RNDX_NO_BR)

        local cx = X + 17

        draw.SimpleText(
            "Ticket #" .. notif.ticket.id,
            "ARK_Notif_Title",
            cx, Y + 11,
            ColorAlpha(C_TITLE, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
        )
        draw.SimpleText(
            ARK_TICKET.FormatTimeAgo(notif.ticket.created_at),
            "ARK_Notif_Dim",
            X + W - 12, Y + 12,
            ColorAlpha(C_DIM, a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP
        )

        local rp = string.Trim(notif.ticket.player_rp_name or "")
        if rp == "" then rp = "—" end
        draw.SimpleText(
            rp,
            "ARK_Notif_Body",
            cx, Y + 31,
            ColorAlpha(C_BODY, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
        )

        draw.SimpleText(
            notif.ticket.player_name or "Inconnu",
            "ARK_Notif_Dim",
            cx, Y + 50,
            ColorAlpha(C_DIM, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
        )

        local raw = notif.ticket.message or ""
        local preview = string.sub(raw, 1, 34) .. (string.len(raw) > 34 and "…" or "")
        draw.SimpleText(
            preview,
            "ARK_Notif_Dim",
            cx, Y + 66,
            ColorAlpha(C_DIM, math.Round(a * 0.65)), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
        )

        local bW, bH = 50, 19
        local bX, bY = X + W - bW - 10, Y + H - bH - 10
        RNDX_Draw(6, bX, bY, bW, bH, ColorAlpha(C_BTN, math.Round(a * 0.88)))
        draw.SimpleText(
            "Gérer",
            "ARK_Notif_Btn",
            bX + bW * 0.5, bY + bH * 0.5,
            ColorAlpha(C_BTN_TXT, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
        )

        if input.IsMouseDown(MOUSE_LEFT) then
            local mx, my = gui.MouseX(), gui.MouseY()
            if mx >= bX and mx <= bX + bW and my >= bY and my <= bY + bH then
                -- L'ancien menu F12 est retire (18/12/2026) : les tickets se gerent dans F11.
                RunConsoleCommand("ark_menustaff")
                table.insert(toRemove, i)
            end
        end
    end

    for i = #toRemove, 1, -1 do
        table.remove(ARK_TICKET.HUDNotifications, toRemove[i])
    end
end)

-- HUD : 1 message de 4 octets (count seul) au lieu de la full list complete
-- (~200B par ticket x N tickets). Si le count cote serveur ne matche pas
-- le notre, on declenche un vrai RequestList. Sinon on a deja tout.
net.Receive("ARK_Ticket_Count", function()
    local serverCount = net.ReadUInt(16)
    local localCount = 0
    if ARK_TICKET.CurrentTickets then
        for _, t in pairs(ARK_TICKET.CurrentTickets) do
            if t.status == ARK_TICKET.STATUS.OPEN then localCount = localCount + 1 end
        end
    end
    if serverCount ~= localCount then
        net.Start("ARK_Ticket_RequestList")
        net.SendToServer()
    end
end)

timer.Create("ARK_Ticket_HUD_AutoRefresh", 300, 0, function()
    if not ARK_TICKET.IsStaff or not ARK_TICKET.IsStaff(LocalPlayer()) then return end
    net.Start("ARK_Ticket_RequestCount")
    net.SendToServer()
end)

print("[ARK TICKET] Client notifications loaded")


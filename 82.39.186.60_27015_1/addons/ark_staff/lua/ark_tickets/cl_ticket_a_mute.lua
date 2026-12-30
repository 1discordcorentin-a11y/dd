-- oink.industries
-- lua source: addons/ark_staff/lua/ark_tickets/cl_ticket_a_mute.lua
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

ARK_TICKET.Mute = ARK_TICKET.Mute or {
    enabled = false,
    until_time = 0
}

function ARK_TICKET.EnableMute()
    ARK_TICKET.Mute.enabled = true
    ARK_TICKET.Mute.until_time = CurTime() + 1800

    cookie.Set("ark_ticket_mute_until", tostring(ARK_TICKET.Mute.until_time))

    chat.AddText(Color(100, 200, 100), "[Ticket] ", color_white, "Notifications en sourdine pour 30 minutes")
end

function ARK_TICKET.DisableMute()
    ARK_TICKET.Mute.enabled = false
    ARK_TICKET.Mute.until_time = 0

    cookie.Delete("ark_ticket_mute_until")

    chat.AddText(Color(100, 200, 100), "[Ticket] ", color_white, "Notifications réactivées")
end

function ARK_TICKET.IsMuted()

    if ARK_TICKET.Mute.enabled and CurTime() > ARK_TICKET.Mute.until_time then
        ARK_TICKET.DisableMute()
        chat.AddText(Color(100, 200, 100), "[Ticket] ", color_white, "Sourdine automatiquement désactivée (30 min écoulées)")
    end

    return ARK_TICKET.Mute.enabled
end

function ARK_TICKET.GetMuteTimeRemaining()
    if not ARK_TICKET.Mute.enabled then return 0 end
    return math.max(0, ARK_TICKET.Mute.until_time - CurTime())
end

function ARK_TICKET.FormatMuteTime(seconds)
    if seconds <= 0 then return "0m" end

    local minutes = math.floor(seconds / 60)
    local secs = math.floor(seconds % 60)

    if minutes > 0 then
        return string.format("%dm %ds", minutes, secs)
    else
        return string.format("%ds", secs)
    end
end

hook.Add("Initialize", "ARK_TICKET_LoadMuteState", function()
    local savedTime = cookie.GetNumber("ark_ticket_mute_until", 0)

    if savedTime > CurTime() then
        ARK_TICKET.Mute.enabled = true
        ARK_TICKET.Mute.until_time = savedTime
        print("[ARK TICKET] Mute state restored")
    end
end)

print("[ARK TICKET] Mute system loaded")


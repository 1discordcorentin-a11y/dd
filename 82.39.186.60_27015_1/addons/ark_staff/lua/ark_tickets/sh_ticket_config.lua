-- oink.industries
-- lua source: addons/ark_staff/lua/ark_tickets/sh_ticket_config.lua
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

ARK_MAP = ARK_MAP or ((game.GetMap() == "rp_arkaia_v2") and "rp_arkaia_v2" or "arkaia_v1_1")

ARK_TICKET = ARK_TICKET or {}
ARK_TICKET.Config = {}
ARK_TICKET.UI = ARK_TICKET.UI or {}

ARK_TICKET.STATUS = {
    OPEN = "open",
    CLAIMED = "claimed",
    IN_PROGRESS = "in_progress",
    CLOSED = "closed",
    SPAM = "spam"
}

ARK_TICKET.PRIORITY = {
    LOW = 1,
    NORMAL = 2,
    HIGH = 3,
    URGENT = 4
}

ARK_TICKET.CATEGORIES = {
    "Aide Générale",
    "Bug Report",
    "Problème Technique",
    "Question RP",
    "Plainte Joueur",
    "Autre"
}

ARK_TICKET.Config.ChatTriggers = {
    "///",
    "@"
}

ARK_TICKET.Config.RateLimit = {
    MaxTicketsPerHour = 30,
    MinTimeBetweenTickets = 10,
    SpamThreshold = 5,
    SpamTimeWindow = 10,
    AutoBanAfterSpam = 1
}

ARK_TICKET.Config.Timeouts = {
    AutoCloseAfter = 3600,
    InactivityClose = 1800
}

ARK_TICKET.Config.StaffZone = {
    Pos = Vector(481.896088, 4787.855957, 14131.689453),
    Ang = Angle(43.662212, -40.730190, 0.000000),
    Map = game.GetMap()
}

ARK_TICKET.Config.Rewards = {
    Currency = "gems",
    BaseReward = 10,
    MaxReward = 40,

    RatingMultipliers = {
        [5] = 1.6,
        [4] = 1.2,
        [3] = 1.0,
        [2] = 0.4,
        [1] = 0.2
    },

    SpeedBonus = {
        VeryFast = { time = 60, bonus = 8 },
        Fast = { time = 180, bonus = 4 },
        Normal = { time = 600, bonus = 0 }
    },

    SlowPenalty = 0.5,
    VerySlowPenalty = 0.1
}

ARK_TICKET.Config.Reminders = {
    Interval = 120,
    AlertThreshold = 300,
    Sound = "buttons/button17.wav"
}

ARK_TICKET.Colors = {
    Primary = Color(100, 150, 255),
    Success = Color(80, 200, 120),
    Warning = Color(255, 180, 60),
    Danger = Color(255, 80, 80),
    Info = Color(100, 200, 255),

    Dark = Color(15, 20, 25),
    DarkHover = Color(25, 35, 45),
    DarkLight = Color(28, 36, 48),

    Glass = Color(255, 255, 255, 10),
    GlassBorder = Color(255, 255, 255, 30),

    Text = Color(255, 255, 255),
    TextMuted = Color(180, 180, 180),
    TextDark = Color(100, 100, 100)
}

ARK_TICKET.Sounds = {
    NewTicket = "buttons/button17.wav",
    TicketClaimed = "buttons/button14.wav",
    TicketClosed = "buttons/button10.wav",
    Survey = "buttons/button9.wav",
    Reward = "slayn/arkaia/arkaia_ambient_levels_canals/windchime2.wav"
}

function ARK_TICKET.GetStatusColor(status)
    if status == ARK_TICKET.STATUS.OPEN then
        return ARK_TICKET.Colors.Warning
    elseif status == ARK_TICKET.STATUS.CLAIMED or status == ARK_TICKET.STATUS.IN_PROGRESS then
        return ARK_TICKET.Colors.Info
    elseif status == ARK_TICKET.STATUS.CLOSED then
        return ARK_TICKET.Colors.Success
    elseif status == ARK_TICKET.STATUS.SPAM then
        return ARK_TICKET.Colors.Danger
    end
    return ARK_TICKET.Colors.TextMuted
end

function ARK_TICKET.GetPriorityColor(priority)
    if priority == ARK_TICKET.PRIORITY.URGENT then
        return ARK_TICKET.Colors.Danger
    elseif priority == ARK_TICKET.PRIORITY.HIGH then
        return ARK_TICKET.Colors.Warning
    elseif priority == ARK_TICKET.PRIORITY.NORMAL then
        return ARK_TICKET.Colors.Info
    end
    return ARK_TICKET.Colors.TextMuted
end

function ARK_TICKET.FormatTimeAgo(timestamp)
    if not timestamp or timestamp <= 0 then return "Inconnu" end
    local diff = math.max(0, os.time() - timestamp)

    if diff < 60 then
        return "À l'instant"
    elseif diff < 3600 then
        local mins = math.floor(diff / 60)
        return mins .. " min"
    elseif diff < 86400 then
        local hours = math.floor(diff / 3600)
        return hours .. " h"
    else
        local days = math.floor(diff / 86400)
        return days .. " j"
    end
end

function ARK_TICKET.FormatDuration(seconds)
    if seconds < 60 then
        return seconds .. "s"
    elseif seconds < 3600 then
        return math.floor(seconds / 60) .. "m " .. (seconds % 60) .. "s"
    else
        return math.floor(seconds / 3600) .. "h " .. math.floor((seconds % 3600) / 60) .. "m"
    end
end

print("[ARK TICKET] Configuration loaded")


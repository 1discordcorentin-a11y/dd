-- oink.industries
-- lua source: addons/ark_staff/lua/autorun/ark_ticket_init.lua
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

local originalPrint = _G.print
local function log(message)
    originalPrint(string.format("[ARK TICKET] %s", message))
end

log("═══════════════════════════════════════")
log("Initialisation du système de tickets...")
log("═══════════════════════════════════════")

local TicketFiles = {

    {path = "ark_tickets/sh_ticket_config.lua", realm = "shared"},

    {path = "ark_tickets/sv_ticket_core.lua", realm = "server"},
    {path = "ark_tickets/sv_ticket_chat.lua", realm = "server"},
    {path = "ark_tickets/sv_ticket_actions.lua", realm = "server"},
    {path = "ark_tickets/sv_ticket_rewards.lua", realm = "server"},
    {path = "ark_tickets/sv_ticket_leaderboard.lua", realm = "server"},
    -- web bridge retire (acces web obsolete) -> remplace par ark_tickets_v2.

    {path = "ark_tickets/cl_ticket_a_mute.lua", realm = "client"},
    {path = "ark_tickets/cl_ticket_a_leaderboard.lua", realm = "client"},

    {path = "ark_tickets/cl_ticket_ui.lua", realm = "client"},
    {path = "ark_tickets/cl_ticket_notifications.lua", realm = "client"},
}

for _, file in ipairs(TicketFiles) do
    if file.realm == "shared" then
        include(file.path)
        if SERVER then AddCSLuaFile(file.path) end
        log(string.format("Chargé : [shared] %s", file.path))
    elseif file.realm == "client" then
        if SERVER then
            AddCSLuaFile(file.path)
            log(string.format("Enregistré : [client] %s", file.path))
        else
            include(file.path)
            log(string.format("Chargé : [client] %s", file.path))
        end
    end
end

if SERVER then
    local function LoadServerTicketFiles()
        for _, file in ipairs(TicketFiles) do
            if file.realm == "server" then
                include(file.path)
                log(string.format("Chargé : [server] %s", file.path))
            end
        end
        log("═══════════════════════════════════════")
        log("Ticket System Initialized Successfully")
        log("═══════════════════════════════════════")
    end

    if ARK_NET_ANTISPAM then
        log("Hot-reload détecté, chargement immédiat des fichiers serveur...")
        LoadServerTicketFiles()
    else
        log("Chargement serveur différé (attente Initialize)...")
        hook.Add("Initialize", "ARK_TICKET_LoadServerFiles", function()
            LoadServerTicketFiles()
        end)
    end
else
    log("═══════════════════════════════════════")
    log("Ticket System Client Initialized")
    log("═══════════════════════════════════════")
end


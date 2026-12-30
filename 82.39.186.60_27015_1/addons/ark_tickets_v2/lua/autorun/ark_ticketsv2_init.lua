-- oink.industries
-- lua source: addons/ark_tickets_v2/lua/autorun/ark_ticketsv2_init.lua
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

-- Systeme de tickets V2 — chargeur (realms).

-- { chemin, realm } — realm in { shared, server, client }.
local FILES = {
    { "ark_ticketsv2/sh_ticketsv2_config.lua",  "shared" },
    { "ark_ticketsv2/sv_ticketsv2_db.lua",      "server" },
    { "ark_ticketsv2/sv_ticketsv2_actions.lua", "server" },
    { "ark_ticketsv2/sv_ticketsv2_ai.lua",      "server" },
    { "ark_ticketsv2/sv_ticketsv2_net.lua",       "server" },
    { "ark_ticketsv2/sv_ticketsv2_analytics.lua", "server" },
    { "ark_ticketsv2/sv_ticketsv2_rewards.lua",   "server" },
    { "ark_ticketsv2/sv_ticketsv2_cutover.lua",   "server" },
    { "ark_ticketsv2/cl_ticketsv2_ui.lua",        "client" },
    { "ark_ticketsv2/cl_ticketsv2_player.lua",    "client" },
    { "ark_ticketsv2/cl_ticketsv2_staff.lua",     "client" },
}

if SERVER then
    for _, f in ipairs(FILES) do
        local path, realm = f[1], f[2]
        if realm == "shared" then
            AddCSLuaFile(path)
            include(path)
        elseif realm == "client" then
            AddCSLuaFile(path)
        elseif realm == "server" then
            include(path)
        end
    end
    print("[TICKETS2] Charge (serveur).")
else
    for _, f in ipairs(FILES) do
        local path, realm = f[1], f[2]
        if realm == "shared" or realm == "client" then
            include(path)
        end
    end
end


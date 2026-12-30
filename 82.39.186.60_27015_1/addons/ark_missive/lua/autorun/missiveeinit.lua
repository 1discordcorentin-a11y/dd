-- oink.industries
-- lua source: addons/ark_missive/lua/autorun/missiveeinit.lua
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
local function log(message) originalPrint(("[ARK - MISSIVE] %s"):format(message)) end

log("Initialisation...")

local MissiveFiles = {
    { path = "ark_missive/sh_missive_net.lua", realm = "shared" },
    { path = "ark_missive/cl_missive_ui.lua", realm = "client" },
    { path = "ark_missive/sv_missive_sql.lua", realm = "server" },
    { path = "ark_missive/sv_missive_interserver.lua", realm = "server" },
    { path = "ark_missive/sv_missive_core.lua", realm = "server" },
    { path = "ark_missive/sv_missive_net.lua", realm = "server" }
}

local function loadFile(f)
    local p, r = f.path, f.realm

    if r == "shared" then
        include(p)
        if SERVER then AddCSLuaFile(p) end

    elseif r == "client" then
        if SERVER then
            AddCSLuaFile(p)
        else
            include(p)
        end

    elseif r == "server" then
        if SERVER then include(p) end
    end

    log(("Chargé : [%s] %s"):format(r, p))
end

for i = 1, #MissiveFiles do
    loadFile(MissiveFiles[i])
end

log("Système MISSIVE initialisé.")


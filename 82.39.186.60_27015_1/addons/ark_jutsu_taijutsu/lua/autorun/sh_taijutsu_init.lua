-- oink.industries
-- lua source: addons/ark_jutsu_taijutsu/lua/autorun/sh_taijutsu_init.lua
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
    originalPrint(("[TAIJUTSU] %s"):format(message))
end

log("Initialisation de l'addon Taijutsu...")

local TaiJutsuFiles = {
    { path = "taijutsu/sh_taijutsu_config.lua", realm = "shared" },
    -- La voie de l'expert se declare AVANT le handler et les menus, qui la
    -- lisent tous les trois.
    { path = "taijutsu/sh_taijutsu_expert.lua", realm = "shared" },
    { path = "taijutsu/sv_taijutsu_expert.lua", realm = "server" },
    { path = "taijutsu/sv_taijutsu_config.lua", realm = "server" },
    { path = "taijutsu/sv_taijutsu_db.lua", realm = "server" },
    { path = "taijutsu/sv_taijutsu_logic.lua", realm = "server" },
    { path = "taijutsu/sv_taijutsu_handler.lua", realm = "server" },
    { path = "taijutsu/sv_taijutsu_attacks.lua", realm = "server" },
    { path = "taijutsu/cl_taijutsu_basic.lua", realm = "client" },
    { path = "taijutsu/cl_taijutsu_menu.lua", realm = "client" },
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

for i = 1, #TaiJutsuFiles do
    loadFile(TaiJutsuFiles[i])
end

log("Addon Taijutsu initialisé avec succès.")


-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sh_sub_init.lua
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
    originalPrint(("[SUBJUTSU] %s"):format(message))
end

log("Initialisation de l'addon SubJutsu...")

local SubJutsuFiles = {
    { path = "subjutsu/sh_subjutsu_config.lua", realm = "shared" },
    { path = "subjutsu/sh_subjutsu_config_2.lua", realm = "shared" },  -- suite de la config (02/12/2026)
    { path = "subjutsu/sv_subjutsu_config.lua", realm = "server" },
    { path = "subjutsu/sv_subjutsu_db.lua", realm = "server" },
    { path = "subjutsu/sv_subjutsu_logic.lua", realm = "server" },
    { path = "subjutsu/cl_subjutsu_basic.lua", realm = "client" },

    { path = "subjutsu/sh_scroll_config.lua", realm = "shared" },
    { path = "subjutsu/sv_scroll_db.lua", realm = "server" },
    { path = "subjutsu/sv_voies.lua", realm = "server" },          -- reglement des deux voies de l'expert
    { path = "subjutsu/sv_scroll_logic.lua", realm = "server" },
    { path = "subjutsu/cl_scroll_mudra_ui.lua", realm = "client" },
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

for i = 1, #SubJutsuFiles do
    loadFile(SubJutsuFiles[i])
end

log("Addon SubJutsu initialisé avec succès.")


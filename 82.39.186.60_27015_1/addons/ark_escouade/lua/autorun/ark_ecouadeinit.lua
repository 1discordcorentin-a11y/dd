-- oink.industries
-- lua source: addons/ark_escouade/lua/autorun/ark_ecouadeinit.lua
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
local function log(message) originalPrint(("[ARK - ESCOUADE] %s"):format(message)) end

log("Initialisation...")

local EscouadeFiles = {
    -- AVANT les deux fichiers de ping : ils y lisent la palette, les durees et
    -- la conversion en metres. Les deux realms doivent voir les MEMES valeurs,
    -- sinon la couleur d'un membre differerait d'un ecran a l'autre.
    { path = "ark_escouade/sh_escouade_ping.lua", realm = "shared" },

    { path = "ark_escouade/cl_escouade_shared_drawing.lua", realm = "client" },
    -- AVANT le menu : celui-ci lit ARK_SQUAD_VOICE pour dessiner les curseurs.
    { path = "ark_escouade/cl_escouade_voice_volume.lua", realm = "client" },
    { path = "ark_escouade/cl_escouade_menu.lua", realm = "client" },
    { path = "ark_escouade/sv_escouade_menu.lua", realm = "server" },

    { path = "ark_escouade/cl_escouade_hud.lua", realm = "client" },

    -- Ping d'escouade. Le serveur APRES sv_escouade_menu : il utilise
    -- ARK_FindPlayerSquad, que ce dernier expose.
    { path = "ark_escouade/sv_escouade_ping.lua", realm = "server" },
    { path = "ark_escouade/cl_escouade_ping.lua", realm = "client" },
}

local function loadFile(f)
    local p, r = f.path, f.realm
    if r == "shared" then
        include(p)
        if SERVER then AddCSLuaFile(p) end
    elseif r == "client" then
        if SERVER then AddCSLuaFile(p) else include(p) end
    elseif r == "server" then
        if SERVER then include(p) end
    end
    log(("Chargé : [%s] %s"):format(r, p))
end

for i = 1, #EscouadeFiles do loadFile(EscouadeFiles[i]) end

log("Système d'escouade initialisé.")


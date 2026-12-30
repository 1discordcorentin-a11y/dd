-- oink.industries
-- lua source: addons/ark_levels/lua/autorun/sh_initlevel.lua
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
    originalPrint(string.format("[ARK - LEVEL HUD] %s", message))
end

log("Initialisation...")

local LevelHudFiles = {
    {path = "ark_levels/cl_levels_hud.lua", realm = "client"},
}

local function loadFile(file)
    if file.realm == "shared" then
        include(file.path)
        if SERVER then AddCSLuaFile(file.path) end
    elseif file.realm == "client" then
        if SERVER then
            AddCSLuaFile(file.path)
        else
            include(file.path)
        end
    elseif file.realm == "server" and SERVER then
        include(file.path)
    end
    log(string.format("Chargé : [%s] %s", file.realm, file.path))
end

for _, file in ipairs(LevelHudFiles) do
    loadFile(file)
end

log("Addon LEVEL HUD initialisé.")


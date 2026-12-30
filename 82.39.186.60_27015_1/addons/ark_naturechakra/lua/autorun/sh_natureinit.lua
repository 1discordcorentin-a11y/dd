-- oink.industries
-- lua source: addons/ark_naturechakra/lua/autorun/sh_natureinit.lua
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

JUTSU_SKILL_TREES = JUTSU_SKILL_TREES or {}

local originalPrint = _G.print
local function log(message)
    originalPrint(string.format("[ARK - NATURE DE CHAKRA] %s", message))
end

log("Initialisation...")

local ChakraFiles = {
    {path = "ark_nature/cl_nature_menu.lua", realm = "client"},
    {path = "ark_nature/sv_chakra_db.lua", realm = "server"},

    {path = "ark_jutsu/sv_jutsu_menu.lua", realm = "server"},
    {path = "ark_jutsu/cl_jutsu_menu.lua", realm = "client"},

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

for _, file in ipairs(ChakraFiles) do
    loadFile(file)
end

log("Addon NATURE DE CHAKRA initialisé.")


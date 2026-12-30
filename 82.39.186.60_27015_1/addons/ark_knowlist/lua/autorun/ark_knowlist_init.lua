-- oink.industries
-- lua source: addons/ark_knowlist/lua/autorun/ark_knowlist_init.lua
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
    originalPrint(string.format("[ARK - KnowList] %s", message))
end

log("Initialisation...")

local KnowListFiles = {
    {path = "ark_knowlist/sh_shared.lua", realm = "shared"},
    {path = "ark_knowlist/sv_sql.lua", realm = "server"},
    {path = "ark_knowlist/sv_core.lua", realm = "server"},
    {path = "ark_knowlist/cl_receive.lua", realm = "client"},
    {path = "ark_knowlist/cl_hud.lua", realm = "client"},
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

for _, file in ipairs(KnowListFiles) do
    loadFile(file)
end

log("Addon KnowList initialisé.")


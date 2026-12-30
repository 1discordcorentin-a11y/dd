-- oink.industries
-- lua source: addons/ark_characters/lua/autorun/characters_init.lua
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
    originalPrint(string.format("[ARK - Characters System] %s", message))
end

log("Initialisation...")

local CharactersFiles = {
    {path = "ark_characters/sh_visages_graves.lua", realm = "shared"},
    {path = "ark_characters/sh_ark_cheveux2.lua", realm = "shared"},
    {path = "ark_characters/cl_characters_ui.lua", realm = "client"},
    {path = "ark_characters/cl_characters_select.lua", realm = "client"},
    {path = "ark_characters/sh_characters_core.lua", realm = "shared"},
    {path = "ark_characters/sh_journal.lua", realm = "shared"},
    {path = "ark_characters/sv_journal.lua", realm = "server"},
    {path = "ark_characters/cl_journal.lua", realm = "client"},
    {path = "ark_characters/cl_characters_lod.lua", realm = "client"},
    {path = "ark_characters/sv_characters_sql.lua", realm = "server"},
    {path = "ark_characters/sv_characters_net.lua", realm = "server"},
    {path = "ark_characters/sv_characters_naissance.lua", realm = "server"},
    {path = "ark_characters/cl_characters_naissance.lua", realm = "client"},
    {path = "ark_characters/cl_characters_creation_page1.lua", realm = "client"},
    {path = "ark_characters/cl_characters_creation_page2.lua", realm = "client"},
    {path = "ark_characters/cl_characters_animator.lua", realm = "client"},
    {path = "ark_characters/cl_characters_faction.lua", realm = "client"},
    {path = "ark_characters/sv_animator_commands.lua", realm = "server"},
    -- Changement de nom au chirurgien = demande au staff (hub). En dernier :
    -- il ne fait que se declarer, rien ne depend de lui au chargement.
    {path = "ark_characters/sv_nom_demandes.lua", realm = "server"},
    {path = "ark_characters/sh_ark_coupe.lua", realm = "shared"},
    {path = "ark_characters/sv_ark_coupe.lua", realm = "server"},
    {path = "ark_characters/cl_ark_coupe.lua", realm = "client"},
}

if SERVER then AddCSLuaFile("ark_characters/cl_characters_lod_catalogue.lua") end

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

for _, file in ipairs(CharactersFiles) do
    loadFile(file)
end

log("Addon Characaters System initialisé.")

-- refresh

-- refresh

-- refresh

-- refresh


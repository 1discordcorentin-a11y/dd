-- oink.industries
-- lua source: addons/ark_hud/lua/autorun/sh_ark_hud.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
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
    originalPrint(string.format("[ARK - HUD] %s", message))
end

log("Initialisation...")

local HudFiles = {
    {path = "ark_basehud/cl_hud_jauges.lua", realm = "client"},
    {path = "ark_basehud/cl_hud.lua", realm = "client"},
    {path = "ark_basehud/cl_hud_figma.lua", realm = "client"},
    -- Mission en cours, bas-droite (12/12/2026) : dessinee par le HUDPaint de cl_hud_figma.
    {path = "ark_basehud/cl_hud_mission.lua", realm = "client"},
    {path = "ark_basehud/cl_hud_liaisons.lua", realm = "client"},
    {path = "ark_basehud/cl_logo_server.lua", realm = "client"},
    -- Date et heure de Paris à gauche du logo (08/12/2026) : base publiée par le serveur, dessin client.
    {path = "ark_basehud/sh_hud_heure.lua", realm = "shared"},
    {path = "ark_basehud/cl_buff_hud.lua", realm = "client"},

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

for _, file in ipairs(HudFiles) do
    loadFile(file)
end

log("Addon HUD initialisé.")


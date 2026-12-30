-- oink.industries
-- lua source: addons/ark_staff/lua/autorun/sh_initstaff.lua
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
    originalPrint(string.format("[ARK - STAFF] %s", message))
end

log("Initialisation...")

if SERVER then AddCSLuaFile("rndx.lua") end

local StaffFiles = {
    {path = "sh_staff.lua", realm = "shared"},
    {path = "ark_menu/sv_staff_permissions.lua", realm = "server"},
    {path = "ark_menu/sv_staff_autoflag.lua", realm = "server"},
    {path = "ark_menu/sv_motif.lua", realm = "server"},
    {path = "ark_menu/cl_chat_filter.lua", realm = "client"},
    {path = "ark_menu/sh_staff_access.lua", realm = "shared"},
    {path = "ark_menu/sv_staff_access.lua", realm = "server"},
    {path = "ark_menu/cl_staff_access.lua", realm = "client"},

    {path = "ark_mode/sv_staffmode.lua", realm = "server"},
    {path = "ark_mode/sv_staff_service.lua", realm = "server"},
    {path = "ark_mode/sv_noclip_speed.lua", realm = "server"},
    {path = "ark_mode/cl_staffmode.lua", realm = "client"},

    {path = "ark_mode/sh_staff_modewheel.lua", realm = "shared"},
    {path = "ark_mode/sv_staff_modewheel.lua", realm = "server"},
    {path = "ark_mode/cl_staff_modewheel.lua", realm = "client"},

    {path = "ark_menu/sv_staffmenu.lua", realm = "server"},
    {path = "ark_menu/sv_sam_player_actions.lua", realm = "server"},

    {path = "ark_menu/sv_chest_staff.lua", realm = "server"},

    {path = "ark_menu/cl_staffmenu_broadcast.lua", realm = "client"},

    {path = "ark_menu/sv_file_security.lua", realm = "server"},
    {path = "ark_menu/cl_file_security.lua", realm = "client"},

    {path = "ark_menu/sv_remboursement.lua", realm = "server"},
    {path = "ark_menu/cl_remboursement.lua", realm = "client"},

    -- Pôle modération : alertes du bot (vocal « besoin d'aide ») en jeu (22/12/2026)
    {path = "ark_menu/sv_pole_alertes.lua", realm = "server"},
    {path = "ark_menu/cl_pole_alertes.lua", realm = "client"},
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

for _, file in ipairs(StaffFiles) do
    loadFile(file)
end

log("Addon STAFF initialisé.")


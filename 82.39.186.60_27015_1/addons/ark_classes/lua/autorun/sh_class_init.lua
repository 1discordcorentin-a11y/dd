-- oink.industries
-- lua source: addons/ark_classes/lua/autorun/sh_class_init.lua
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

print("[ARK CLASSES] Loading class system...")

-- 09/12 (FPS) : coupe-circuit des etincelles lointaines de la Ruee (jutsus/cl_combattant_ruee.lua) ; 0 = tout est cree comme avant.
CreateConVar("ark_classes_fx_loin", "1", { FCVAR_REPLICATED }, "Classes : effets courts poses au monde, a plus de 3 000 u et derriere la vue, non crees (0 = comme avant)", 0, 1)

include("ark_classes/config/sh_class_config.lua")
AddCSLuaFile("ark_classes/config/sh_class_config.lua")

if file.Exists("ark_classes/sh_class_core.lua", "LUA") then
    include("ark_classes/sh_class_core.lua")
    AddCSLuaFile("ark_classes/sh_class_core.lua")
end

if SERVER then

    include("ark_classes/config/sv_class_config.lua")

    include("ark_classes/sv_class_db.lua")

    if file.Exists("ark_classes/sv_class_core.lua", "LUA") then
        include("ark_classes/sv_class_core.lua")
    end

    if file.Exists("ark_classes/sv_class_passives.lua", "LUA") then
        include("ark_classes/sv_class_passives.lua")
    end

    -- (Retire) sv_reset_all_classes.lua : `!resetallclasses` / `ark_reset_all_classes`
    -- vidaient les classes de tout le serveur d'une seule frappe, sans confirmation,
    -- et reposaient les points de chaque personnage a niveau + bonus sans rien retirer
    -- des autres arbres. La commande SAM `resetprogression` couvre ce besoin.

    local jutsuFiles = file.Find("ark_classes/jutsus/sv_*.lua", "LUA")
    for _, fileName in ipairs(jutsuFiles) do
        include("ark_classes/jutsus/" .. fileName)
        print("[ARK CLASSES] Loaded jutsu: " .. fileName)
    end

    print("[ARK CLASSES] Server components loaded")
end

if CLIENT then

    if file.Exists("ark_classes/cl_class_menu.lua", "LUA") then
        include("ark_classes/cl_class_menu.lua")
    end

    if file.Exists("autorun/client/cl_class_ui.lua", "LUA") then
        include("autorun/client/cl_class_ui.lua")
    end

    local jutsuFiles = file.Find("ark_classes/jutsus/cl_*.lua", "LUA")
    for _, fileName in ipairs(jutsuFiles) do
        include("ark_classes/jutsus/" .. fileName)
        print("[ARK CLASSES] Loaded client jutsu: " .. fileName)
    end

    print("[ARK CLASSES] Client components loaded")
else

    if file.Exists("ark_classes/cl_class_menu.lua", "LUA") then
        AddCSLuaFile("ark_classes/cl_class_menu.lua")
    end

    if file.Exists("autorun/client/cl_class_ui.lua", "LUA") then
        AddCSLuaFile("autorun/client/cl_class_ui.lua")
    end

    local jutsuFiles = file.Find("ark_classes/jutsus/cl_*.lua", "LUA")
    for _, fileName in ipairs(jutsuFiles) do
        AddCSLuaFile("ark_classes/jutsus/" .. fileName)
    end
end

if SERVER then
    util.AddNetworkString("ARK_Class_SelectClass")
    util.AddNetworkString("ARK_Class_SyncData")
    util.AddNetworkString("ARK_Class_RequestData")
    util.AddNetworkString("ARK_Class_UpgradeJutsu")
    util.AddNetworkString("ARK_Class_ResetClass")
    util.AddNetworkString("ARK_Class_UpdateSingleJutsu")

    util.AddNetworkString("ARK_Class_RandomResult")
end

print("[ARK CLASSES] Class system initialized")


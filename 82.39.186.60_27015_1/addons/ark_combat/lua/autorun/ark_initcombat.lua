-- oink.industries
-- lua source: addons/ark_combat/lua/autorun/ark_initcombat.lua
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
    originalPrint(string.format("[ARK - Combat System] %s", message))
end

log("Initialisation...")

local CombatFiles = {
    {path = "ark_melee/sh_melee_class_combo.lua", realm = "shared"},

    {path = "ark_melee/sv_melee.lua", realm = "server"},
    {path = "ark_melee/cl_melee.lua", realm = "client"},
    {path = "ark_melee/sv_melee_impact.lua", realm = "server"},
    {path = "ark_melee/cl_melee_impact.lua", realm = "client"},
    -- 22/11/2026 : la parade de melee (touche melee_parade, ARK_Parade_Try) est retiree : une seule garde, la parade
    -- parfaite d'ark_toshi sur F, dans tous les modes du combat.
    {path = "ark_melee/sv_aerial.lua", realm = "server"},

    -- AVANT les deux realms du menu : ils y lisent la règle d'octroi des KG.
    {path = "ark_menu/sh_combat_learn_lock.lua", realm = "shared"},
    -- AVANT le menu, la barre et le HUD : la regle des slots medicaux (13, 14).
    {path = "ark_menu/sh_combat_slots_medicaux.lua", realm = "shared"},
    -- AVANT le menu, la barre et le HUD : l'interrupteur de la seconde barre (ark_barre2).
    {path = "ark_menu/sh_combat_barre2.lua", realm = "shared"},
    -- 21/11/2026 : dash et double saut rendus apres un court verrou pendant certaines techniques longues.
    {path = "ark_menu/sv_gel_lanceur.lua", realm = "server"},
    {path = "ark_menu/sv_combat_menu.lua", realm = "server"},
    {path = "ark_menu/sv_combat_superadmin_learn.lua", realm = "server"},
    {path = "ark_menu/cl_combat_menu.lua", realm = "client"},
    {path = "ark_menu/cl_combat_design.lua", realm = "client"},
    {path = "ark_menu/cl_combat_slots.lua", realm = "client"},
    {path = "ark_menu/cl_combat_description.lua", realm = "client"},
    {path = "ark_menu/cl_combat_interface.lua", realm = "client"},
    {path = "ark_menu/cl_combat_instructions.lua", realm = "client"},
    {path = "ark_menu/cl_combat_hud.lua", realm = "client"},

    {path = "ark_mode/sh_mode_combat.lua", realm = "shared"},
    {path = "ark_mode/sv_mode_combat.lua", realm = "server"},
    {path = "ark_mode/cl_mode_combat.lua", realm = "client"},
    {path = "ark_mode/sv_combat_poings.lua", realm = "server"},
}

local function loadFile(file)
    if not file.path then return end

    if file.realm == "shared" then
        if SERVER then AddCSLuaFile(file.path) end
        include(file.path)
    elseif file.realm == "client" then
        if SERVER then
            AddCSLuaFile(file.path)
        else
            include(file.path)
        end
    elseif file.realm == "server" and SERVER then
        include(file.path)
    end
    log(string.format("Charge : [%s] %s", file.realm, file.path))
end

for _, file in ipairs(CombatFiles) do
    loadFile(file)
end

log("Addon Combat System initialise avec succes.")


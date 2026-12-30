-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/sh_ark_weapons_loader.lua
﻿-- ───────────────────────────────────────────────────────────────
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

if SERVER then AddCSLuaFile() end

local function LoadArkWeapon(name)
    local path = "weapons/" .. name .. ".lua"

    SWEP = { Primary = {}, Secondary = {}, Base = "weapon_base" }

    if SERVER then AddCSLuaFile(path) end
    include(path)

    if SWEP.PrintName then
        weapons.Register(SWEP, name)
    else
        print("[ARK] Failed to register weapon: " .. name)
    end

    SWEP = nil
end

local weps = {
    "ark_swep_base_kenjutsu",
    "ark_swep_katana",
    "ark_swep_shibuki",
    "ark_swep_kotetsu",
    "ark_swep_corail",
    "ark_swep_lame_hashira",
    "ark_swep_samehada",
    "ark_swep_kubikiribocho",
    "ark_swep_hiramekarei",
    "ark_swep_jashinblade",
    "ark_swep_jashinblade_bis",
    "ark_swep_yoko_scythe",
    "ark_swep_nuibari",
    "ark_swep_kiba",
    "ark_swep_gunbai",
    "ark_swep_kabutowari",
    "ark_swep_griffes",
    "ark_swep_kaguya_sword",
    "ark_swep_kaguya_colonne",
    "ark_swep_eventail",
    "ark_swep_faux_saiya",
    "ark_swep_menottes",
    "ark_swep_piece_avarice",
    "ark_swep_lame_couperet",
    "ark_swep_persee",
    "ark_swep_lame_chakra",
    "ark_swep_shinobu_no_kata",
    "ark_swep_epee_foudre",
    "ark_swep_epee_foudre_rare",
    "ark_swep_fuma_shuriken",
    "ark_swep_scellement_de_feu",
    "ark_swep_enma",
    "ark_swep_lames_ailees",
    "ark_swep_chastiefol",
    "ark_swep_rita",
    "ark_swep_miroir",
    "ark_swep_pilon",
    "ark_swep_dagues_maudites",
    "ark_swep_kusarigama_salamandre",
}

for _, w in ipairs(weps) do
    LoadArkWeapon(w)
end


-- oink.industries
-- lua source: addons/lp_roleplay/lua/autorun/lp_roleplay_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : équipement de base de tous les métiers (partagé)
    - lp_mains          : mains vides (rien en main)
    - lp_carte_identite : carte d'identité (nom et prénom du personnage)
    - weapon_fists      : poings (arme de base de Garry's Mod, renommée « Poings »)
    La liste des armes données à tous les métiers est dans
    darkrpmodification/lua/darkrp_config/settings.lua (GM.Config.DefaultWeapons).
    Version 6 (23/10) : v4 sans le système « s'asseoir » (remplacé par Sit Anywhere) ; mains en main au spawn pour tous
    les métiers ; noms français des clés / poche / poings appliqués de façon fiable.
    Version 10 (03/11) : AFK → métier libéré (redevient Citoyen, sauf Citoyen / Citoyen VIP) ; sortie d'AFK au spawn du métier (sv_afk.lua)
    Version 9 (03/11) : portes des groupes de métiers verrouillées au démarrage (sv_portes_metiers.lua)
    Version 7-8 (29/10) : changement de métier au F4 → le joueur est placé sur un spawn de son nouveau métier
    (/setspawn, /addspawn de DarkRP) ; changement refusé 30 s après un affrontement (sv_spawn_metier.lua) ;
    plus de carkill : un véhicule ne blesse plus un piéton (sv_carkill.lua).
---------------------------------------------------------------------------]]
AddCSLuaFile()
AddCSLuaFile("lp_roleplay/sh_identite.lua")
AddCSLuaFile("lp_roleplay/cl_identite.lua")

LPRP = LPRP or {}
LPRP.Version = "10"

include("lp_roleplay/sh_identite.lua")
if SERVER then
    include("lp_roleplay/sv_identite.lua")
    include("lp_roleplay/sv_spawn_metier.lua")
    include("lp_roleplay/sv_carkill.lua")
    include("lp_roleplay/sv_portes_metiers.lua")
    -- Gestion AFK transférée à lp_afk (module DarkRP).
else
    include("lp_roleplay/cl_identite.lua")
end

-- Noms et aides en français des armes de base (même méthode que le module
-- « weaponsettings » de DarkRP : modifier la table enregistrée une fois le gamemode chargé)
local NOMS = {
    weapon_fists = { "Poings", "Clic gauche / droit : frapper" },
    keys = { "Clés", "Clic gauche : verrouiller\nClic droit : déverrouiller\nRecharger : menu de la porte" },
    pocket = { "Inventaire", "Clic gauche : ramasser\nClic droit : poser\nRecharger : ouvrir l'inventaire" },
}

local function FranciserArmes()
    for classe, t in pairs(NOMS) do
        local swep = weapons.GetStored(classe)
        if swep then
            swep.PrintName = t[1]
            swep.Instructions = t[2]
        end
    end
end
-- 23/10 : appliqué à plusieurs moments (les armes du gamemode ne sont pas toujours enregistrées à OnGamemodeLoaded),
-- et toujours sans renvoyer de valeur (une valeur renvoyée par un hook arrête les autres hooks du même événement).
hook.Add("OnGamemodeLoaded", "LP_RP_NomsArmes", function() FranciserArmes() end)
hook.Add("Initialize", "LP_RP_NomsArmes", function() FranciserArmes() end)
hook.Add("InitPostEntity", "LP_RP_NomsArmes", function() FranciserArmes() end)
hook.Add("OnReloaded", "LP_RP_NomsArmes", function() FranciserArmes() end)
-- arme déjà créée (renommage arrivé après) : on corrige aussi l'instance
hook.Add("OnEntityCreated", "LP_RP_NomsArmes", function(e)
    local t = IsValid(e) and NOMS[e:GetClass()]
    if t then e.PrintName = t[1] e.Instructions = t[2] end
end)

-- Tous les métiers : on apparaît les mains vides (lp_mains en main, case 1 du sélecteur)
if SERVER then
    hook.Add("PlayerSpawn", "LP_RP_MainsVides", function(ply)
        timer.Simple(0.3, function()
            if IsValid(ply) and ply:Alive() and ply:HasWeapon("lp_mains") then ply:SelectWeapon("lp_mains") end
        end)
    end)
end


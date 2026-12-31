-- oink.industries
-- lua source: addons/lp_drones/lua/autorun/lp_drones_init.lua
--[[-------------------------------------------------------------------------
    lp_drones (17/12/2026, 1.0.2 le 28/12) — drone de reconnaissance du RAID (Liberty Paris)
    Dépend de : AVDrones (GModStore, licence d'Ayatoo, dossier addons/avdrones, NON modifié, module darkrp = false)
                + son contenu Workshop 1991832497 (modèles, sons) dans la collection du serveur.
    Ce fichier se charge après « avdrones_startload.lua » (ordre alphabétique des fichiers autorun).
      partagé : sh_config, sh_drones   ·   serveur : sv_drones   ·   client : cl_drones (1.0.2)
---------------------------------------------------------------------------]]
local dossier = "lp_drones/"
if SERVER then
    AddCSLuaFile(dossier .. "sh_config.lua")
    AddCSLuaFile(dossier .. "sh_drones.lua")
    AddCSLuaFile(dossier .. "cl_drones.lua")
end
include(dossier .. "sh_config.lua")
include(dossier .. "sh_drones.lua")
if SERVER and not LPDrones.Absent then include(dossier .. "sv_drones.lua") end
if CLIENT and not LPDrones.Absent then include(dossier .. "cl_drones.lua") end


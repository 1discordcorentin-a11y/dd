-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_civil_auto_ecole_peugeot_308.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : AUTO ECOLE - Peugeot 308 (Glide)
    Reprend la classe Photon « AUTO ECOLE - Peugeot 308 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_peugeot_308gti_2011"
ENT.PrintName = "AUTO ECOLE - Peugeot 308"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_CIVIL"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = false
ENT.LPSansSirene = true -- service : gyrophares seulement, pas de son

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/autoecole_prop/autoecole_prop.mdl", pos = Vector( 0, -61, 72.8 ), ang = Angle( 0, 0, 5 ), scale = 3, skin = 2, bodygroups = { { 1, 1 } }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/raytor/pn_jour.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/pn_nuit.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {

    }
end

if SERVER then
    ENT.LPSkin = 8
    ENT.LPEngineVariante = { MinRPMTorque = 3800, MaxRPMTorque = 4500, BrakePower = 3600, ForwardTractionMax = 2900, SideTractionMultiplier = 21, SideTractionMin = 1500, MaxSteerAngle = 37, CounterSteer = 0.3, SteerConeMaxSpeed = 1500, SteerConeMaxAngle = 0.3, SteerConeChangeRate = 8, PowerDistribution = 0.7 }
end


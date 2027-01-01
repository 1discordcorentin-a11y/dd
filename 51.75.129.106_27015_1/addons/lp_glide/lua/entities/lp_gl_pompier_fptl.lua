-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_pompier_fptl.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : FPTL - Pompier (Glide)
    Renault FPTL de Rytrak (Workshop 1996569349), remplace le FA au garage pompier.
    Gyros : modèles et positions du script d'origine (contenu « Rytrak Cars - Shared
    Textures » requis) ; éclats placés sur l'axe du camion (réglages : variantes.fptl).
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_rytrak_rytrak_fptl"
ENT.PrintName = "FPTL - Pompier"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POMPIER"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/rytrak/props/gyro.mdl", pos = Vector( -1, 105, 89 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/rytrak/props/gyro.mdl", pos = Vector( -52, 105, 89 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/rytrak/props/gyro.mdl", pos = Vector( -29, -95, 87 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/rytrak/props/small_gyro.mdl", pos = Vector( -1, 135, 43 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
    { model = "models/rytrak/props/small_gyro.mdl", pos = Vector( -52, 135, 43 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- accessoire
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/police_nationale/siren_pompier.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/sp.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 105, 33, 98 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- gyro toit avant gauche
        { offset = Vector( 105, 33, 98 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- gyro toit avant gauche
        { offset = Vector( 105, -18, 98 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- gyro toit avant droit
        { offset = Vector( 105, -18, 98 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- gyro toit avant droit
        { offset = Vector( -95, 10, 95 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- gyro arrière
        { offset = Vector( -95, 10, 95 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- gyro arrière
        { offset = Vector( 137, 33, 46 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 180, dir = Vector( 1, 0, 0 ) }, -- feu de calandre gauche
        { offset = Vector( 137, 33, 46 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- feu de calandre gauche
        { offset = Vector( 137, -18, 46 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- feu de calandre droit
        { offset = Vector( 137, -18, 46 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- feu de calandre droit
    }
end

if SERVER then
    -- livrée par défaut du modèle
end


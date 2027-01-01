-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_pompier_cd2.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : CD 2 - Pompier (Glide)
    Reprend la classe Photon « cd_2_-_pompier_194695431 » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_azok30_renault_midlum_300_fsr"
ENT.PrintName = "CD 2 - Pompier"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POMPIER"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/schmal/dome_light.mdl", pos = Vector( 0, 120, 106 ), ang = Angle( 0, 90, 0 ), scale = 2.3, skin = 2, bodygroups = {  }, submaterials = {  } }, -- Dome Light Blue
    { model = "models/schmal/dome_light.mdl", pos = Vector( 20, 13.5, 130.7 ), ang = Angle( 0, 90, 0 ), scale = 2.4, skin = 2, bodygroups = {  }, submaterials = {  } }, -- Dome Light Blue
    { model = "models/schmal/dome_light.mdl", pos = Vector( -40, -160, 111.5 ), ang = Angle( 0, 90, 0 ), scale = 2.4, skin = 2, bodygroups = {  }, submaterials = {  } }, -- Dome Light Blue
    { model = "models/schmal/dome_light.mdl", pos = Vector( 40, -160, 111.5 ), ang = Angle( 0, 90, 0 ), scale = 2.4, skin = 2, bodygroups = {  }, submaterials = {  } }, -- Dome Light Blue
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 22, 165.5, 41.5 ), ang = Angle( 0, -3, 0 ), scale = 1.5, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -23, 165.5, 41.5 ), ang = Angle( 0, 3, 0 ), scale = 1.5, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/police_nationale/siren_pompier.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/sp.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 120, 0, 111.75 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 120, 0, 111.75 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 120, 0, 111.75 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 120, 0, 111.75 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 13.5, -20, 136.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Dome Light Blue
        { offset = Vector( 13.5, -20, 136.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Dome Light Blue
        { offset = Vector( 13.5, -20, 136.7 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Dome Light Blue
        { offset = Vector( 13.5, -20, 136.7 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Dome Light Blue
        { offset = Vector( -160, 40, 117.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( -160, 40, 117.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( -160, 40, 117.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( -160, 40, 117.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( -160, -40, 117.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( -160, -40, 117.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( -160, -40, 117.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( -160, -40, 117.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 166.13, -24.23, 41.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 166.13, -24.23, 41.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 166.36, -19.85, 41.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 166.36, -19.85, 41.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 166.36, 20.85, 41.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 166.36, 20.85, 41.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 166.13, 25.23, 41.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 166.13, 25.23, 41.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
    }
end

if SERVER then
    ENT.LPSkin = 0
    ENT.LPBodygroups = { [1] = 1 }
end


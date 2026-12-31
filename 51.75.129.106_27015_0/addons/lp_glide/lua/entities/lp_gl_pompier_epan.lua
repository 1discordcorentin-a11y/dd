-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_pompier_epan.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : MAN - EPAN - Pompier (Glide)
    Reprend la classe Photon « MAN - EPAN - Pompier » de lp_vehicules :
    livrée, accessoires et positions des gyrophares Photon d'origine.
    Généré par tools/generer.py.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "lp_gl_m_rytrak_pariscity_epsa"
ENT.PrintName = "MAN - EPAN - Pompier"
ENT.Author = "Liberty Paris"
ENT.GlideCategory = "LP_POMPIER"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanSwitchSiren = true
ENT.LPEchelle = true -- échelle pivotante + nacelle (lua/lp_glide/echelle)

-- Rampes, feux et accessoires d'origine (repère du modèle, valeurs Photon)
ENT.LPProps = {
    { model = "models/rytrak/epsa_part1.mdl", pos = Vector( 0, 0, 0 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  }, suitSkin = true }, -- cabine, intérieur et bas de caisse (pièce séparée, posée à l'apparition par le script d'origine autorun/pariscity_epsa.lua)
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 18.5, 152.5, 34 ), ang = Angle( 0, 0, 0 ), scale = 1.25, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -18.5, 152.5, 34 ), ang = Angle( 0, 0, 0 ), scale = 1.25, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 0, 190, 122.5 ), ang = Angle( 0, 0, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -31.5, -157.5, 39.5 ), ang = Angle( 0, 180, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 32.5, -157.5, 39.5 ), ang = Angle( 0, 180, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( 14, -165, 101 ), ang = Angle( 90, 180, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
    { model = "models/sentry/props/ion_photon.mdl", pos = Vector( -14.5, -165, 101 ), ang = Angle( 90, 180, 0 ), scale = 1, skin = 0, bodygroups = {  }, submaterials = {  } }, -- Whelen Ion
}

if CLIENT then
    ENT.SirenLoopSound = ")emv/sirens/police_nationale/siren_pompier.wav"
    ENT.SirenLoopAltSound = ")emv/sirens/raytor/sp.wav"
    ENT.SirenVolume = 0.9
    ENT.SirenCycle = 0.8

    -- Gauche : deux éclats (0 et 0,2 s), puis droite (0,4 et 0,6 s)
    ENT.SirenLights = {
        { offset = Vector( 127, 34, 104.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 127, 34, 104.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 127, 34, 104.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 127, 34, 104.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 127, -31, 104.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 220, dir = Vector( 1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 127, -31, 104.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 127, -31, 104.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 127, -31, 104.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( -135, -32, 96.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( -135, -32, 96.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( -135, -32, 96.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( -135, -32, 96.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Dome Light Blue
        { offset = Vector( 153.12, -20.33, 34 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 153.12, -20.33, 34 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 153.12, -16.67, 34 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 153.12, -16.67, 34 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 153.12, 16.67, 34 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 153.12, 16.67, 34 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 153.12, 20.33, 34 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 153.12, 20.33, 34 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( 1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( 190.5, -1.46, 122.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Whelen Ion
        { offset = Vector( 190.5, -1.46, 122.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( 190.5, 1.46, 122.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 220 }, -- Whelen Ion
        { offset = Vector( 190.5, 1.46, 122.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 40, lightRadius = 0 }, -- Whelen Ion
        { offset = Vector( -158, 32.96, 39.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -158, 32.96, 39.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -158, 30.04, 39.5 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -158, 30.04, 39.5 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -158, -31.04, 39.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -158, -31.04, 39.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -158, -33.96, 39.5 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -158, -33.96, 39.5 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -165.5, -14, 99.54 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -165.5, -14, 99.54 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -165.5, -14, 102.46 ), time = 0.4, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -165.5, -14, 102.46 ), time = 0.6, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -165.5, 14.5, 99.54 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -165.5, 14.5, 99.54 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -165.5, 14.5, 102.46 ), time = 0, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
        { offset = Vector( -165.5, 14.5, 102.46 ), time = 0.2, duration = 0.12, color = Color( 30, 90, 255 ), size = 28, lightRadius = 0, dir = Vector( -1, 0, 0 ) }, -- Whelen Ion
    }
end

if SERVER then
    ENT.LPSkin = 0
end


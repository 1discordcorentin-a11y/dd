-- oink.industries
-- lua source: lua/entities/one77.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Aston Martin One-77"
ENT.GlideCategory = "Aston Martin"
ENT.ChassisModel = "models/astonmartin/one77.mdl"
ENT.ExplosionGibs = { "models/astonmartin/one77.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/one77.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -215, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -105.25,25.9366,0.379207 ), scale = 2 },
        { pos = Vector( -105.25,-25.9366,0.379207 ), scale = 2 },
        { pos = Vector( -106.031,18.0542,0.379207 ), scale = 2 },
        { pos = Vector( -106.031,-18.0542,0.379207 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -72.82,0,35.89 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 115.5,29.2,20),color = Color(208,249,255) },
        { offset = Vector( 115.5,-29.2,20),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
--reverse
        { type = "reverse", offset = Vector( -108.941,4.1292,26.4264 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -108.941,1.44761,26.4416 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -108.941,-4.1292,26.4264 ), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "reverse", offset = Vector( -108.941,-1.44761,26.4416 ), dir = Vector( -1, 0, 0 ), size = 11 },
--brake
	{ type = "brake", offset = Vector( -107.593,15.611,26.7417 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -107.857,13.8565,26.8279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -108.118,12.0501,26.8961 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -108.354,10.1763,26.945 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -108.552,8.62411,27.0133 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -108.723,6.94009,27.072 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -108.885,4.99224,27.1403 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -109.043,3.44016,27.1402 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -109.233,1.55961,27.1404 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -109.233,-0.019863,27.1407 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -109.233,-1.55964,27.1404 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -107.593,-15.611,26.7417 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -107.857,-13.8565,26.8279 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -108.118,-12.0501,26.8961 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -108.354,-10.1763,26.945 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -108.552,-8.62411,27.0133 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -108.723,-6.94009,27.072 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "brake", offset = Vector( -108.885,-4.99224,27.1403 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "brake", offset = Vector( -109.043,-3.44016,27.1402 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
--rear lights 
	{ type = "taillight", offset = Vector( -106.951,21.4196,26.4738 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -106.397,23.048,26.4328 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -105.921,24.4795,26.2558 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -105.492,25.7658,26.1515 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -104.937,27.2836,25.9646 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -104.383,28.5782,25.8519 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -103.76,30.0968,25.7303 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -103.088,31.475,25.5787 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -102.436,32.8819,25.3594 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -101.74,34.1376,25.2158 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -101.158,35.3662,25.0536 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -99.318,36.7236,24.815 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -98.42,38.0495,24.5416 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -97.345,39.4753,24.2318 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -96.213,41.2736,23.7046 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -98.42,38.0495,23.5416 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -98.345,39.4753,23.2318 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -97.213,41.2736,22.7046 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -97.09,40.9137,21.2573 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -98.017,40.3695,20.3927 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -98.94,39.7181,19.6629 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -100.146,38.3859,19.3799 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -101.627,36.446,19.2573 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -102.863,34.7502,19.1921 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -103.042,32.7181,19.1797 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -105.054,30.9398,19.1787 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -106.271,28.6148,19.1701 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -107.29,26.5187,19.1894 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -108.242,24.5966,19.161 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -106.951,-21.4196,26.4738 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -106.397,-23.048,26.4328 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -105.921,-24.4795,26.2558 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -105.492,-25.7658,26.1515 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -104.937,-27.2836,25.9646 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -104.383,-28.5782,25.8519 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -103.76,-30.0968,25.7303 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -103.088,-31.475,25.5787 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -102.436,-32.8819,25.3594 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -101.74,-34.1376,25.2158 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -101.158,-35.3662,25.0536 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -99.318,-36.7236,24.815 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -98.42,-38.0495,24.5416 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -97.345,-39.4753,24.2318 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -96.213,-41.2736,23.7046 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -98.42,-38.0495,23.5416 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -98.345,-39.4753,23.2318 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -97.213,-41.2736,22.7046 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -97.09,-40.9137,21.2573 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -98.017,-40.3695,20.3927 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -98.94,-39.7181,19.6629 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -100.146,-38.3859,19.3799 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -101.627,-36.446,19.2573 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -102.863,-34.7502,19.1921 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -103.042,-32.7181,19.1797 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -105.054,-30.9398,19.1787 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -106.271,-28.6148,19.1701 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "taillight", offset = Vector( -107.29,-26.5187,19.1894 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "taillight", offset = Vector( -108.242,-24.5966,19.161 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
--headlights		
        { type = "headlight", offset = Vector(93.7117,35.7621,17.1764),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "low"},
        { type = "headlight", offset = Vector(93.7117,35.7621,17.1764),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "low"},
        { type = "headlight", offset = Vector(93.7117,-35.7621,17.1764),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "low"},
        { type = "headlight", offset = Vector(93.7117,-35.7621,17.1764),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 20,beamType = "low"},
        { type = "headlight", offset = Vector(93.7117,35.7621,17.1764),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "high"},
        { type = "headlight", offset = Vector(93.7117,35.7621,17.1764),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "high"},
        { type = "headlight", offset = Vector(93.7117,-35.7621,17.1764),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "high"},
        { type = "headlight", offset = Vector(93.7117,-35.7621,17.1764),color = Color(208,249,255), dir = Vector( 1, 0, 0 ),size = 25,beamType = "high"},					
--signals			
	{ type = "signal_left", offset = Vector( -106.951,21.4196,26.4738 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_left", offset = Vector( -106.397,23.048,26.4328 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -105.921,24.4795,26.2558 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -105.492,25.7658,26.1515 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_left", offset = Vector( -104.937,27.2836,25.9646 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -104.383,28.5782,25.8519 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -103.76,30.0968,25.7303 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_left", offset = Vector( -103.088,31.475,25.5787 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -102.436,32.8819,25.3594 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -101.74,34.1376,25.2158 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_left", offset = Vector( -101.158,35.3662,25.0536 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -99.318,36.7236,24.815 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -98.42,38.0495,24.5416 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_left", offset = Vector( -97.345,39.4753,24.2318 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -96.213,41.2736,23.7046 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -98.42,38.0495,23.5416 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_left", offset = Vector( -98.345,39.4753,23.2318 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -97.213,41.2736,22.7046 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -97.09,40.9137,21.2573 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_left", offset = Vector( -98.017,40.3695,20.3927 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -98.94,39.7181,19.6629 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_left", offset = Vector( -100.146,38.3859,19.3799 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -101.627,36.446,19.2573 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -102.863,34.7502,19.1921 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_left", offset = Vector( -103.042,32.7181,19.1797 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -105.054,30.9398,19.1787 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -106.271,28.6148,19.1701 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_left", offset = Vector( -107.29,26.5187,19.1894 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( -108.242,24.5966,19.161 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -106.951,-21.4196,26.4738 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_right", offset = Vector( -106.397,-23.048,26.4328 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -105.921,-24.4795,26.2558 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -105.492,-25.7658,26.1515 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_right", offset = Vector( -104.937,-27.2836,25.9646 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -104.383,-28.5782,25.8519 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -103.76,-30.0968,25.7303 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_right", offset = Vector( -103.088,-31.475,25.5787 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -102.436,-32.8819,25.3594 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -101.74,-34.1376,25.2158 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_right", offset = Vector( -101.158,-35.3662,25.0536 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -99.318,-36.7236,24.815 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -98.42,-38.0495,24.5416 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_right", offset = Vector( -97.345,-39.4753,24.2318 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -96.213,-41.2736,23.7046 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -98.42,-38.0495,23.5416 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_right", offset = Vector( -98.345,-39.4753,23.2318 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -97.213,-41.2736,22.7046 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -97.09,-40.9137,21.2573 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_right", offset = Vector( -98.017,-40.3695,20.3927 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -98.94,-39.7181,19.6629 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_right", offset = Vector( -100.146,-38.3859,19.3799 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -101.627,-36.446,19.2573 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -102.863,-34.7502,19.1921 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_right", offset = Vector( -103.042,-32.7181,19.1797 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -105.054,-30.9398,19.1787 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -106.271,-28.6148,19.1701 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
        { type = "signal_right", offset = Vector( -107.29,-26.5187,19.1894 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( -108.242,-24.5966,19.161 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 11 },

	{ type = "signal_left", offset = Vector( 99.8305,30.421,13.305 ),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( 98.6616,32.105,13.4053 ),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( 97.5281,33.6904,13.4999 ),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( 96.415,35.3036,13.6187 ),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 11 },
	{ type = "signal_left", offset = Vector( 95.2987,36.9076,13.7368 ),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( 99.8305,-30.421,13.305 ),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( 98.6616,-32.105,13.4053 ),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( 97.5281,-33.6904,13.4999 ),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( 96.415,-35.3036,13.6187 ),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 11 },
	{ type = "signal_right", offset = Vector( 95.2987,-36.9076,13.7368 ),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 11 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "one77" )
    end
end

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        -- === SPEEDOMETER ===
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 3000, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_guage", self._SmoothSpeed)


        -- === TACHOMETER (RPM) ===
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 8000)
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
    end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.2 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 12800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

		self:CreateSeat( Vector( -42,19,-6), Angle( 0, -90, 0 ), Vector( 40, 80, 0 ), true )
                self:CreateSeat( Vector( -28,-19,-3), Angle( 0, -90, 16 ), Vector( 40, -80, 0 ), true )      

        self:CreateWheel( Vector( 70.2163,43.6382,8 ), {
            model = "models/astonmartin/wheel_one77.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( 70.2163,-43.6382,8 ), {
            model = "models/astonmartin/wheel_one77.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
			radius = 17
        } )

        self:CreateWheel( Vector( -70.2341,44.3496,8 ), {
            model = "models/astonmartin/wheel_one77.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
			radius = 18
        } )

        self:CreateWheel( Vector( -70.2341,-44.3496,8 ), {
            model = "models/astonmartin/wheel_one77.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
           useModelSize = false,
			radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end



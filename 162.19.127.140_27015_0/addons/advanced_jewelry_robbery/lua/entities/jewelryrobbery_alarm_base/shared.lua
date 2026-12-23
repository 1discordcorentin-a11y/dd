-- oink.industries
-- lua source: addons/advanced_jewelry_robbery/lua/entities/jewelryrobbery_alarm_base/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Alarm"
ENT.Category = "Advanced Robbery"
ENT.Author = "Venatuss"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true


game.AddParticles( "particles/sterling/ajr_vfx.pcf" )
PrecacheParticleSystem( "ajr_sparks_base" )
PrecacheParticleSystem( "ajr_sparks_01" )


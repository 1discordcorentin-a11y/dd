-- oink.industries
-- lua source: lua/autorun/zck_load.lua
AddCSLuaFile()

local flags = bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY)
CreateConVar("zck_snowball_damage", "25", flags, "Damage dealt by a snowball hit (0 = no damage)", 0)
CreateConVar("zck_snowball_maxammo", "30", flags, "Maximum number of snowballs a player can carry", 1)

sound.Add({
	name = "zck_snowball_impact",
	channel = CHAN_STATIC,
	volume = 1,
	level = SNDLVL_65dB,
	pitch = {98, 100},
	sound = {"weapons/snowball/snowball_impact01.wav", "weapons/snowball/snowball_impact02.wav"}
})

sound.Add({
	name = "zck_snowball_pickup",
	channel = CHAN_STATIC,
	volume = 1,
	level = SNDLVL_65dB,
	pitch = {98, 100},
	sound = {
		"weapons/snowball/zck_snowball_pickup01.wav",
		"weapons/snowball/zck_snowball_pickup02.wav",
		"weapons/snowball/zck_snowball_pickup03.wav",
		"weapons/snowball/zck_snowball_pickup04.wav",
		"weapons/snowball/zck_snowball_pickup05.wav"
	}
})

game.AddParticles("particles/zck_snowball.pcf")
PrecacheParticleSystem("zck_snowball_explode")
PrecacheParticleSystem("zck_snowball_pickup")
PrecacheParticleSystem("zck_snowball_trail")

if CLIENT then
	surface.CreateFont("zck_font01", {
		font = "Arial",
		size = ScreenScale(50),
		weight = ScreenScale(300),
		antialias = true,
	})
end


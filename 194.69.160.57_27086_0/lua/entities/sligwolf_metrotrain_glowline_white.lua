-- oink.industries
-- lua source: lua/entities/sligwolf_metrotrain_glowline_white.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

DEFINE_BASECLASS("sligwolf_glow")

ENT.Spawnable 			= false
ENT.AdminOnly 			= false
ENT.RenderGroup 		= RENDERGROUP_BOTH
ENT.DoNotDuplicate 		= true

if not SligWolf_Addons then return end
if not SligWolf_Addons.IsLoaded then return end
if not SligWolf_Addons.IsLoaded() then return end

ENT.GlowPoints = {
	{
		pos = Vector(0, 0, 10),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, 12),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, 14),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, 16),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, 18),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, 20),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, 22),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, 24),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, 26),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, 28),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, 30),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, 32),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, 34),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -10),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -12),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -14),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -16),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -18),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -20),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -22),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -24),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -26),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -28),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -30),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -32),
		ang = Angle(),
	},
	{
		pos = Vector(0, 0, -34),
		ang = Angle(),
	},
}


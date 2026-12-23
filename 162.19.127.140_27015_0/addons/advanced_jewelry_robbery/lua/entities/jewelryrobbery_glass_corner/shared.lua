-- oink.industries
-- lua source: addons/advanced_jewelry_robbery/lua/entities/jewelryrobbery_glass_corner/shared.lua
ENT.Type = "anim"
ENT.Base = "jewelryrobbery_glass_base"
ENT.PrintName = "Jewelry glass corner"

AddCSLuaFile()
ENT.Author = "Venatuss"
ENT.Spawnable = true
ENT.AdminOnly = true -- AUDIT : sinon n'importe qui la fait apparaitre depuis le menu
ENT.displayPos = Vector(66, 0, 55)

ENT.model = Model("models/sterling/ajr_cabnet2.mdl")

ENT.JewelryPos = {
	{
		up = 39,
		forward = 50,
		right = 0,
	},

	{
		up = 39,
		forward = 30,
		right = -30,
		ang = Angle(0, 45, 0)
	},
	{
		up = 39,
		forward = 10,
		right = -50,
		ang = Angle(0, 45, 0)
	},
	{
		up = 39,
		forward = -10,
		right = -70,
		ang = Angle(0, 45, 0)
	},

	{
		up = 39,
		forward = 30,
		right = 30,
		ang = Angle(0, -45, 0)
	},
	{
		up = 39,
		forward = 10,
		right = 50,
		ang = Angle(0, -45, 0)
	},
	{
		up = 39,
		forward = -10,
		right = 70,
		ang = Angle(0, -45, 0)
	},
}

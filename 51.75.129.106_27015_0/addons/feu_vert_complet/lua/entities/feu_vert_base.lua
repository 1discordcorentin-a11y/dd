-- oink.industries
-- lua source: addons/feu_vert_complet/lua/entities/feu_vert_base.lua
AddCSLuaFile()
AddCSLuaFile("feu_vert/sh_base_vehicule.lua")

ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.PrintName = "Feu Vert (base)"
ENT.Author = "Feu Vert"
ENT.Spawnable = false
ENT.AdminOnly = false
ENT.RenderGroup = RENDERGROUP_BOTH

include("feu_vert/sh_base_vehicule.lua")(ENT, baseclass.Get("base_glide_car"))


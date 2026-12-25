-- oink.industries
-- lua source: lua/entities/ladder_small2/shared.lua
if (SERVER) then
	AddCSLuaFile();
end;

ENT.Type 			= "anim";
ENT.Base 			= "ladder_base";
ENT.PrintName		= "Ladder (Small - Attached)"
ENT.Category		= "Ladders"
ENT.Spawnable		= true
ENT.AdminOnly		= false
ENT.Model			= Model("models/props_c17/metalladder002.mdl");
ENT.RenderGroup 	= RENDERGROUP_BOTH;

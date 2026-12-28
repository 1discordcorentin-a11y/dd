-- oink.industries
-- lua source: addons/aeris-main/lua/entities/aeris_arene_porte.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Porte (épreuve Feu)"
ENT.Spawnable = false

local CONFIG = include("aeris_arenes/feu/sh_epreuve.lua")
local DOOR_MODELS = {
	left = "models/pokemon/motostoke_feu/porte_g.mdl",
	right = "models/pokemon/motostoke_feu/porte_d.mdl",
}
local OPEN_RATE = 0.8
local THICKNESS = 8

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Open")
end

function ENT:Initialize()
	self:SetModel(DOOR_MODELS.left)
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_BBOX)
	local mins = Vector(-THICKNESS, -CONFIG.DOOR_WIDTH, 0)
	local maxs = Vector(THICKNESS, CONFIG.DOOR_WIDTH, CONFIG.DOOR_HEIGHT)
	self:SetCollisionBounds(mins, maxs)
	self:DrawShadow(false)
	if CLIENT then self:SetRenderBounds(mins - Vector(0, CONFIG.DOOR_WIDTH, 0), maxs + Vector(0, CONFIG.DOOR_WIDTH, 0)) end
end

if SERVER then
	function ENT:Think()
		self:SetNotSolid(self:GetOpen())
	end

	return
end

local opening = 0

function ENT:Draw()
	if not IsValid(self.left) then
		self.left = ClientsideModel(DOOR_MODELS.left, RENDERGROUP_OPAQUE)
		self.right = ClientsideModel(DOOR_MODELS.right, RENDERGROUP_OPAQUE)
		self.left:SetNoDraw(true)
		self.right:SetNoDraw(true)
	end

	opening = math.Approach(opening, self:GetOpen() and 1 or 0, FrameTime() * OPEN_RATE)
	local slide = opening * CONFIG.DOOR_WIDTH
	self.left:SetPos(Vector(0, -slide, 0))
	self.right:SetPos(Vector(0, slide, 0))
	self.left:DrawModel()
	self.right:DrawModel()
end

function ENT:OnRemove()
	if IsValid(self.left) then self.left:Remove() end
	if IsValid(self.right) then self.right:Remove() end
end


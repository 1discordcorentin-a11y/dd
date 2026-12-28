-- oink.industries
-- lua source: addons/aeris-main/lua/entities/aeris_arene_borne.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Borne (épreuve Eau)"
ENT.Spawnable = false

local CONFIG = include("aeris_arenes/eau/sh_epreuve.lua")
local MODEL_PATH = "models/pokemon/hulbury_eau/borne_%s_%s.mdl"
local BOX_MINS = Vector(-22, -24, 0)
local BOX_MAXS = Vector(22, 24, 56)

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Pressed")
	self:NetworkVar("String", 0, "ColorName")
end

local function modelOf(colorName, part)
	return string.format(MODEL_PATH, CONFIG.SWITCH_MODEL[colorName] or "red", part)
end

function ENT:Initialize()
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_BBOX)
	self:SetCollisionBounds(BOX_MINS, BOX_MAXS)
	if CLIENT then return end

	self:SetModel(modelOf(self:GetColorName(), "pied"))
	self:SetCollisionBounds(BOX_MINS, BOX_MAXS)
	self:SetUseType(SIMPLE_USE)
end

if SERVER then
	function ENT:Use(activator)
		hook.Run("aeris/arenes/eau/switch-used", self, activator)
	end

	return
end

local TURN_RATE = 400
local PRESSED_ROLL = 180

function ENT:Draw()
	self:DrawModel()
	if not IsValid(self.dial) then
		self.dial = ClientsideModel(modelOf(self:GetColorName(), "cadran"), RENDERGROUP_OPAQUE)
		self.dial:SetNoDraw(true)
		self.roll = self:GetPressed() and PRESSED_ROLL or 0
	end

	local target = self:GetPressed() and PRESSED_ROLL or 0
	self.roll = math.Approach(self.roll, target, FrameTime() * TURN_RATE)
	local angles = self:GetAngles()
	local pivot = self:LocalToWorld(CONFIG.DIAL_PIVOT)
	local axis = self:LocalToWorld(CONFIG.DIAL_AXIS) - self:GetPos()
	angles:RotateAroundAxis(axis, self.roll)
	local position = LocalToWorld(CONFIG.DIAL_CENTER - CONFIG.DIAL_PIVOT, angle_zero, pivot, angles)
	self.dial:SetPos(position)
	self.dial:SetAngles(angles)
	self.dial:SetupBones()
	self.dial:DrawModel()
end

function ENT:OnRemove()
	if IsValid(self.dial) then self.dial:Remove() end
end


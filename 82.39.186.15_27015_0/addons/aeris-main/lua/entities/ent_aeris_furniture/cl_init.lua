-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_furniture/cl_init.lua
include("shared.lua")

local POP_DURATION = 0.35
local POP_STRENGTH = 0.1
local CARRIED_ALPHA = 0.25

function ENT:Initialize()
	local tTracked = Aeris.Houses.Furniture.Tracked
	if tTracked then
		tTracked[self] = true
	end
end

function ENT:OnRemove()
	local tTracked = Aeris.Houses.Furniture.Tracked
	if tTracked then
		tTracked[self] = nil
	end
end

function ENT:Draw()
	if self:GetCarried() then return end

	local flAge = CurTime() - self:GetPlacedAt()
	if flAge < 0 or flAge >= POP_DURATION then
		self:DrawModel()
		return
	end

	local flFrac = flAge / POP_DURATION
	local flScale = 1 + POP_STRENGTH * math.sin(flFrac * math.pi) * (1 - flFrac)
	local mScale = Matrix()
	mScale:Scale(Vector(flScale, flScale, flScale))

	self:EnableMatrix("RenderMultiply", mScale)
	self:DrawModel()
	self:DisableMatrix("RenderMultiply")
end

function ENT:DrawTranslucent()
	if not self:GetCarried() then return end

	render.SetBlend(CARRIED_ALPHA)
	self:DrawModel()
	render.SetBlend(1)
end


-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_wild_pokemon/cl_init.lua
include("shared.lua")

local FADE_DURATION = 0.5

function ENT:Initialize()
	self:SetCustomCollisionCheck(true)
end

function ENT:Draw()
	if self:IsStanding() then
		if self.bShrunk then
			self:DisableMatrix("RenderMultiply")
			self.bShrunk = nil
		end

		self:DrawModel()

		return
	end

	local fScale = 1 - (CurTime() - self:GetFallenAt()) / FADE_DURATION
	if fScale <= 0 then return end

	local mScale = Matrix()
	mScale:Scale(Vector(fScale, fScale, fScale))
	self:EnableMatrix("RenderMultiply", mScale)
	self.bShrunk = true

	self:DrawModel()
end


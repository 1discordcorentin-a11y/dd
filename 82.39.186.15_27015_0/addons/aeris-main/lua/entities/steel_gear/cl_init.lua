-- oink.industries
-- lua source: addons/aeris-main/lua/entities/steel_gear/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self.particle = CreateParticleSystemNoEntity(self.HaloParticle, self:GetPos(), self:GetAngles())
	if IsValid(self.particle) then
		self.particle:StartEmission()
	end
end

function ENT:OnRemove()
	if IsValid(self.particle) then
		self.particle:StopEmission()
		self.particle = nil
	end
end

function ENT:UpdateHaloParticle()
	if not IsValid(self.particle) then return end

	local aParticle = self:GetAngles()
	aParticle:RotateAroundAxis(aParticle:Forward(), 90)

	self.particle:SetControlPoint(0, self:GetPos())
	self.particle:SetControlPointOrientation(
		0,
		aParticle:Forward(),
		aParticle:Right(),
		aParticle:Up()
	)
end

function ENT:Draw()
	local nSide = self:GetSpinSide()
	if nSide == 0 then
		nSide = 1
	end

	local aAng = self:GetAngles()
	local nSpin = (CurTime() - self:GetCreationTime()) * self.SpinSpeed * nSide
	aAng:RotateAroundAxis(aAng:Right(), nSpin)

	self:SetRenderOrigin(self:GetPos())
	self:SetRenderAngles(aAng)
	self:DrawModel()
	self:SetRenderOrigin()
	self:SetRenderAngles()

	self:UpdateHaloParticle()
end


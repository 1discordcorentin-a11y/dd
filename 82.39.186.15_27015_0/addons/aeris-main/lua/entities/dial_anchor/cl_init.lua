-- oink.industries
-- lua source: addons/aeris-main/lua/entities/dial_anchor/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self._a = self:GetNWEntity("A")
	self._b = self:GetNWEntity("B")
	self:_UpdateBeam()
end

net.Receive("Aeris.Fight:DialAnchor:Explode", function()
	local pTarget = net.ReadEntity()
	if not IsValid(pTarget) then return end

	local fx = CreateParticleSystem(pTarget, "[11]_dial_light_expl", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 60))
	if IsValid(fx) then
		fx:StartEmission()
	end
end)

function ENT:_StopBeam()
	if IsValid(self.beamFx) then
		if self.beamFx.StopEmissionAndDestroyImmediately then
			self.beamFx:StopEmissionAndDestroyImmediately()
		else
			self.beamFx:StopEmission()
		end

		self.beamFx = nil
	end
end

function ENT:_UpdateBeam()
	if IsValid(self._a) and IsValid(self._b) then
		local nMaxDist = self:GetNWFloat("Radius", 180) * 2
		if self._a:GetPos():Distance(self._b:GetPos()) <= nMaxDist then
			if not IsValid(self.beamFx) then
				self.beamFx = CreateParticleSystem(self._a, "[11]_dial_light", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 50))
				if IsValid(self.beamFx) then
					self.beamFx:StartEmission()
				end
			end
		else
			self:_StopBeam()
		end
	else
		self:_StopBeam()
	end
end

function ENT:OnRemove()
	self:_StopBeam()
end

function ENT:Think()
	local pNwA = self:GetNWEntity("A")
	local pNwB = self:GetNWEntity("B")

	if self._a ~= pNwA or self._b ~= pNwB then
		self._a = pNwA
		self._b = pNwB
		self:_UpdateBeam()
	end

	if IsValid(self.beamFx) and IsValid(self._b) then
		self.beamFx:SetControlPoint(1, self._b:GetPos() + Vector(0, 0, 50))
	end

	self:NextThink(CurTime())

	return true
end


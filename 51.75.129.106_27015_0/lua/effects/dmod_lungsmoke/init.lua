-- oink.industries
-- lua source: lua/effects/dmod_lungsmoke/init.lua
function EFFECT:Init(data)
	if not IsValid(data:GetEntity()) then return end
		self.WeaponEnt = data:GetEntity()
		self.Attachment = data:GetAttachment()
		self.Position = self:GetTracerShootPos(data:GetOrigin(), self.WeaponEnt, self.Attachment)
		self.Forward = data:GetNormal()
		self.Angle = self.Forward:Angle()
		self.Right = self.Angle:Right()
		self.Up = self.Angle:Up()
		if self.WeaponEnt == nil or self.WeaponEnt:GetOwner() == nil or self.WeaponEnt:GetOwner():GetVelocity() == nil then
			return
		else
		local emitter = ParticleEmitter(self.Position)
		if emitter != nil then
			for i = 1, 3 do
				local particle = emitter:Add("particle/smokesprites_000"..math.random(1,9), self.Position + 8 * self.Forward)
				particle:SetVelocity(100 * self.Forward + 9 * VectorRand()) // + AddVel)
				particle:SetAirResistance(400)
				particle:SetGravity(Vector(0, 0, math.Rand(25, 100)))
				particle:SetDieTime(math.Rand(4, 6))
				particle:SetStartAlpha(math.Rand(150, 180))
				particle:SetEndAlpha(0)
				particle:SetStartSize(math.Rand(4, 6))
				particle:SetEndSize(math.Rand(25, 45))
				particle:SetRoll(math.Rand(-25, 25))
				particle:SetRollDelta(math.Rand(-0.1, 0.1))
				particle:SetColor(100, 100, 100)
			end
		end
		emitter:Finish()
	end
end
function EFFECT:Think()
	return false
end
function EFFECT:Render()
end

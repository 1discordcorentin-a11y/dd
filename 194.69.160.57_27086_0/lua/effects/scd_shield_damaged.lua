-- oink.industries
-- lua source: lua/effects/scd_shield_damaged.lua
local mat = Material("models/spawn_effect2")

local active = {}

function EFFECT:Init(data)
	local target = data:GetEntity()
	self.Target = target
	self.Duration = data:GetScale() or 1
	self.Color = data:GetMagnitude() or 1
	self.DieTime = CurTime() + self.Duration

	if not IsValid(target) then return end

	local old = active[target]
	if old and old ~= self then old.Replaced = true end
	active[target] = self

	self:SetPos(target:GetPos())
end

function EFFECT:Think()
	local target = self.Target
	if self.Replaced or not IsValid(target) or CurTime() > self.DieTime then
		if target and active[target] == self then active[target] = nil end
		return false
	end
	self:SetPos(target:GetPos())
	return true
end

function EFFECT:Render()
	local target = self.Target
	if self.Replaced or not IsValid(target) then return end

	local alpha = math.Clamp((self.DieTime - CurTime()) / self.Duration, 0, 1)
	alpha = alpha * alpha

	render.SetBlend(alpha)
	render.SetColorModulation(1 - self.Color, 0, self.Color)
	render.MaterialOverride(mat)
	target:DrawModel()
	render.MaterialOverride()
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
end


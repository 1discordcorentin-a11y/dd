-- oink.industries
-- lua source: addons/aeris-main/lua/entities/rock_projectile/cl_init.lua
include("shared.lua")

function ENT:Draw()
	local nFadeStart = self:GetFadeStart()
	local nBlend = 1

	if nFadeStart > 0 then
		local nDuration = math.max(self:GetFadeDuration(), 0.05)
		local nFrac = math.Clamp((CurTime() - nFadeStart) / nDuration, 0, 1)
		nBlend = 1 - nFrac
	end

	render.SetBlend(nBlend)
	self:DrawModel()
	render.SetBlend(1)
end


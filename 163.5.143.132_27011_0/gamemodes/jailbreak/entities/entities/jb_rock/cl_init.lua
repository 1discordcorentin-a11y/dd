-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_rock/cl_init.lua
include("shared.lua")

-- Respawn: the rock comes out of the ground (RISE_TIME s). Hit: quick squash and bounce (SQUASH_TIME s).
-- The squash start time (self.JBSquashAt) is set by gamemode/mining/cl_mining.lua when a hit arrives.
local RISE_TIME = 0.8
local SQUASH_TIME = 0.3
local SQUASH_AMOUNT = 0.14

function ENT:Draw()
	local now = CurTime()
	local spawned = self:GetNW2Float("jb_spawned", 0)
	local age = now - spawned
	local rising = spawned > 0 and age < RISE_TIME

	if rising then
		if not self.JBRiseDust then
			self.JBRiseDust = true
			if JailBreak.MiningRiseDust then JailBreak:MiningRiseDust(self) end
		end
		local f = age / RISE_TIME
		local ease = 1 - (1 - f) ^ 3
		local height = (self:OBBMaxs().z - self:OBBMins().z) * self:GetModelScale()
		self:SetRenderOrigin(self:GetPos() - Vector(0, 0, height * (1 - ease)))
	end

	local sinceHit = self.JBSquashAt and (now - self.JBSquashAt) or SQUASH_TIME
	if sinceHit < SQUASH_TIME then
		-- squash (flat and wide) then stretch, fading out
		local f = sinceHit / SQUASH_TIME
		local s = SQUASH_AMOUNT * math.sin(f * math.pi * 2) * (1 - f)
		local m = Matrix()
		m:Scale(Vector(1 + s, 1 + s, 1 - s * 1.4))
		self:EnableMatrix("RenderMultiply", m)
		self.JBMatrixOn = true
	elseif self.JBMatrixOn then
		self:DisableMatrix("RenderMultiply")
		self.JBMatrixOn = false
	end

	self:DrawModel()

	if rising then self:SetRenderOrigin() end
end


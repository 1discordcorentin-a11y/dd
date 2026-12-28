-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/duel/shared/sh_main.lua
local CFG = Aeris.Duel.Config

Aeris.Duel.STATES = {
	None = 0,
	Countdown = 1,
	Fight = 2,
	Result = 3,
}

Aeris.Duel.ENDINGS = {
	Knockout = 1,
	Forfeit = 2,
	Exit = 3,
	Disconnect = 4,
	Character = 5,
	Timeout = 6,
	Unavailable = 7,
}

Aeris.Duel.DRAW = 3

function Aeris.Duel:GetTerrains()
	return CFG.MapTerrains[game.GetMap()] or {}
end

function Aeris.Duel:ToWorld(tTerrain, vOffset)
	return (LocalToWorld(vOffset, angle_zero, tTerrain.pos, tTerrain.ang or angle_zero))
end

function Aeris.Duel:ToLocal(tTerrain, vPos)
	return (WorldToLocal(vPos, angle_zero, tTerrain.pos, tTerrain.ang or angle_zero))
end

function Aeris.Duel:IsInTerrain(iTerrain, vPos, iMargin)
	local tTerrain = self:GetTerrains()[iTerrain]
	if not tTerrain then return false end

	local vDelta = self:ToLocal(tTerrain, vPos)
	if vDelta.z < -CFG.Depth or vDelta.z > CFG.Height then return false end

	iMargin = iMargin or 0

	local vHalf = tTerrain.half or CFG.HalfSize

	return math.abs(vDelta.x) <= vHalf.x + iMargin and math.abs(vDelta.y) <= vHalf.y + iMargin
end

function Aeris.Duel:GetTerrainAt(vPos)
	for iTerrain in ipairs(self:GetTerrains()) do
		if self:IsInTerrain(iTerrain, vPos) then return iTerrain end
	end
end


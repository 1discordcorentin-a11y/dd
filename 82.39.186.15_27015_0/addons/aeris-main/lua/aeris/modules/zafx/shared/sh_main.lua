-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/zafx/shared/sh_main.lua
Aeris.ZaFx = Aeris.ZaFx or {}

local MUZZLE_FORWARD = 0.3
local MUZZLE_UP = 0.6
local PLAYER_CHARGE_TIME = 0.3

Aeris.ZaFx.NetEvent = "Aeris.ZaFx:Event"
Aeris.ZaFx.Events = {
	Start = 0,
	Launch = 1,
	Impact = 2,
	Cancel = 3,
	Untrack = 4
}
Aeris.ZaFx.Results = {
	Fade = 0,
	Wall = 1,
	Hit = 2,
	Touch = 3
}

function Aeris.ZaFx.GetHeight(eEnt)
	local _, vMaxs = eEnt:GetModelBounds()

	return vMaxs.z * eEnt:GetModelScale()
end

function Aeris.ZaFx.GetChargeTime(eCaster, tAttack)
	if not eCaster:IsPlayer() then return tAttack.ChargeTime end

	return math.min(tAttack.ChargeTime, tAttack.PlayerChargeTime or PLAYER_CHARGE_TIME)
end

function Aeris.ZaFx.GetMuzzleOffset(eEnt)
	local nHeight = Aeris.ZaFx.GetHeight(eEnt)

	return Vector(nHeight * MUZZLE_FORWARD, 0, nHeight * MUZZLE_UP)
end


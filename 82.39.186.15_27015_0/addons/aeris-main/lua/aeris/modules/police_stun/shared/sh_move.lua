-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police_stun/shared/sh_move.lua
local CFG = Aeris.PoliceStun.Config

local BLOCKED_BUTTONS = bit.bor(IN_SPEED, IN_JUMP, IN_DUCK, IN_USE, IN_ATTACK, IN_ATTACK2, IN_RELOAD)
local SWIM_LEVEL = 2
local FLOAT_SPEED = 25
local STILL_SPEED = 15

local SEQUENCE_GROUND = "AS_C000_FFF_BCD_Paralysis Retarget"
local SEQUENCE_AIR = "AS_C000_FFF_BCD_ParalysisAir Retarget"
local SEQUENCE_SWIM = "AS_C000_FFF_BCD_ParalysisSwim Retarget"

hook.Add("StartCommand", "aeris/police-stun/block-buttons", function(ply, cmd)
	if not Aeris.PoliceStun.IsParalyzed(ply) then return end

	cmd:RemoveKey(BLOCKED_BUTTONS)

	if Aeris.PoliceStun.IsLocked(ply) then
		cmd:ClearMovement()
	end
end)

hook.Add("SetupMove", "aeris/police-stun/slow", function(ply, mv)
	if not Aeris.PoliceStun.IsParalyzed(ply) then return end

	mv:SetMaxSpeed(mv:GetMaxSpeed() * CFG.SpeedMultiplier)
	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * CFG.SpeedMultiplier)

	if ply:WaterLevel() < SWIM_LEVEL then return end

	local vVelocity = mv:GetVelocity()
	vVelocity.z = math.max(vVelocity.z, FLOAT_SPEED)
	mv:SetVelocity(vVelocity)
end)

local function getParalysisSequence(ply)
	if ply:WaterLevel() >= SWIM_LEVEL then return SEQUENCE_SWIM end

	return ply:IsOnGround() and SEQUENCE_GROUND or SEQUENCE_AIR
end

hook.Add("CalcMainActivity", "aeris/police-stun/animation", function(ply, vVelocity)
	if not Aeris.PoliceStun.IsParalyzed(ply) or ply:GetCharacterType() ~= "trainer" then return end
	if vVelocity:Length2DSqr() > STILL_SPEED * STILL_SPEED and not Aeris.PoliceStun.IsLocked(ply) then return end

	local iSequence = ply:LookupSequence(getParalysisSequence(ply))
	if iSequence < 0 then return end

	return ACT_INVALID, iSequence
end)


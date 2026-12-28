-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rollers/shared/sh_anim.lua
local tConfig = Aeris.Rollers.Config

local MIN_JUMP_DURATION = 0.01
local MAX_JUMP_CYCLE = 0.99

local tSeqCache = {}

local function GetSequences(ply)
	local sModel = ply:GetModel()
	local tSeq = tSeqCache[sModel]
	if tSeq then return tSeq end

	tSeq = {
		glide = ply:LookupSequence(tConfig.AnimGlide),
		idle = ply:LookupSequence(tConfig.AnimIdle),
		sprint = ply:LookupSequence(tConfig.AnimSprint),
		crouch = ply:LookupSequence(tConfig.AnimCrouch),
		jump = ply:LookupSequence(tConfig.AnimJump),
		brake = ply:LookupSequence(tConfig.AnimBrake)
	}
	if tSeq.glide >= 0 and tSeq.idle >= 0 then
		tSeqCache[sModel] = tSeq
	end

	return tSeq
end

local function CanPlayRollerAnim(ply, plyTable)
	if Aeris.Rollers:IsActive(ply) == false then return false end
	if ply:Alive() == false or ply:InVehicle() then return false end
	if ply:GetMoveType() ~= MOVETYPE_WALK or ply:WaterLevel() > 1 then return false end
	if plyTable.seqOverride then return false end
	if ply.GetIsFlying and ply:GetIsFlying() then return false end

	return true
end

local function GetAirAnim(ply, plyTable, tSeq)
	if tSeq.jump < 0 then return end

	local flNow = CurTime()
	plyTable.AerisRollersAirStart = plyTable.AerisRollersAirStart or flNow

	local flDuration = math.max(ply:SequenceDuration(tSeq.jump), MIN_JUMP_DURATION)
	plyTable.AerisRollersCycle = math.min((flNow - plyTable.AerisRollersAirStart) / flDuration, MAX_JUMP_CYCLE)
	plyTable.AerisRollersRate = 0
	plyTable.m_bJumping = false
	plyTable.m_bWasOnGround = false

	return tSeq.jump
end

local function GetGroundAnim(ply, plyTable, tSeq, flSpeed)
	if Aeris.Rollers:IsBraking(ply) then
		plyTable.AerisRollersRate = 1

		if tSeq.brake >= 0 then return tSeq.brake end

		return tSeq.crouch >= 0 and tSeq.crouch or tSeq.idle
	end

	if ply:Crouching() then
		plyTable.AerisRollersRate = 1

		return tSeq.crouch >= 0 and tSeq.crouch or tSeq.idle
	end

	plyTable.AerisRollersRate = 1
	if flSpeed <= tConfig.AnimGlideMinSpeed then return tSeq.idle end

	local flSprintSpeed = ply:GetWalkSpeed() * tConfig.SpeedMultiplier * tConfig.AnimSprintSpeedRatio
	local bSprint = flSpeed > flSprintSpeed or ply:KeyDown(IN_SPEED)
	if bSprint and tSeq.sprint >= 0 then
		local flRate = flSpeed / tConfig.AnimSprintRefSpeed
		plyTable.AerisRollersRate = math.Clamp(flRate, tConfig.AnimSprintMinRate, tConfig.AnimSprintMaxRate)

		return tSeq.sprint
	end

	local flRate = flSpeed / tConfig.AnimGlideRefSpeed
	plyTable.AerisRollersRate = math.Clamp(flRate, tConfig.AnimGlideMinRate, tConfig.AnimGlideMaxRate)

	return tSeq.glide
end

hook.Add("CalcMainActivity", "Aeris.Rollers:Anim", function(ply, vVelocity)
	local plyTable = ply:GetTable()
	plyTable.AerisRollersRate = nil
	plyTable.AerisRollersCycle = nil

	if CanPlayRollerAnim(ply, plyTable) == false then
		plyTable.AerisRollersAirStart = nil

		return
	end

	if ply:KeyDown(IN_WALK) then
		plyTable.AerisRollersAirStart = nil

		return
	end

	local tSeq = GetSequences(ply)
	local iSeq

	if ply:IsOnGround() == false then
		iSeq = GetAirAnim(ply, plyTable, tSeq)
	else
		plyTable.AerisRollersAirStart = nil
		if plyTable.m_bJumping then return end

		iSeq = GetGroundAnim(ply, plyTable, tSeq, vVelocity:Length2D())
		plyTable.m_bWasOnGround = true
		plyTable.m_bWasNoclipping = false
	end

	if not iSeq or iSeq < 0 then
		plyTable.AerisRollersRate = nil
		plyTable.AerisRollersCycle = nil

		return
	end

	return ACT_INVALID, iSeq
end)

hook.Add("UpdateAnimation", "Aeris.Rollers:Anim", function(ply)
	local plyTable = ply:GetTable()
	local flRate = plyTable.AerisRollersRate
	if not flRate then return end

	ply:SetPlaybackRate(flRate)

	local flCycle = plyTable.AerisRollersCycle
	if flCycle then
		ply:SetCycle(flCycle)
	end

	return true
end)


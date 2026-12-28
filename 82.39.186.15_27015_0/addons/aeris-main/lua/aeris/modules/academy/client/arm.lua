-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/client/arm.lua
Aeris.Academy.Arms = {}

local Academy = Aeris.Academy
local Arms = Academy.Arms
local CFG = Academy.Config

local HOLD_TIME = 0.9
local BLEND_SPEED = 7
local FOLLOW_SPEED = 18
local PALM_LENGTH = 5.5
local HAND_BONE = "ValveBiped.Bip01_R_Hand"
local CURL = 28

local writers = {}

local function poseArm(pPlayer)
	local tWriter = writers[pPlayer]
	if not tWriter or tWriter.weight < 0.01 or not Aeris.Healer or not Aeris.Healer.IK then return end

	local IK = Aeris.Healer.IK
	local vForward = -tWriter.ent:GetForward()
	local vPole = -vector_up - pPlayer:GetRight() * -0.6
	local fWeight = tWriter.weight * tWriter.weight * (3 - 2 * tWriter.weight)
	IK:Reach(pPlayer, "R", tWriter.pos - vForward * PALM_LENGTH, fWeight, vPole)
	if fWeight > 0.5 then IK:Curl(pPlayer, "R", CURL) end
end

function Arms:OnStroke(tCanvas, tOp)
	local pPlayer = tOp.author
	if not IsValid(pPlayer) or pPlayer == LocalPlayer() then return end

	local tPoints = tOp.points
	local vTarget = tCanvas:ToWorld(tPoints[#tPoints - 1], tPoints[#tPoints], 1)
	local tWriter = writers[pPlayer]
	if not tWriter then
		tWriter = {weight = 0, pos = vTarget, callback = pPlayer:AddCallback("BuildBonePositions", poseArm)}
		writers[pPlayer] = tWriter
	end

	tWriter.ent, tWriter.target, tWriter.time = tCanvas.ent, vTarget, RealTime()
	tWriter.tool = tOp.kind == Academy.KIND_BRUSH and "brush" or "chalk"
	tWriter.color, tWriter.size = tOp.color, tOp.size
end

hook.Add("Think", "aeris/academy/move-arms", function()
	for pPlayer, tWriter in pairs(writers) do
		if not IsValid(pPlayer) then
			writers[pPlayer] = nil
		else
			local bBusy = IsValid(tWriter.ent) and tWriter.time > RealTime() - HOLD_TIME
			local fStep = math.min(FrameTime() * FOLLOW_SPEED, 1)
			tWriter.weight = math.Approach(tWriter.weight, bBusy and 1 or 0, FrameTime() * BLEND_SPEED)
			tWriter.pos = LerpVector(fStep, tWriter.pos, tWriter.target)
			if not bBusy and tWriter.weight == 0 or not IsValid(tWriter.ent) then
				pPlayer:RemoveCallback("BuildBonePositions", tWriter.callback)
				writers[pPlayer] = nil
			end
		end
	end
end)

hook.Add("PostPlayerDraw", "aeris/academy/draw-held-tool", function(pPlayer)
	local tWriter = writers[pPlayer]
	if not tWriter or tWriter.weight < 0.3 or not IsValid(tWriter.ent) then return end

	local iBone = pPlayer:LookupBone(HAND_BONE)
	local mHand = iBone and pPlayer:GetBoneMatrix(iBone)
	if not mHand then return end

	local vHand = mHand:GetTranslation()
	local bTouching = vHand:Distance(tWriter.pos) < PALM_LENGTH * 2
	local vTip = bTouching and tWriter.pos or vHand + (tWriter.pos - vHand):GetNormalized() * PALM_LENGTH
	Academy:DrawToolModel(tWriter.ent, vTip, tWriter.tool, tWriter.color, tWriter.size)
end)


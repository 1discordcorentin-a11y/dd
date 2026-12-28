-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/client/trainer_actions.lua
local TURN_TIME = 0.12

local isRollRequested = false

local function registerRollBind()
	Aeris.Bind:RegisterAction("aeris_trainer_roll", function()
		if gui.IsGameUIVisible() or vgui.CursorVisible() then return end

		isRollRequested = true
	end)
end

registerRollBind()

hook.Add("CreateMove", "aeris/fight/trainer-roll", function(cmd)
	if not isRollRequested or cmd:CommandNumber() == 0 then return end

	isRollRequested = false
	cmd:AddKey(Aeris.Fight.TrainerRollButton)
end)

net.Receive("Aeris.Fight:TrainerAction", function()
	local ply, id, yaw = Aeris.Fight.ReadTrainerAction()
	if not IsValid(ply) then return end

	local isPredicted = Aeris.Fight.IsPredictedTrainerAction(id) and not game.SinglePlayer()
	if isPredicted and ply == LocalPlayer() then return end

	Aeris.Fight.ShowTrainerAction(ply, id, yaw)
end)

local function getBaseYaw(ply, plyTable)
	local now = UnPredictedCurTime()
	if plyTable.AerisBaseYawTime ~= now then
		plyTable.AerisBaseYaw, plyTable.AerisBaseYawTime = ply:GetRenderAngles().y, now
	end

	return plyTable.AerisBaseYaw
end

local function getActionTurn(anim, baseYaw, turn)
	if not anim or not anim.yaw then return turn end

	local elapsed = UnPredictedCurTime() - anim.start
	local remaining = anim.action.lock - elapsed
	if remaining <= 0 then return turn end

	local weight = math.Clamp(math.min(elapsed, remaining) / TURN_TIME, 0, 1)

	return turn + math.AngleDifference(anim.yaw, baseYaw + turn) * weight
end

hook.Add("PrePlayerDraw", "aeris/fight/trainer-action-yaw", function(ply)
	local plyTable = ply:GetTable()
	local frame = FrameNumber()
	if plyTable.AerisTurnFrame == frame then return end

	plyTable.AerisTurnFrame = frame
	local baseYaw = getBaseYaw(ply, plyTable)
	local turn = getActionTurn(plyTable.AerisActionAnim, baseYaw, Aeris.Fight.GetTrainerTurn(plyTable))
	if turn == 0 then return end

	ply:SetRenderAngles(Angle(0, baseYaw + turn, 0))
	ply:InvalidateBoneCache()
	ply:SetupBones()
end)


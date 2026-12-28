-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/client/target_lock.lua
local CFG = Aeris.Fight.Config.Lock
local NET_LOCK = "Aeris.Fight:Lock"
local COUNT_BITS = 3
local MAX_PITCH = 80
local MARKER_MIN, MARKER_MAX = 54, 130
local MARKER_RATIO = 0.55
local APPEAR_TIME = 0.18
local APPEAR_SCALE = 1.8
local SPIN_SPEED = 1.4
local DOT_COUNT = 4
local DOT_SIZE = 11
local HIDDEN_ALPHA = 0.4
local COLOR_INK = Color(11, 34, 82, 255 * 0.35)

local lockedAt = 0
local mouseMovedAt = 0

net.Receive(NET_LOCK, function()
	local target = net.ReadEntity()
	LocalPlayer().AerisLockTarget = IsValid(target) and target or nil
	lockedAt = RealTime()
end)

local function getAngleTo(eye, aim, target)
	local path = target:WorldSpaceCenter() - eye
	local distance = path:Length()
	local size = math.deg(math.atan2(target:BoundingRadius() / 2, distance))

	return math.deg(math.acos(math.Clamp(aim:Dot(path / distance), -1, 1))) - size
end

local function getCandidates(ply)
	local eye, aim = ply:GetShootPos(), ply:GetAimVector()
	local candidates = {}
	for _, target in ipairs(Aeris.Fight.GetTargets()) do
		if target == ply or target:IsDormant() or not target:Alive() or Aeris.Fight.IsUntouchable(target) then continue end
		if not Aeris.Fight.IsWithinReach(ply, target, CFG.Range) then continue end

		local angle = getAngleTo(eye, aim, target)
		if angle <= CFG.Cone then candidates[#candidates + 1] = {entity = target, angle = angle} end
	end
	table.SortByMember(candidates, "angle", true)

	return candidates
end

function Aeris.Fight.RequestLock()
	local ply = LocalPlayer()
	local candidates = getCandidates(ply)
	local count = math.min(#candidates, CFG.MaxCandidates)
	if count == 0 and not Aeris.Fight.GetLockedTarget(ply) then return end

	net.Start(NET_LOCK)
	net.WriteUInt(count, COUNT_BITS)
	for i = 1, count do
		net.WriteEntity(candidates[i].entity)
	end
	net.SendToServer()
end

local function isLookingAround(cmd)
	if cmd:GetMouseX() ~= 0 or cmd:GetMouseY() ~= 0 then mouseMovedAt = RealTime() end

	return RealTime() - mouseMovedAt < CFG.CameraMouseDelay
end

hook.Add("CreateMove", "aeris/fight/follow-lock", function(cmd)
	local ply = LocalPlayer()
	local target = Aeris.Fight.GetLockedTarget(ply)
	if not target or target:IsDormant() or ply.AerisSpinView or ply.forcedViewAngle then return end

	local path = target:WorldSpaceCenter() - ply:GetShootPos()
	if path:Length2D() < CFG.CameraMinDistance then return end

	local view, wanted = cmd:GetViewAngles(), path:Angle()
	local pitch, yaw = math.AngleDifference(wanted.p, view.p), math.AngleDifference(wanted.y, view.y)
	local gap = math.sqrt(pitch ^ 2 + yaw ^ 2)
	local excess = gap - CFG.CameraDeadZone
	if excess <= 0 then return end

	local speed = math.min(excess * CFG.CameraSpeed, CFG.CameraMaxTurn)
	if isLookingAround(cmd) then speed = speed * CFG.CameraMouseRatio end

	local step = math.min(speed * RealFrameTime(), excess) / gap
	view.p = math.Clamp(view.p + pitch * step, -MAX_PITCH, MAX_PITCH)
	view.y = view.y + yaw * step
	cmd:SetViewAngles(view)
end)

local function getMarkerSize(target)
	local feet = target:GetPos()
	local head = feet + Vector(0, 0, Aeris.ZaFx.GetHeight(target))
	local height = math.abs(head:ToScreen().y - feet:ToScreen().y)

	return math.Clamp(height * MARKER_RATIO, RY(MARKER_MIN), RY(MARKER_MAX))
end

local function drawMarker(RNDX, x, y, size)
	local colors = Aeris.HUD.Colors
	RNDX.DrawCircleOutlined(x, y, size + RY(6), COLOR_INK, RY(8))
	RNDX.DrawCircleOutlined(x, y, size, color_white, RY(3))

	local spin = RealTime() * SPIN_SPEED
	local dot = RY(DOT_SIZE)
	for i = 1, DOT_COUNT do
		local angle = spin + i * math.pi * 2 / DOT_COUNT
		local dotX, dotY = x + math.cos(angle) * size / 2, y + math.sin(angle) * size / 2
		RNDX.DrawCircle(dotX, dotY, dot + RY(4), color_white)
		RNDX.DrawCircle(dotX, dotY, dot, colors.Brand)
	end
end

hook.Add("HUDPaint", "aeris/fight/lock-marker", function()
	local RNDX = Argon.RNDX
	local ply = LocalPlayer()
	local target = Aeris.Fight.GetLockedTarget(ply)
	if not RNDX or not target or target:IsDormant() or not Aeris.HUD.ShouldDraw() then return end

	local screen = (Aeris.Bones:GetBodyPos(target) or target:WorldSpaceCenter()):ToScreen()
	if not screen.visible then return end

	local appear = math.Clamp((RealTime() - lockedAt) / APPEAR_TIME, 0, 1)
	local alpha = Aeris.Fight.IsBehindWall(ply, target) and HIDDEN_ALPHA or 1
	surface.SetAlphaMultiplier(appear * alpha)
	drawMarker(RNDX, screen.x, screen.y, getMarkerSize(target) * Lerp(appear, APPEAR_SCALE, 1))
	surface.SetAlphaMultiplier(1)
end)


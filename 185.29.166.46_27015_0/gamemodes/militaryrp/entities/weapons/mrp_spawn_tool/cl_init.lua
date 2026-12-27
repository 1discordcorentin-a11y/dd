-- oink.industries
-- lua source: gamemodes/militaryrp/entities/weapons/mrp_spawn_tool/cl_init.lua
include("shared.lua")

local Spawns = ParadoxMRP.Spawns
local UI = Paradox.UI
local R = UI.Renderer
local MRPUI = ParadoxMRP.UI

local RENDER_HOOK_ID = "ParadoxMRP:SpawnTool3D"
local BIND_HOOK_ID = "ParadoxMRP:SpawnToolWheel"
local KEY_HOOK_ID = "ParadoxMRP:SpawnToolKeys"

local MAX_RENDER_DIST_SQR = 3500 * 3500
local AIM_BASE_DIST_SQR = 44 * 44
local AIM_RAY_DIST_SQR = 28 * 28
local RING_SEGMENTS = 24
local RING_RADIUS = 18
local ARROW_LENGTH = 34
local ARROW_WING = 10
local HUD_CONTROLS_HINT = "Clic G : Placer · Clic D : Menu · R : Supprimer visé · "
	.. "Shift+Molette / +/- : ±15° · Alt : Regard"

local colHudBg = Color(14, 20, 27, 238)
local colHudBorder = Color(54, 68, 82, 240)
local colHudText = Color(242, 246, 249, 255)
local colHudMuted = Color(172, 188, 202, 255)
local colHudGold = Color(222, 197, 139, 255)
local colHudGreen = Color(87, 220, 171, 255)
local colHudRed = Color(228, 86, 86, 255)
local colLabelBg = Color(14, 20, 27, 224)
local colGhostValid = Color(87, 220, 171, 235)
local colGhostInvalid = Color(228, 86, 86, 235)
local colAimHighlight = Color(245, 92, 92, 255)

local ringUnit = {}

for i = 0, RING_SEGMENTS do
	local a = (i / RING_SEGMENTS) * math.pi * 2
	ringUnit[i + 1] = {math.cos(a), math.sin(a)}
end

local tmpAimFilter = {}
local tmpAimRes = {}
local tmpAimSpec = {
	start = Vector(0, 0, 0),
	endpos = Vector(0, 0, 0),
	filter = tmpAimFilter,
	output = tmpAimRes,
}

local tmpHullPos = Vector(0, 0, 0)
local tmpHullRes = {}
local tmpHullSpec = {
	start = tmpHullPos,
	endpos = tmpHullPos,
	mins = Spawns.HULL_MINS,
	maxs = Spawns.HULL_MAXS,
	mask = MASK_PLAYERSOLID,
	output = tmpHullRes,
}

local frameCache = {
	num = -1,
	eyeX = 0,
	eyeY = 0,
	eyeZ = 0,
	fwdX = 0,
	fwdY = 0,
	fwdZ = 0,
	eyeYaw = 0,
	tr = tmpAimRes,
	aimed = nil,
	hullChecked = false,
	hullClear = false,
}

local tmpV1 = Vector(0, 0, 0)
local tmpV2 = Vector(0, 0, 0)
local tmpV3 = Vector(0, 0, 0)
local tmpV4 = Vector(0, 0, 0)
local tmpAngZero = Angle(0, 0, 0)

local hooksActive = false
local lastReloadAt = 0

local hudCache = {
	ver = -1,
	scopeType = 0,
	scopeKey = "",
	yawDeg = -1,
	usePlayerYaw = false,
	label = "",
	headerLine = "",
	yawLine = "",
	yawLineBlocked = "",
	countBadge = "",
	accentCol = colHudGold,
}

local function syncHudPalette()
	local colors = UI and UI.Theme and UI.Theme.colors
	if not istable(colors) then return end

	if colors.window then
		colHudBg.r, colHudBg.g, colHudBg.b = colors.window.r, colors.window.g, colors.window.b
		colLabelBg.r, colLabelBg.g, colLabelBg.b = colors.window.r, colors.window.g, colors.window.b
	end

	if colors.border then
		colHudBorder.r, colHudBorder.g, colHudBorder.b = colors.border.r, colors.border.g, colors.border.b
	end

	if colors.gold then
		colHudGold.r, colHudGold.g, colHudGold.b = colors.gold.r, colors.gold.g, colors.gold.b
	end
end

syncHudPalette()
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:SpawnToolPalette", syncHudPalette)
hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:SpawnToolTheme", syncHudPalette)

local function showFeedback(ok, message)
	if not isstring(message) or message == "" then return end

	if ParadoxMRP.Toast then
		ParadoxMRP.Toast(message, ok and "success" or "error", 4, "Outil Spawns", "spawn_tool")

		return
	end

	chat.AddText(ok and colHudGreen or colHudRed, "[OUTIL SPAWNS] ", colHudText, message)
end

local function isHoldingTool(ply)
	if not IsValid(ply) then return false end

	local wep = ply:GetActiveWeapon()

	return IsValid(wep) and wep:GetClass() == "mrp_spawn_tool"
end

local function isLocalOwner(self)
	local owner = self:GetOwner()

	return IsValid(owner) and owner == LocalPlayer()
end

local function findAimedSpawn(fc)
	local eyeX, eyeY, eyeZ = fc.eyeX, fc.eyeY, fc.eyeZ
	local fwdX, fwdY, fwdZ = fc.fwdX, fc.fwdY, fc.fwdZ
	local hitPos = fc.tr.HitPos
	local points = Spawns.Points
	local bestPoint = nil
	local bestDistSqr = Spawns.MAX_PLACE_DIST_SQR

	for i = 1, #points do
		local pt = points[i]
		local px, py, pz = pt.pos.x, pt.pos.y, pt.pos.z
		local ex, ey, ez = px - eyeX, py - eyeY, (pz + 36) - eyeZ
		local eyeDistSqr = ex * ex + ey * ey + ez * ez

		if eyeDistSqr <= bestDistSqr then
			local proj = ex * fwdX + ey * fwdY + ez * fwdZ
			local hitRay = false

			if proj > 0 and proj <= Spawns.MAX_PLACE_DIST then
				local rx = ex - fwdX * proj
				local ry = ey - fwdY * proj
				local rz = ez - fwdZ * proj
				hitRay = (rx * rx + ry * ry + rz * rz) <= AIM_RAY_DIST_SQR
			end

			local hitBase = false

			if hitPos then
				local bx, by, bz = px - hitPos.x, py - hitPos.y, pz - hitPos.z
				hitBase = (bx * bx + by * by + bz * bz) <= AIM_BASE_DIST_SQR
			end

			if hitRay or hitBase then
				bestDistSqr = eyeDistSqr
				bestPoint = pt
			end
		end
	end

	return bestPoint
end

local function updateFrameCache(ply, force)
	local fn = FrameNumber()
	if not force and frameCache.num == fn then return frameCache end

	local eye = ply:EyePos()
	local fwd = ply:GetAimVector()

	frameCache.num = fn
	frameCache.eyeX, frameCache.eyeY, frameCache.eyeZ = eye.x, eye.y, eye.z
	frameCache.fwdX, frameCache.fwdY, frameCache.fwdZ = fwd.x, fwd.y, fwd.z

	if (fwd.x * fwd.x + fwd.y * fwd.y) > 0.0001 then
		frameCache.eyeYaw = math.deg(math.atan2(fwd.y, fwd.x))
	else
		frameCache.eyeYaw = ply:EyeAngles().y
	end

	tmpAimSpec.start.x, tmpAimSpec.start.y, tmpAimSpec.start.z = eye.x, eye.y, eye.z
	tmpAimSpec.endpos.x = eye.x + fwd.x * Spawns.MAX_PLACE_DIST
	tmpAimSpec.endpos.y = eye.y + fwd.y * Spawns.MAX_PLACE_DIST
	tmpAimSpec.endpos.z = eye.z + fwd.z * Spawns.MAX_PLACE_DIST
	tmpAimFilter[1] = ply
	util.TraceLine(tmpAimSpec)

	frameCache.aimed = findAimedSpawn(frameCache)
	frameCache.hullChecked = false
	frameCache.hullClear = false

	return frameCache
end

local function getActiveYaw(fc)
	local st = Spawns.ToolState

	if st.usePlayerYaw then
		return Spawns.NormalizeYaw(fc.eyeYaw) or 0
	end

	return Spawns.NormalizeYaw(st.yaw) or 0
end

local function isFrameHullClear(ply, fc)
	if fc.hullChecked then return fc.hullClear end

	local pos = fc.tr.HitPos
	tmpHullPos.x = pos.x
	tmpHullPos.y = pos.y
	tmpHullPos.z = pos.z + Spawns.SPAWN_Z_OFFSET
	tmpHullSpec.filter = ply
	util.TraceHull(tmpHullSpec)

	fc.hullChecked = true
	fc.hullClear = not tmpHullRes.Hit and not tmpHullRes.StartSolid and not tmpHullRes.AllSolid

	return fc.hullClear
end

local function drawGroundRingAndArrow(px, py, pz, yawDeg, col)
	local zRing = pz + 2

	for i = 1, RING_SEGMENTS do
		local u1 = ringUnit[i]
		local u2 = ringUnit[i + 1]
		tmpV1.x, tmpV1.y, tmpV1.z = px + u1[1] * RING_RADIUS, py + u1[2] * RING_RADIUS, zRing
		tmpV2.x, tmpV2.y, tmpV2.z = px + u2[1] * RING_RADIUS, py + u2[2] * RING_RADIUS, zRing
		render.DrawLine(tmpV1, tmpV2, col, true)
	end

	local rad = math.rad(yawDeg)
	local fx, fy = math.cos(rad), math.sin(rad)
	local rx, ry = -fy, fx

	tmpV1.x, tmpV1.y, tmpV1.z = px, py, zRing + 2
	tmpV2.x, tmpV2.y, tmpV2.z = px + fx * ARROW_LENGTH, py + fy * ARROW_LENGTH, zRing + 2
	render.DrawLine(tmpV1, tmpV2, col, true)

	tmpV3.x = tmpV2.x - fx * ARROW_WING + rx * (ARROW_WING * 0.65)
	tmpV3.y = tmpV2.y - fy * ARROW_WING + ry * (ARROW_WING * 0.65)
	tmpV3.z = zRing + 2
	render.DrawLine(tmpV2, tmpV3, col, true)

	tmpV4.x = tmpV2.x - fx * ARROW_WING - rx * (ARROW_WING * 0.65)
	tmpV4.y = tmpV2.y - fy * ARROW_WING - ry * (ARROW_WING * 0.65)
	tmpV4.z = zRing + 2
	render.DrawLine(tmpV2, tmpV4, col, true)
end

local function drawSpawnMarker3D(px, py, pz, yawDeg, col, drawBox)
	drawGroundRingAndArrow(px, py, pz, yawDeg, col)

	if drawBox then
		tmpV1.x, tmpV1.y, tmpV1.z = px, py, pz + Spawns.SPAWN_Z_OFFSET
		render.DrawWireframeBox(tmpV1, tmpAngZero, Spawns.HULL_MINS, Spawns.HULL_MAXS, col, true)
	end
end

local function adjustManualYaw(ply, delta)
	local st = Spawns.ToolState

	if st.usePlayerYaw then
		local cur = Spawns.NormalizeYaw(ply:EyeAngles().y) or 0
		local snapped = math.floor(cur / Spawns.YAW_STEP + 0.5) * Spawns.YAW_STEP
		st.yaw = Spawns.NormalizeYaw(snapped + delta) or 0
		st.usePlayerYaw = false
	else
		st.yaw = Spawns.NormalizeYaw((st.yaw or 0) + delta) or 0
	end

	surface.PlaySound("ui/buttonrollover.wav")
end

local function cleanupToolHooks()
	if not hooksActive then return end

	hook.Remove("PostDrawTranslucentRenderables", RENDER_HOOK_ID)
	hook.Remove("PlayerBindPress", BIND_HOOK_ID)
	hook.Remove("PlayerButtonDown", KEY_HOOK_ID)
	hooksActive = false
end

local function installToolHooks()
	if hooksActive then return end

	hooksActive = true

	hook.Add("PostDrawTranslucentRenderables", RENDER_HOOK_ID, function(isDepth, isSkybox)
		if isDepth or isSkybox then return end

		local ply = LocalPlayer()

		if not isHoldingTool(ply) or not ply:Alive() then
			cleanupToolHooks()

			return
		end

		local fc = updateFrameCache(ply, false)
		local tr = fc.tr
		local aimed = fc.aimed
		local eyeX, eyeY, eyeZ = fc.eyeX, fc.eyeY, fc.eyeZ
		local points = Spawns.Points

		render.SetColorMaterial()

		for i = 1, #points do
			local pt = points[i]
			local dx = pt.pos.x - eyeX
			local dy = pt.pos.y - eyeY
			local dz = pt.pos.z - eyeZ

			if (dx * dx + dy * dy + dz * dz) <= MAX_RENDER_DIST_SQR then
				local isAimed = pt == aimed
				local col = isAimed and colAimHighlight
					or (Spawns.ScopeColors[pt.scopeType] or colHudGold)
				drawSpawnMarker3D(pt.pos.x, pt.pos.y, pt.pos.z, pt.yaw, col, true)
			end
		end

		if aimed or not tr.Hit or tr.HitSky or tr.HitNormal.z <= 0.5 then return end

		local clear = isFrameHullClear(ply, fc)
		local ghostCol = clear and colGhostValid or colGhostInvalid
		drawSpawnMarker3D(tr.HitPos.x, tr.HitPos.y, tr.HitPos.z, getActiveYaw(fc), ghostCol, true)
	end)

	hook.Add("PlayerBindPress", BIND_HOOK_ID, function(ply, bind, pressed)
		if not pressed or vgui.CursorVisible() then return end
		if not isHoldingTool(ply) or not ply:KeyDown(IN_SPEED) then return end
		if bind ~= "invprev" and bind ~= "invnext" then return end

		adjustManualYaw(ply, bind == "invprev" and Spawns.YAW_STEP or -Spawns.YAW_STEP)

		return true
	end, HOOK_HIGH)

	hook.Add("PlayerButtonDown", KEY_HOOK_ID, function(ply, button)
		if not IsFirstTimePredicted() or vgui.CursorVisible() then return end
		if not isHoldingTool(ply) then return end

		if button == KEY_LALT or button == KEY_RALT then
			local st = Spawns.ToolState
			st.usePlayerYaw = not st.usePlayerYaw
			surface.PlaySound("buttons/lightswitch2.wav")

			return
		end

		local isPlus = button == KEY_PAD_PLUS or button == KEY_EQUAL
		local isMinus = button == KEY_PAD_MINUS or button == KEY_MINUS
		if not isPlus and not isMinus then return end

		adjustManualYaw(ply, isPlus and Spawns.YAW_STEP or -Spawns.YAW_STEP)
	end)
end

local function ensurePointLabelCache(pt, fontMeta)
	if pt._hudVer == Spawns.Version and pt._hudTitle then return end

	local meta = Spawns.ResolveScopeMeta(pt.scopeType, pt.scopeKey)
	pt._hudVer = Spawns.Version
	pt._hudTitle = "[" .. meta.badge .. "] " .. meta.label .. " · #" .. pt.id
	pt._hudSub = pt.label ~= "" and pt.label or (Spawns.FormatYawDeg(pt.yaw) .. "°")
	pt._hudAimPrompt = "Point visé : #" .. pt.id .. " · Appuyez sur [R] pour supprimer"
	pt._hudStripeCol = meta.color or colHudGold
	pt._hudScopeCol = meta.scopeColor or colHudGold

	surface.SetFont(fontMeta)
	local tw = surface.GetTextSize(pt._hudTitle)
	local sw = surface.GetTextSize(pt._hudSub)
	pt._hudW = math.max(tw, sw, 128) + 22
end

local function updateHudTextCache(fc)
	local st = Spawns.ToolState
	local yawDeg = Spawns.FormatYawDeg(getActiveYaw(fc))

	if hudCache.ver == Spawns.Version
		and hudCache.scopeType == st.scopeType
		and hudCache.scopeKey == st.scopeKey
		and hudCache.yawDeg == yawDeg
		and hudCache.usePlayerYaw == st.usePlayerYaw
		and hudCache.label == st.label then
		return
	end

	local meta = Spawns.ResolveScopeMeta(st.scopeType, st.scopeKey)
	local count = Spawns.GetCountForScope(st.scopeType, st.scopeKey)

	hudCache.ver = Spawns.Version
	hudCache.scopeType = st.scopeType
	hudCache.scopeKey = st.scopeKey
	hudCache.yawDeg = yawDeg
	hudCache.usePlayerYaw = st.usePlayerYaw
	hudCache.label = st.label
	hudCache.accentCol = meta.color or colHudGold
	hudCache.headerLine = "OUTIL SPAWNS · [" .. meta.badge .. "] " .. meta.label
	hudCache.countBadge = "[" .. count .. "] · Carte : " .. #Spawns.Points .. "/" .. Spawns.MAX_SPAWNS_PER_MAP

	local modeTag = st.usePlayerYaw and "Regard" or "Manuel"
	local lblPart = st.label ~= "" and (" · Libellé : " .. st.label) or ""
	hudCache.yawLine = "Yaw : " .. yawDeg .. "° (" .. modeTag .. ")" .. lblPart
	hudCache.yawLineBlocked = hudCache.yawLine .. " · Zone bloquée"
end

local function drawPointLabels(fc, aimed, fontMeta, fontSmall, sw, sh)
	local eyeX, eyeY, eyeZ = fc.eyeX, fc.eyeY, fc.eyeZ
	local points = Spawns.Points

	for i = 1, #points do
		local pt = points[i]
		local dx = pt.pos.x - eyeX
		local dy = pt.pos.y - eyeY
		local dz = pt.pos.z - eyeZ

		if (dx * dx + dy * dy + dz * dz) <= MAX_RENDER_DIST_SQR then
			tmpV1.x, tmpV1.y, tmpV1.z = pt.pos.x, pt.pos.y, pt.pos.z + 82
			local screen = tmpV1:ToScreen()

			if screen.visible and screen.x > -100 and screen.x < sw + 100
				and screen.y > -50 and screen.y < sh + 50 then
				ensurePointLabelCache(pt, fontMeta)

				local isAimed = pt == aimed
				local borderCol = isAimed and colAimHighlight or pt._hudScopeCol
				local tw = pt._hudW
				local lx = math.floor(screen.x - tw * 0.5)
				local ly = math.floor(screen.y - 36)

				R.Rect(lx, ly, tw, 36, 0, colLabelBg)
				R.Outline(lx, ly, tw, 36, 0, borderCol, isAimed and 2 or 1)
				R.Rect(lx, ly, 3, 36, 0, pt._hudStripeCol)

				draw.SimpleText(pt._hudTitle, fontMeta, screen.x + 1, ly + 10,
					colHudText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(isAimed and "[R] Supprimer ce point" or pt._hudSub,
					fontSmall, screen.x + 1, ly + 25,
					isAimed and colAimHighlight or borderCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end
end

function SWEP:DrawHUD()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	installToolHooks()
	Spawns.EnsureSelectedScope()

	local fc = updateFrameCache(ply, false)
	local tr = fc.tr
	local aimed = fc.aimed
	local fontTitle = MRPUI.Font("action")
	local fontMeta = MRPUI.Font("meta")
	local fontSmall = MRPUI.Font("meta12")
	local sw, sh = ScrW(), ScrH()

	drawPointLabels(fc, aimed, fontMeta, fontSmall, sw, sh)

	if Spawns.IsMenuOpen() then return end

	updateHudTextCache(fc)

	local u = UI.Scale
	local bw = u(620)
	local bh = u(96)
	local bx = math.floor((sw - bw) * 0.5)
	local by = sh - bh - u(104)

	R.Rect(bx, by, bw, bh, 0, colHudBg)
	R.Outline(bx, by, bw, bh, 0, colHudBorder, 1)
	R.Rect(bx, by, u(4), bh, 0, hudCache.accentCol)

	draw.SimpleText(hudCache.headerLine, fontTitle, bx + u(16), by + u(11),
		colHudText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(hudCache.countBadge, fontSmall, bx + bw - u(14), by + u(15),
		colHudGold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	local statusText = hudCache.yawLine
	local statusCol = colHudGreen

	if aimed then
		ensurePointLabelCache(aimed, fontMeta)
		statusText = aimed._hudAimPrompt
		statusCol = colAimHighlight
	elseif not tr.Hit or tr.HitSky or tr.HitNormal.z <= 0.5 then
		statusCol = colHudMuted
	elseif not isFrameHullClear(ply, fc) then
		statusText = hudCache.yawLineBlocked
		statusCol = colHudRed
	end

	draw.SimpleText(statusText, fontMeta, bx + u(16), by + u(42),
		statusCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(HUD_CONTROLS_HINT, fontSmall, bx + u(16), by + u(68),
		colHudMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

function SWEP:OnToolPrimary()
	local ply = LocalPlayer()
	if not IsValid(ply) or not Spawns.CanManage(ply) then
		showFeedback(false, "Permission " .. Spawns.PRIVILEGE .. " requise.")

		return
	end

	if not Spawns.EnsureSelectedScope() then
		showFeedback(false, "Sélectionnez une faction, un régiment ou un métier (Clic D).")
		Spawns.OpenMenu()

		return
	end

	local fc = updateFrameCache(ply, true)
	local tr = fc.tr

	if not tr.Hit or tr.HitSky then
		showFeedback(false, "Visez une surface au sol.")

		return
	end

	if tr.HitNormal.z <= 0.5 then
		showFeedback(false, "Surface trop inclinée pour un point d'apparition.")

		return
	end

	if not isFrameHullClear(ply, fc) then
		showFeedback(false, "Emplacement bloqué : espace libre 32×72 u requis.")

		return
	end

	local st = Spawns.ToolState
	Spawns.SendAdd(st.scopeType, st.scopeKey, tr.HitPos, getActiveYaw(fc), st.label)
end

function SWEP:OnToolSecondary()
	local ply = LocalPlayer()
	if not IsValid(ply) or not Spawns.CanManage(ply) then
		showFeedback(false, "Permission " .. Spawns.PRIVILEGE .. " requise.")

		return
	end

	Spawns.OpenMenu()
end

function SWEP:OnToolReload()
	local now = CurTime()
	if now < lastReloadAt then return end

	lastReloadAt = now + 0.35

	local ply = LocalPlayer()
	if not IsValid(ply) or not Spawns.CanManage(ply) then
		showFeedback(false, "Permission " .. Spawns.PRIVILEGE .. " requise.")

		return
	end

	local fc = updateFrameCache(ply, true)
	local aimed = fc.aimed

	if not aimed then
		showFeedback(false, "Visez un point d'apparition pour le supprimer (ou Clic D pour la liste).")

		return
	end

	Spawns.SendDelete(aimed.id)
end

function SWEP:Deploy()
	if not isLocalOwner(self) then return true end

	installToolHooks()
	Spawns.EnsureSelectedScope()
	Spawns.RequestSync(false)

	return true
end

function SWEP:Holster()
	if isLocalOwner(self) then
		cleanupToolHooks()
	end

	return true
end

function SWEP:OnRemove()
	if isLocalOwner(self) then
		cleanupToolHooks()
	end
end

function SWEP:PrimaryAttack()
	if not IsFirstTimePredicted() then return end

	self:SetNextPrimaryFire(CurTime() + 0.25)

	if not game.SinglePlayer() then
		self:OnToolPrimary()
	end
end

function SWEP:SecondaryAttack()
	if not IsFirstTimePredicted() then return end

	self:SetNextSecondaryFire(CurTime() + 0.25)

	if not game.SinglePlayer() then
		self:OnToolSecondary()
	end
end

function SWEP:Reload()
	if not IsFirstTimePredicted() then return end

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:KeyPressed(IN_RELOAD) then return end

	if not game.SinglePlayer() then
		self:OnToolReload()
	end
end


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/houses/client/cl_furniture_place.lua
local FURN = Aeris.Houses.Furniture
local CFG = FURN.Config

local FURNITURE_CLASS = "ent_aeris_furniture"
local CLIENT_TOLERANCE = 1
local ROTATE_STEP = 15
local ROTATE_FINE_STEP = 2
local TILT_STEP = 15
local LIFT_STEP = 2
local HALF_TURN = 180
local FULL_TURN = 360
local GHOST_LERP_SPEED = 18
local GHOST_ALPHA = 0.55
local WALL_MAX_NZ = 0.3
local FLOOR_MIN_NZ = 0.7
local GRAB_COOLDOWN = 0.3
local MOVE_BIND = "aeris_furniture_move_key"
local KEY_RELEASE_DELAY = 0.3
local VECTOR_UP = Vector(0, 0, 1)
local VECTOR_DROP = Vector(0, 0, 2000)
local BLOCKED_KEYS = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_USE, IN_DUCK)
local TICK_SOUND = "buttons/lightswitch2.wav"
local DENY_SOUND = "buttons/button10.wav"

local COLOR_VALID = Color(110, 230, 150)
local COLOR_INVALID = Color(240, 90, 90)
local COLOR_HALO = Color(92, 177, 253)
local COLOR_DIAL = Color(28, 123, 236, 64)

local HUD_BOTTOM = 40
local HUD_PAD = 20
local HUD_RADIUS = 22
local HUD_SLIDE = 0.35
local HEADER_H = 60
local MODES_H = 44
local ACTIONS_H = 32
local SECTION_GAP = 14
local KEY_H = 28
local KEY_PAD = 16
local LABEL_GAP = 8
local ACTION_GAP = 28
local MODE_PAD = 14
local MOUSE_W = 20
local MOUSE_BUTTON_RATIO = 0.45
local LOOK_OFFSET = 60
local LOOK_H = 52

local ACTIONS = {
	{mouse = "left", label = "Poser"},
	{mouse = "right", label = "Annuler"},
	{key = "R", label = "Réinitialiser"}
}
local ACTIONS_MOVING = table.Copy(ACTIONS)
table.insert(ACTIONS_MOVING, {key = "G", label = "Ranger"})

local MODES = {
	{id = "yaw", label = "Tourner"},
	{id = "fine", key = "Maj", label = "Précis"},
	{id = "pitch", key = "Alt", label = "Incliner"},
	{id = "roll", key = "Alt + Maj", label = "Pencher"},
	{id = "lift", key = "Ctrl", label = "Hauteur"}
}

local tPlacing
local eLookAt
local flNextGrab = 0
local flStoppedAt = 0
local bStashWasDown = false
local tHaloList = {}

function FURN.GetMoveKey()
	local sKey = Aeris.Bind:GetKeyLabel(MOVE_BIND)
	if sKey ~= "" then return sKey end

	sKey = Aeris.Bind:GetKeyLabel(Aeris.Bind:GetSecondaryConVar(MOVE_BIND))

	return sKey ~= "" and sKey or "—"
end

function FURN.IsPlacing()
	return tPlacing ~= nil
end

function FURN.IsUsingKeys()
	return tPlacing ~= nil or RealTime() - flStoppedAt < KEY_RELEASE_DELAY
end

function FURN.StopPlacing()
	if not tPlacing then return end

	if IsValid(tPlacing.ghost) then
		tPlacing.ghost:Remove()
	end

	tPlacing = nil
	flStoppedAt = RealTime()
end

function FURN.CancelPlacing()
	if tPlacing and tPlacing.moving then
		net.Start("Aeris:Houses:Furniture:Release")
		net.SendToServer()
	end

	FURN.StopPlacing()
end

local function GetFacingYaw()
	return math.NormalizeAngle(LocalPlayer():EyeAngles().y + HALF_TURN)
end

local function GetDefaultYaw(tItem)
	local flFront = tItem.front or 0
	if tItem.mount == "wall" then return -flFront end

	return math.NormalizeAngle(math.Round(GetFacingYaw() / ROTATE_STEP) * ROTATE_STEP - flFront)
end

function FURN.StartPlacing(sItemId, eFurniture)
	local tItem = FURN.ById[sItemId]
	if not tItem then return end

	FURN.StopPlacing()

	local eGhost = ClientsideModel(tItem.model, RENDERGROUP_TRANSLUCENT)
	if not IsValid(eGhost) then return end

	eGhost:SetNoDraw(true)
	eGhost:SetSkin(tItem.skin or 0)

	local aStart = IsValid(eFurniture) and eFurniture:GetAngles() or Angle(0, GetDefaultYaw(tItem), 0)
	local tState = {
		item = tItem,
		furniture = eFurniture,
		moving = IsValid(eFurniture),
		ghost = eGhost,
		mins = eGhost:OBBMins() + Vector(0, 0, tItem.sink or 0),
		maxs = eGhost:OBBMaxs(),
		pitch = aStart.p,
		yaw = tItem.mount == "wall" and GetDefaultYaw(tItem) or aStart.y,
		roll = aStart.r,
		lift = 0,
		openedAt = RealTime()
	}
	tState.filter = function(eEnt)
		return eEnt ~= tState.furniture and not eEnt:IsPlayer()
	end

	tPlacing = tState
	surface.PlaySound(TICK_SOUND)
	Aeris.Phone:Stow()
end

local function IsWall(vNormal)
	return math.abs(vNormal.z) < WALL_MAX_NZ
end

local function ComputeAngle(p, tr)
	if p.item.mount ~= "wall" then return Angle(p.pitch, p.yaw, p.roll) end

	local flBase = tr.Hit and IsWall(tr.HitNormal) and tr.HitNormal:Angle().y or GetFacingYaw()

	return Angle(p.pitch, flBase + p.yaw, p.roll)
end

local function KeepsSurface(p, vNormal)
	if vNormal.z >= FLOOR_MIN_NZ then return true end
	if p.item.mount == "wall" then return IsWall(vNormal) end
	if p.item.mount == "ceiling" then return vNormal.z <= -FLOOR_MIN_NZ end

	return false
end

local function DropToFloor(p, vPos, aAng)
	local vCenter = (p.mins + p.maxs) / 2
	vCenter:Rotate(aAng)

	local vStart = vPos + vCenter
	local tr = util.TraceLine({start = vStart, endpos = vStart - VECTOR_DROP, filter = p.filter, mask = MASK_SOLID})
	local vRest = FURN.RestOnSurface(tr.HitPos, VECTOR_UP, p.mins, p.maxs, aAng)

	return Vector(vPos.x, vPos.y, vRest.z)
end

local function GetCenteredHit(p, tr, vNormal, aAng)
	local vCenter = (p.mins + p.maxs) / 2
	vCenter:Rotate(aAng)

	return tr.HitPos - vCenter + vNormal * vCenter:Dot(vNormal)
end

local function ComputeTransform(p, tr)
	local aAng = ComputeAngle(p, tr)
	local vNormal = tr.Hit and tr.HitNormal or VECTOR_UP
	local vHit = GetCenteredHit(p, tr, vNormal, aAng)
	local vPos = FURN.RestOnSurface(vHit, vNormal, p.mins, p.maxs, aAng)

	if not tr.Hit or not KeepsSurface(p, vNormal) then
		vPos = DropToFloor(p, vPos, aAng)
	end

	vPos.z = vPos.z + p.lift

	return vPos, aAng
end

local function Evaluate(p, tRoom, vPos, aAng)
	if not p.moving and FURN.PlacedCount >= CFG.MaxPlaced then return false, "Limite de meubles atteinte" end

	return FURN.CheckPlacement(tRoom, p.mins, p.maxs, vPos, aAng, CLIENT_TOLERANCE)
end

local function ApproachAngle(aFrom, aTo, flFrac)
	return Angle(
		aFrom.p + math.AngleDifference(aTo.p, aFrom.p) * flFrac,
		aFrom.y + math.AngleDifference(aTo.y, aFrom.y) * flFrac,
		aFrom.r + math.AngleDifference(aTo.r, aFrom.r) * flFrac
	)
end

local function UpdatePlacing(p)
	local bLost = not IsValid(p.ghost) or p.moving and not IsValid(p.furniture)
	local _, tRoom = FURN.GetEditableRoom()
	if bLost or not tRoom or not LocalPlayer():Alive() then
		FURN.CancelPlacing()
		return
	end

	local ply = LocalPlayer()
	local vEye = ply:EyePos()
	local tr = util.TraceLine({
		start = vEye,
		endpos = vEye + ply:GetAimVector() * CFG.Reach,
		filter = p.filter,
		mask = MASK_SOLID
	})

	local vPos, aAng = ComputeTransform(p, tr)
	p.pos, p.ang = vPos, aAng
	p.valid, p.reason = Evaluate(p, tRoom, vPos, aAng)

	local flFrac = math.min(FrameTime() * GHOST_LERP_SPEED, 1)
	p.drawPos = p.drawPos and LerpVector(flFrac, p.drawPos, vPos) or vPos
	p.drawAng = p.drawAng and ApproachAngle(p.drawAng, aAng, flFrac) or aAng
end

local function UpdateLookAt()
	eLookAt = nil

	local sHouse = FURN.GetEditableRoom()
	if not sHouse then return end

	local tr = LocalPlayer():GetEyeTrace()
	local eEnt = tr.Entity
	if not IsValid(eEnt) or eEnt:GetClass() ~= FURNITURE_CLASS then return end
	if eEnt:GetHouseId() ~= sHouse or eEnt:GetCarried() then return end
	if tr.StartPos:DistToSqr(tr.HitPos) > CFG.Reach * CFG.Reach then return end

	eLookAt = eEnt
end

local function StepAngle(flAngle, iDir, flStep)
	local flSnapped = iDir > 0
		and math.floor(flAngle / flStep) * flStep + flStep
		or math.ceil(flAngle / flStep) * flStep - flStep

	return math.NormalizeAngle(flSnapped)
end

local function IsAnyKeyDown(iLeft, iRight)
	return input.IsKeyDown(iLeft) or input.IsKeyDown(iRight)
end

local function GetScrollMode()
	if IsAnyKeyDown(KEY_LCONTROL, KEY_RCONTROL) then return "lift" end

	local bShift = IsAnyKeyDown(KEY_LSHIFT, KEY_RSHIFT)
	if IsAnyKeyDown(KEY_LALT, KEY_RALT) then return bShift and "roll" or "pitch" end

	return bShift and "fine" or "yaw"
end

local SCROLL_ACTIONS = {
	yaw = function(p, iDir) p.yaw = StepAngle(p.yaw, iDir, ROTATE_STEP) end,
	fine = function(p, iDir) p.yaw = math.NormalizeAngle(p.yaw + iDir * ROTATE_FINE_STEP) end,
	pitch = function(p, iDir) p.pitch = StepAngle(p.pitch, iDir, TILT_STEP) end,
	roll = function(p, iDir) p.roll = StepAngle(p.roll, iDir, TILT_STEP) end,
	lift = function(p, iDir) p.lift = math.Clamp(p.lift + iDir * LIFT_STEP, 0, CFG.MaxLift) end
}

local function Scroll(iDir)
	SCROLL_ACTIONS[GetScrollMode()](tPlacing, iDir)
	surface.PlaySound(TICK_SOUND)
end

local function Confirm()
	local p = tPlacing
	if not p.valid or not p.pos then
		surface.PlaySound(DENY_SOUND)
		return
	end

	if p.moving then
		net.Start("Aeris:Houses:Furniture:Move")
	else
		net.Start("Aeris:Houses:Furniture:Place")
		net.WriteString(p.item.id)
	end

	net.WriteVector(p.pos)
	net.WriteAngle(p.ang)
	net.SendToServer()

	FURN.StopPlacing()
end

local function Reset()
	local p = tPlacing
	p.pitch, p.roll, p.lift = 0, 0, 0
	p.yaw = GetDefaultYaw(p.item)
	surface.PlaySound(TICK_SOUND)
end

local PLACING_BINDS = {
	["invprev"] = function() Scroll(1) end,
	["invnext"] = function() Scroll(-1) end,
	["+attack"] = Confirm,
	["+attack2"] = FURN.CancelPlacing,
	["+reload"] = Reset,
	["+use"] = function() end
}

hook.Add("PlayerBindPress", "Aeris:Houses:FurnitureInput", function(_, sBind, bPressed)
	if not bPressed or not tPlacing then return end

	local fnAction = PLACING_BINDS[sBind]
	if not fnAction then return end

	fnAction()

	return true
end)

Aeris.Bind:RegisterAction("aeris_furniture_move", function()
	if not IsValid(eLookAt) or flNextGrab > CurTime() then return end

	flNextGrab = CurTime() + GRAB_COOLDOWN
	net.Start("Aeris:Houses:Furniture:Grab")
	net.WriteEntity(eLookAt)
	net.SendToServer()
end)

hook.Add("CreateMove", "Aeris:Houses:FurnitureBlockKeys", function(cmd)
	if not tPlacing then return end

	cmd:RemoveKey(BLOCKED_KEYS)
end)

local function PollStashKey()
	local bDown = input.IsKeyDown(KEY_G) and not vgui.GetKeyboardFocus() and not gui.IsGameUIVisible()
	local bPressed = bDown and not bStashWasDown
	bStashWasDown = bDown
	if not bPressed or not tPlacing.moving then return end

	net.Start("Aeris:Houses:Furniture:Stash")
	net.SendToServer()
	FURN.StopPlacing()
end

hook.Add("Think", "Aeris:Houses:FurniturePlacing", function()
	if not tPlacing then
		UpdateLookAt()
		return
	end

	eLookAt = nil
	UpdatePlacing(tPlacing)
	if tPlacing then
		PollStashKey()
	end
end)

net.Receive("Aeris:Houses:Furniture:Grabbed", function()
	local eFurniture = net.ReadEntity()
	if not IsValid(eFurniture) then return end

	FURN.StartPlacing(eFurniture:GetItemId(), eFurniture)
end)

hook.Add("PostDrawTranslucentRenderables", "Aeris:Houses:FurnitureGhost", function(bDepth, bSkybox)
	local p = tPlacing
	if bDepth or bSkybox or not p or not p.drawPos or not IsValid(p.ghost) then return end

	local cTint = p.valid and COLOR_VALID or COLOR_INVALID
	p.ghost:SetPos(p.drawPos)
	p.ghost:SetAngles(p.drawAng)
	p.ghost:SetupBones()

	render.SetColorModulation(cTint.r / 255, cTint.g / 255, cTint.b / 255)
	render.SetBlend(GHOST_ALPHA)
	p.ghost:DrawModel()
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)

	render.DrawWireframeBox(p.drawPos, p.drawAng, p.mins, p.maxs, cTint, true)
end)

hook.Add("PreDrawHalos", "Aeris:Houses:FurnitureHalo", function()
	if not IsValid(eLookAt) then return end

	tHaloList[1] = eLookAt
	halo.Add(tHaloList, COLOR_HALO, 3, 3, 1, true, false)
end)

local function DrawCard(RNDX, x, y, iW, iH, iRadius)
	local tColors = Aeris.HUD.Colors
	RNDX.DrawShadows(iRadius, x, y, iW, iH, tColors.Shadow, RY(10), RY(24))
	RNDX.Draw(iRadius, x, y, iW, iH, tColors.Panel)
end

local function GetKeyWidth(sKey)
	return math.max(RY(KEY_H), Argon:GetTextWidth(sKey, Aeris.HUD.Font(12, "Bold")) + RY(KEY_PAD))
end

local function DrawKey(RNDX, sKey, x, iCY, cFill, cText)
	local iW, iH = GetKeyWidth(sKey), RY(KEY_H)
	RNDX.Draw(RY(8), x, iCY - iH / 2, iW, iH, cFill)
	draw.SimpleText(sKey, Aeris.HUD.Font(12, "Bold"), x + iW / 2, iCY, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return iW
end

local function DrawMouse(RNDX, sPart, x, iCY)
	local tColors = Aeris.HUD.Colors
	local iW, iH = RY(MOUSE_W), RY(KEY_H)
	local y = iCY - iH / 2
	local iWheelW, iWheelH = RY(4), RY(9)

	RNDX.Draw(iW / 2, x, y, iW, iH, tColors.Surface)

	if sPart ~= "wheel" then
		local iStart = sPart == "left" and x or x + iW / 2
		render.SetScissorRect(iStart, y, iStart + iW / 2, y + iH * MOUSE_BUTTON_RATIO, true)
		RNDX.Draw(iW / 2, x, y, iW, iH, tColors.Brand)
		render.SetScissorRect(0, 0, 0, 0, false)
	else
		RNDX.Draw(iWheelW / 2, x + (iW - iWheelW) / 2, y + RY(5), iWheelW, iWheelH, tColors.Brand)
	end

	RNDX.DrawOutlined(iW / 2, x, y, iW, iH, tColors.Brand, RY(2))

	return iW
end

local function GetActionsWidth(tActions, sFont)
	local iW = RY(ACTION_GAP) * (#tActions - 1)
	for _, tAction in ipairs(tActions) do
		local iIconW = tAction.mouse and RY(MOUSE_W) or GetKeyWidth(tAction.key)
		iW = iW + iIconW + RY(LABEL_GAP) + Argon:GetTextWidth(tAction.label, sFont)
	end

	return iW
end

local function DrawActions(RNDX, tActions, x, iCY, sFont)
	local tColors = Aeris.HUD.Colors
	for _, tAction in ipairs(tActions) do
		local iIconW = tAction.mouse and DrawMouse(RNDX, tAction.mouse, x, iCY)
			or DrawKey(RNDX, tAction.key, x, iCY, tColors.Surface, tColors.Brand)
		x = x + iIconW + RY(LABEL_GAP)
		draw.SimpleText(tAction.label, sFont, x, iCY, tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + Argon:GetTextWidth(tAction.label, sFont) + RY(ACTION_GAP)
	end
end

local function GetModeWidth(tMode, sFont)
	local iKeyW = tMode.key and GetKeyWidth(tMode.key) + RY(LABEL_GAP) or 0

	return RY(MODE_PAD) * 2 + iKeyW + Argon:GetTextWidth(tMode.label, sFont)
end

local function GetModesWidth(sFont)
	local iW = RY(MODE_PAD) * 2 + RY(MOUSE_W)
	for _, tMode in ipairs(MODES) do
		iW = iW + GetModeWidth(tMode, sFont)
	end

	return iW
end

local function DrawModes(RNDX, x, y, iW, sFont)
	local tColors = Aeris.HUD.Colors
	local iH, iInset = RY(MODES_H), RY(4)
	local iCY = y + iH / 2
	local sActive = GetScrollMode()

	RNDX.Draw(iH / 2, x, y, iW, iH, tColors.Surface)
	x = x + RY(MODE_PAD)
	x = x + DrawMouse(RNDX, "wheel", x, iCY) + RY(MODE_PAD) - iInset

	for _, tMode in ipairs(MODES) do
		local bActive = tMode.id == sActive
		local iModeW = GetModeWidth(tMode, sFont)
		if bActive then
			RNDX.Draw(iH / 2 - iInset, x, y + iInset, iModeW, iH - iInset * 2, tColors.Brand)
		end

		local iTextX = x + RY(MODE_PAD)
		if tMode.key then
			iTextX = iTextX + DrawKey(RNDX, tMode.key, iTextX, iCY, color_white, tColors.Brand) + RY(LABEL_GAP)
		end

		draw.SimpleText(tMode.label, sFont, iTextX, iCY, bActive and color_white or tColors.Text, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
		x = x + iModeW
	end
end

local function DrawDial(RNDX, p, x, y)
	local tColors = Aeris.HUD.Colors
	local iSize = RY(HEADER_H)
	local iCX, iCY = x + iSize / 2, y + iSize / 2
	local flFacing = math.rad(p.drawAng.y + (p.item.front or 0) - LocalPlayer():EyeAngles().y)
	local iOrbit = iSize / 2 - RY(2)

	RNDX.DrawCircle(iCX, iCY, iSize, tColors.Surface)
	RNDX.DrawCircleOutlined(iCX, iCY, iSize, COLOR_DIAL, RY(4))
	RNDX.DrawCircle(iCX - math.sin(flFacing) * iOrbit, iCY - math.cos(flFacing) * iOrbit, RY(12), tColors.Brand)
	draw.SimpleText(math.Round(p.yaw) % FULL_TURN .. "°", Aeris.HUD.Font(12, "Bold"), iCX, iCY, tColors.Text,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function GetDetails(p)
	local tDetails = {}
	if p.lift > 0 then
		tDetails[#tDetails + 1] = "Hauteur +" .. p.lift
	end
	if math.Round(p.pitch) ~= 0 then
		tDetails[#tDetails + 1] = string.format("Inclinaison %d°", math.Round(p.pitch))
	end
	if math.Round(p.roll) ~= 0 then
		tDetails[#tDetails + 1] = string.format("Penché %d°", math.Round(p.roll))
	end
	if #tDetails > 0 then return table.concat(tDetails, " · ") end

	return p.moving and "Déplacement du meuble" or "Nouveau meuble"
end

local function GetStatusText(p)
	return p.valid and "Emplacement libre" or p.reason or ""
end

local function DrawHeader(RNDX, p, x, y, iW)
	local tColors = Aeris.HUD.Colors
	local iCY = y + RY(HEADER_H) / 2
	local iTextX = x + RY(HEADER_H) + RY(16)

	DrawDial(RNDX, p, x, y)
	draw.SimpleText(p.item.name, Aeris.HUD.Font(20, "Bold"), iTextX, iCY - RY(12), tColors.Text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	draw.SimpleText(GetDetails(p), Aeris.HUD.Font(13, "Medium"), iTextX, iCY + RY(14), tColors.Muted, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)

	local sStatus, sFont = GetStatusText(p), Aeris.HUD.Font(13, "Bold")
	local iPillW, iPillH = Argon:GetTextWidth(sStatus, sFont) + RY(28), RY(34)
	local iPillX = x + iW - iPillW
	RNDX.Draw(iPillH / 2, iPillX, iCY - iPillH / 2, iPillW, iPillH, Aeris.HUD.GetHealthColor(p.valid and 1 or 0))
	draw.SimpleText(sStatus, sFont, iPillX + iPillW / 2, iCY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawPlacingHud(RNDX, p)
	if not p.drawAng then return end

	local tActions = p.moving and ACTIONS_MOVING or ACTIONS
	local sFont = Aeris.HUD.Font(13, "SemiBold")
	local iPad, iGap = RY(HUD_PAD), RY(SECTION_GAP)
	local iInnerW, iActionsW = GetModesWidth(sFont), GetActionsWidth(tActions, sFont)
	local iW = iInnerW + iPad * 2
	local iH = iPad * 2 + RY(HEADER_H) + RY(MODES_H) + RY(ACTIONS_H) + iGap * 2

	local flFrac = 1 - (1 - math.min((RealTime() - p.openedAt) / HUD_SLIDE, 1)) ^ 3
	local x = (ScrW() - iW) / 2
	local y = Lerp(flFrac, ScrH() + RY(30), ScrH() - iH - RY(HUD_BOTTOM))

	DrawCard(RNDX, x, y, iW, iH, RY(HUD_RADIUS))
	DrawHeader(RNDX, p, x + iPad, y + iPad, iInnerW)

	local iModesY = y + iPad + RY(HEADER_H) + iGap
	DrawModes(RNDX, x + iPad, iModesY, iInnerW, sFont)

	local iActionsCY = iModesY + RY(MODES_H) + iGap + RY(ACTIONS_H) / 2
	DrawActions(RNDX, tActions, x + (iW - iActionsW) / 2, iActionsCY, sFont)
end

local function DrawLookHint(RNDX, eFurniture)
	local tItem = FURN.ById[eFurniture:GetItemId()]
	if not tItem then return end

	local tColors = Aeris.HUD.Colors
	local sKey = FURN.GetMoveKey()
	local sNameFont, sHintFont = Aeris.HUD.Font(14, "Bold"), Aeris.HUD.Font(11, "Medium")
	local iTextW = math.max(Argon:GetTextWidth(tItem.name, sNameFont), Argon:GetTextWidth("Déplacer", sHintFont))
	local iPad, iGap, iH = RY(14), RY(12), RY(LOOK_H)
	local iW = iPad * 2 + GetKeyWidth(sKey) + iGap + iTextW
	local x, y = (ScrW() - iW) / 2, ScrH() / 2 + RY(LOOK_OFFSET)
	local iCY = y + iH / 2

	DrawCard(RNDX, x, y, iW, iH, RY(16))

	local iTextX = x + iPad + DrawKey(RNDX, sKey, x + iPad, iCY, tColors.Brand, color_white) + iGap
	draw.SimpleText(tItem.name, sNameFont, iTextX, iCY - RY(9), tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("Déplacer", sHintFont, iTextX, iCY + RY(11), tColors.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "Aeris:Houses:FurnitureHud", function()
	local RNDX = Argon and Argon.RNDX
	if not RNDX or not Aeris.HUD.ShouldDraw() then return end

	if tPlacing then
		DrawPlacingHud(RNDX, tPlacing)
	elseif IsValid(eLookAt) then
		DrawLookHint(RNDX, eLookAt)
	end
end)


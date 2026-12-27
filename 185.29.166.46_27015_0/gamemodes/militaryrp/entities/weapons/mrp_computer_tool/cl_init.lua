-- oink.industries
-- lua source: gamemodes/militaryrp/entities/weapons/mrp_computer_tool/cl_init.lua
include("shared.lua")

local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local Tool = ParadoxMRP.ComputerTool
local Action = Tool.Action
local Storage = Tool.Storage
local Axis = Tool.Axis

local RENDER_HOOK_ID = "ParadoxMRP:ComputerToolRender3D"
local BIND_HOOK_ID = "ParadoxMRP:ComputerToolWheel"
local KEY_HOOK_ID = "ParadoxMRP:ComputerToolKeys"
local ESCAPE_HOOK_ID = "ParadoxMRP:ComputerToolEscape"

local NET_DEBOUNCE = 0.40
local INSPECT_COOLDOWN = 0.35
local INSPECT_TTL = 1.50
local INSPECT_CACHE_MAX = 64
local BUSY_TIMEOUT = 6.0
local ESCAPE_SUPPRESS_SECONDS = 0.20

local colHudBg = Color(14, 20, 27, 238)
local colHudBorder = Color(54, 68, 82, 240)
local colHudText = Color(242, 246, 249, 255)
local colHudMuted = Color(172, 188, 202, 255)
local colHudAccent = Color(85, 173, 255, 255)
local colHudGreen = Color(87, 220, 171, 255)
local colHudGold = Color(222, 197, 139, 255)
local colHudRed = Color(228, 86, 86, 255)
local colGhostValid = Color(87, 220, 171, 155)
local colGhostInvalid = Color(228, 86, 86, 155)
local colAimBox = Color(222, 197, 139, 240)
local colAxisX = Color(235, 86, 86, 255)
local colAxisY = Color(87, 220, 130, 255)
local colAxisZ = Color(85, 173, 255, 255)
local colPanelBg = Color(14, 20, 27, 248)
local colCardBg = Color(20, 27, 34, 236)
local colTrackBg = Color(30, 40, 50, 240)
local colBadgeOk = Color(87, 220, 171, 36)
local colBadgeWarn = Color(222, 197, 139, 36)

local tmpAimFilter = {}
local tmpTraceRes = {}
local tmpAimSpec = {
	start = Vector(0, 0, 0),
	endpos = Vector(0, 0, 0),
	filter = tmpAimFilter,
	output = tmpTraceRes,
}
local tmpGhostPos = Vector(0, 0, 0)
local tmpGhostAng = Angle(0, 0, 0)
local tmpBoxPos = Vector(0, 0, 0)
local tmpBoxAng = Angle(0, 0, 0)
local tmpAxisOrigin = Vector(0, 0, 0)
local tmpAxisEnd = Vector(0, 0, 0)

local toolState = {
	angP = 0,
	angY = 0,
	angR = 0,
	relativeYaw = true,
	heightOffset = 0,
	activeAxis = Axis.YAW,
	draftFaction = "",
	draftLabel = "",
	movingEnt = nil,
	nextSendAt = 0,
	nextInspectAt = 0,
	busy = false,
	busyUntil = 0,
	hooksActive = false,
}

local ghostModel = nil
local ghostLift = 0
local activeMenu = nil
local activeConfirm = nil
local menuInspectRefresh = nil
local lastReloadAt = 0
local inspectCache = {}
local inspectCount = 0

local cachedTraceFrame = -1
local cachedTracePly = nil

local escWasDown = false
local prevGameUIOpen = false
local escHandledFrame = -1
local escSuppressUntil = 0

local hudCache = {
	mode = 0,
	targetKey = "",
	p = 9999,
	y = 9999,
	r = 9999,
	axis = 0,
	rel = nil,
	zOff = 9999,
	storage = -1,
	storedID = -1,
	valid = nil,
	err = "",
	header = "",
	badge = "",
	line3 = "",
	line4 = "",
	accent = colHudAccent,
}

local function syncPalette()
	local colors = UI and UI.Theme and UI.Theme.colors
	if not istable(colors) then return end

	if colors.window then
		colHudBg.r, colHudBg.g, colHudBg.b = colors.window.r, colors.window.g, colors.window.b
		colPanelBg.r, colPanelBg.g, colPanelBg.b = colors.window.r, colors.window.g, colors.window.b
	end

	if colors.border then
		colHudBorder.r, colHudBorder.g, colHudBorder.b = colors.border.r, colors.border.g, colors.border.b
	end

	if colors.surface then
		colCardBg.r, colCardBg.g, colCardBg.b = colors.surface.r, colors.surface.g, colors.surface.b
	end

	if colors.raised then
		colTrackBg.r, colTrackBg.g, colTrackBg.b = colors.raised.r, colors.raised.g, colors.raised.b
	end

	if colors.gold then
		colHudAccent.r, colHudAccent.g, colHudAccent.b = colors.gold.r, colors.gold.g, colors.gold.b
		colAimBox.r, colAimBox.g, colAimBox.b = colors.gold.r, colors.gold.g, colors.gold.b
	end
end

syncPalette()
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:ComputerToolPalette", syncPalette)
hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:ComputerToolTheme", syncPalette)

local function detachEscapeHook()
	hook.Remove("PreRender", ESCAPE_HOOK_ID)
	escWasDown = false
	prevGameUIOpen = false
	escSuppressUntil = 0
end

local function closeActiveMenu(suppressGameUI)
	if suppressGameUI then
		local frame = FrameNumber()
		if frame == escHandledFrame then return end

		escHandledFrame = frame
		escWasDown = true
		prevGameUIOpen = false
		escSuppressUntil = SysTime() + ESCAPE_SUPPRESS_SECONDS

		if gui and isfunction(gui.HideGameUI) then
			gui.HideGameUI()
		end
	end

	if IsValid(activeConfirm) then
		activeConfirm:Remove()
		activeConfirm = nil

		return
	end

	if IsValid(activeMenu) then
		activeMenu:Remove()
	end

	activeMenu = nil
	menuInspectRefresh = nil
end

local function bindEntryEscape(entry)
	if not IsValid(entry) then return end

	local prevKeyTyped = entry.OnKeyCodeTyped
	entry.OnKeyCodeTyped = function(self, code)
		if code ~= KEY_ESCAPE then
			if isfunction(prevKeyTyped) then
				return prevKeyTyped(self, code)
			end

			return
		end

		if prevGameUIOpen or FrameNumber() == escHandledFrame then
			return true
		end

		if self.KillFocus then
			self:KillFocus()
		end

		closeActiveMenu(true)

		return true
	end
end

local function attachEscapeHook()
	escWasDown = input and isfunction(input.IsKeyDown) and input.IsKeyDown(KEY_ESCAPE) or false
	prevGameUIOpen = gui and isfunction(gui.IsGameUIVisible) and gui.IsGameUIVisible() or false
	escHandledFrame = -1
	escSuppressUntil = 0

	hook.Add("PreRender", ESCAPE_HOOK_ID, function()
		local now = SysTime()
		local escDown = input.IsKeyDown(KEY_ESCAPE)
		local gameUIOpen = gui.IsGameUIVisible()
		local escRising = escDown and not escWasDown
		local uiRising = gameUIOpen and not prevGameUIOpen
		local wasGameUIOpen = prevGameUIOpen
		escWasDown = escDown
		prevGameUIOpen = gameUIOpen

		if not IsValid(activeMenu) and not IsValid(activeConfirm) then
			if escRising or now >= escSuppressUntil then
				detachEscapeHook()

				return
			end

			if gameUIOpen then
				gui.HideGameUI()
				prevGameUIOpen = false
			end

			return
		end

		if wasGameUIOpen then
			if escRising or not gameUIOpen then
				escHandledFrame = FrameNumber()
			end

			return
		end

		if now < escSuppressUntil then
			if gameUIOpen then
				gui.HideGameUI()
				prevGameUIOpen = false
			end

			return
		end

		if escRising or uiRising then
			closeActiveMenu(true)
			prevGameUIOpen = false
		end
	end)
end

local function showFeedback(ok, message)
	if not isstring(message) or message == "" then return end

	if ParadoxMRP.Toast then
		ParadoxMRP.Toast(message, ok and "success" or "error", 4, "Outil Ordinateur", "computer_tool")

		return
	end

	chat.AddText(ok and colHudGreen or colHudRed, "[OUTIL ORDINATEUR] ", colHudText, message)
end

local function isHoldingTool(ply)
	if not IsValid(ply) then return false end

	local wep = ply:GetActiveWeapon()

	return IsValid(wep) and wep:GetClass() == "mrp_computer_tool"
end

local function destroyGhost()
	if IsValid(ghostModel) then
		ghostModel:Remove()
	end

	ghostModel = nil
	ghostLift = 0
end

local function ensureGhost()
	if IsValid(ghostModel) then return ghostModel end

	local mdl = Tool.ResolveModel()
	local ent = ClientsideModel(mdl, RENDERGROUP_TRANSLUCENT)
	if not IsValid(ent) then return nil end

	ent:SetMaterial("models/debug/debugwhite")
	ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
	ent:SetColor(colGhostValid)
	ent:DrawShadow(false)

	local mins = ent:OBBMins()
	ghostLift = mins and math.max(0, -mins.z) or 0
	ghostModel = ent

	return ent
end

local function computeAimTrace(ply, forceFresh)
	local frame = FrameNumber()

	if not forceFresh and cachedTraceFrame == frame and cachedTracePly == ply then
		return tmpTraceRes
	end

	local startPos = ply:EyePos()
	local dir = ply.GetAimVector and ply:GetAimVector() or ply:EyeAngles():Forward()

	tmpAimSpec.start.x, tmpAimSpec.start.y, tmpAimSpec.start.z = startPos.x, startPos.y, startPos.z
	tmpAimSpec.endpos.x = startPos.x + dir.x * Tool.MAX_EDIT_DIST
	tmpAimSpec.endpos.y = startPos.y + dir.y * Tool.MAX_EDIT_DIST
	tmpAimSpec.endpos.z = startPos.z + dir.z * Tool.MAX_EDIT_DIST
	tmpAimFilter[1] = ply

	if IsValid(toolState.movingEnt) then
		tmpAimFilter[2] = toolState.movingEnt
	else
		tmpAimFilter[2] = nil
	end

	util.TraceLine(tmpAimSpec)
	cachedTraceFrame = frame
	cachedTracePly = ply

	return tmpTraceRes
end

local function getAimedComputer(tr)
	if IsValid(toolState.movingEnt) then return nil end
	if not tr or not IsValid(tr.Entity) then return nil end

	if tr.Entity:GetClass() ~= Tool.CLASS then return nil end

	return tr.Entity
end

local function computePlacementInfo(ply, tr)
	if not tr or not tr.Hit or tr.HitSky then
		return false, "Visez une surface où poser le poste."
	end

	if ply:EyePos():DistToSqr(tr.HitPos) > Tool.MAX_PLACE_DIST_SQR then
		return false, "Trop éloigné (max 600 u)."
	end

	return true, nil
end

local function computeEffectiveAngles(ply)
	local p = Tool.NormalizeAngle(toolState.angP)
	local r = Tool.NormalizeAngle(toolState.angR)
	local y = toolState.angY

	if toolState.relativeYaw and IsValid(ply) then
		y = ply:EyeAngles().y + 180 + y
	end

	return p, Tool.NormalizeAngle(y), r
end

local function computeGhostTransform(ply, tr)
	local ent = ensureGhost()
	if not IsValid(ent) then return nil, nil, nil end

	local hitPos = tr.HitPos
	tmpGhostPos.x = hitPos.x
	tmpGhostPos.y = hitPos.y
	tmpGhostPos.z = hitPos.z + ghostLift + toolState.heightOffset

	local p, y, r = computeEffectiveAngles(ply)
	tmpGhostAng.p, tmpGhostAng.y, tmpGhostAng.r = p, y, r

	ent:SetPos(tmpGhostPos)
	ent:SetAngles(tmpGhostAng)

	return ent, tmpGhostPos, tmpGhostAng
end

local function drawAxisGizmo(pos, ang)
	local fwd = ang:Forward()
	local right = ang:Right()
	local up = ang:Up()
	local lenX = toolState.activeAxis == Axis.PITCH and 26 or 16
	local lenY = toolState.activeAxis == Axis.YAW and 26 or 16
	local lenZ = toolState.activeAxis == Axis.ROLL and 26 or 16

	tmpAxisOrigin.x, tmpAxisOrigin.y, tmpAxisOrigin.z = pos.x, pos.y, pos.z + 12

	tmpAxisEnd.x = tmpAxisOrigin.x + fwd.x * lenX
	tmpAxisEnd.y = tmpAxisOrigin.y + fwd.y * lenX
	tmpAxisEnd.z = tmpAxisOrigin.z + fwd.z * lenX
	render.DrawLine(tmpAxisOrigin, tmpAxisEnd, colAxisX, true)

	tmpAxisEnd.x = tmpAxisOrigin.x + right.x * lenY
	tmpAxisEnd.y = tmpAxisOrigin.y + right.y * lenY
	tmpAxisEnd.z = tmpAxisOrigin.z + right.z * lenY
	render.DrawLine(tmpAxisOrigin, tmpAxisEnd, colAxisY, true)

	tmpAxisEnd.x = tmpAxisOrigin.x + up.x * lenZ
	tmpAxisEnd.y = tmpAxisOrigin.y + up.y * lenZ
	tmpAxisEnd.z = tmpAxisOrigin.z + up.z * lenZ
	render.DrawLine(tmpAxisOrigin, tmpAxisEnd, colAxisZ, true)
end

local function drawAimedHighlight(ent)
	local pos = ent:GetPos()
	local ang = ent:GetAngles()
	tmpBoxPos.x, tmpBoxPos.y, tmpBoxPos.z = pos.x, pos.y, pos.z
	tmpBoxAng.p, tmpBoxAng.y, tmpBoxAng.r = ang.p, ang.y, ang.r

	render.SetColorMaterial()
	render.DrawWireframeBox(tmpBoxPos, tmpBoxAng, ent:OBBMins(), ent:OBBMaxs(), colAimBox, true)
	drawAxisGizmo(tmpBoxPos, tmpBoxAng)
end

local function setInspectEntry(entIdx, entry)
	local existed = inspectCache[entIdx] ~= nil

	if not existed and inspectCount >= INSPECT_CACHE_MAX then
		inspectCache = {}
		inspectCount = 0
	end

	inspectCache[entIdx] = entry

	if not existed then
		inspectCount = inspectCount + 1
	end
end

local function deleteInspectEntry(entIdx)
	if inspectCache[entIdx] == nil then return end

	inspectCache[entIdx] = nil
	inspectCount = math.max(0, inspectCount - 1)
end

local function requestInspect(ent, force)
	if not IsValid(ent) then return end

	local idx = ent:EntIndex()
	local now = CurTime()
	local cached = inspectCache[idx]

	if not force and cached and (now - (cached.requestedAt or 0)) < INSPECT_TTL then
		return
	end

	if now < toolState.nextInspectAt then return end

	if not cached then
		setInspectEntry(idx, {requestedAt = now})
	else
		cached.requestedAt = now
	end

	toolState.nextInspectAt = now + INSPECT_COOLDOWN
	net.Start(Tool.NET_INSPECT)
	net.WriteEntity(ent)
	net.SendToServer()
end

local function canSendAction()
	local now = CurTime()

	if toolState.busy and now >= toolState.busyUntil then
		toolState.busy = false
		toolState.busyUntil = 0
	end

	if toolState.busy then
		showFeedback(false, "Opération précédente en attente du serveur...")

		return false
	end

	if now < toolState.nextSendAt then return false end

	toolState.nextSendAt = now + NET_DEBOUNCE
	toolState.busy = true
	toolState.busyUntil = now + BUSY_TIMEOUT

	return true
end

local function writeFactionAndLabel(factionID, stationLabel)
	local hasFaction = factionID ~= nil
	net.WriteBool(hasFaction)

	if hasFaction then
		net.WriteString(factionID)
	end

	local hasLabel = stationLabel ~= nil
	net.WriteBool(hasLabel)

	if hasLabel then
		net.WriteString(stationLabel)
	end
end

local function sendSpawn(pos, angP, angY, angR, factionID, stationLabel)
	if not canSendAction() then return end

	net.Start(Tool.NET_ACTION)
	net.WriteUInt(Action.SPAWN, Tool.ActionBits)
	net.WriteFloat(pos.x)
	net.WriteFloat(pos.y)
	net.WriteFloat(pos.z)
	net.WriteFloat(angP)
	net.WriteFloat(angY)
	net.WriteFloat(angR)
	writeFactionAndLabel(factionID, stationLabel)
	net.SendToServer()
end

local function sendUpdate(ent, opts)
	if not IsValid(ent) or not canSendAction() then return end

	net.Start(Tool.NET_ACTION)
	net.WriteUInt(Action.UPDATE, Tool.ActionBits)
	net.WriteEntity(ent)

	local hasPos = isvector(opts.pos)
	net.WriteBool(hasPos)

	if hasPos then
		net.WriteFloat(opts.pos.x)
		net.WriteFloat(opts.pos.y)
		net.WriteFloat(opts.pos.z)
	end

	local hasAng = isnumber(opts.angP) and isnumber(opts.angY) and isnumber(opts.angR)
	net.WriteBool(hasAng)

	if hasAng then
		net.WriteFloat(opts.angP)
		net.WriteFloat(opts.angY)
		net.WriteFloat(opts.angR)
	end

	writeFactionAndLabel(opts.factionID, opts.stationLabel)
	net.SendToServer()
end

local function sendDelete(ent)
	if not IsValid(ent) or not canSendAction() then return end

	net.Start(Tool.NET_ACTION)
	net.WriteUInt(Action.DELETE, Tool.ActionBits)
	net.WriteEntity(ent)
	net.SendToServer()
end

local function adjustActiveAxis(delta)
	if toolState.activeAxis == Axis.PITCH then
		toolState.angP = Tool.NormalizeAngle(toolState.angP + delta)
	elseif toolState.activeAxis == Axis.ROLL then
		toolState.angR = Tool.NormalizeAngle(toolState.angR + delta)
	else
		toolState.angY = Tool.NormalizeAngle(toolState.angY + delta)
	end

	surface.PlaySound("ui/buttonrollover.wav")
end

local function cycleActiveAxis()
	if toolState.activeAxis == Axis.YAW then
		toolState.activeAxis = Axis.PITCH
	elseif toolState.activeAxis == Axis.PITCH then
		toolState.activeAxis = Axis.ROLL
	else
		toolState.activeAxis = Axis.YAW
	end

	surface.PlaySound("ui/buttonclick.wav")
end

local function getWheelStep(ply)
	if ply:KeyDown(IN_DUCK) then return Tool.STEP_MICRO end
	if ply:KeyDown(IN_SPEED) then return Tool.STEP_FINE end

	return Tool.STEP_COARSE
end

local function cleanupToolHooks()
	if toolState.hooksActive then
		hook.Remove("PostDrawTranslucentRenderables", RENDER_HOOK_ID)
		hook.Remove("PlayerBindPress", BIND_HOOK_ID)
		hook.Remove("PlayerButtonDown", KEY_HOOK_ID)
		toolState.hooksActive = false
	end

	toolState.movingEnt = nil
	cachedTraceFrame = -1
	cachedTracePly = nil
	destroyGhost()
end

local function installToolHooks()
	if toolState.hooksActive then return end

	toolState.hooksActive = true

	hook.Add("PostDrawTranslucentRenderables", RENDER_HOOK_ID, function(isDepth, isSkybox)
		if isDepth or isSkybox then return end

		local ply = LocalPlayer()

		if not isHoldingTool(ply) or not ply:Alive() or not Tool.CanManage(ply) then
			cleanupToolHooks()

			return
		end

		local tr = computeAimTrace(ply, false)
		local aimed = getAimedComputer(tr)

		if IsValid(aimed) then
			destroyGhost()
			drawAimedHighlight(aimed)

			return
		end

		if not tr or not tr.Hit or tr.HitSky then
			destroyGhost()

			return
		end

		local ghost, pos, ang = computeGhostTransform(ply, tr)
		if not IsValid(ghost) then return end

		local valid = computePlacementInfo(ply, tr)
		ghost:SetColor(valid and colGhostValid or colGhostInvalid)
		render.SetColorMaterial()
		drawAxisGizmo(pos, ang)
	end)

	hook.Add("PlayerBindPress", BIND_HOOK_ID, function(ply, bind, pressed)
		if not pressed or vgui.CursorVisible() then return end
		if not isHoldingTool(ply) or not Tool.CanManage(ply) then return end
		if bind ~= "invprev" and bind ~= "invnext" then return end

		local step = getWheelStep(ply)
		adjustActiveAxis(bind == "invprev" and step or -step)

		return true
	end, HOOK_HIGH)

	hook.Add("PlayerButtonDown", KEY_HOOK_ID, function(ply, button)
		if not IsFirstTimePredicted() or vgui.CursorVisible() then return end
		if not isHoldingTool(ply) or not Tool.CanManage(ply) then return end

		if button == KEY_LALT or button == KEY_RALT then
			cycleActiveAxis()

			return
		end

		local isPlus = button == KEY_PAD_PLUS or button == KEY_EQUAL
		local isMinus = button == KEY_PAD_MINUS or button == KEY_MINUS
		if not isPlus and not isMinus then return end

		local step = getWheelStep(ply)
		adjustActiveAxis(isPlus and step or -step)
	end)
end

local function buildFactionChoices()
	local choices = {{id = "", label = "Toutes factions (Auto)"}}
	local ordered = {}

	for id, fac in pairs(ParadoxMRP.Factions or {}) do
		ordered[#ordered + 1] = {id = id, label = fac.country or id}
	end

	table.sort(ordered, function(a, b) return a.id < b.id end)

	for i = 1, #ordered do
		choices[#choices + 1] = ordered[i]
	end

	return choices
end

local function makeSectionLabel(parent, text, topGap)
	local u = UI.Scale
	local lbl = UI.Create("DLabel", parent)
	lbl:Dock(TOP)
	lbl:DockMargin(0, u(topGap or 10), 0, u(4))
	lbl:SetTall(u(18))
	lbl:SetFont(MRPUI.Font("meta"))
	lbl:SetTextColor(C.muted)
	lbl:SetText(text)

	return lbl
end

local function styleActionButton(btn, label, variant, fontKey)
	btn.paradoxVariant = variant
	btn:SetFont(MRPUI.Font(fontKey or "section"))
	btn:SetText(label)

	return btn
end

local function roundAngle(v)
	return math.floor(Tool.NormalizeAngle(v) * 10 + 0.5) / 10
end

local function buildAngleRow(parent, axisLabel, axisCol, initialValue, onChanged)
	local u = UI.Scale
	local currentVal = roundAngle(initialValue or 0)

	local wrap = vgui.Create("DPanel", parent)
	wrap:Dock(TOP)
	wrap:SetTall(u(66))
	wrap:DockMargin(0, 0, 0, u(8))
	wrap:DockPadding(u(10), u(6), u(10), u(6))
	wrap.Paint = function(_, w, h)
		R.Rect(0, 0, w, h, 0, colCardBg)
		R.Outline(0, 0, w, h, 0, colHudBorder, 1)
		R.Rect(0, 0, u(3), h, 0, axisCol)
	end

	local topRow = vgui.Create("DPanel", wrap)
	topRow:Dock(TOP)
	topRow:SetTall(u(28))
	topRow.Paint = nil

	local lbl = UI.Create("DLabel", topRow)
	lbl:Dock(LEFT)
	lbl:SetWide(u(120))
	lbl:SetFont(MRPUI.Font("meta"))
	lbl:SetTextColor(C.text)
	lbl:SetText(axisLabel)

	local inputField = UI.Create("DTextEntry", topRow)
	local function setVal(nextVal, skipText)
		currentVal = roundAngle(nextVal)

		if not skipText and IsValid(inputField) then
			inputField:SetValue(tostring(currentVal))
		end

		if onChanged then onChanged(currentVal) end
	end

	local steps = {
		{text = "-45", delta = -45},
		{text = "-15", delta = -15},
		{text = "-5", delta = -5},
	}

	for i = 1, #steps do
		local st = steps[i]
		local b = styleActionButton(UI.Create("DButton", topRow), st.text, "secondary", "meta12")
		b:Dock(LEFT)
		b:SetWide(u(42))
		b:DockMargin(0, 0, u(4), 0)
		b.DoClick = function() setVal(currentVal + st.delta) end
	end

	inputField:Dock(LEFT)
	inputField:SetWide(u(68))
	inputField:DockMargin(u(2), 0, u(6), 0)
	inputField:SetFont(MRPUI.Font("meta"))
	inputField:SetValue(tostring(currentVal))
	bindEntryEscape(inputField)
	inputField.OnChange = function(self)
		local num = tonumber(self:GetValue())

		if isnumber(num) and Tool.IsFiniteAngle(num) then
			setVal(num, true)
		end
	end

	local rightSteps = {
		{text = "+5", delta = 5},
		{text = "+15", delta = 15},
		{text = "+45", delta = 45},
		{text = "0°", reset = true},
	}

	for i = 1, #rightSteps do
		local st = rightSteps[i]
		local b = styleActionButton(UI.Create("DButton", topRow), st.text, "secondary", "meta12")
		b:Dock(LEFT)
		b:SetWide(u(42))
		b:DockMargin(0, 0, u(4), 0)
		b.DoClick = function() setVal(st.reset and 0 or (currentVal + st.delta)) end
	end

	local sliderBar = vgui.Create("DPanel", wrap)
	sliderBar:Dock(BOTTOM)
	sliderBar:SetTall(u(18))
	sliderBar:SetCursor("hand")

	local dragging = false
	local function updateFromMouse(panel)
		local mx = panel:CursorPos()
		local w = math.max(1, panel:GetWide())
		local frac = math.Clamp(mx / w, 0, 1)
		local deg = math.floor((frac * 360 - 180) + 0.5)
		setVal(deg)
	end

	sliderBar.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT then return end

		dragging = true
		self:MouseCapture(true)
		updateFromMouse(self)
	end

	sliderBar.OnMouseReleased = function(self)
		dragging = false
		self:MouseCapture(false)
	end

	sliderBar.OnCursorMoved = function(self)
		if dragging then updateFromMouse(self) end
	end

	sliderBar.Paint = function(_, w, h)
		local barY = math.floor(h * 0.5) - 2
		R.Rect(0, barY, w, 4, 0, colTrackBg)
		local centerX = math.floor(w * 0.5)
		R.Rect(centerX, 2, 1, h - 4, 0, colHudBorder)

		local frac = math.Clamp((currentVal + 180) / 360, 0, 1)
		local knobX = math.floor(frac * (w - 8))
		local fillX = math.min(centerX, knobX + 4)
		local fillW = math.abs((knobX + 4) - centerX)
		R.Rect(fillX, barY, fillW, 4, 0, axisCol)
		R.Rect(knobX, 2, 8, h - 4, 0, colHudText)
	end

	return {
		get = function() return currentVal end,
		set = setVal,
	}
end

local function createToolFrame(title, subtitle, width, height)
	closeActiveMenu(false)

	local u = UI.Scale
	local frame = vgui.Create("DFrame")
	frame:SetSize(u(width), u(height))
	frame:Center()
	frame:SetTitle("")
	frame:ShowCloseButton(false)
	frame:SetDraggable(true)
	frame:MakePopup()
	frame:SetKeyboardInputEnabled(true)

	frame.Paint = function(_, w, h)
		R.Rect(0, 0, w, h, 0, colPanelBg)
		R.Outline(0, 0, w, h, 0, colHudBorder, 1)
		R.Rect(0, 0, w, u(3), 0, colHudAccent)
	end

	frame.OnKeyCodePressed = function(_, code)
		if code ~= KEY_ESCAPE then return end
		if prevGameUIOpen or FrameNumber() == escHandledFrame then return end

		closeActiveMenu(true)
	end

	frame.OnRemove = function()
		if activeMenu == frame then
			activeMenu = nil
			menuInspectRefresh = nil
		end

		if not IsValid(activeConfirm) and SysTime() >= escSuppressUntil then
			detachEscapeHook()
		end
	end

	local header = vgui.Create("DPanel", frame)
	header:Dock(TOP)
	header:SetTall(u(60))
	header:DockPadding(u(20), u(10), u(16), u(10))
	header.Paint = function(_, w, h)
		R.Rect(0, h - 1, w, 1, 0, colHudBorder)
	end

	local closeBtn = styleActionButton(UI.Create("DButton", header), "FERMER", "secondary", "meta")
	closeBtn:Dock(RIGHT)
	closeBtn:SetWide(u(96))
	closeBtn:DockMargin(u(10), u(4), 0, u(4))
	closeBtn.DoClick = function()
		closeActiveMenu(false)
	end

	local titleLbl = UI.Create("DLabel", header)
	titleLbl:Dock(TOP)
	titleLbl:SetTall(u(24))
	titleLbl:SetFont(MRPUI.Font("action"))
	titleLbl:SetTextColor(C.text)
	titleLbl:SetText(title)

	local subLbl = UI.Create("DLabel", header)
	subLbl:Dock(TOP)
	subLbl:SetTall(u(18))
	subLbl:SetFont(MRPUI.Font("meta12"))
	subLbl:SetTextColor(C.muted)
	subLbl:SetText(subtitle)

	activeMenu = frame
	attachEscapeHook()

	return frame
end

local function confirmDeleteComputer(ent, onConfirmed)
	local cached = inspectCache[ent:EntIndex()]
	local detail = "Supprimer ce poste Common Computer de la carte ?"

	if cached and cached.storageKind == Storage.SQL then
		detail = string.format(
			"Supprimer ce Common Computer de la carte ET de la base SQL (#%d) ?",
			cached.storedID or 0
		)
	elseif cached and cached.storageKind == Storage.PERMA then
		detail = string.format(
			"Supprimer ce Common Computer de la carte ET de Paradox.Persistence (#%d) ?",
			cached.storedID or 0
		)
	end

	if MRPUI and MRPUI.Confirm then
		local win = MRPUI.Confirm("Supprimer le Common Computer", detail, function()
			activeConfirm = nil
			if not IsValid(ent) then return end

			sendDelete(ent)

			if onConfirmed then onConfirmed() end
		end)

		activeConfirm = win
		attachEscapeHook()

		if IsValid(win) then
			local prevRemove = win.OnRemove
			win.OnRemove = function(self)
				if activeConfirm == self then activeConfirm = nil end
				if isfunction(prevRemove) then prevRemove(self) end
			end
		end

		return
	end

	sendDelete(ent)

	if onConfirmed then onConfirmed() end
end

local function openConfigMenu(editEnt)
	local isEdit = IsValid(editEnt)
	local entIdx = isEdit and editEnt:EntIndex() or 0

	if isEdit then
		requestInspect(editEnt, true)
	end

	local title = isEdit and "ÉDITION COMMON COMPUTER · ANGLES XYZ"
		or "OUTIL ORDINATEUR · PLACEMENT & ANGLES XYZ"
	local sub = isEdit
		and "Ajustez les angles X/Y/Z, la faction et le libellé puis sauvegardez en SQL."
		or "Réglez les angles X/Y/Z, le décalage hauteur et la faction puis posez au clic gauche."
	local frame = createToolFrame(title, sub, 640, isEdit and 690 or 650)
	local u = UI.Scale

	local body = vgui.Create("DPanel", frame)
	body:Dock(FILL)
	body:DockPadding(u(20), u(12), u(20), u(14))
	body.Paint = nil

	local initP = toolState.angP
	local initY = toolState.angY
	local initR = toolState.angR
	local initFac = toolState.draftFaction
	local initLbl = toolState.draftLabel

	if isEdit then
		local ang = editEnt:GetAngles()
		local cached = inspectCache[entIdx]
		initP = cached and cached.received and cached.angP or ang.p
		initY = cached and cached.received and cached.angY or ang.y
		initR = cached and cached.received and cached.angR or ang.r
		initFac = (cached and cached.received and cached.factionID)
			or (editEnt.GetFactionID and editEnt:GetFactionID()) or ""
		initLbl = (cached and cached.received and cached.stationLabel)
			or (editEnt.GetStationLabel and editEnt:GetStationLabel()) or ""
	end

	local statusHeader = isEdit and ("mrp_computer · Entité #" .. entIdx) or ""
	local statusText = "Lecture du statut SQL..."
	local statusBg = colBadgeWarn
	local statusCol = colHudGold

	if isEdit then
		local statusCard = vgui.Create("DPanel", body)
		statusCard:Dock(TOP)
		statusCard:SetTall(u(50))
		statusCard:DockMargin(0, 0, 0, u(8))
		statusCard.Paint = function(_, w, h)
			R.Rect(0, 0, w, h, 0, statusBg)
			R.Outline(0, 0, w, h, 0, statusCol, 1)
			draw.SimpleText(statusHeader, MRPUI.Font("meta12"), u(12), u(15),
				colHudMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(statusText, MRPUI.Font("meta"), u(12), u(34),
				statusCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	local scroll = UI.Create("DScrollPanel", body)
	scroll:Dock(FILL)

	makeSectionLabel(scroll, "ORIENTATION 3D (ANGLES XYZ EN DEGRÉS : -180° À +180°)", 2)

	local userTouchedAngles = false
	local rowP, rowY, rowR

	local function syncDraftAngles()
		if not isEdit then
			toolState.angP = rowP.get()
			toolState.angY = rowY.get()
			toolState.angR = rowR.get()
		end
	end

	rowP = buildAngleRow(scroll, "ANGLE X (PITCH)", colAxisX, initP, function()
		userTouchedAngles = true
		syncDraftAngles()
	end)
	rowY = buildAngleRow(scroll, "ANGLE Y (YAW)", colAxisY, initY, function()
		userTouchedAngles = true
		syncDraftAngles()
	end)
	rowR = buildAngleRow(scroll, "ANGLE Z (ROLL)", colAxisZ, initR, function()
		userTouchedAngles = true
		syncDraftAngles()
	end)

	local utilRow = vgui.Create("DPanel", scroll)
	utilRow:Dock(TOP)
	utilRow:SetTall(u(34))
	utilRow:DockMargin(0, u(2), 0, u(8))
	utilRow.Paint = nil

	local resetBtn = styleActionButton(UI.Create("DButton", utilRow), "RÉINIT. 0 / 0 / 0", "secondary", "meta12")
	resetBtn:Dock(LEFT)
	resetBtn:SetWide(u(140))
	resetBtn:DockMargin(0, 0, u(6), 0)
	resetBtn.DoClick = function()
		rowP.set(0)
		rowY.set(0)
		rowR.set(0)
	end

	local relBtn
	local refreshRelBtn

	local faceBtn = styleActionButton(UI.Create("DButton", utilRow), "FACE À MOI", "secondary", "meta12")
	faceBtn:Dock(LEFT)
	faceBtn:SetWide(u(120))
	faceBtn:DockMargin(0, 0, u(6), 0)
	faceBtn.DoClick = function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		if isEdit and not IsValid(editEnt) then return end

		if not isEdit then
			toolState.relativeYaw = false

			if refreshRelBtn then refreshRelBtn() end
		end

		local yaw = isEdit
			and Tool.NormalizeAngle((ply:GetPos() - editEnt:GetPos()):Angle().y)
			or Tool.NormalizeAngle(ply:EyeAngles().y + 180)
		rowP.set(0)
		rowY.set(yaw)
		rowR.set(0)
	end

	local surfaceBtn = styleActionButton(UI.Create("DButton", utilRow), "ALIGNER SURFACE", "secondary", "meta12")
	surfaceBtn:Dock(LEFT)
	surfaceBtn:SetWide(u(144))
	surfaceBtn:DockMargin(0, 0, u(6), 0)
	surfaceBtn.DoClick = function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local tr = computeAimTrace(ply, true)
		if not tr or not tr.Hit then return end

		if not isEdit then
			toolState.relativeYaw = false

			if refreshRelBtn then refreshRelBtn() end
		end

		local surfAng = tr.HitNormal:Angle()
		surfAng:RotateAroundAxis(surfAng:Right(), -90)
		rowP.set(surfAng.p)
		rowY.set(surfAng.y)
		rowR.set(surfAng.r)
	end

	if not isEdit then
		relBtn = styleActionButton(UI.Create("DButton", utilRow), "", "secondary", "meta12")
		relBtn:Dock(FILL)
		refreshRelBtn = function()
			if not IsValid(relBtn) then return end

			relBtn:SetText(toolState.relativeYaw and "MODE : YAW RELATIF" or "MODE : XYZ ABSOLU")
		end

		refreshRelBtn()
		relBtn.DoClick = function()
			toolState.relativeYaw = not toolState.relativeYaw
			refreshRelBtn()
		end
	end

	local heightInput
	if not isEdit then
		makeSectionLabel(scroll, "DÉCALAGE HAUTEUR Z (-20 À +40 u)", 4)
		local hRow = vgui.Create("DPanel", scroll)
		hRow:Dock(TOP)
		hRow:SetTall(u(34))
		hRow.Paint = nil

		local resetH = styleActionButton(UI.Create("DButton", hRow), "0 u", "secondary", "meta12")
		resetH:Dock(RIGHT)
		resetH:SetWide(u(64))
		resetH:DockMargin(u(6), 0, 0, 0)

		heightInput = UI.Create("DTextEntry", hRow)
		heightInput:Dock(FILL)
		heightInput:SetFont(MRPUI.Font("meta"))
		heightInput:SetValue(tostring(toolState.heightOffset))
		bindEntryEscape(heightInput)
		heightInput.OnChange = function(self)
			local num = tonumber(self:GetValue())

			if isnumber(num) and Tool.IsFiniteNumber(num) then
				toolState.heightOffset = math.Clamp(num, Tool.HEIGHT_MIN, Tool.HEIGHT_MAX)
			end
		end

		resetH.DoClick = function()
			toolState.heightOffset = 0
			if IsValid(heightInput) then heightInput:SetValue("0") end
		end
	end

	makeSectionLabel(scroll, "FACTION DU POSTE", 8)
	local factionChoices = buildFactionChoices()
	local factionCombo = UI.Create("DComboBox", scroll)
	factionCombo:Dock(TOP)
	factionCombo:SetTall(u(36))
	factionCombo:SetFont(MRPUI.Font("meta"))
	factionCombo:SetSortItems(false)

	for i = 1, #factionChoices do
		local ch = factionChoices[i]
		factionCombo:AddChoice(ch.label, ch.id, ch.id == initFac)
	end

	makeSectionLabel(scroll, "LIBELLÉ DU POSTE (EX. PC ÉTAT-MAJOR)", 8)
	local labelInput = UI.Create("DTextEntry", scroll)
	labelInput:Dock(TOP)
	labelInput:SetTall(u(36))
	labelInput:SetFont(MRPUI.Font("meta"))
	labelInput:SetValue(initLbl)
	bindEntryEscape(labelInput)

	if labelInput.SetPlaceholderText then
		labelInput:SetPlaceholderText("COMMON COMPUTER")
	end

	local function readFactionVal()
		if not IsValid(factionCombo) then return initFac end

		local _, data = factionCombo:GetSelected()

		return isstring(data) and data or initFac
	end

	if isEdit then
		local function refreshEditStatus()
			local cached = inspectCache[entIdx]
			if not cached or not cached.received then return end

			if cached.storageKind == Storage.SQL then
				statusBg, statusCol = colBadgeOk, colHudGreen
				statusText = string.format("Sauvegardé en base SQL · paradox_mrp_computers #%d", cached.storedID or 0)
			elseif cached.storageKind == Storage.PERMA then
				statusBg, statusCol = colBadgeOk, colHudAccent
				statusText = string.format("Ancien poste Paradox.Persistence #%d (mise à jour sans doublon)",
					cached.storedID or 0)
			else
				statusBg, statusCol = colBadgeWarn, colHudGold
				statusText = "Non sauvegardé (cliquez Appliquer pour convertir en persistant SQL)"
			end

			if not userTouchedAngles then
				rowP.set(cached.angP or initP)
				rowY.set(cached.angY or initY)
				rowR.set(cached.angR or initR)
			end
		end

		refreshEditStatus()
		menuInspectRefresh = function(idx)
			if idx == entIdx then refreshEditStatus() end
		end

		local moveBtn = styleActionButton(UI.Create("DButton", scroll), "DÉPLACER CE POSTE EN 3D", "secondary", "meta")
		moveBtn:Dock(TOP)
		moveBtn:SetTall(u(38))
		moveBtn:DockMargin(0, u(10), 0, 0)
		moveBtn.DoClick = function()
			if not IsValid(editEnt) then return end

			toolState.movingEnt = editEnt
			toolState.relativeYaw = false
			toolState.angP = rowP.get()
			toolState.angY = rowY.get()
			toolState.angR = rowR.get()
			toolState.draftFaction = readFactionVal()
			toolState.draftLabel = Tool.SanitizeLabel(labelInput:GetValue())
			surface.PlaySound("ui/buttonclick.wav")
			showFeedback(true, "Mode déplacement : Clic G pour reposer & sauvegarder · Clic D pour annuler.")
			closeActiveMenu(false)
		end
	end

	local footer = vgui.Create("DPanel", body)
	footer:Dock(BOTTOM)
	footer:SetTall(u(46))
	footer:DockMargin(0, u(12), 0, 0)
	footer.Paint = nil

	if isEdit then
		local delBtn = styleActionButton(UI.Create("DButton", footer), "SUPPRIMER", "danger", "section")
		delBtn:Dock(RIGHT)
		delBtn:SetWide(u(145))
		delBtn:DockMargin(u(10), 0, 0, 0)
		delBtn.DoClick = function()
			if not IsValid(editEnt) then return end

			confirmDeleteComputer(editEnt, function()
				closeActiveMenu(false)
			end)
		end

		local saveBtn = styleActionButton(UI.Create("DButton", footer), "APPLIQUER & SAUVEGARDER", "primary", "section")
		saveBtn:Dock(FILL)
		saveBtn.DoClick = function()
			if not IsValid(editEnt) then
				showFeedback(false, "Ce poste n'existe plus.")

				return
			end

			sendUpdate(editEnt, {
				angP = rowP.get(),
				angY = rowY.get(),
				angR = rowR.get(),
				factionID = readFactionVal(),
				stationLabel = Tool.SanitizeLabel(labelInput:GetValue()),
			})
			closeActiveMenu(false)
		end

		return
	end

	local placeNowBtn = styleActionButton(UI.Create("DButton", footer), "PLACER ICI", "secondary", "section")
	placeNowBtn:Dock(RIGHT)
	placeNowBtn:SetWide(u(150))
	placeNowBtn:DockMargin(u(10), 0, 0, 0)
	placeNowBtn.DoClick = function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		toolState.angP = rowP.get()
		toolState.angY = rowY.get()
		toolState.angR = rowR.get()
		toolState.draftFaction = readFactionVal()
		toolState.draftLabel = Tool.SanitizeLabel(labelInput:GetValue())

		local tr = computeAimTrace(ply, true)
		local valid, err = computePlacementInfo(ply, tr)

		if not valid then
			showFeedback(false, err)

			return
		end

		local _, pos, ang = computeGhostTransform(ply, tr)
		local p, y, r = computeEffectiveAngles(ply)
		sendSpawn(pos or tr.HitPos, ang and ang.p or p, ang and ang.y or y, ang and ang.r or r,
			toolState.draftFaction, toolState.draftLabel)
		closeActiveMenu(false)
	end

	local applyBtn = styleActionButton(UI.Create("DButton", footer), "APPLIQUER AU GHOST & FERMER", "primary", "section")
	applyBtn:Dock(FILL)
	applyBtn.DoClick = function()
		toolState.angP = rowP.get()
		toolState.angY = rowY.get()
		toolState.angR = rowR.get()
		toolState.draftFaction = readFactionVal()
		toolState.draftLabel = Tool.SanitizeLabel(labelInput:GetValue())
		surface.PlaySound("buttons/button14.wav")
		closeActiveMenu(false)
	end
end

local function applyResultCache(action, entIdx, hasID, storedID)
	if not entIdx then return end

	if action == Action.DELETE then
		deleteInspectEntry(entIdx)

		return
	end

	if not hasID then return end

	local existing = inspectCache[entIdx]
	local cached = existing or {}
	cached.received = true

	if cached.storageKind ~= Storage.PERMA then
		cached.storageKind = Storage.SQL
	end

	cached.storedID = storedID
	cached.requestedAt = CurTime()

	if not existing then
		setInspectEntry(entIdx, cached)
	end
end

net.Receive(Tool.NET_RESULT, function()
	local ok = net.ReadBool()
	local action = net.ReadUInt(Tool.ActionBits)
	local message = net.ReadString()
	local hasEnt = net.ReadBool()
	local entIdx = hasEnt and net.ReadUInt(16) or nil
	local hasID = net.ReadBool()
	local storedID = hasID and net.ReadUInt(32) or nil

	toolState.busy = false
	toolState.busyUntil = 0

	if ok and action == Action.UPDATE and IsValid(toolState.movingEnt) then
		toolState.movingEnt = nil
		destroyGhost()
	end

	if ok then
		applyResultCache(action, entIdx, hasID, storedID)
	end

	surface.PlaySound(ok and "buttons/button14.wav" or "buttons/button10.wav")
	showFeedback(ok, message)
end)

net.Receive(Tool.NET_INSPECT, function()
	local entIdx = net.ReadUInt(16)
	local storageKind = net.ReadUInt(Tool.StorageBits)
	local storedID = net.ReadBool() and net.ReadUInt(32) or 0
	local angP = net.ReadFloat()
	local angY = net.ReadFloat()
	local angR = net.ReadFloat()
	local factionID = net.ReadBool() and net.ReadString() or ""
	local stationLabel = net.ReadBool() and net.ReadString() or ""

	setInspectEntry(entIdx, {
		received = true,
		requestedAt = CurTime(),
		storageKind = storageKind,
		storedID = storedID,
		angP = angP,
		angY = angY,
		angR = angR,
		factionID = factionID,
		stationLabel = stationLabel,
	})

	if menuInspectRefresh then
		menuInspectRefresh(entIdx)
	end
end)

function SWEP:OnToolPrimary()
	local ply = self:GetOwner()
	if not IsValid(ply) or ply ~= LocalPlayer() then return end

	if not Tool.CanManage(ply) then
		showFeedback(false, "Permission " .. Tool.GetPrivilegeName() .. " requise.")

		return
	end

	local tr = computeAimTrace(ply, true)

	if IsValid(toolState.movingEnt) then
		local valid, err = computePlacementInfo(ply, tr)

		if not valid then
			showFeedback(false, err)

			return
		end

		local _, pos, ang = computeGhostTransform(ply, tr)
		local p, y, r = computeEffectiveAngles(ply)
		sendUpdate(toolState.movingEnt, {
			pos = pos or tr.HitPos,
			angP = ang and ang.p or p,
			angY = ang and ang.y or y,
			angR = ang and ang.r or r,
			factionID = toolState.draftFaction,
			stationLabel = toolState.draftLabel,
		})

		return
	end

	local aimed = getAimedComputer(tr)

	if IsValid(aimed) then
		openConfigMenu(aimed)

		return
	end

	local valid, err = computePlacementInfo(ply, tr)

	if not valid then
		showFeedback(false, err)

		return
	end

	local _, pos, ang = computeGhostTransform(ply, tr)
	local p, y, r = computeEffectiveAngles(ply)
	sendSpawn(pos or tr.HitPos, ang and ang.p or p, ang and ang.y or y, ang and ang.r or r,
		toolState.draftFaction, toolState.draftLabel)
end

function SWEP:OnToolSecondary()
	local ply = self:GetOwner()
	if not IsValid(ply) or ply ~= LocalPlayer() then return end

	if not Tool.CanManage(ply) then
		showFeedback(false, "Permission " .. Tool.GetPrivilegeName() .. " requise.")

		return
	end

	if IsValid(toolState.movingEnt) then
		toolState.movingEnt = nil
		destroyGhost()
		surface.PlaySound("ui/buttonclickrelease.wav")
		showFeedback(true, "Déplacement annulé.")

		return
	end

	local tr = computeAimTrace(ply, true)
	local aimed = getAimedComputer(tr)
	surface.PlaySound("ui/buttonclick.wav")
	openConfigMenu(aimed)
end

function SWEP:OnToolReload()
	local ply = self:GetOwner()
	if not IsValid(ply) or ply ~= LocalPlayer() then return end

	local now = CurTime()
	if now < lastReloadAt then return end

	lastReloadAt = now + 0.35

	if not Tool.CanManage(ply) then
		showFeedback(false, "Permission " .. Tool.GetPrivilegeName() .. " requise.")

		return
	end

	local tr = computeAimTrace(ply, true)
	local aimed = getAimedComputer(tr)

	if IsValid(aimed) then
		requestInspect(aimed, false)
		surface.PlaySound("ui/buttonclick.wav")
		confirmDeleteComputer(aimed)

		return
	end

	surface.PlaySound("ui/buttonclick.wav")
	openConfigMenu(nil)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.25)
	if not IsFirstTimePredicted() or game.SinglePlayer() then return end

	self:OnToolPrimary()
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.25)
	if not IsFirstTimePredicted() or game.SinglePlayer() then return end

	self:OnToolSecondary()
end

function SWEP:Reload()
	if not IsFirstTimePredicted() or game.SinglePlayer() then return end

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:KeyPressed(IN_RELOAD) then return end

	self:OnToolReload()
end

function SWEP:Deploy()
	local owner = self:GetOwner()

	if owner == LocalPlayer() and Tool.CanManage(owner) then
		installToolHooks()
	end

	return true
end

function SWEP:Holster()
	if self:GetOwner() == LocalPlayer() then
		cleanupToolHooks()
	end

	return true
end

function SWEP:OnRemove()
	if self:GetOwner() == LocalPlayer() then
		cleanupToolHooks()
	end
end

hook.Add("ShutDown", "ParadoxMRP:ComputerToolCleanup", function()
	cleanupToolHooks()
	detachEscapeHook()
end)

local function refreshHudCache(ply, tr)
	local p, y, r = computeEffectiveAngles(ply)
	local rp = math.floor(p + 0.5)
	local ry = math.floor(y + 0.5)
	local rr = math.floor(r + 0.5)

	if IsValid(toolState.movingEnt) then
		local valid, err = computePlacementInfo(ply, tr)
		local errStr = err or ""

		if hudCache.mode == 1 and hudCache.p == rp and hudCache.y == ry and hudCache.r == rr
			and hudCache.axis == toolState.activeAxis and hudCache.valid == valid and hudCache.err == errStr then
			return
		end

		hudCache.mode, hudCache.p, hudCache.y, hudCache.r = 1, rp, ry, rr
		hudCache.axis, hudCache.valid, hudCache.err = toolState.activeAxis, valid, errStr
		hudCache.header = "OUTIL ORDINATEUR · DÉPLACEMENT"
		hudCache.badge = string.format("X %d° · Y %d° · Z %d°", rp, ry, rr)
		hudCache.line3 = valid
			and "Clic G : Reposer & sauvegarder · Molette : Axe " .. Tool.AxisNames[toolState.activeAxis]
			or errStr
		hudCache.line4 = "Alt : Changer d'axe (Y/X/Z) · Shift : ±5° · Ctrl : ±1° · Clic D : Annuler"
		hudCache.accent = valid and colHudGreen or colHudRed

		return
	end

	local aimed = getAimedComputer(tr)

	if IsValid(aimed) then
		requestInspect(aimed, false)
		local idx = aimed:EntIndex()
		local cached = inspectCache[idx]
		local ang = aimed:GetAngles()
		local ap = math.floor(Tool.NormalizeAngle(ang.p) + 0.5)
		local ay = math.floor(Tool.NormalizeAngle(ang.y) + 0.5)
		local ar = math.floor(Tool.NormalizeAngle(ang.r) + 0.5)
		local stKind = cached and cached.received and cached.storageKind or -1
		local stID = cached and cached.received and (cached.storedID or 0) or -1

		if hudCache.mode == 2 and hudCache.targetKey == idx and hudCache.p == ap and hudCache.y == ay
			and hudCache.r == ar and hudCache.storage == stKind and hudCache.storedID == stID then
			return
		end

		hudCache.mode, hudCache.targetKey = 2, idx
		hudCache.p, hudCache.y, hudCache.r = ap, ay, ar
		hudCache.storage, hudCache.storedID = stKind, stID
		hudCache.header = "CIBLE · COMMON COMPUTER"

		if stKind == Storage.SQL then
			hudCache.badge = "SQL #" .. stID
			hudCache.accent = colHudGreen
		elseif stKind == Storage.PERMA then
			hudCache.badge = "PARADOX #" .. stID
			hudCache.accent = colHudAccent
		elseif stKind == Storage.NONE then
			hudCache.badge = "NON SAUVEGARDÉ"
			hudCache.accent = colHudGold
		else
			hudCache.badge = "LECTURE..."
			hudCache.accent = colHudGold
		end

		hudCache.line3 = "Clic G / Clic D : Éditer angles XYZ & config · R : Supprimer"
		hudCache.line4 = string.format("Angles actuels : X %d° · Y %d° · Z %d°", ap, ay, ar)

		return
	end

	local valid, err = computePlacementInfo(ply, tr)
	local errStr = err or ""

	if hudCache.mode == 3 and hudCache.p == rp and hudCache.y == ry and hudCache.r == rr
		and hudCache.axis == toolState.activeAxis and hudCache.rel == toolState.relativeYaw
		and hudCache.zOff == toolState.heightOffset and hudCache.valid == valid and hudCache.err == errStr then
		return
	end

	hudCache.mode, hudCache.p, hudCache.y, hudCache.r = 3, rp, ry, rr
	hudCache.axis, hudCache.rel, hudCache.zOff = toolState.activeAxis, toolState.relativeYaw, toolState.heightOffset
	hudCache.valid, hudCache.err = valid, errStr
	hudCache.header = "OUTIL ORDINATEUR · COMMON COMPUTER"
	hudCache.badge = string.format("X %d° · Y %d° · Z %d°", rp, ry, rr)
	hudCache.line3 = valid
		and ("Clic G : Placer (SQL) · Clic D : Angles XYZ & Config · Molette : " .. Tool.AxisNames[toolState.activeAxis])
		or errStr
	hudCache.line4 = string.format(
		"Alt : Axe Y/X/Z · Shift ±5° · Ctrl ±1° · Hauteur %+d u · %s",
		math.floor(toolState.heightOffset + 0.5),
		toolState.relativeYaw and "Relatif" or "Absolu"
	)
	hudCache.accent = valid and colHudAccent or colHudRed
end

function SWEP:DrawHUD()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	if not Tool.CanManage(ply) then
		if toolState.hooksActive then
			cleanupToolHooks()
		end

		return
	end

	installToolHooks()

	if IsValid(activeMenu) or IsValid(activeConfirm) then return end

	local tr = computeAimTrace(ply, false)
	refreshHudCache(ply, tr)

	local u = UI.Scale
	local sw, sh = ScrW(), ScrH()
	local bw = u(600)
	local bh = u(96)
	local bx = math.floor((sw - bw) * 0.5)
	local by = sh - bh - u(104)

	R.Rect(bx, by, bw, bh, 0, colHudBg)
	R.Outline(bx, by, bw, bh, 0, colHudBorder, 1)
	R.Rect(bx, by, u(4), bh, 0, hudCache.accent)

	draw.SimpleText(hudCache.header, MRPUI.Font("action"), bx + u(16), by + u(12),
		colHudText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(hudCache.badge, MRPUI.Font("meta"), bx + bw - u(14), by + u(14),
		hudCache.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	draw.SimpleText(hudCache.line3, MRPUI.Font("meta"), bx + u(16), by + u(44),
		hudCache.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(hudCache.line4, MRPUI.Font("meta12"), bx + u(16), by + u(68),
		colHudMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end


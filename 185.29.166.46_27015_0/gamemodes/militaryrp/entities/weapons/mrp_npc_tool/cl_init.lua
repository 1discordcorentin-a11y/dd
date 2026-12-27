-- oink.industries
-- lua source: gamemodes/militaryrp/entities/weapons/mrp_npc_tool/cl_init.lua
include("shared.lua")

local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local Tool = ParadoxMRP.NPCTool
local Action = Tool.Action

-- Repli si un client a reçu ce fichier avant la nouvelle version de shared.lua.
Tool.EntryKey = Tool.EntryKey or function(def)
	return istable(def) and (def.key or def.class) or nil
end

local RENDER_HOOK_ID = "ParadoxMRP:NPCToolRender3D"
local BIND_HOOK_ID = "ParadoxMRP:NPCToolWheel"
local KEY_HOOK_ID = "ParadoxMRP:NPCToolKeys"
local ESCAPE_HOOK_ID = "ParadoxMRP:NPCToolEscape"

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
local colPanelBg = Color(14, 20, 27, 248)
local colCardBg = Color(20, 27, 34, 236)
local colRowBg = Color(20, 27, 34, 228)
local colRowHover = Color(30, 40, 50, 240)
local colRowSel = Color(38, 50, 62, 246)
local colBadgeOk = Color(87, 220, 171, 36)
local colBadgeWarn = Color(222, 197, 139, 36)
local colBadgeErr = Color(228, 86, 86, 40)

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

local MAX_EXTRA_PADS = 12
local PAD_REMOVE_RADIUS_SQR = 400 * 400
local ZONE_DEFAULT_DIST = 300
local ZONE_LINE_LIFT = 20
local ZONE_ARROW_LIFT = 12
local ZONE_ARROW_WING = 26
local ZONE_MAX_DIST_SQR = 4000 * 4000
local ROTOR_SEGMENTS = 24

local ZONE_PRESETS = {
	infanterie = {
		mins = Vector(-140, -60, 0),
		maxs = Vector(140, 60, 110),
		arrowLen = 110
	},
	blinde = {
		mins = Vector(-180, -75, 0),
		maxs = Vector(180, 75, 120),
		arrowLen = 140
	},
	heliport = {
		mins = Vector(-220, -65, 0),
		maxs = Vector(220, 65, 140),
		arrowLen = 160,
		rotorRadius = 350,
		rotorZ = 155
	}
}

local ROTOR_COS = {}
local ROTOR_SIN = {}

for i = 0, ROTOR_SEGMENTS do
	local angleRad = (i / ROTOR_SEGMENTS) * math.pi * 2
	ROTOR_COS[i] = math.cos(angleRad)
	ROTOR_SIN[i] = math.sin(angleRad)
end

local colZoneMain = Color(87, 220, 171, 235)
local colZoneExtra = Color(85, 173, 255, 220)
local colZoneRotor = Color(222, 197, 139, 190)
local colZoneLink = Color(222, 197, 139, 185)
local colZoneInvalid = Color(228, 86, 86, 235)
local tmpZoneCenter = Vector(0, 0, 0)
local tmpZoneAng = Angle(0, 0, 0)
local tmpZoneLinkStart = Vector(0, 0, 0)
local tmpZoneLinkEnd = Vector(0, 0, 0)
local tmpArrowBase = Vector(0, 0, 0)
local tmpArrowTip = Vector(0, 0, 0)
local tmpArrowWing = Vector(0, 0, 0)
local tmpForward = Vector(0, 0, 0)
local tmpRight = Vector(0, 0, 0)
local tmpRotorA = Vector(0, 0, 0)
local tmpRotorB = Vector(0, 0, 0)

local toolState = {
	selectedClass = "mrp_armorer",
	draftModel = "",
	draftLabel = "",
	draftFaction = "",
	draftCustomID = "",
	draftDealerID = 0,
	draftSpawnZonePos = nil,
	draftSpawnZoneYaw = nil,
	pickingZone = nil,
	yawOffset = 0,
	movingEnt = nil,
	nextSendAt = 0,
	nextInspectAt = 0,
	busy = false,
	busyUntil = 0,
	hooksActive = false,
}

local ghostModel = nil
local ghostModelPath = ""
local ghostLift = 0
local activeMenu = nil
local menuInspectRefresh = nil
local lastReloadAt = 0
local inspectCache = {}
local inspectCount = 0

local cachedTraceFrame = -1
local cachedTracePly = nil

local escWasDown = false
local wasGameUIOpen = false
local escHandledFrame = -1
local escSuppressUntil = 0

local hudCache = {
	mode = 0,
	targetKey = "",
	yaw = 9999,
	badgeState = -1,
	permaID = -1,
	valid = nil,
	err = "",
	model = "",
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
		colRowBg.r, colRowBg.g, colRowBg.b = colors.surface.r, colors.surface.g, colors.surface.b
	end

	if colors.raised then
		colRowHover.r, colRowHover.g, colRowHover.b = colors.raised.r, colors.raised.g, colors.raised.b
	end

	if colors.selected then
		colRowSel.r, colRowSel.g, colRowSel.b = colors.selected.r, colors.selected.g, colors.selected.b
	end

	if colors.gold then
		colHudAccent.r, colHudAccent.g, colHudAccent.b = colors.gold.r, colors.gold.g, colors.gold.b
		colAimBox.r, colAimBox.g, colAimBox.b = colors.gold.r, colors.gold.g, colors.gold.b
	end
end

syncPalette()
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:NPCToolPalette", syncPalette)
hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:NPCToolTheme", syncPalette)

local function detachEscapeHook()
	hook.Remove("PreRender", ESCAPE_HOOK_ID)
	escWasDown = false
	wasGameUIOpen = false
	escSuppressUntil = 0
end

local function closeActiveMenu(suppressGameUI)
	if suppressGameUI then
		local frame = FrameNumber()

		if frame ~= escHandledFrame then
			escHandledFrame = frame
			escWasDown = true
			wasGameUIOpen = false
			escSuppressUntil = SysTime() + ESCAPE_SUPPRESS_SECONDS

			if gui and isfunction(gui.HideGameUI) then
				gui.HideGameUI()
			end
		end
	end

	if IsValid(activeMenu) then
		activeMenu:Remove()
	end

	activeMenu = nil
	menuInspectRefresh = nil
end

local function attachEscapeHook()
	escWasDown = input and isfunction(input.IsKeyDown) and input.IsKeyDown(KEY_ESCAPE) or false
	wasGameUIOpen = gui and isfunction(gui.IsGameUIVisible) and gui.IsGameUIVisible() or false
	escHandledFrame = -1
	escSuppressUntil = 0

	hook.Add("PreRender", ESCAPE_HOOK_ID, function()
		local now = SysTime()
		local escDown = input.IsKeyDown(KEY_ESCAPE)
		local gameUIOpen = gui.IsGameUIVisible()
		local escRising = escDown and not escWasDown
		local uiRising = gameUIOpen and not wasGameUIOpen
		escWasDown = escDown
		wasGameUIOpen = gameUIOpen

		if not IsValid(activeMenu) then
			if escRising or now >= escSuppressUntil then
				detachEscapeHook()

				return
			end

			if gameUIOpen then
				gui.HideGameUI()
				wasGameUIOpen = false
			end

			return
		end

		if now < escSuppressUntil then
			if gameUIOpen then
				gui.HideGameUI()
				wasGameUIOpen = false
			end

			return
		end

		if escRising or uiRising then
			closeActiveMenu(true)
			wasGameUIOpen = false
		end
	end)
end

local function showFeedback(ok, message)
	if not isstring(message) or message == "" then return end

	if ParadoxMRP.Toast then
		ParadoxMRP.Toast(message, ok and "success" or "error", 4, "Outil PNJ", "npc_tool")

		return
	end

	chat.AddText(ok and colHudGreen or colHudRed, "[OUTIL PNJ] ", colHudText, message)
end

local function isHoldingTool(ply)
	if not IsValid(ply) then return false end

	local wep = ply:GetActiveWeapon()

	return IsValid(wep) and wep:GetClass() == "mrp_npc_tool"
end

local function getSelectedEntry()
	local entry = Tool.GetEntry(toolState.selectedClass)
	if entry then return entry end

	local catalog = Tool.GetCatalog()

	if catalog[1] then
		toolState.selectedClass = Tool.EntryKey(catalog[1])

		return catalog[1]
	end

	return nil
end

local function selectClass(className)
	local entry = Tool.GetEntry(className)
	if not entry then return end

	toolState.selectedClass = Tool.EntryKey(entry)
	toolState.draftModel = ""
	toolState.draftLabel = entry.defaultLabel or ""
	toolState.draftFaction = entry.fixedFaction or ""
	toolState.draftCustomID = ""
	toolState.draftDealerID = 0
	toolState.draftSpawnZonePos = nil
	toolState.draftSpawnZoneYaw = nil
end

local function destroyGhost()
	if IsValid(ghostModel) then
		ghostModel:Remove()
	end

	ghostModel = nil
	ghostModelPath = ""
	ghostLift = 0
end

local function ensureGhost(modelPath)
	if IsValid(ghostModel) and ghostModelPath == modelPath then
		return ghostModel
	end

	destroyGhost()

	local safeModel = (isstring(modelPath) and modelPath ~= "" and util.IsValidModel(modelPath))
		and modelPath or "models/Humans/Group03/male_07.mdl"
	local ent = ClientsideModel(safeModel, RENDERGROUP_TRANSLUCENT)
	if not IsValid(ent) then return nil end

	ent:SetMaterial("models/debug/debugwhite")
	ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
	ent:SetColor(colGhostValid)
	ent:DrawShadow(false)

	local idle = ent:SelectWeightedSequence(ACT_IDLE)

	if idle < 0 then
		idle = ent:LookupSequence("idle_all_01")
	end

	if idle >= 0 then
		ent:ResetSequence(idle)
	end

	local mins = ent:OBBMins()
	ghostLift = mins and math.max(0, -mins.z) or 0
	ghostModel = ent
	ghostModelPath = safeModel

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

local function getAimedManagedEntity(tr)
	if IsValid(toolState.movingEnt) then return nil, nil end
	if not tr or not IsValid(tr.Entity) then return nil, nil end

	local ent = tr.Entity
	local entry = Tool.GetEntry(ent:GetClass())
	if not entry then return nil, nil end

	return ent, entry
end

local function computePlacementInfo(ply, tr)
	if not tr or not tr.Hit or tr.HitSky then
		return false, "Visez une surface au sol."
	end

	if tr.HitNormal.z <= 0.5 then
		return false, "Surface trop inclinée pour placer un PNJ."
	end

	if ply:EyePos():DistToSqr(tr.HitPos) > Tool.MAX_PLACE_DIST_SQR then
		return false, "Trop éloigné (max 600 u)."
	end

	return true, nil
end

local function computeGhostTransform(ply, tr, entry, overrideModel)
	local modelPath = overrideModel or Tool.ResolveEntryModel(entry, toolState.draftModel)
	local ent = ensureGhost(modelPath)
	if not IsValid(ent) then return nil, nil end

	local hitPos = tr.HitPos
	tmpGhostPos.x = hitPos.x
	tmpGhostPos.y = hitPos.y
	tmpGhostPos.z = hitPos.z + (entry.isNPC and 0 or ghostLift)

	tmpGhostAng.p = 0
	tmpGhostAng.y = Tool.NormalizeYaw(ply:EyeAngles().y + 180 + toolState.yawOffset)
	tmpGhostAng.r = 0

	ent:SetPos(tmpGhostPos)
	ent:SetAngles(tmpGhostAng)

	return ent, tmpGhostPos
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
		if inspectCount >= INSPECT_CACHE_MAX then
			inspectCache = {}
			inspectCount = 0
		end

		cached = {requestedAt = now}
		inspectCache[idx] = cached
		inspectCount = inspectCount + 1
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

local function writeOptionalConfig(cfg, allowEmptyModel)
	local hasModel = isstring(cfg.model) and (allowEmptyModel or cfg.model ~= "")
	net.WriteBool(hasModel)

	if hasModel then
		net.WriteString(cfg.model)
	end

	local hasLabel = cfg.label ~= nil
	net.WriteBool(hasLabel)

	if hasLabel then
		net.WriteString(cfg.label)
	end

	local hasFaction = cfg.faction ~= nil
	net.WriteBool(hasFaction)

	if hasFaction then
		net.WriteString(cfg.faction)
	end

	local hasCustomID = cfg.customID ~= nil
	net.WriteBool(hasCustomID)

	if hasCustomID then
		net.WriteString(cfg.customID)
	end

	local hasDealerID = isnumber(cfg.dealerID)
	net.WriteBool(hasDealerID)

	if hasDealerID then
		net.WriteUInt(math.Clamp(math.floor(cfg.dealerID), 0, 65535), 16)
	end
end

local function sendSpawn(entry, pos, yaw)
	if not canSendAction() then return end

	net.Start(Tool.NET_ACTION)
	net.WriteUInt(Action.SPAWN, Tool.ActionBits)
	net.WriteString(Tool.EntryKey(entry))
	net.WriteFloat(pos.x)
	net.WriteFloat(pos.y)
	net.WriteFloat(pos.z)
	net.WriteFloat(yaw)
	writeOptionalConfig({
		model = entry.allowModel and toolState.draftModel or nil,
		label = entry.hasLabel and toolState.draftLabel or nil,
		faction = entry.hasFaction and toolState.draftFaction or nil,
		customID = entry.hasCustomID and toolState.draftCustomID or nil,
		dealerID = entry.hasDealerID and toolState.draftDealerID or nil,
	}, false)

	if entry.hasSpawnZone or entry.class == "mrp_cardealer" then
		local hasZone = isvector(toolState.draftSpawnZonePos) and isnumber(toolState.draftSpawnZoneYaw)
		net.WriteBool(hasZone)

		if hasZone then
			net.WriteVector(toolState.draftSpawnZonePos)
			net.WriteFloat(toolState.draftSpawnZoneYaw)
		end
	end

	net.SendToServer()
end

local function sendUpdate(ent, opts, allowEmptyModel)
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

	local hasYaw = isnumber(opts.yaw)
	net.WriteBool(hasYaw)

	if hasYaw then
		net.WriteFloat(opts.yaw)
	end

	writeOptionalConfig(opts, allowEmptyModel == true)
	net.SendToServer()
end

local function sendSave(ent, pos, yaw)
	if not IsValid(ent) or not canSendAction() then return end

	net.Start(Tool.NET_ACTION)
	net.WriteUInt(Action.SAVE, Tool.ActionBits)
	net.WriteEntity(ent)

	local hasPos = isvector(pos)
	net.WriteBool(hasPos)

	if hasPos then
		net.WriteFloat(pos.x)
		net.WriteFloat(pos.y)
		net.WriteFloat(pos.z)
	end

	local hasYaw = isnumber(yaw)
	net.WriteBool(hasYaw)

	if hasYaw then
		net.WriteFloat(yaw)
	end

	net.SendToServer()
end

local function sendDelete(ent)
	if not IsValid(ent) or not canSendAction() then return end

	net.Start(Tool.NET_ACTION)
	net.WriteUInt(Action.DELETE, Tool.ActionBits)
	net.WriteEntity(ent)
	net.SendToServer()
end

local function sendSetSpawnZone(ent, pos, yaw)
	if not IsValid(ent) or not canSendAction() then return end

	net.Start(Tool.NET_ACTION)
	net.WriteUInt(Action.SET_SPAWN_ZONE, Tool.ActionBits)
	net.WriteUInt(ent:EntIndex(), 16)
	net.WriteVector(pos)
	net.WriteFloat(Tool.NormalizeYaw(yaw))
	net.SendToServer()
end

local function sendResetSpawnZone(ent)
	if not IsValid(ent) or not canSendAction() then return end

	net.Start(Tool.NET_ACTION)
	net.WriteUInt(Action.RESET_SPAWN_ZONE, Tool.ActionBits)
	net.WriteUInt(ent:EntIndex(), 16)
	net.SendToServer()
end

local function sendSpawnPad(ent, op, pos, yaw)
	if not IsValid(ent) or not canSendAction() then return end

	net.Start(Tool.NET_ACTION)
	net.WriteUInt(Action.SPAWN_PAD, Tool.ActionBits)
	net.WriteUInt(ent:EntIndex(), 16)
	net.WriteUInt(op, 2)

	if op == 0 or op == 1 then
		net.WriteVector(pos)
	end

	if op == 0 then
		net.WriteFloat(Tool.NormalizeYaw(yaw))
	end

	net.SendToServer()
end

local EMPTY_PADS = {}
local padsCacheByDealer = {}
local DELETABLE_EXTERNAL_CLASSES = {
	mrp_armorer = true,
	mrp_vehicle_spawner = true,
	mrp_cardealer = true,
}

local function readNetPadList()
	local dealerID = net.ReadUInt(16)
	local count = net.ReadUInt(4)

	if count == 0 then
		return dealerID, nil
	end

	local list = {}

	for i = 1, count do
		list[i] = {
			offset = net.ReadVector(),
			yaw = net.ReadFloat(),
		}
	end

	return dealerID, list
end

net.Receive("ParadoxMRP:CarDealerPadsSync", function()
	local mode = net.ReadUInt(2)

	if mode == 1 then
		padsCacheByDealer = {}
		local dealerCount = net.ReadUInt(12)

		for _ = 1, dealerCount do
			local dealerID, list = readNetPadList()

			if dealerID > 0 and list then
				padsCacheByDealer[dealerID] = list
			end
		end

		return
	end

	if mode == 2 then
		local dealerID, list = readNetPadList()

		if dealerID > 0 then
			padsCacheByDealer[dealerID] = list
		end
	end
end)

-- Plaques supplémentaires d'un concessionnaire (alimentées par ParadoxMRP:CarDealerPadsSync).
local function readSpawnPads(ent)
	if not IsValid(ent) or not ent.GetDealerID then return EMPTY_PADS end

	local dealerID = ent:GetDealerID()

	if not isnumber(dealerID) or dealerID <= 0 then return EMPTY_PADS end

	return padsCacheByDealer[dealerID] or EMPTY_PADS
end

local function adjustYaw(delta)
	toolState.yawOffset = Tool.NormalizeYaw(toolState.yawOffset + delta)
	surface.PlaySound("ui/buttonrollover.wav")
end

local function cleanupToolHooks()
	if toolState.hooksActive then
		hook.Remove("PostDrawTranslucentRenderables", RENDER_HOOK_ID)
		hook.Remove("PlayerBindPress", BIND_HOOK_ID)
		hook.Remove("PlayerButtonDown", KEY_HOOK_ID)
		toolState.hooksActive = false
	end

	toolState.movingEnt = nil
	toolState.pickingZone = nil
	cachedTraceFrame = -1
	cachedTracePly = nil
	destroyGhost()
end

local function drawAimedHighlight(ent)
	local pos = ent:GetPos()
	local ang = ent:GetAngles()
	tmpBoxPos.x, tmpBoxPos.y, tmpBoxPos.z = pos.x, pos.y, pos.z
	tmpBoxAng.p, tmpBoxAng.y, tmpBoxAng.r = ang.p, ang.y, ang.r

	render.SetColorMaterial()
	render.DrawWireframeBox(tmpBoxPos, tmpBoxAng, ent:OBBMins(), ent:OBBMaxs(), colAimBox, true)
end

local function resolveDealerKind(ent, entry)
	local cd = ParadoxMRP and ParadoxMRP.CarDealer
	local fromLabel = cd and cd.DealerKindFromLabel

	if IsValid(ent) then
		local kind = ent.GetDealerKind and ent:GetDealerKind() or ""

		if ZONE_PRESETS[kind] then return kind end

		if fromLabel and ent.GetDealerLabel then
			local inferred = fromLabel(ent:GetDealerLabel())

			if ZONE_PRESETS[inferred] then return inferred end
		end

		return "infanterie"
	end

	if istable(entry) and ZONE_PRESETS[entry.fixedKind] then
		return entry.fixedKind
	end

	if fromLabel and isstring(toolState.draftLabel) and toolState.draftLabel ~= "" then
		local inferred = fromLabel(toolState.draftLabel)

		if ZONE_PRESETS[inferred] then return inferred end
	end

	return "infanterie"
end

local function findClosestPadIndex(ent, hitPos)
	if not IsValid(ent) or not hitPos then return nil end

	local entPos = ent:GetPos()
	local pads = readSpawnPads(ent)
	local bestIndex
	local bestDistSqr

	for i, pad in ipairs(pads) do
		local dx = (entPos.x + pad.offset.x) - hitPos.x
		local dy = (entPos.y + pad.offset.y) - hitPos.y
		local dz = (entPos.z + pad.offset.z) - hitPos.z
		local distSqr = dx * dx + dy * dy + dz * dz

		if distSqr <= PAD_REMOVE_RADIUS_SQR and (not bestDistSqr or distSqr < bestDistSqr) then
			bestIndex, bestDistSqr = i, distSqr
		end
	end

	return bestIndex
end

local function drawSpawnZonePreview(originPos, centerPos, yaw, color, preset)
	local boxCol = color or colZoneMain
	local linkCol = boxCol == colZoneInvalid and colZoneInvalid or colZoneLink
	local spec = preset or ZONE_PRESETS.infanterie
	local arrowLen = spec.arrowLen
	local rad = math.rad(yaw)
	local cosY = math.cos(rad)
	local sinY = math.sin(rad)

	tmpForward.x, tmpForward.y, tmpForward.z = cosY, sinY, 0
	tmpRight.x, tmpRight.y, tmpRight.z = sinY, -cosY, 0
	tmpZoneAng.p, tmpZoneAng.y, tmpZoneAng.r = 0, yaw, 0

	render.SetColorMaterial()

	if originPos then
		tmpZoneLinkStart.x = originPos.x
		tmpZoneLinkStart.y = originPos.y
		tmpZoneLinkStart.z = originPos.z + ZONE_LINE_LIFT

		tmpZoneLinkEnd.x = centerPos.x
		tmpZoneLinkEnd.y = centerPos.y
		tmpZoneLinkEnd.z = centerPos.z + ZONE_LINE_LIFT

		render.DrawLine(tmpZoneLinkStart, tmpZoneLinkEnd, linkCol, true)
	end

	render.DrawWireframeBox(centerPos, tmpZoneAng, spec.mins, spec.maxs, boxCol, true)

	tmpArrowBase.x = centerPos.x
	tmpArrowBase.y = centerPos.y
	tmpArrowBase.z = centerPos.z + ZONE_ARROW_LIFT

	tmpArrowTip.x = tmpArrowBase.x + tmpForward.x * arrowLen
	tmpArrowTip.y = tmpArrowBase.y + tmpForward.y * arrowLen
	tmpArrowTip.z = tmpArrowBase.z
	render.DrawLine(tmpArrowBase, tmpArrowTip, boxCol, true)

	tmpArrowWing.x = tmpArrowTip.x - tmpForward.x * ZONE_ARROW_WING + tmpRight.x * ZONE_ARROW_WING
	tmpArrowWing.y = tmpArrowTip.y - tmpForward.y * ZONE_ARROW_WING + tmpRight.y * ZONE_ARROW_WING
	tmpArrowWing.z = tmpArrowTip.z
	render.DrawLine(tmpArrowTip, tmpArrowWing, boxCol, true)

	tmpArrowWing.x = tmpArrowTip.x - tmpForward.x * ZONE_ARROW_WING - tmpRight.x * ZONE_ARROW_WING
	tmpArrowWing.y = tmpArrowTip.y - tmpForward.y * ZONE_ARROW_WING - tmpRight.y * ZONE_ARROW_WING
	tmpArrowWing.z = tmpArrowTip.z
	render.DrawLine(tmpArrowTip, tmpArrowWing, boxCol, true)

	if spec.rotorRadius then
		local radius = spec.rotorRadius
		local rz = centerPos.z + spec.rotorZ
		local rotorCol = boxCol == colZoneInvalid and colZoneInvalid or colZoneRotor

		for i = 0, ROTOR_SEGMENTS - 1 do
			tmpRotorA.x = centerPos.x + ROTOR_COS[i] * radius
			tmpRotorA.y = centerPos.y + ROTOR_SIN[i] * radius
			tmpRotorA.z = rz

			tmpRotorB.x = centerPos.x + ROTOR_COS[i + 1] * radius
			tmpRotorB.y = centerPos.y + ROTOR_SIN[i + 1] * radius
			tmpRotorB.z = rz

			render.DrawLine(tmpRotorA, tmpRotorB, rotorCol, true)
		end
	end
end

local function drawDealerExistingPads(ent, preset, highlightPadIndex)
	local entPos = ent:GetPos()

	if ent.GetHasCustomSpawn and ent:GetHasCustomSpawn() then
		local zPos = ent:GetSpawnZonePos()
		tmpZoneCenter.x, tmpZoneCenter.y, tmpZoneCenter.z = zPos.x, zPos.y, zPos.z
		drawSpawnZonePreview(entPos, tmpZoneCenter, ent:GetSpawnZoneYaw(), colZoneMain, preset)
	else
		local entYaw = ent:GetAngles().y
		local rad = math.rad(entYaw)
		tmpZoneCenter.x = entPos.x + math.cos(rad) * ZONE_DEFAULT_DIST
		tmpZoneCenter.y = entPos.y + math.sin(rad) * ZONE_DEFAULT_DIST
		tmpZoneCenter.z = entPos.z
		drawSpawnZonePreview(entPos, tmpZoneCenter, entYaw, colZoneMain, preset)
	end

	for i, pad in ipairs(readSpawnPads(ent)) do
		tmpZoneCenter.x = entPos.x + pad.offset.x
		tmpZoneCenter.y = entPos.y + pad.offset.y
		tmpZoneCenter.z = entPos.z + pad.offset.z
		local col = highlightPadIndex == i and colZoneInvalid or colZoneExtra
		drawSpawnZonePreview(entPos, tmpZoneCenter, pad.yaw, col, preset)
	end
end

local function computeZonePickInfo(tr, pick)
	if pick.padOp == 1 then
		if not IsValid(pick.ent) then
			return false, "Concessionnaire introuvable."
		end

		if #readSpawnPads(pick.ent) == 0 then
			return false, "Aucune plaque supplémentaire sur ce concessionnaire."
		end

		if not tr or not tr.Hit or tr.HitSky then
			return false, "Visez une plaque supplémentaire à retirer."
		end

		if not findClosestPadIndex(pick.ent, tr.HitPos) then
			return false, "Visez une plaque supplémentaire (à moins de 400 u)."
		end

		return true, nil
	end

	if not tr or not tr.Hit or tr.HitSky then
		return false, "Visez une surface au sol."
	end

	if tr.HitNormal.z <= 0.5 then
		return false, "Surface trop inclinée pour une zone véhicule."
	end

	if not pick.isDraft then
		if not IsValid(pick.ent) then
			return false, "Concessionnaire introuvable."
		end

		if pick.padOp == 0 and #readSpawnPads(pick.ent) >= MAX_EXTRA_PADS then
			return false, "Maximum " .. MAX_EXTRA_PADS .. " plaques supplémentaires atteint."
		end

		if tr.HitPos:DistToSqr(pick.ent:GetPos()) > ZONE_MAX_DIST_SQR then
			return false, "Zone trop éloignée du concessionnaire (max 4000 u)."
		end
	end

	return true, nil
end

local function renderPickingZonePreview(tr, pick)
	destroyGhost()

	if not pick.isDraft and not IsValid(pick.ent) then
		toolState.pickingZone = nil

		return
	end

	local entry = pick.isDraft and getSelectedEntry() or nil
	local preset = ZONE_PRESETS[resolveDealerKind(pick.ent, entry)]
	local hasHit = tr and tr.Hit and not tr.HitSky

	if pick.padOp == 1 then
		local targetIdx = hasHit and findClosestPadIndex(pick.ent, tr.HitPos) or nil
		drawDealerExistingPads(pick.ent, preset, targetIdx)

		return
	end

	if not pick.isDraft then
		drawDealerExistingPads(pick.ent, preset, nil)
	end

	if not hasHit then return end

	local valid = computeZonePickInfo(tr, pick)
	local baseCol = pick.padOp == 0 and colZoneExtra or colZoneMain
	local previewCol = valid and baseCol or colZoneInvalid
	local originPos = not pick.isDraft and pick.ent:GetPos() or nil

	tmpZoneCenter.x, tmpZoneCenter.y, tmpZoneCenter.z = tr.HitPos.x, tr.HitPos.y, tr.HitPos.z
	drawSpawnZonePreview(originPos, tmpZoneCenter, pick.yaw, previewCol, preset)
end

local function adjustZoneYaw(delta)
	local pick = toolState.pickingZone

	if not pick then return end

	pick.yaw = Tool.NormalizeYaw(pick.yaw + delta)
	surface.PlaySound("ui/buttonrollover.wav")
end

local function installToolHooks()
	if toolState.hooksActive then return end

	toolState.hooksActive = true

	hook.Add("PostDrawTranslucentRenderables", RENDER_HOOK_ID, function(isDepth, isSkybox)
		if isDepth or isSkybox then return end

		local ply = LocalPlayer()

		if not isHoldingTool(ply) or not ply:Alive() then
			cleanupToolHooks()

			return
		end

		local tr = computeAimTrace(ply, false)
		local pick = toolState.pickingZone

		if pick then
			renderPickingZonePreview(tr, pick)

			return
		end

		local aimedEnt = getAimedManagedEntity(tr)

		if IsValid(aimedEnt) then
			destroyGhost()
			drawAimedHighlight(aimedEnt)

			if aimedEnt:GetClass() == "mrp_cardealer" then
				local preset = ZONE_PRESETS[resolveDealerKind(aimedEnt, nil)]
				drawDealerExistingPads(aimedEnt, preset, nil)
			end

			return
		end

		local entry
		local overrideModel

		if IsValid(toolState.movingEnt) then
			entry = Tool.GetEntry(toolState.movingEnt:GetClass())
			overrideModel = toolState.movingEnt:GetModel()
		else
			entry = getSelectedEntry()
		end

		if not entry or not tr or not tr.Hit or tr.HitSky then
			destroyGhost()

			return
		end

		local ghost = computeGhostTransform(ply, tr, entry, overrideModel)

		if not IsValid(ghost) then return end

		local valid = computePlacementInfo(ply, tr)
		ghost:SetColor(valid and colGhostValid or colGhostInvalid)

		if (entry.hasSpawnZone or entry.class == "mrp_cardealer") and not IsValid(toolState.movingEnt)
			and isvector(toolState.draftSpawnZonePos) and isnumber(toolState.draftSpawnZoneYaw) then
			local preset = ZONE_PRESETS[resolveDealerKind(nil, entry)]
			tmpZoneCenter.x = toolState.draftSpawnZonePos.x
			tmpZoneCenter.y = toolState.draftSpawnZonePos.y
			tmpZoneCenter.z = toolState.draftSpawnZonePos.z
			drawSpawnZonePreview(tmpGhostPos, tmpZoneCenter, toolState.draftSpawnZoneYaw, colZoneMain, preset)
		end
	end)

	hook.Add("PlayerBindPress", BIND_HOOK_ID, function(ply, bind, pressed)
		if not pressed or vgui.CursorVisible() then return end

		if not isHoldingTool(ply) then return end

		if bind ~= "invprev" and bind ~= "invnext" then return end

		local pick = toolState.pickingZone

		if pick and pick.padOp == 1 then return true end

		local step = ply:KeyDown(IN_SPEED) and Tool.YAW_FINE_STEP or Tool.YAW_STEP
		local delta = bind == "invprev" and step or -step

		if pick then
			adjustZoneYaw(delta)
		else
			adjustYaw(delta)
		end

		return true
	end, HOOK_HIGH)

	hook.Add("PlayerButtonDown", KEY_HOOK_ID, function(ply, button)
		if not IsFirstTimePredicted() or vgui.CursorVisible() then return end

		if not isHoldingTool(ply) then return end

		local isPlus = button == KEY_PAD_PLUS or button == KEY_EQUAL
		local isMinus = button == KEY_PAD_MINUS or button == KEY_MINUS

		if not isPlus and not isMinus then return end

		local pick = toolState.pickingZone

		if pick and pick.padOp == 1 then return end

		local step = ply:KeyDown(IN_SPEED) and Tool.YAW_FINE_STEP or Tool.YAW_STEP
		local delta = isPlus and step or -step

		if pick then
			adjustZoneYaw(delta)
		else
			adjustYaw(delta)
		end
	end)
end

local function buildFactionChoices()
	local choices = {{id = "", label = "Toutes factions (Neutre)"}}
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

local function makeLabel(parent, text, topGap)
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

local function createTextField(parent, initialValue, placeholder)
	local u = UI.Scale
	local entry = UI.Create("DTextEntry", parent)
	entry:Dock(TOP)
	entry:SetTall(u(36))
	entry:SetFont(MRPUI.Font("meta"))
	entry:SetValue(initialValue or "")

	if placeholder and entry.SetPlaceholderText then
		entry:SetPlaceholderText(placeholder)
	end

	return entry
end

local function buildModelControls(parent, entry, initialModel)
	local u = UI.Scale
	local modelInput

	if not entry.allowModel then
		makeLabel(parent, "MODÈLE (VERROUILLÉ SUR CETTE ENTITÉ)", 8)
		local fixed = UI.Create("DLabel", parent)
		fixed:Dock(TOP)
		fixed:SetTall(u(22))
		fixed:SetFont(MRPUI.Font("meta12"))
		fixed:SetTextColor(C.text)
		fixed:SetText(entry.defaultModel or "Modèle par défaut")

		return function() return nil end
	end

	makeLabel(parent, "MODÈLE PRÉDÉFINI", 8)
	local presetCombo = UI.Create("DComboBox", parent)
	presetCombo:Dock(TOP)
	presetCombo:SetTall(u(36))
	presetCombo:SetFont(MRPUI.Font("meta"))
	presetCombo:SetSortItems(false)
	presetCombo:AddChoice("Par défaut (" .. (entry.defaultModel or "") .. ")", "", initialModel == "")

	for i = 1, #Tool.ModelPresets do
		local preset = Tool.ModelPresets[i]
		local match = initialModel ~= "" and string.lower(initialModel) == string.lower(preset.path)
		presetCombo:AddChoice(preset.label, preset.path, match)
	end

	makeLabel(parent, "CHEMIN MODÈLE (.MDL) PERSONNALISÉ", 8)
	modelInput = createTextField(parent, initialModel, entry.defaultModel or "models/Humans/Group03/male_07.mdl")

	presetCombo.OnSelect = function(_, _, _, data)
		if IsValid(modelInput) then
			modelInput:SetValue(isstring(data) and data or "")
		end
	end

	return function()
		return IsValid(modelInput) and string.Trim(modelInput:GetValue()) or ""
	end
end

local function buildEntityFields(parent, entry, initial, lockDealerID)
	local u = UI.Scale
	local getModel = buildModelControls(parent, entry, initial.model or "")
	local labelInput
	local factionCombo
	local factionChoices
	local customIDInput
	local dealerIDLabel
	local dealerIDInput
	local isDealerLocked = lockDealerID == true

	if entry.hasLabel then
		makeLabel(parent, "TITRE AFFICHÉ EN 3D", 8)
		labelInput = createTextField(parent, initial.label or entry.defaultLabel or "", entry.defaultLabel)
	end

	if entry.hasFaction then
		makeLabel(parent, "FACTION AUTORISÉE", 8)
		factionChoices = buildFactionChoices()
		factionCombo = UI.Create("DComboBox", parent)
		factionCombo:Dock(TOP)
		factionCombo:SetTall(u(36))
		factionCombo:SetFont(MRPUI.Font("meta"))
		factionCombo:SetSortItems(false)

		local curFac = initial.faction or ""

		for i = 1, #factionChoices do
			local choice = factionChoices[i]
			factionCombo:AddChoice(choice.label, choice.id, choice.id == curFac)
		end
	end

	if entry.hasCustomID then
		makeLabel(parent, string.upper(entry.customIDLabel or "IDENTIFIANT"), 8)
		customIDInput = createTextField(parent, initial.customID or "", "Laisser vide = auto")
	end

	local function applyDealerIDLock(locked, knownID)
		isDealerLocked = locked == true

		if IsValid(dealerIDLabel) then
			dealerIDLabel:SetText(isDealerLocked
				and "IDENTIFIANT CONCESSIONNAIRE (VERROUILLÉ — ZONES LIÉES)"
				or "IDENTIFIANT CONCESSIONNAIRE (0 = AUTO)")
		end

		if not IsValid(dealerIDInput) then return end

		if isnumber(knownID) and knownID > 0 then
			dealerIDInput:SetValue(tostring(knownID))
		end

		if dealerIDInput.SetEditable then
			dealerIDInput:SetEditable(not isDealerLocked)
		end

		if dealerIDInput.SetEnabled then
			dealerIDInput:SetEnabled(not isDealerLocked)
		end
	end

	if entry.hasDealerID then
		dealerIDLabel = makeLabel(parent, "IDENTIFIANT CONCESSIONNAIRE (0 = AUTO)", 8)
		dealerIDInput = createTextField(parent, tostring(initial.dealerID or 0), "0")
		dealerIDInput:SetNumeric(true)
		applyDealerIDLock(isDealerLocked, initial.dealerID)
	end

	local function readFields()
		local facVal

		if IsValid(factionCombo) then
			local _, data = factionCombo:GetSelected()
			facVal = isstring(data) and data or (initial.faction or "")
		end

		local dealerNum

		if IsValid(dealerIDInput) and not isDealerLocked then
			dealerNum = math.Clamp(math.floor(tonumber(dealerIDInput:GetValue()) or 0), 0, 65535)
		end

		return {
			model = entry.allowModel and getModel() or nil,
			label = IsValid(labelInput) and Tool.SanitizeText(labelInput:GetValue(), Tool.MAX_LABEL_LEN) or nil,
			faction = facVal,
			customID = IsValid(customIDInput) and string.Trim(customIDInput:GetValue()) or nil,
			dealerID = dealerNum,
		}
	end

	return readFields, applyDealerIDLock
end

local function formatSpawnZoneState(hasCustom, pos, yaw)
	if hasCustom and isvector(pos) then
		return string.format(
			"Zone personnalisée (%.0f, %.0f, %.0f · %.0f°)",
			pos.x,
			pos.y,
			pos.z,
			math.floor((Tool.NormalizeYaw(yaw or 0)) + 0.5)
		)
	end

	return "Par défaut (300 u devant le PNJ)"
end

local function buildSpawnZoneSection(parent, ent)
	local u = UI.Scale
	makeLabel(parent, "ZONE DE SPAWN VÉHICULE", 12)

	local infoBox = vgui.Create("DPanel", parent)
	infoBox:Dock(TOP)
	infoBox:SetTall(u(34))
	infoBox:DockPadding(u(10), 0, u(10), 0)
	infoBox.Paint = function(_, w, h)
		R.Rect(0, 0, w, h, 0, colCardBg)
		R.Outline(0, 0, w, h, 0, colHudBorder, 1)
	end

	local stateLbl = UI.Create("DLabel", infoBox)
	stateLbl:Dock(FILL)
	stateLbl:SetFont(MRPUI.Font("meta12"))
	stateLbl:SetTextColor(C.text)

	local function refreshZoneLabel()
		if not IsValid(stateLbl) then return end

		if IsValid(ent) then
			local cached = inspectCache[ent:EntIndex()]
			local hasCustom = false
			local pos
			local yaw = 0

			if cached and cached.received then
				hasCustom = cached.hasCustomSpawn == true
				pos = cached.spawnZonePos
				yaw = cached.spawnZoneYaw or 0
			elseif ent.GetHasCustomSpawn and ent:GetHasCustomSpawn() then
				hasCustom = true
				pos = ent:GetSpawnZonePos()
				yaw = ent:GetSpawnZoneYaw()
			end

			stateLbl:SetText(formatSpawnZoneState(hasCustom, pos, yaw))
			stateLbl:SetTextColor(hasCustom and colHudGreen or C.muted)

			return
		end

		local hasDraft = isvector(toolState.draftSpawnZonePos) and isnumber(toolState.draftSpawnZoneYaw)
		stateLbl:SetText(formatSpawnZoneState(hasDraft, toolState.draftSpawnZonePos, toolState.draftSpawnZoneYaw))
		stateLbl:SetTextColor(hasDraft and colHudGreen or C.muted)
	end

	local btnRow = vgui.Create("DPanel", parent)
	btnRow:Dock(TOP)
	btnRow:SetTall(u(34))
	btnRow:DockMargin(0, u(6), 0, 0)
	btnRow.Paint = nil

	local posBtn = styleActionButton(UI.Create("DButton", btnRow), "Définir à ma position", "secondary", "meta12")
	posBtn:Dock(LEFT)
	posBtn:SetWide(u(178))
	posBtn:DockMargin(0, 0, u(6), 0)

	local pickBtn = styleActionButton(UI.Create("DButton", btnRow), "Choisir au viseur (3D)", "secondary", "meta12")
	pickBtn:Dock(LEFT)
	pickBtn:SetWide(u(178))
	pickBtn:DockMargin(0, 0, u(6), 0)

	local resetBtn = styleActionButton(UI.Create("DButton", btnRow), "Réinitialiser", "danger", "meta12")
	resetBtn:Dock(FILL)

	local function applyZone(pos, yaw)
		local cleanYaw = Tool.NormalizeYaw(yaw)

		if IsValid(ent) then
			sendSetSpawnZone(ent, pos, cleanYaw)

			return
		end

		toolState.draftSpawnZonePos = Vector(pos.x, pos.y, pos.z)
		toolState.draftSpawnZoneYaw = cleanYaw
		refreshZoneLabel()
		surface.PlaySound("buttons/button14.wav")
	end

	posBtn.DoClick = function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		applyZone(ply:GetPos(), ply:EyeAngles().y)
	end

	pickBtn.DoClick = function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local isDraft = not IsValid(ent)
		local initialYaw = ply:EyeAngles().y

		if isDraft and isnumber(toolState.draftSpawnZoneYaw) then
			initialYaw = toolState.draftSpawnZoneYaw
		elseif not isDraft and ent.GetHasCustomSpawn and ent:GetHasCustomSpawn() then
			initialYaw = ent:GetSpawnZoneYaw()
		elseif not isDraft then
			initialYaw = ent:GetAngles().y
		end

		toolState.movingEnt = nil
		toolState.pickingZone = {
			ent = isDraft and nil or ent,
			isDraft = isDraft,
			yaw = Tool.NormalizeYaw(initialYaw),
		}
		installToolHooks()
		surface.PlaySound("ui/buttonclick.wav")
		showFeedback(true, "ZONE SPAWN VÉHICULE · Clic G : Valider · Molette : Pivoter · Clic D : Annuler")
		closeActiveMenu(false)
	end

	resetBtn.DoClick = function()
		if IsValid(ent) then
			sendResetSpawnZone(ent)

			return
		end

		toolState.draftSpawnZonePos = nil
		toolState.draftSpawnZoneYaw = nil
		refreshZoneLabel()
		surface.PlaySound("ui/buttonclickrelease.wav")
	end

	-- Plaques supplémentaires (concessionnaire déjà posé) : une sortie libre est cherchée sur
	-- la plaque principale puis sur chacune d'elles, selon la taille du véhicule.
	if IsValid(ent) then
		local padInfo = vgui.Create("DPanel", parent)
		padInfo:Dock(TOP)
		padInfo:SetTall(u(30))
		padInfo:DockMargin(0, u(10), 0, 0)
		padInfo.Paint = function(_, w, h)
			R.Rect(0, 0, w, h, 0, colCardBg)
			R.Outline(0, 0, w, h, 0, colHudBorder, 1)
			local count = #readSpawnPads(ent)
			draw.SimpleText("Plaques supplémentaires : " .. count .. " / " .. MAX_EXTRA_PADS,
				MRPUI.Font("meta12"), u(10), h * 0.5,
				count > 0 and colHudGreen or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		local padRow = vgui.Create("DPanel", parent)
		padRow:Dock(TOP)
		padRow:SetTall(u(34))
		padRow:DockMargin(0, u(6), 0, 0)
		padRow.Paint = nil

		local function startPadPick(op, text)
			local ply = LocalPlayer()
			if not IsValid(ply) or not IsValid(ent) then return end

			toolState.movingEnt = nil
			toolState.pickingZone = {
				ent = ent,
				isDraft = false,
				padOp = op,
				yaw = Tool.NormalizeYaw(ply:EyeAngles().y),
			}
			installToolHooks()
			surface.PlaySound("ui/buttonclick.wav")
			showFeedback(true, text)
			closeActiveMenu(false)
		end

		local addPadBtn = styleActionButton(UI.Create("DButton", padRow), "Ajouter une plaque (viseur)",
			"secondary", "meta12")
		addPadBtn:Dock(LEFT)
		addPadBtn:SetWide(u(178))
		addPadBtn:DockMargin(0, 0, u(6), 0)
		addPadBtn.DoClick = function()
			startPadPick(0, "PLAQUE SUPPLÉMENTAIRE · Clic G : Poser · Molette : Pivoter · Clic D : Annuler")
		end

		local removePadBtn = styleActionButton(UI.Create("DButton", padRow), "Retirer une plaque (viseur)",
			"secondary", "meta12")
		removePadBtn:Dock(LEFT)
		removePadBtn:SetWide(u(178))
		removePadBtn:DockMargin(0, 0, u(6), 0)
		removePadBtn.DoClick = function()
			startPadPick(1, "RETIRER UNE PLAQUE · Clic G sur la plaque · Clic D : Annuler")
		end

		local clearPadBtn = styleActionButton(UI.Create("DButton", padRow), "Tout retirer", "danger", "meta12")
		clearPadBtn:Dock(FILL)
		clearPadBtn.DoClick = function()
			sendSpawnPad(ent, 2)
		end
	end

	refreshZoneLabel()

	return refreshZoneLabel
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
		if code == KEY_ESCAPE then
			closeActiveMenu(true)
		end
	end

	frame.OnRemove = function()
		if activeMenu == frame then
			activeMenu = nil
			menuInspectRefresh = nil
		end

		if SysTime() >= escSuppressUntil then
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

local function confirmDeleteEntity(ent, entry, onConfirmed)
	local cached = inspectCache[ent:EntIndex()]
	local canDeleteExternal = entry and DELETABLE_EXTERNAL_CLASSES[entry.class] == true

	if cached and cached.isExternal and not canDeleteExternal then
		showFeedback(false, "Entité gérée par une table SQL dédiée (lecture seule via Outil PNJ).")

		return
	end

	local label = entry and entry.label or "ce PNJ"
	local detail

	if cached and cached.isExternal then
		detail = string.format("Supprimer %s de la carte ET de sa table SQL dédiée ?", label)
	elseif cached and cached.isPersisted then
		detail = string.format("Supprimer %s de la carte ET de Paradox.Persistence (#%d) ?", label, cached.permaID or 0)
	else
		detail = string.format("Supprimer %s de la carte ?", label)
	end

	if MRPUI and MRPUI.Confirm then
		MRPUI.Confirm("Supprimer le PNJ", detail, function()
			if not IsValid(ent) then return end

			sendDelete(ent)

			if onConfirmed then onConfirmed() end
		end)

		return
	end

	sendDelete(ent)

	if onConfirmed then onConfirmed() end
end

local function openPlacementMenu()
	local catalog = Tool.GetCatalog()

	if #catalog == 0 then
		showFeedback(false, "Aucune classe PNJ enregistrée sur ce gamemode.")

		return
	end

	local currentEntry = getSelectedEntry()
	local frame = createToolFrame(
		"OUTIL PNJ · CONFIGURATION DE PLACEMENT",
		"Sélectionnez un type de PNJ, réglez son modèle puis posez-le au clic gauche (sauvegarde Paradox auto).",
		860, 580
	)
	local u = UI.Scale

	local body = vgui.Create("DPanel", frame)
	body:Dock(FILL)
	body:DockPadding(u(18), u(14), u(18), u(14))
	body.Paint = nil

	local leftScroll = UI.Create("DScrollPanel", body)
	leftScroll:Dock(LEFT)
	leftScroll:SetWide(u(290))
	leftScroll:DockMargin(0, 0, u(16), 0)

	local rightWrap = vgui.Create("DPanel", body)
	rightWrap:Dock(FILL)
	rightWrap.Paint = nil

	local rightScroll = UI.Create("DScrollPanel", rightWrap)
	rightScroll:Dock(FILL)

	local footer = vgui.Create("DPanel", rightWrap)
	footer:Dock(BOTTOM)
	footer:SetTall(u(46))
	footer:DockMargin(0, u(12), 0, 0)
	footer.Paint = nil

	local readFields = nil
	local yawInput = nil

	local function buildRightForm()
		rightScroll:Clear()

		local entry = getSelectedEntry()
		if not entry then return end

		local infoCard = vgui.Create("DPanel", rightScroll)
		infoCard:Dock(TOP)
		infoCard:SetTall(u(66))
		infoCard:DockPadding(u(14), u(10), u(14), u(10))
		infoCard.Paint = function(_, w, h)
			R.Rect(0, 0, w, h, 0, colCardBg)
			R.Outline(0, 0, w, h, 0, colHudBorder, 1)
			R.Rect(0, 0, u(3), h, 0, colHudAccent)
		end

		local nameLbl = UI.Create("DLabel", infoCard)
		nameLbl:Dock(TOP)
		nameLbl:SetTall(u(22))
		nameLbl:SetFont(MRPUI.Font("section"))
		nameLbl:SetTextColor(C.text)
		nameLbl:SetText(entry.label .. "  (" .. entry.class .. ")")

		local descLbl = UI.Create("DLabel", infoCard)
		descLbl:Dock(TOP)
		descLbl:SetTall(u(20))
		descLbl:SetFont(MRPUI.Font("meta12"))
		descLbl:SetTextColor(C.muted)
		descLbl:SetText(entry.desc or "")

		readFields = buildEntityFields(rightScroll, entry, {
			model = toolState.draftModel,
			label = toolState.draftLabel,
			faction = toolState.draftFaction,
			customID = toolState.draftCustomID,
			dealerID = toolState.draftDealerID,
		})

		if entry.hasSpawnZone or entry.class == "mrp_cardealer" then
			buildSpawnZoneSection(rightScroll, nil)
		end

		makeLabel(rightScroll, "DÉCALAGE D'ORIENTATION YAW (°)", 10)
		local yawRow = vgui.Create("DPanel", rightScroll)
		yawRow:Dock(TOP)
		yawRow:SetTall(u(36))
		yawRow.Paint = nil

		local resetYawBtn = styleActionButton(UI.Create("DButton", yawRow), "RÉINIT. 0°", "secondary", "meta")
		resetYawBtn:Dock(RIGHT)
		resetYawBtn:SetWide(u(110))
		resetYawBtn:DockMargin(u(8), 0, 0, 0)

		yawInput = UI.Create("DTextEntry", yawRow)
		yawInput:Dock(FILL)
		yawInput:SetFont(MRPUI.Font("meta"))
		yawInput:SetNumeric(true)
		yawInput:SetValue(tostring(math.floor(toolState.yawOffset + 0.5)))

		resetYawBtn.DoClick = function()
			toolState.yawOffset = 0

			if IsValid(yawInput) then
				yawInput:SetValue("0")
			end
		end
	end

	local applyBtn = styleActionButton(UI.Create("DButton", footer), "APPLIQUER AU GHOST & FERMER", "primary", "section")
	applyBtn:Dock(FILL)
	applyBtn.DoClick = function()
		local entry = getSelectedEntry()
		if not entry or not readFields then return end

		local vals = readFields()

		if vals.model and vals.model ~= "" and not Tool.ValidateModelPath(vals.model) then
			showFeedback(false, "Chemin de modèle invalide (attendu : models/.../*.mdl).")

			return
		end

		toolState.draftModel = vals.model or ""
		toolState.draftLabel = vals.label or ""
		toolState.draftFaction = vals.faction or ""
		toolState.draftCustomID = vals.customID or ""
		toolState.draftDealerID = vals.dealerID or 0

		if IsValid(yawInput) then
			local num = tonumber(yawInput:GetValue())

			if isnumber(num) and Tool.IsFiniteAngle(num) then
				toolState.yawOffset = Tool.NormalizeYaw(num)
			end
		end

		destroyGhost()
		surface.PlaySound("buttons/button14.wav")
		closeActiveMenu(false)
	end

	for i = 1, #catalog do
		local def = catalog[i]
		local row = vgui.Create("DButton", leftScroll)
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, u(6))
		row:SetTall(u(50))
		row:SetText("")

		local rowSub = def.category .. " · " .. def.class

		row.Paint = function(self, w, h)
			local selected = toolState.selectedClass == Tool.EntryKey(def)
			local bg = selected and colRowSel or (self:IsHovered() and colRowHover or colRowBg)
			R.Rect(0, 0, w, h, 0, bg)
			R.Outline(0, 0, w, h, 0, selected and colHudAccent or colHudBorder, 1)

			if selected then
				R.Rect(0, 0, u(3), h, 0, colHudAccent)
			end

			draw.SimpleText(def.label, MRPUI.Font("meta"), u(12), u(15),
				colHudText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(rowSub, MRPUI.Font("meta12"), u(12), u(35),
				colHudMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		row.DoClick = function()
			selectClass(Tool.EntryKey(def))
			surface.PlaySound("ui/buttonclick.wav")
			buildRightForm()
		end
	end

	if currentEntry then
		buildRightForm()
	end
end

local function readInitialEntityValues(ent, entry)
	local cached = inspectCache[ent:EntIndex()] or {}
	local label = cached.label or ""
	local faction = cached.faction or ""
	local customID = cached.customID or ""
	local dealerID = cached.dealerID or 0

	if label == "" and ent.GetArmorerLabel then label = ent:GetArmorerLabel() end
	if label == "" and ent.GetDealerLabel then label = ent:GetDealerLabel() end
	if faction == "" and ent.GetDealerFaction then faction = ent:GetDealerFaction() end
	if faction == "" and ent.GetGarageFaction then faction = ent:GetGarageFaction() end
	if customID == "" and ent.GetPointID then customID = ent:GetPointID() end
	if customID == "" and ent.GetGarageID then customID = ent:GetGarageID() end
	if dealerID == 0 and ent.GetDealerID then dealerID = ent:GetDealerID() end

	local curModel = ent:GetModel() or ""

	if string.lower(curModel) == string.lower(entry.defaultModel or "") then
		curModel = ""
	end

	return {
		model = curModel,
		label = label,
		faction = faction,
		customID = customID,
		dealerID = dealerID,
	}
end

local function openEditMenu(ent, entry)
	if not IsValid(ent) then return end

	requestInspect(ent, true)

	local entIdx = ent:EntIndex()
	local frame = createToolFrame(
		"ÉDITION PNJ · " .. string.upper(entry.label),
		"Modifiez l'apparence, l'orientation ou la configuration puis sauvegardez dans Paradox.Persistence.",
		640, 600
	)
	local u = UI.Scale

	local body = vgui.Create("DPanel", frame)
	body:Dock(FILL)
	body:DockPadding(u(20), u(14), u(20), u(14))
	body.Paint = nil

	local statusCard = vgui.Create("DPanel", body)
	statusCard:Dock(TOP)
	statusCard:SetTall(u(54))
	statusCard:DockPadding(u(14), u(8), u(14), u(8))
	statusCard:DockMargin(0, 0, 0, u(10))

	local statusHeader = entry.class .. " · Entité #" .. entIdx
	local statusText = "Lecture du statut Paradox.Persistence..."
	local statusBg = colBadgeWarn
	local statusCol = colHudGold
	local isReadOnly = false

	local scroll = UI.Create("DScrollPanel", body)
	scroll:Dock(FILL)

	local hasSpawnZone = entry.hasSpawnZone == true or entry.class == "mrp_cardealer"
	local canDeleteExternal = DELETABLE_EXTERNAL_CLASSES[entry.class] == true
	local initial = readInitialEntityValues(ent, entry)
	local initialCached = inspectCache[entIdx]
	local initialLockDealer = entry.class == "mrp_cardealer"
		and initialCached ~= nil and (initialCached.isPersisted == true or initialCached.isExternal == true)
	local readFields, setDealerIDLock = buildEntityFields(scroll, entry, initial, initialLockDealer)
	local refreshZoneLabel = hasSpawnZone and buildSpawnZoneSection(scroll, ent) or nil

	makeLabel(scroll, "ORIENTATION YAW (°)", 10)
	local yawRow = vgui.Create("DPanel", scroll)
	yawRow:Dock(TOP)
	yawRow:SetTall(u(36))
	yawRow.Paint = nil

	local faceMeBtn = styleActionButton(UI.Create("DButton", yawRow), "ORIENTER VERS MOI", "secondary", "meta")
	faceMeBtn:Dock(RIGHT)
	faceMeBtn:SetWide(u(168))
	faceMeBtn:DockMargin(u(8), 0, 0, 0)

	local yawInput = UI.Create("DTextEntry", yawRow)
	yawInput:Dock(FILL)
	yawInput:SetFont(MRPUI.Font("meta"))
	yawInput:SetNumeric(true)
	yawInput:SetValue(tostring(math.floor(Tool.NormalizeYaw(ent:GetAngles().y) + 0.5)))

	faceMeBtn.DoClick = function()
		local ply = LocalPlayer()
		if not IsValid(ply) or not IsValid(ent) then return end

		local dir = ply:GetPos() - ent:GetPos()
		local yaw = Tool.NormalizeYaw(dir:Angle().y)

		if IsValid(yawInput) then
			yawInput:SetValue(tostring(math.floor(yaw + 0.5)))
		end
	end

	local moveRow = vgui.Create("DPanel", scroll)
	moveRow:Dock(TOP)
	moveRow:SetTall(u(40))
	moveRow:DockMargin(0, u(12), 0, 0)
	moveRow.Paint = nil

	local moveBtn = styleActionButton(UI.Create("DButton", moveRow), "DÉPLACER CE PNJ EN 3D", "secondary", "meta")
	moveBtn:Dock(FILL)

	local footer = vgui.Create("DPanel", body)
	footer:Dock(BOTTOM)
	footer:SetTall(u(46))
	footer:DockMargin(0, u(12), 0, 0)
	footer.Paint = nil

	local deleteBtn = styleActionButton(UI.Create("DButton", footer), "SUPPRIMER", "danger", "section")
	deleteBtn:Dock(RIGHT)
	deleteBtn:SetWide(u(150))
	deleteBtn:DockMargin(u(10), 0, 0, 0)

	local saveBtn = styleActionButton(UI.Create("DButton", footer), "SAUVEGARDER (PARADOX)", "primary", "section")
	saveBtn:Dock(FILL)

	local function refreshStatusBadge()
		local cached = inspectCache[entIdx]
		if not cached or not cached.received then return end

		isReadOnly = cached.isExternal == true

		if isReadOnly then
			statusBg = colBadgeErr
			statusCol = colHudRed

			if hasSpawnZone then
				statusText = "SQL DÉDIÉ · Zones modifiables · Supprimer retire de la base SQL"
			elseif canDeleteExternal then
				statusText = "SQL DÉDIÉ (édition verrouillée) · Supprimer retire de la base SQL"
			else
				statusText = "SQL DÉDIÉ (lecture seule) · Utilisez la commande du module dédié"
			end
		elseif cached.isPersisted then
			statusBg = colBadgeOk
			statusCol = colHudGreen
			statusText = string.format("Sauvegardé dans Paradox.Persistence · ID #%d", cached.permaID or 0)
		else
			statusBg = colBadgeWarn
			statusCol = colHudGold
			statusText = "Non sauvegardé dans Paradox.Persistence (cliquez Sauvegarder)"
		end

		if entry.class == "mrp_cardealer" and setDealerIDLock then
			setDealerIDLock(cached.isPersisted == true or cached.isExternal == true, cached.dealerID)
		end

		if IsValid(saveBtn) then saveBtn:SetEnabled(not isReadOnly) end
		if IsValid(deleteBtn) then deleteBtn:SetEnabled(not isReadOnly or canDeleteExternal) end
		if IsValid(moveBtn) then moveBtn:SetEnabled(not isReadOnly) end
	end

	refreshStatusBadge()
	menuInspectRefresh = function(idx)
		if idx == entIdx then
			refreshStatusBadge()

			if refreshZoneLabel then
				refreshZoneLabel()
			end
		end
	end

	statusCard.Paint = function(_, w, h)
		R.Rect(0, 0, w, h, 0, statusBg)
		R.Outline(0, 0, w, h, 0, statusCol, 1)
		draw.SimpleText(statusHeader, MRPUI.Font("meta12"), u(12), u(16),
			colHudMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(statusText, MRPUI.Font("meta"), u(12), u(36),
			statusCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	moveBtn.DoClick = function()
		if isReadOnly or not IsValid(ent) then return end

		toolState.pickingZone = nil
		toolState.movingEnt = ent
		toolState.yawOffset = 0
		surface.PlaySound("ui/buttonclick.wav")
		showFeedback(true, "Mode déplacement : Clic gauche pour repositionner & sauvegarder · Clic droit pour annuler.")
		closeActiveMenu(false)
	end

	deleteBtn.DoClick = function()
		if (isReadOnly and not canDeleteExternal) or not IsValid(ent) then return end

		confirmDeleteEntity(ent, entry, function()
			closeActiveMenu(false)
		end)
	end

	saveBtn.DoClick = function()
		if isReadOnly then return end

		if not IsValid(ent) then
			showFeedback(false, "Ce PNJ n'existe plus.")

			return
		end

		local vals = readFields()

		if vals.model and vals.model ~= "" and not Tool.ValidateModelPath(vals.model) then
			showFeedback(false, "Chemin de modèle invalide (attendu : models/.../*.mdl).")

			return
		end

		local yawNum = tonumber(yawInput:GetValue())

		if not isnumber(yawNum) or not Tool.IsFiniteAngle(yawNum) then
			showFeedback(false, "Angle yaw invalide.")

			return
		end

		vals.yaw = Tool.NormalizeYaw(yawNum)
		sendUpdate(ent, vals, entry.allowModel == true)
		closeActiveMenu(false)
	end
end

net.Receive(Tool.NET_RESULT, function()
	local ok = net.ReadBool()
	local action = net.ReadUInt(Tool.ActionBits)
	local message = net.ReadString()
	local hasEnt = net.ReadBool()
	local entIdx = hasEnt and net.ReadUInt(16) or nil
	local hasPerma = net.ReadBool()
	local permaID = hasPerma and net.ReadUInt(32) or nil

	toolState.busy = false
	toolState.busyUntil = 0

	if ok and action == Action.SPAWN then
		toolState.draftSpawnZonePos = nil
		toolState.draftSpawnZoneYaw = nil
	end

	if ok and (action == Action.SET_SPAWN_ZONE or action == Action.SPAWN_PAD) and toolState.pickingZone then
		toolState.pickingZone = nil
	end

	if ok and action == Action.UPDATE and IsValid(toolState.movingEnt) then
		toolState.movingEnt = nil
		destroyGhost()
	end

	if ok and entIdx then
		if action == Action.DELETE then
			inspectCache[entIdx] = nil
		elseif hasPerma then
			local cached = inspectCache[entIdx] or {}
			cached.received = true
			cached.isPersisted = true
			cached.isExternal = false
			cached.permaID = permaID
			cached.requestedAt = CurTime()
			inspectCache[entIdx] = cached
		end
	end

	surface.PlaySound(ok and "buttons/button14.wav" or "buttons/button10.wav")
	showFeedback(ok, message)
end)

net.Receive(Tool.NET_INSPECT, function()
	local entIdx = net.ReadUInt(16)
	local isPersisted = net.ReadBool()
	local permaID = isPersisted and net.ReadUInt(32) or nil
	local isExternal = net.ReadBool()
	local label = net.ReadBool() and net.ReadString() or ""
	local faction = net.ReadBool() and net.ReadString() or ""
	local customID = net.ReadBool() and net.ReadString() or ""
	local dealerID = net.ReadBool() and net.ReadUInt(16) or 0
	local hasCustomSpawn = net.ReadBool()
	local spawnZonePos
	local spawnZoneYaw

	if hasCustomSpawn then
		spawnZonePos = net.ReadVector()
		spawnZoneYaw = net.ReadFloat()
	end

	inspectCache[entIdx] = {
		received = true,
		requestedAt = CurTime(),
		isPersisted = isPersisted,
		permaID = permaID,
		isExternal = isExternal,
		label = label,
		faction = faction,
		customID = customID,
		dealerID = dealerID,
		hasCustomSpawn = hasCustomSpawn,
		spawnZonePos = spawnZonePos,
		spawnZoneYaw = spawnZoneYaw,
	}

	if menuInspectRefresh then
		menuInspectRefresh(entIdx)
	end
end)

function SWEP:OnToolPrimary()
	local ply = self:GetOwner()
	if not IsValid(ply) or ply ~= LocalPlayer() then return end

	if not Tool.CanManage(ply) then
		showFeedback(false, "Permission paradoxrp:persistence requise.")

		return
	end

	local tr = computeAimTrace(ply, true)
	local pick = toolState.pickingZone

	if pick then
		if not pick.isDraft and not IsValid(pick.ent) then
			toolState.pickingZone = nil
			showFeedback(false, "Concessionnaire introuvable.")

			return
		end

		local valid, err = computeZonePickInfo(tr, pick)

		if not valid then
			showFeedback(false, err)

			return
		end

		local cleanYaw = Tool.NormalizeYaw(pick.yaw)

		if pick.isDraft then
			toolState.draftSpawnZonePos = Vector(tr.HitPos.x, tr.HitPos.y, tr.HitPos.z)
			toolState.draftSpawnZoneYaw = cleanYaw
			toolState.pickingZone = nil
			surface.PlaySound("buttons/button14.wav")
			showFeedback(true, "Zone de spawn enregistrée dans le brouillon.")
			openPlacementMenu()

			return
		end

		if pick.padOp then
			sendSpawnPad(pick.ent, pick.padOp, tr.HitPos, cleanYaw)

			return
		end

		sendSetSpawnZone(pick.ent, tr.HitPos, cleanYaw)

		return
	end

	if IsValid(toolState.movingEnt) then
		local valid, err = computePlacementInfo(ply, tr)

		if not valid then
			showFeedback(false, err)

			return
		end

		local entry = Tool.GetEntry(toolState.movingEnt:GetClass())
		if not entry then
			toolState.movingEnt = nil

			return
		end

		local _, pos = computeGhostTransform(ply, tr, entry, toolState.movingEnt:GetModel())
		local yaw = Tool.NormalizeYaw(ply:EyeAngles().y + 180 + toolState.yawOffset)
		sendUpdate(toolState.movingEnt, {pos = pos or tr.HitPos, yaw = yaw}, false)

		return
	end

	local aimedEnt = getAimedManagedEntity(tr)

	if IsValid(aimedEnt) then
		sendSave(aimedEnt)

		return
	end

	local entry = getSelectedEntry()

	if not entry then
		showFeedback(false, "Aucun type de PNJ sélectionné.")

		return
	end

	local valid, err = computePlacementInfo(ply, tr)

	if not valid then
		showFeedback(false, err)

		return
	end

	local _, pos = computeGhostTransform(ply, tr, entry)
	local yaw = Tool.NormalizeYaw(ply:EyeAngles().y + 180 + toolState.yawOffset)
	sendSpawn(entry, pos or tr.HitPos, yaw)
end

function SWEP:OnToolSecondary()
	local ply = self:GetOwner()
	if not IsValid(ply) or ply ~= LocalPlayer() then return end

	if not Tool.CanManage(ply) then
		showFeedback(false, "Permission paradoxrp:persistence requise.")

		return
	end

	if toolState.pickingZone then
		toolState.pickingZone = nil
		surface.PlaySound("ui/buttonclickrelease.wav")
		showFeedback(true, "Sélection de zone annulée.")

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
	local aimedEnt, aimedEntry = getAimedManagedEntity(tr)
	surface.PlaySound("ui/buttonclick.wav")

	if IsValid(aimedEnt) and aimedEntry then
		openEditMenu(aimedEnt, aimedEntry)

		return
	end

	openPlacementMenu()
end

function SWEP:OnToolReload()
	local ply = self:GetOwner()
	if not IsValid(ply) or ply ~= LocalPlayer() then return end

	local now = CurTime()
	if now < lastReloadAt then return end

	lastReloadAt = now + 0.35

	if not Tool.CanManage(ply) then
		showFeedback(false, "Permission paradoxrp:persistence requise.")

		return
	end

	local tr = computeAimTrace(ply, true)
	local aimedEnt, aimedEntry = getAimedManagedEntity(tr)

	if IsValid(aimedEnt) and aimedEntry then
		requestInspect(aimedEnt, false)
		surface.PlaySound("ui/buttonclick.wav")
		confirmDeleteEntity(aimedEnt, aimedEntry)

		return
	end

	surface.PlaySound("ui/buttonclick.wav")
	openPlacementMenu()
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
	if self:GetOwner() == LocalPlayer() then
		installToolHooks()
	end

	return true
end

function SWEP:Holster()
	cleanupToolHooks()

	return true
end

function SWEP:OnRemove()
	cleanupToolHooks()
end

hook.Add("ShutDown", "ParadoxMRP:NPCToolCleanup", function()
	cleanupToolHooks()
	detachEscapeHook()
end)

local function refreshHudCache(ply, tr)
	local pick = toolState.pickingZone

	if pick then
		local valid, err = computeZonePickInfo(tr, pick)
		local yaw = math.floor(Tool.NormalizeYaw(pick.yaw) + 0.5)
		local errStr = err or ""
		local padOp = pick.padOp
		local key = pick.isDraft and "draft"
			or (padOp == 0 and "pad_add" or (padOp == 1 and "pad_remove" or "main"))

		if hudCache.mode == 5 and hudCache.targetKey == key and hudCache.yaw == yaw
			and hudCache.valid == valid and hudCache.err == errStr then
			return
		end

		hudCache.mode, hudCache.targetKey, hudCache.yaw = 5, key, yaw
		hudCache.valid, hudCache.err = valid, errStr

		if padOp == 0 then
			hudCache.header = "AJOUT PLAQUE DE SORTIE"
			hudCache.badge = "YAW " .. yaw .. "°"
			hudCache.line3 = valid
				and "Clic G : Poser la plaque · Molette : Pivoter · Clic D : Annuler" or errStr
			hudCache.line4 = "Persistance immédiate · Shift+Molette : ±5°"
			hudCache.accent = valid and colHudGreen or colHudRed
		elseif padOp == 1 then
			hudCache.header = "RETRAIT PLAQUE DE SORTIE"
			hudCache.badge = valid and "CIBLE" or "AUCUNE"
			hudCache.line3 = valid
				and "Clic G : Retirer la plaque visée (en rouge) · Clic D : Annuler" or errStr
			hudCache.line4 = "Persistance immédiate · Rayon de sélection : 400 u"
			hudCache.accent = valid and colHudGold or colHudRed
		else
			hudCache.header = "ZONE PRINCIPALE DE SORTIE"
			hudCache.badge = "YAW " .. yaw .. "°"
			hudCache.line3 = valid
				and "Clic G : Valider · Molette : Pivoter · Clic D : Annuler" or errStr
			hudCache.line4 = pick.isDraft
				and "Brouillon de création · Shift+Molette : ±5°"
				or "Persistance immédiate · Shift+Molette : ±5°"
			hudCache.accent = valid and colHudGreen or colHudRed
		end

		return
	end

	if IsValid(toolState.movingEnt) then
		local entry = Tool.GetEntry(toolState.movingEnt:GetClass())
		local name = entry and entry.label or toolState.movingEnt:GetClass()
		local valid, err = computePlacementInfo(ply, tr)
		local yaw = math.floor(Tool.NormalizeYaw(ply:EyeAngles().y + 180 + toolState.yawOffset) + 0.5)
		local errStr = err or ""

		if hudCache.mode == 1 and hudCache.targetKey == name and hudCache.yaw == yaw
			and hudCache.valid == valid and hudCache.err == errStr then
			return
		end

		hudCache.mode, hudCache.targetKey, hudCache.yaw = 1, name, yaw
		hudCache.valid, hudCache.err = valid, errStr
		hudCache.header = "OUTIL PNJ · DÉPLACEMENT (" .. name .. ")"
		hudCache.badge = "YAW " .. yaw .. "°"
		hudCache.line3 = valid
			and "Clic G : Reposer & sauvegarder · Molette : Pivoter · Clic D : Annuler" or errStr
		hudCache.line4 = "Persistance directe via Paradox.Persistence"
		hudCache.accent = valid and colHudGreen or colHudRed

		return
	end

	local aimedEnt, aimedEntry = getAimedManagedEntity(tr)

	if IsValid(aimedEnt) and aimedEntry then
		requestInspect(aimedEnt, false)
		local idx = aimedEnt:EntIndex()
		local cached = inspectCache[idx]
		local badgeState = 0
		local permaID = 0

		if cached and cached.received then
			if cached.isExternal then
				badgeState = 3
			elseif cached.isPersisted then
				badgeState = 2
				permaID = cached.permaID or 0
			else
				badgeState = 1
			end
		end

		local mdl = aimedEnt:GetModel() or "—"

		if hudCache.mode == 2 and hudCache.targetKey == aimedEntry.class and hudCache.badgeState == badgeState
			and hudCache.permaID == permaID and hudCache.model == mdl then
			return
		end

		hudCache.mode, hudCache.targetKey = 2, aimedEntry.class
		hudCache.badgeState, hudCache.permaID, hudCache.model = badgeState, permaID, mdl
		hudCache.header = "CIBLE PNJ · " .. aimedEntry.label

		if badgeState == 3 then
			if DELETABLE_EXTERNAL_CLASSES[aimedEntry.class] then
				hudCache.badge = "SQL DÉDIÉ"
				hudCache.line3 = "Table SQL dédiée · R : Supprimer (SQL) · Clic D : Voir infos"
			else
				hudCache.badge = "SQL DÉDIÉ (LECTURE SEULE)"
				hudCache.line3 = "Géré par une table SQL dédiée · Clic D : Voir infos"
			end

			hudCache.accent = colHudRed
		elseif badgeState == 2 then
			hudCache.badge = "PARADOX #" .. permaID
			hudCache.line3 = "Clic G : Sauvegarder · Clic D : Éditer · R : Supprimer"
			hudCache.accent = colHudGreen
		elseif badgeState == 1 then
			hudCache.badge = "NON SAUVEGARDÉ"
			hudCache.line3 = "Clic G : Sauvegarder · Clic D : Éditer · R : Supprimer"
			hudCache.accent = colHudGold
		else
			hudCache.badge = "LECTURE..."
			hudCache.line3 = "Clic G : Sauvegarder · Clic D : Éditer · R : Supprimer"
			hudCache.accent = colHudGold
		end

		hudCache.line4 = "Modèle : " .. mdl

		return
	end

	local entry = getSelectedEntry()

	if not entry then
		if hudCache.mode == 4 then return end

		hudCache.mode = 4
		hudCache.header, hudCache.badge = "OUTIL PNJ", "AUCUN"
		hudCache.line3, hudCache.line4 = "Aucun type de PNJ enregistré.", ""
		hudCache.accent = colHudRed

		return
	end

	local valid, err = computePlacementInfo(ply, tr)
	local yaw = math.floor(Tool.NormalizeYaw(ply:EyeAngles().y + 180 + toolState.yawOffset) + 0.5)
	local activeModel = toolState.draftModel ~= "" and toolState.draftModel or (entry.defaultModel or "—")
	local errStr = err or ""

	if hudCache.mode == 3 and hudCache.targetKey == Tool.EntryKey(entry) and hudCache.yaw == yaw
		and hudCache.valid == valid and hudCache.err == errStr and hudCache.model == activeModel then
		return
	end

	hudCache.mode, hudCache.targetKey, hudCache.yaw = 3, Tool.EntryKey(entry), yaw
	hudCache.valid, hudCache.err, hudCache.model = valid, errStr, activeModel
	hudCache.header = "OUTIL PNJ · " .. entry.label
	hudCache.badge = "YAW " .. yaw .. "°"
	hudCache.line3 = valid
		and "Clic G : Placer & sauvegarder · Clic D : Choisir PNJ · Molette : Pivoter" or errStr
	hudCache.line4 = "Modèle : " .. activeModel .. " · Shift+Molette : ±5°"
	hudCache.accent = valid and colHudAccent or colHudRed
end

function SWEP:DrawHUD()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	installToolHooks()

	if IsValid(activeMenu) then return end

	local tr = computeAimTrace(ply, false)
	refreshHudCache(ply, tr)

	local u = UI.Scale
	local sw, sh = ScrW(), ScrH()
	local bw = u(580)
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


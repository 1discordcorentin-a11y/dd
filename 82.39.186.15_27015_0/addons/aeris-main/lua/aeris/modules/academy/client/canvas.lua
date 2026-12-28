-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/client/canvas.lua
Aeris.Academy.Canvases = Aeris.Academy.Canvases or {}
Aeris.Academy.Canvas = {}
Aeris.Academy.Canvas.__index = Aeris.Academy.Canvas

local Academy = Aeris.Academy
local Canvas = Academy.Canvas
local Strokes = Academy.Strokes
local Codec = Academy.Codec
local CFG = Academy.Config

local SLOT_COUNT = 4
local REPLAY_BUDGET = 0.004
local REPLAY_SHARE = 0.25
local REVEAL_TIME = 0.1
local WRITE_SPEED = 2600
local WRITE_MAX_TIME = 2.5
local AUTHOR_MEMORY = 0.6
local AUTO_MIPMAP = 2
local TEXTURE_FLAGS = bit.bor(4, 8, 8192)
local PROBE_SIZE = 4
local PROBE_DELAY = 0.5
local PROBE_DARKEST = 25

local slots = {}
local scratch
local replay
local texProbe
local nextProbe = 0

local function createTarget(sName)
	return GetRenderTargetEx(
		sName, CFG.Canvas.width, CFG.Canvas.height, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
		TEXTURE_FLAGS, AUTO_MIPMAP, IMAGE_FORMAT_RGB888
	)
end

local function getScratch()
	scratch = scratch or createTarget("aeris_academy_scratch")

	return scratch
end

local function createSlot(iSlot)
	local texTarget = createTarget("aeris_academy_board_" .. iSlot)
	local matBoard = CreateMaterial("aeris_academy_board_" .. iSlot, "VertexLitGeneric", {
		["$basetexture"] = texTarget:GetName(),
		["$model"] = 1,
	})

	local matProbe = CreateMaterial("aeris_academy_probe_" .. iSlot, "UnlitGeneric", {
		["$basetexture"] = texTarget:GetName(),
		["$ignorez"] = 1,
	})

	return {target = texTarget, material = matBoard, probe = matProbe}
end

local function takeSlot(tCanvas)
	for i = 1, SLOT_COUNT do
		slots[i] = slots[i] or createSlot(i)
		if not slots[i].owner then
			slots[i].owner = tCanvas

			return slots[i]
		end
	end
end

local function getSurfaceIndex(eBoard)
	for i, sMaterial in ipairs(eBoard:GetMaterials()) do
		if sMaterial == CFG.SurfaceMaterial then return i - 1 end
	end

	return 0
end

function Academy:GetCanvas(eBoard)
	return self.Canvases[eBoard]
end

function Canvas.New(eBoard)
	local tCanvas = setmetatable({
		ent = eBoard, ops = {}, byId = {}, live = {}, writing = {}, pending = {},
		ready = false, visible = false, authors = {},
	}, Canvas)
	Academy.Canvases[eBoard] = tCanvas

	return tCanvas
end

function Canvas:Acquire()
	if self.slot then return end

	self.slot = takeSlot(self)
	if self.slot then self:Replay() end
end

function Canvas:Release()
	if replay and replay.canvas == self then replay = nil end
	if self.slot then self.slot.owner = nil end
	self.slot, self.visible = nil, false
end

function Canvas:Destroy()
	self:Release()
	Academy.Canvases[self.ent] = nil
end

function Canvas:Show()
	self.visible = true
	self.surface = getSurfaceIndex(self.ent)
end

function Academy:DrawBoard(eBoard)
	local tCanvas = self.Canvases[eBoard]
	if not tCanvas or not tCanvas.visible then return eBoard:DrawModel() end

	render.MaterialOverrideByIndex(tCanvas.surface, tCanvas.slot.material)
	eBoard:DrawModel()
	render.MaterialOverrideByIndex(tCanvas.surface)
end

function Canvas:Replay()
	self.needReplay = true
	if replay and replay.canvas == self then replay = nil end
end

function Canvas:ToWorld(fX, fY, fLift)
	local tSurface, tSize = CFG.Surface, CFG.Canvas

	return self.ent:LocalToWorld(Vector(
		tSurface.depth + (fLift or 0),
		(fX / tSize.width - 0.5) * tSurface.width,
		(0.5 - fY / tSize.height) * tSurface.height
	))
end

function Canvas:FromRay(vOrigin, vDirection)
	local tSurface, tSize = CFG.Surface, CFG.Canvas
	local vStart = self.ent:WorldToLocal(vOrigin)
	local vStep = self.ent:WorldToLocal(vOrigin + vDirection) - vStart
	if vStep.x > -0.001 then return end

	local fTime = (tSurface.depth - vStart.x) / vStep.x
	if fTime < 0 then return end

	local fX = ((vStart.y + vStep.y * fTime) / tSurface.width + 0.5) * tSize.width
	local fY = (0.5 - (vStart.z + vStep.z * fTime) / tSurface.height) * tSize.height

	return fX, fY, fX >= 0 and fY >= 0 and fX <= tSize.width and fY <= tSize.height
end

function Canvas:GetMatrix()
	local tSurface, tSize = CFG.Surface, CFG.Canvas
	local vOrigin = self:ToWorld(0, 0, 0.06)
	local vRight = (self:ToWorld(tSize.width, 0, 0.06) - vOrigin) / tSize.width
	local vDown = (self:ToWorld(0, tSize.height, 0.06) - vOrigin) / tSize.height
	local vForward = self.ent:GetForward() * tSurface.width / tSize.width

	return Matrix({
		{vRight.x, vDown.x, vForward.x, vOrigin.x},
		{vRight.y, vDown.y, vForward.y, vOrigin.y},
		{vRight.z, vDown.z, vForward.z, vOrigin.z},
		{0, 0, 0, 1},
	})
end

function Canvas:AddOp(tOp)
	if self.byId[tOp.id] then return end

	self.ops[#self.ops + 1] = tOp
	self.byId[tOp.id] = tOp
end

function Canvas:RemoveOps(fnFilter)
	local tKept = {}
	for _, tOp in ipairs(self.ops) do
		if fnFilter(tOp) then
			if tOp.id then self.byId[tOp.id] = nil end
			self.live[tOp] = nil
			tOp.removed = true
		else
			tKept[#tKept + 1] = tOp
		end
	end

	self.ops = tKept
	self:Replay()
end

local function advanceStroke(tOp, bFinal)
	local tPoints = tOp.points
	local iCount = #tPoints / 2
	local bStart = not tOp.from
	local iFrom = tOp.from or 1
	if bFinal and tOp.closed then return end
	if iCount < 2 and not bFinal or iCount == 0 then return end
	if not bFinal and not bStart and iFrom >= iCount - 1 then return end

	local tLine = Strokes.BuildLine(tPoints, iFrom, bFinal)
	if tOp.kind == Academy.KIND_CHALK then
		local cColor = CFG.Colors[tOp.color].color
		Strokes.DrawChalk(tLine, CFG.ChalkSizes[tOp.size] / 2, cColor, bStart, bFinal)
	else
		tOp.length = Strokes.DrawBrush(tLine, CFG.BrushSizes[tOp.size] / 2, tOp.length or 0, bStart, bFinal)
	end

	tOp.from = math.max(iCount - 1, 1)
	tOp.closed = bFinal
end

local function revealPoints(tOp)
	local tQueue = tOp.queue
	if not tQueue or #tQueue == 0 then return end

	tOp.revealRate = math.max(tOp.revealRate or 0, #tQueue / 2 / REVEAL_TIME)
	tOp.reveal = (tOp.reveal or 0) + tOp.revealRate * FrameTime()
	local iCount = math.min(math.floor(tOp.reveal), #tQueue / 2)
	tOp.reveal = tOp.reveal - iCount

	for i = 1, iCount * 2 do
		tOp.points[#tOp.points + 1] = tQueue[i]
	end

	tOp.queue = {}
	for i = iCount * 2 + 1, #tQueue do
		tOp.queue[#tOp.queue + 1] = tQueue[i]
	end
	if #tOp.queue == 0 then tOp.revealRate, tOp.reveal = 0, 0 end
end

function Canvas:UpdateLive()
	for tOp in pairs(self.live) do
		local iBefore = #tOp.points
		revealPoints(tOp)

		local bFinal = tOp.finished and (not tOp.queue or #tOp.queue == 0)
		if self.visible then advanceStroke(tOp, bFinal) end
		if #tOp.points > iBefore then
			Academy.Sounds:OnStroke(self, tOp, iBefore)
			Academy.Arms:OnStroke(self, tOp)
		end

		if bFinal then
			self.live[tOp] = nil
			tOp.queue = nil
			if not tOp.localId then tOp.points = nil end
		end
	end
end

local function getWritingLength(tLine)
	local iLast = #tLine - 3

	return math.Distance(tLine[1], tLine[2], tLine[iLast], tLine[iLast + 1]) + 40
end

function Canvas:QueueWriting(tOp)
	if tOp.kind ~= Academy.KIND_TEXT then
		self.writing[#self.writing + 1] = {op = tOp, length = 200}

		return
	end

	local cColor, fRadius = CFG.Colors[tOp.color].color, Strokes.GetTextRadius(tOp.size)
	local iX, iY, sText = Codec.DecodeText(tOp.data)
	for _, tLine in ipairs((Strokes.LayoutText(iX, iY, sText, tOp.size))) do
		self.writing[#self.writing + 1] = {
			op = tOp, line = tLine, color = cColor, radius = fRadius, length = getWritingLength(tLine),
		}
	end
end

function Canvas:UpdateWriting()
	local tWriting = self.writing
	if #tWriting == 0 then return end
	if not self.visible then
		self.writing = {}

		return
	end

	if not self.writeSpeed then
		local fTotal = 0
		for _, tItem in ipairs(tWriting) do
			fTotal = fTotal + tItem.length
		end
		self.writeSpeed = math.max(WRITE_SPEED, fTotal / WRITE_MAX_TIME)
		self.writeCredit, self.writeIndex = 0, 1
	end

	self.writeCredit = self.writeCredit + self.writeSpeed * FrameTime()
	while self.writeCredit > 0 and tWriting[self.writeIndex] do
		local tItem = tWriting[self.writeIndex]
		if not tItem.op.removed then
			if tItem.line then
				Strokes.DrawChalk(tItem.line, tItem.radius, tItem.color, true, true)
				Academy.Sounds:OnWriting(self, tItem.line[1], tItem.line[2])
			else
				Strokes.DrawOp(tItem.op)
			end
		end
		self.writeCredit = self.writeCredit - tItem.length
		self.writeIndex = self.writeIndex + 1
	end

	if not tWriting[self.writeIndex] then
		self.writing, self.writeSpeed = {}, nil
	end
end

local function drawIn(texTarget, fnDraw)
	render.PushRenderTarget(texTarget, 0, 0, CFG.Canvas.width, CFG.Canvas.height)
	cam.Start2D()
	local bOk, sError = pcall(fnDraw)
	cam.End2D()
	render.PopRenderTarget()
	if not bOk then ErrorNoHaltWithStack(sError) end
end

local function drawReplayedOp(tOp)
	if tOp.points then
		tOp.from, tOp.length, tOp.closed = nil, nil, nil
		advanceStroke(tOp, false)
	else
		Strokes.DrawOp(tOp)
	end
end

local WIPE_TIME = 0.9
local WIPE_ROWS = 6
local WIPE_STEPS = 6
local WIPE_RADIUS = 160
local WIPE_STREAK = 7

local function getWipePoint(iRow, fAcross)
	if iRow % 2 == 1 then fAcross = 1 - fAcross end

	return fAcross * CFG.Canvas.width, (iRow + 0.5) * CFG.Canvas.height / WIPE_ROWS
end

function Canvas:UpdateWipe()
	local fFrom = (self.wipeProgress or 0) * WIPE_ROWS
	local fTo = math.min((RealTime() - self.wipe) / WIPE_TIME, 1) * WIPE_ROWS
	local fX, fY

	for iRow = math.floor(fFrom), math.ceil(fTo) - 1 do
		local fStart, fEnd = math.max(fFrom - iRow, 0), math.min(fTo - iRow, 1)
		local tPoints = {}
		for iStep = 0, WIPE_STEPS do
			fX, fY = getWipePoint(iRow, Lerp(iStep / WIPE_STEPS, fStart, fEnd))
			tPoints[#tPoints + 1], tPoints[#tPoints + 2] = fX, fY
		end

		local fLength = (iRow + fStart) * CFG.Canvas.width
		Strokes.DrawBrush(Strokes.BuildPolyline(tPoints), WIPE_RADIUS, fLength, true, true, WIPE_STREAK)
	end

	if fX then Academy.Sounds:OnWipe(self, fX, fY) end
	self.wipeProgress = fTo / WIPE_ROWS
	if fTo < WIPE_ROWS then return end

	self.wipe, self.wipeProgress = nil, nil
	self:Replay()
end

function Canvas:IsWiped()
	texProbe = texProbe or GetRenderTarget("aeris_academy_probe", PROBE_SIZE, PROBE_SIZE)
	render.PushRenderTarget(texProbe)
	cam.Start2D()
	surface.SetDrawColor(color_white)
	surface.SetMaterial(self.slot.probe)
	surface.DrawTexturedRect(0, 0, PROBE_SIZE, PROBE_SIZE)
	cam.End2D()
	render.CapturePixels()
	local _, iGreen = render.ReadPixel(1, 1)
	render.PopRenderTarget()

	return iGreen < PROBE_DARKEST
end

local function repairWiped()
	if nextProbe > RealTime() then return end

	nextProbe = RealTime() + PROBE_DELAY
	for _, tCanvas in pairs(Academy.Canvases) do
		if tCanvas.visible and tCanvas:IsWiped() then
			drawIn(tCanvas.slot.target, Strokes.DrawBackground)
			tCanvas:Replay()
		end
	end
end

local function stepReplay()
	local tCanvas = replay.canvas
	local fEnd = SysTime() + math.max(REPLAY_BUDGET, FrameTime() * REPLAY_SHARE) * (tCanvas.visible and 1 or 2)

	drawIn(getScratch(), function()
		if replay.index == 0 then
			Strokes.DrawBackground()
			replay.index = 1
		end

		while tCanvas.ops[replay.index] do
			local tOp = tCanvas.ops[replay.index]
			replay.index = replay.index + 1
			if not tCanvas.live[tOp] then Strokes.DrawOp(tOp) end
			if SysTime() > fEnd then return end
		end

		for tOp in pairs(tCanvas.live) do
			drawReplayedOp(tOp)
		end
		replay.done = true
	end)

	if not replay.done then return end

	render.CopyTexture(getScratch(), tCanvas.slot.target)
	tCanvas.writing, tCanvas.writeSpeed = {}, nil
	tCanvas.wipe, tCanvas.wipeProgress = nil, nil
	tCanvas:Show()
	replay = nil
end

local function startReplay()
	for _, tCanvas in pairs(Academy.Canvases) do
		if tCanvas.needReplay and tCanvas.ready and tCanvas.slot then
			tCanvas.needReplay = nil
			replay = {canvas = tCanvas, index = 0}

			return
		end
	end
end

function Academy:RenderCanvases()
	for _, tCanvas in pairs(self.Canvases) do
		local bActive = next(tCanvas.live) or #tCanvas.writing > 0 or tCanvas.wipe
		if bActive and tCanvas.visible then
			drawIn(tCanvas.slot.target, function()
				if tCanvas.wipe then tCanvas:UpdateWipe() end
				tCanvas:UpdateLive()
				tCanvas:UpdateWriting()
			end)
		elseif bActive then
			tCanvas:UpdateLive()
			tCanvas:UpdateWriting()
		end
	end

	if not replay then
		repairWiped()
		startReplay()
	end
	if replay then stepReplay() end
end

function Academy:RedrawAll()
	for _, tCanvas in pairs(self.Canvases) do
		tCanvas:Replay()
	end
end

local function whenReady(tCanvas, fnAction)
	if tCanvas.ready then return fnAction() end

	tCanvas.pending[#tCanvas.pending + 1] = fnAction
end

local function readBlob()
	return net.ReadData(net.ReadUInt(16))
end

net.Receive("Aeris.Academy:Sync", function()
	local tCanvas = Academy.Canvases[net.ReadEntity()]
	local bFirst, bLast = net.ReadBool(), net.ReadBool()
	local sChunk = readBlob()
	if not tCanvas then return end

	if bFirst then
		tCanvas.sync, tCanvas.pending, tCanvas.ready = {}, {}, false
	end
	if not tCanvas.sync then return end

	table.insert(tCanvas.sync, sChunk)
	if not bLast then return end

	local sData = table.concat(tCanvas.sync)
	local a, b, c = string.byte(sData, 1, 3)
	local iLength = a + b * 256 + c * 65536
	local tOps = Codec.Unpack(util.Decompress(string.sub(sData, 4, 3 + iLength)) or "")
	for _, tOp in ipairs(Codec.Unpack(string.sub(sData, 4 + iLength))) do
		tOp.points, tOp.lastX, tOp.lastY = {}, 0, 0
		tOp.lastX, tOp.lastY = Codec.DecodePoints(tOp.data, tOp.points, 0, 0)
		tOps[#tOps + 1] = tOp
	end

	Academy.Pen:Forget(tCanvas)
	tCanvas.sync, tCanvas.ops, tCanvas.byId, tCanvas.live = nil, {}, {}, {}
	for _, tOp in ipairs(tOps) do
		tCanvas:AddOp(tOp)
		if tOp.points then tCanvas.live[tOp] = true end
	end

	tCanvas.ready = true
	tCanvas:Replay()
	for _, fnAction in ipairs(tCanvas.pending) do
		fnAction()
	end
	tCanvas.pending = {}
end)

local function receiveChunk(tCanvas, tMessage)
	local tOp = tCanvas.byId[tMessage.id]

	if tMessage.author == LocalPlayer() then
		local tMine = Academy.Pen:Confirm(tCanvas, tMessage.localId, tMessage.id)
		if tMine then
			tMine.data = tMine.data .. tMessage.data

			return
		end
	end

	if not tOp and tMessage.start then
		tOp = {
			id = tMessage.id, kind = tMessage.kind, color = tMessage.color, size = tMessage.size,
			data = "", points = {}, queue = {}, lastX = 0, lastY = 0,
		}
		tCanvas:AddOp(tOp)
		tCanvas.live[tOp] = true
	end
	if not tOp or not tCanvas.live[tOp] then return end

	tOp.queue = tOp.queue or {}
	tOp.lastX, tOp.lastY = Codec.DecodePoints(tMessage.data, tOp.queue, tOp.lastX, tOp.lastY)
	tOp.data = tOp.data .. tMessage.data
	tOp.finished = tMessage.finish
	tOp.author = tMessage.author
end

net.Receive("Aeris.Academy:Stroke", function()
	local tCanvas = Academy.Canvases[net.ReadEntity()]
	local tMessage = {
		id = net.ReadUInt(24), author = net.ReadEntity(), localId = net.ReadUInt(8), start = net.ReadBool(),
	}
	if tMessage.start then
		tMessage.kind, tMessage.color, tMessage.size = net.ReadUInt(2), net.ReadUInt(4), net.ReadUInt(3)
	end
	tMessage.finish = net.ReadBool()
	tMessage.data = net.ReadData(net.ReadUInt(10)) or ""
	if not tCanvas then return end

	whenReady(tCanvas, function() receiveChunk(tCanvas, tMessage) end)
end)

net.Receive("Aeris.Academy:Ops", function()
	local tCanvas = Academy.Canvases[net.ReadEntity()]
	local bAnimate = net.ReadBool()
	local tOps = Codec.Unpack(util.Decompress(readBlob()) or "")
	if not tCanvas then return end

	whenReady(tCanvas, function()
		tCanvas.writeSpeed = nil
		for _, tOp in ipairs(tOps) do
			tCanvas:AddOp(tOp)
			if tCanvas.visible and bAnimate then tCanvas:QueueWriting(tOp) end
		end
		if not (tCanvas.visible and bAnimate) then tCanvas:Replay() end
	end)
end)

net.Receive("Aeris.Academy:Remove", function()
	local tCanvas = Academy.Canvases[net.ReadEntity()]
	local tIds = {}
	for _ = 1, net.ReadUInt(14) do
		tIds[net.ReadUInt(24)] = true
	end
	if not tCanvas then return end

	whenReady(tCanvas, function()
		tCanvas:RemoveOps(function(tOp) return tOp.id and tIds[tOp.id] end)
	end)
end)

net.Receive("Aeris.Academy:Clear", function()
	local tCanvas = Academy.Canvases[net.ReadEntity()]
	if not tCanvas then return end

	whenReady(tCanvas, function()
		Academy.Pen:Forget(tCanvas)
		tCanvas.ops, tCanvas.byId, tCanvas.live, tCanvas.writing = {}, {}, {}, {}
		tCanvas.writeSpeed = nil
		if tCanvas.visible then
			tCanvas.wipe, tCanvas.wipeProgress = RealTime(), 0
		else
			tCanvas:Replay()
		end
	end)
end)

local function watch(eBoard, bWatch)
	net.Start("Aeris.Academy:Watch")
	net.WriteEntity(eBoard)
	net.WriteBool(bWatch)
	net.SendToServer()
end

local WATCH_RETRY = 4

local function updateBoard(eBoard, vEye)
	local tCanvas = Academy.Canvases[eBoard]
	local fDistance = eBoard:GetPos():Distance(vEye)

	if fDistance > CFG.ForgetDistance or eBoard:IsDormant() then
		if not tCanvas then return end

		tCanvas:Destroy()

		return watch(eBoard, false)
	end
	if fDistance > CFG.WatchDistance then return end

	if not tCanvas then
		tCanvas = Canvas.New(eBoard)
		tCanvas.asked = RealTime()
		watch(eBoard, true)
	elseif not tCanvas.ready and not tCanvas.sync and tCanvas.asked < RealTime() - WATCH_RETRY then
		tCanvas.asked = RealTime()
		watch(eBoard, true)
	end
	if tCanvas.ready then tCanvas:Acquire() end
end

timer.Create("aeris/academy/watch-boards", 0.5, 0, function()
	if not IsValid(LocalPlayer()) then return end

	local vEye = LocalPlayer():EyePos()
	local tBoards = ents.FindByClass(CFG.BoardClass)
	table.sort(tBoards, function(a, b)
		return a:GetPos():DistToSqr(vEye) < b:GetPos():DistToSqr(vEye)
	end)

	for eBoard, tCanvas in pairs(Academy.Canvases) do
		if not IsValid(eBoard) then tCanvas:Destroy() end
	end
	for i, eBoard in ipairs(tBoards) do
		local tCanvas = Academy.Canvases[eBoard]
		if i > SLOT_COUNT and tCanvas then tCanvas:Release() end
		updateBoard(eBoard, vEye)
	end
end)

hook.Add("OnScreenSizeChanged", "aeris/academy/redraw", function()
	Academy:RedrawAll()
end)


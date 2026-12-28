-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/client/pen.lua
Aeris.Academy.Pen = Aeris.Academy.Pen or {
	tool = "chalk",
	color = 1,
	sizes = {chalk = 2, line = 2, brush = 2, text = 2},
	drafts = {},
	localId = 0,
}

local Academy = Aeris.Academy
local Pen = Academy.Pen
local Strokes = Academy.Strokes
local Codec = Academy.Codec
local CFG = Academy.Config

local SEND_INTERVAL = 0.09
local MIN_STEP = 5
local STEP_RATIO = 0.3
local SPLIT_POINTS = CFG.MaxStrokePoints - 40
local SNAP_ANGLE = math.pi / 12
local SAMPLE_INTERVAL = 1 / 100
local CAMERA_FOV = 60
local CAMERA_MARGIN = 1.12
local CAMERA_MIN = 32
local CAMERA_SPEED = 10
local ZOOM_STEP = 0.86
local LEAVE_CHECK = 0.3
local MODEL_LIFT = 0.1

Pen.TOOLS = {
	chalk = {kind = Academy.KIND_CHALK, sizes = CFG.PlayerSizes},
	line = {kind = Academy.KIND_CHALK, sizes = CFG.PlayerSizes},
	brush = {kind = Academy.KIND_BRUSH, sizes = #CFG.BrushSizes},
	text = {kind = Academy.KIND_TEXT, sizes = CFG.PlayerSizes},
	inspect = {},
}

function Pen:IsActive()
	return self.canvas ~= nil
end

function Pen:GetSize()
	return self.sizes[self.tool] or 1
end

function Pen:SetTool(sTool)
	if self.tool == sTool then return end

	self:FinishStroke()
	self:CommitText()
	self.tool = sTool
end

function Pen:Open(eBoard)
	local tCanvas = Academy:GetCanvas(eBoard)
	if not tCanvas or not tCanvas.ready then return end
	if self:IsActive() then self:Close() end

	self.canvas = tCanvas
	self.zoom, self.focusX, self.focusY = 1, CFG.Canvas.width / 2, CFG.Canvas.height / 2
	self.view = nil
	self.gaze = false
	Aeris.Phone:Stow()
	self.savedMode = Aeris.ThirdPerson and Aeris.ThirdPerson.Mode
	if self.savedMode then Aeris.ThirdPerson.Mode = 5 end
	Academy:OpenToolbar()
end

function Pen:Close()
	if not self:IsActive() then return end

	self:FinishStroke()
	self:CommitText()
	self.canvas = nil
	if self.savedMode then Aeris.ThirdPerson.Mode = self.savedMode end
	Academy:CloseToolbar()
end

function Pen:SetGaze(bGaze)
	self:FinishStroke()
	self:CommitText()
	self.gaze = bGaze
	if bGaze and self.tool == "text" then self.tool = "chalk" end
	Academy:RefreshToolbar()
end

function Pen:Forget(tCanvas)
	for iId, tDraft in pairs(self.drafts) do
		if tDraft.canvas == tCanvas then self.drafts[iId] = nil end
	end
	if self.canvas == tCanvas then self.stroke = nil end
end

function Pen:Confirm(tCanvas, iLocalId, iId)
	local tDraft = self.drafts[iLocalId]
	if not tDraft or tDraft.canvas ~= tCanvas then return end

	local tOp = tDraft.op
	if not tOp.id then
		tOp.id = iId
		tCanvas.byId[iId] = tOp
	end

	return tOp
end

net.Receive("Aeris.Academy:Reject", function()
	local tCanvas = Academy.Canvases[net.ReadEntity()]
	local tDraft = Pen.drafts[net.ReadUInt(8)]
	local bFull = net.ReadBool()
	if not tCanvas or not tDraft or tDraft.canvas ~= tCanvas then return end

	if Pen.stroke == tDraft.op then Pen.stroke = nil end
	if tDraft.op.id then
		tCanvas.live[tDraft.op], tDraft.op.points = nil, nil
		tCanvas:Replay()
	else
		tCanvas:RemoveOps(function(tOp) return tOp == tDraft.op end)
	end
	if bFull then notification.AddLegacy("Le tableau est plein, il faut l'effacer.", NOTIFY_ERROR, 5) end
end)

function Pen:GetPointer(vOrigin, aAngles)
	if self.gaze then return self.canvas:FromRay(vOrigin, aAngles:Forward()) end
	if not vgui.CursorVisible() then return end

	return self.canvas:FromRay(vOrigin, gui.ScreenToVector(gui.MousePos()))
end

function Pen:Send(bFinish)
	local tOp = self.stroke
	local sChunk
	sChunk, tOp.sentX, tOp.sentY = Codec.EncodePoints(tOp.points, tOp.sent + 1, tOp.sentX, tOp.sentY)

	net.Start("Aeris.Academy:Stroke")
	net.WriteEntity(self.canvas.ent)
	net.WriteUInt(tOp.localId, 8)
	net.WriteBool(tOp.sent == 0)
	if tOp.sent == 0 then
		net.WriteUInt(tOp.kind, 2)
		net.WriteUInt(tOp.color, 4)
		net.WriteUInt(tOp.size, 3)
	end
	net.WriteBool(bFinish)
	net.WriteUInt(#sChunk, 10)
	net.WriteData(sChunk, #sChunk)
	net.SendToServer()

	tOp.sent = #tOp.points
	self.nextSend = RealTime() + SEND_INTERVAL
end

function Pen:StartStroke(fX, fY)
	self.localId = (self.localId + 1) % 256
	local tOp = {
		kind = self.TOOLS[self.tool].kind, color = self.color, size = self:GetSize(),
		data = "", points = {fX, fY}, localId = self.localId, sent = 0, sentX = 0, sentY = 0,
	}
	self.stroke = tOp
	self.drafts[self.localId] = {canvas = self.canvas, op = tOp}
	self.canvas.ops[#self.canvas.ops + 1] = tOp
	self.canvas.live[tOp] = true
	self.nextSend = RealTime() + SEND_INTERVAL
	Academy.Sounds:OnStroke(self.canvas, tOp, 0)
end

function Pen:FinishStroke()
	self.anchor = nil
	if not self.stroke then return end

	self:Send(true)
	self.stroke.finished = true
	self.stroke = nil
end

local function getStep(tOp)
	local fSize = tOp.kind == Academy.KIND_CHALK and CFG.ChalkSizes[tOp.size] or CFG.BrushSizes[tOp.size]

	return math.max(MIN_STEP, fSize * STEP_RATIO)
end

function Pen:ExtendStroke(fX, fY)
	local tOp = self.stroke
	local tPoints = tOp.points
	local iCount = #tPoints
	if self.nextSample > RealTime() then return end
	if math.Distance(tPoints[iCount - 1], tPoints[iCount], fX, fY) < getStep(tOp) then return end

	tPoints[iCount + 1], tPoints[iCount + 2] = fX, fY
	self.nextSample = RealTime() + SAMPLE_INTERVAL
	Academy.Sounds:OnStroke(self.canvas, tOp, iCount)

	if iCount / 2 > SPLIT_POINTS then
		self:FinishStroke()
		self:StartStroke(fX, fY)
	elseif self.nextSend < RealTime() then
		self:Send(false)
	end
end

function Pen:SnapLine(fX, fY)
	if not input.IsShiftDown() then return fX, fY end

	local fDeltaX, fDeltaY = fX - self.anchor.x, fY - self.anchor.y
	local fAngle = math.Round(math.atan2(fDeltaY, fDeltaX) / SNAP_ANGLE) * SNAP_ANGLE
	local fLength = fDeltaX * math.cos(fAngle) + fDeltaY * math.sin(fAngle)
	local fEndX = self.anchor.x + math.cos(fAngle) * fLength
	local fEndY = self.anchor.y + math.sin(fAngle) * fLength

	return math.Clamp(math.Round(fEndX), 0, CFG.Canvas.width), math.Clamp(math.Round(fEndY), 0, CFG.Canvas.height)
end

function Pen:UpdateLine(fX, fY, bDown)
	if bDown and not self.anchor then
		self.anchor = {x = fX, y = fY}
	elseif not bDown and self.anchor then
		local tAnchor = self.anchor
		local fEndX, fEndY = self:SnapLine(fX, fY)
		if tAnchor.x ~= fEndX or tAnchor.y ~= fEndY then
			self:StartStroke(tAnchor.x, tAnchor.y)
			table.Add(self.stroke.points, {fEndX, fEndY})
		end
		self:FinishStroke()
	end
end

function Pen:UpdateFree(fX, fY, bInside, bDown)
	if not bDown or not bInside and not self.stroke then return self:FinishStroke() end

	if self.stroke then
		self:ExtendStroke(fX, fY)
		if not bInside then self:FinishStroke() end
	else
		self.nextSample = 0
		self:StartStroke(fX, fY)
	end
end

function Pen:CheckRange()
	if (self.nextCheck or 0) > RealTime() then return true end

	self.nextCheck = RealTime() + LEAVE_CHECK
	local eBoard, pPlayer = self.canvas.ent, LocalPlayer()

	return IsValid(eBoard)
		and (self.gaze or Academy:HasToolbar())
		and Academy.Canvases[eBoard] == self.canvas
		and pPlayer:Alive()
		and Academy:IsNearBoard(pPlayer, eBoard)
		and Academy:CanWrite(pPlayer, eBoard)
end

function Pen:Update(vOrigin, aAngles)
	if not self:CheckRange() then return self:Close() end

	local fX, fY, bInside = self:GetPointer(vOrigin, aAngles)
	if not fX then
		self.pointer = nil

		return self:FinishStroke()
	end

	fX = math.Clamp(math.Round(fX), 0, CFG.Canvas.width)
	fY = math.Clamp(math.Round(fY), 0, CFG.Canvas.height)
	self.pointer = bInside and {x = fX, y = fY} or nil

	local bDown = self.down and self.canvas.visible and not self.canvas.wipe
	if self.tool == "line" then
		self:UpdateLine(fX, fY, bDown)
	elseif self.tool == "chalk" or self.tool == "brush" then
		self:UpdateFree(fX, fY, bInside, bDown)
	end
end

function Pen:Press()
	self.down = true
	if not self.pointer then return end

	if self.tool == "text" then
		self:CommitText()
		self:StartText(self.pointer.x, self.pointer.y)
	elseif self.tool == "inspect" then
		Academy:Inspect(self.canvas, self.pointer.x, self.pointer.y)
	end
end

function Pen:Release()
	self.down = false
end

function Pen:StartText(fX, fY)
	self.text = {x = fX, y = fY + math.Round(CFG.TextSizes[self:GetSize()] * 4), value = ""}
	Academy:FocusTextEntry()
	self:RefreshText()
end

local function destroyMeshes(tText)
	for _, meshText in ipairs(tText.meshes or {}) do
		meshText:Destroy()
	end
end

function Pen:RefreshText()
	local tText = self.text
	if not tText then return end
	destroyMeshes(tText)

	tText.size, tText.color = self:GetSize(), self.color
	tText.meshes, tText.endX, tText.endY = Strokes.BuildTextMeshes(
		tText.x, tText.y, tText.value, tText.size, CFG.Colors[tText.color].color
	)
end

function Pen:SetText(sText)
	if not self.text then return end

	local tChars, iLines = {}, 1
	for _, iCode in utf8.codes(Academy.CleanText(utf8.force(sText))) do
		local sChar = utf8.char(iCode)
		if sChar == "\n" then iLines = iLines + 1 end
		if #tChars >= CFG.MaxText or iLines > CFG.MaxTextLines then break end
		if Academy.HasGlyph(sChar) then tChars[#tChars + 1] = sChar end
	end

	self.text.value = table.concat(tChars)
	self:RefreshText()
end

function Pen:CancelText()
	if self.text then destroyMeshes(self.text) end
	self.text = nil
	Academy:FocusTextEntry()
end

function Pen:CommitText()
	local tText = self.text
	if not tText then return end

	if string.Trim(tText.value) ~= "" and self.canvas then
		net.Start("Aeris.Academy:Text")
		net.WriteEntity(self.canvas.ent)
		net.WriteUInt(tText.x, 13)
		net.WriteUInt(math.min(tText.y, CFG.Canvas.height), 11)
		net.WriteUInt(tText.color, 4)
		net.WriteUInt(tText.size, 3)
		net.WriteString(tText.value)
		net.SendToServer()
	end

	self:CancelText()
end

function Pen:Undo()
	if self.text then return self:CancelText() end
	if self.stroke or not self.canvas then return end

	net.Start("Aeris.Academy:Undo")
	net.WriteEntity(self.canvas.ent)
	net.SendToServer()
end

function Pen:Zoom(iDirection)
	if self.gaze then return end

	local tPointer = self.pointer
	local fZoom = math.Clamp(self.zoom * ZOOM_STEP ^ iDirection, 0, 1)
	if iDirection > 0 and tPointer then
		self.focusX = Lerp(0.3, self.focusX, tPointer.x)
		self.focusY = Lerp(0.3, self.focusY, tPointer.y)
	elseif iDirection < 0 then
		self.focusX = Lerp(0.3, self.focusX, CFG.Canvas.width / 2)
		self.focusY = Lerp(0.3, self.focusY, CFG.Canvas.height / 2)
	end
	self.zoom = fZoom
end

function Pen:Pan(fX, fY)
	self.focusX = math.Clamp(self.focusX + fX, 0, CFG.Canvas.width)
	self.focusY = math.Clamp(self.focusY + fY, 0, CFG.Canvas.height)
end

local function getViewDistance()
	local fHalf = math.tan(math.rad(CAMERA_FOV / 2)) * (ScrW() / ScrH()) / (4 / 3)
	local fWide = CFG.Surface.width / 2 * CAMERA_MARGIN / fHalf
	local fTall = CFG.Surface.height * 0.66 / (fHalf * ScrH() / ScrW())

	return math.max(fWide, fTall)
end

function Pen:GetView(vEye, aEye)
	local eBoard = self.canvas.ent
	local fFull = getViewDistance()
	local fDistance = math.max(fFull * self.zoom, CAMERA_MIN)
	local fPart = 1 - fDistance / fFull
	local fCenterX, fCenterY = CFG.Canvas.width / 2, CFG.Canvas.height / 2
	local fDrop = (1 - fPart) * CFG.Canvas.height * 0.07
	local vTarget = self.canvas:ToWorld(
		Lerp(math.min(fPart * 1.6, 1), fCenterX, self.focusX),
		Lerp(math.min(fPart * 1.6, 1), fCenterY, self.focusY) + fDrop,
		fDistance
	)
	local aTarget = (-eBoard:GetForward()):Angle()

	self.view = self.view or {origin = vEye, angles = aEye}
	local fStep = math.min(FrameTime() * CAMERA_SPEED, 1)
	self.view.origin = LerpVector(fStep, self.view.origin, vTarget)
	self.view.angles = LerpAngle(fStep, self.view.angles, aTarget)

	return {origin = self.view.origin, angles = self.view.angles, fov = CAMERA_FOV, drawviewer = false}
end

hook.Add("CalcView", "aeris/academy/writing-camera", function(_, vOrigin, aAngles)
	if not Pen:IsActive() or Pen.gaze then
		Pen.view = nil

		return
	end

	return Pen:GetView(vOrigin, aAngles)
end)

hook.Add("PrePlayerDraw", "aeris/academy/clear-writing-view", function()
	if Pen:IsActive() and not Pen.gaze then return true end
end)

hook.Add("RenderScene", "aeris/academy/render-canvases", function(vOrigin, aAngles)
	if Pen:IsActive() then Pen:Update(vOrigin, aAngles) end
	Academy:RenderCanvases()
end)

local BLOCKED_BUTTONS = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_ZOOM)

hook.Add("CreateMove", "aeris/academy/block-attacks", function(tCommand)
	if not Pen:IsActive() then return end

	tCommand:SetButtons(bit.band(tCommand:GetButtons(), bit.bnot(BLOCKED_BUTTONS)))
end)

hook.Add("PlayerBindPress", "aeris/academy/gaze-controls", function(_, sBind, bPressed)
	if not Pen:IsActive() or not Pen.gaze then return end

	if string.find(sBind, "+attack2", 1, true) then
		if bPressed then Pen:SetGaze(false) end

		return true
	elseif string.find(sBind, "+use", 1, true) then
		if bPressed then Pen:Close() end

		return true
	elseif string.find(sBind, "invnext", 1, true) or string.find(sBind, "invprev", 1, true) then
		local iStep = string.find(sBind, "invprev", 1, true) and 1 or -1
		Pen:ChangeSize(iStep)

		return true
	elseif string.find(sBind, "+attack", 1, true) or string.find(sBind, "slot", 1, true) then
		return true
	end
end)

function Pen:ChangeSize(iStep)
	local iMax = self.TOOLS[self.tool].sizes
	if not iMax then return end

	self.sizes[self.tool] = math.Clamp(self:GetSize() + iStep, 1, iMax)
	self:RefreshText()
end

hook.Add("Think", "aeris/academy/gaze-button", function()
	if not Pen:IsActive() or not Pen.gaze then return end

	local bDown = input.IsMouseDown(MOUSE_LEFT) and not vgui.CursorVisible()
	if bDown and not Pen.down then Pen:Press() end
	if not bDown and Pen.down then Pen:Release() end
end)

local eChalk, eBrush

local function getToolModel(sTool)
	if sTool == "brush" then
		if not IsValid(eBrush) then eBrush = ClientsideModel(CFG.BrushModel, RENDERGROUP_OTHER) end
		eBrush:SetNoDraw(true)

		return eBrush
	end

	if not IsValid(eChalk) then eChalk = ClientsideModel(CFG.ChalkModel, RENDERGROUP_OTHER) end
	eChalk:SetNoDraw(true)

	return eChalk
end

local CHALK_REACH = 1.7

function Academy:DrawToolModel(eBoard, vTip, sTool, iColor, iSize)
	local eModel = getToolModel(sTool)
	local vForward, vUp, vRight = eBoard:GetForward(), eBoard:GetUp(), -eBoard:GetRight()

	if sTool == "brush" then
		local fScale = CFG.BrushSizes[iSize or 2] / CFG.BrushSizes[2]
		eModel:SetModelScale(fScale)
		eModel:SetPos(vTip + vForward * (fScale + MODEL_LIFT))
		eModel:SetAngles((-vRight):AngleEx(vForward))
		render.SetColorModulation(1, 1, 1)
	else
		local vAxis = (vForward - vUp * 0.7 + vRight * 0.5):GetNormalized()
		local aChalk = vAxis:Angle()
		aChalk:RotateAroundAxis(aChalk:Up(), 90)
		local cColor = CFG.Colors[iColor].color
		eModel:SetPos(vTip + vAxis * CHALK_REACH)
		eModel:SetAngles(aChalk)
		render.SetColorModulation(cColor.r / 255, cColor.g / 255, cColor.b / 255)
	end

	eModel:SetupBones()
	eModel:DrawModel()
	render.SetColorModulation(1, 1, 1)
end

local function drawTail()
	local tOp = Pen.stroke
	local tPoints = tOp.points
	local iCount = #tPoints
	local fX, fY = tPoints[iCount - 1], tPoints[iCount]
	local fFromX = iCount >= 4 and (tPoints[iCount - 3] + fX) / 2 or fX
	local fFromY = iCount >= 4 and (tPoints[iCount - 2] + fY) / 2 or fY
	local tLine = Strokes.BuildPolyline({fFromX, fFromY, fX, fY, Pen.pointer.x, Pen.pointer.y})
	Strokes.DrawChalk(tLine, CFG.ChalkSizes[tOp.size] / 2, CFG.Colors[tOp.color].color, true, true)
end

local CURSOR_BLINK = 2
local CURSOR_COLOR = Color(255, 255, 255)

local function drawText()
	local tText = Pen.text
	Strokes.DrawMeshes(tText.meshes)
	if RealTime() * CURSOR_BLINK % 2 > 1.2 then return end

	local fScale = CFG.TextSizes[tText.size]
	local fX, fY = tText.endX + fScale, tText.endY
	Strokes.DrawChalk(Strokes.BuildPolyline({fX, fY + fScale * 2, fX, fY - fScale * 9}), 5, CURSOR_COLOR, true, true)
end

hook.Add("PostDrawTranslucentRenderables", "aeris/academy/draw-pen", function(bDepth, bSkybox)
	if bDepth or bSkybox or not Pen:IsActive() or not IsValid(Pen.canvas.ent) then return end

	cam.PushModelMatrix(Pen.canvas:GetMatrix())
	if Pen.text then drawText() end
	if Pen.pointer then
		if Pen.stroke and Pen.stroke.kind == Academy.KIND_CHALK then drawTail() end
		if Pen.anchor then
			local fX, fY = Pen:SnapLine(Pen.pointer.x, Pen.pointer.y)
			local tLine = Strokes.BuildPolyline({Pen.anchor.x, Pen.anchor.y, fX, fY})
			Strokes.DrawChalk(tLine, CFG.ChalkSizes[Pen:GetSize()] / 2, CFG.Colors[Pen.color].color, true, true)
		end
	end
	cam.PopModelMatrix()

	local bModel = Pen.pointer and (Pen.tool ~= "text" and Pen.tool ~= "inspect")
	if bModel then
		local vTip = Pen.canvas:ToWorld(Pen.pointer.x, Pen.pointer.y)
		Academy:DrawToolModel(Pen.canvas.ent, vTip, Pen.tool, Pen.color, Pen:GetSize())
	end
end)

net.Receive("Aeris.Academy:Open", function()
	Pen:Open(net.ReadEntity())
end)


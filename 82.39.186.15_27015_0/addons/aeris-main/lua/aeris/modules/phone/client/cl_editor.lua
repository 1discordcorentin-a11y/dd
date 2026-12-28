-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_editor.lua
local Phone = Aeris.Phone
local PHOTO = Phone.Config.Photo
local CFG = Phone.Config.Editor

Phone.Editor = Phone.Editor or {}

local Editor = Phone.Editor

local SHADOW = Color(0, 0, 0, 170)
local LINE_HEIGHT = 1.12

Editor.WIDTH = 400
Editor.SCALE = PHOTO.Width / Editor.WIDTH
Editor.HEIGHT = PHOTO.Height / Editor.SCALE

local function CreateTarget(sName, iWidth, iHeight)
	return GetRenderTargetEx(sName, iWidth, iHeight, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0, 0,
		IMAGE_FORMAT_BGRA8888)
end

local rtPhoto = CreateTarget("aeris_phone_editor", PHOTO.Width, PHOTO.Height)
local rtThumb = CreateTarget("aeris_phone_editor_thumb", PHOTO.ThumbWidth, PHOTO.ThumbHeight)
local rtAvatar = CreateTarget("aeris_phone_editor_avatar", PHOTO.AvatarSize, PHOTO.AvatarSize)

Editor.mView = CreateMaterial("aeris_phone_editor_view", "UnlitGeneric", {["$basetexture"] = rtPhoto:GetName()})

function Editor:Open(sName)
	self.sName = sName
	self.tItems = {}
	self.tStroke, self.tSelected = nil, nil
	self.bRedraw = true
end

function Editor:IsEmpty()
	return #self.tItems == 0
end

function Editor:StartStroke(x, y, cColor, iSize)
	self.tStroke = {points = {{x = x, y = y}}, color = cColor, size = iSize, drawn = 0}
	self.tItems[#self.tItems + 1] = self.tStroke
end

function Editor:ExtendStroke(x, y)
	local tPoints = self.tStroke.points
	local tLast = tPoints[#tPoints]
	if math.Distance(x, y, tLast.x, tLast.y) >= 1.5 then tPoints[#tPoints + 1] = {x = x, y = y} end
end

function Editor:AddText(sText, cColor, iSize)
	self.tSelected = {text = sText, color = cColor, size = iSize, x = self.WIDTH / 2, y = self.HEIGHT / 2}
	self.tItems[#self.tItems + 1] = self.tSelected
end

function Editor:Remove(tItem)
	table.RemoveByValue(self.tItems, tItem)
	self.tStroke, self.tSelected = nil, nil
	self.bRedraw = true
end

function Editor:GetLines(tText)
	return Phone.Draw.Wrap(tText.text, tText.size, "Bold", self.WIDTH - 24)
end

function Editor:GetBounds(tText)
	local tLines, flWidth = self:GetLines(tText), 0
	for _, sLine in ipairs(tLines) do
		flWidth = math.max(flWidth, Phone.Draw.TextWidth(sLine, tText.size, "Bold"))
	end

	local flHeight = #tLines * tText.size * LINE_HEIGHT

	return tText.x - flWidth / 2, tText.y - flHeight / 2, flWidth, flHeight
end

function Editor:DrawText(tText, sFont, x, y, flScale)
	local tLines = self:GetLines(tText)
	local flLine = tText.size * LINE_HEIGHT * flScale
	local iShadow = math.max(math.Round(tText.size * flScale / 16), 1)
	local iX = math.Round(x + tText.x * flScale)
	for i, sLine in ipairs(tLines) do
		local iY = math.Round(y + tText.y * flScale + (i - 1 - #tLines / 2) * flLine)
		draw.SimpleText(sLine, sFont, iX + iShadow, iY + iShadow, SHADOW, TEXT_ALIGN_CENTER)
		draw.SimpleText(sLine, sFont, iX, iY, tText.color, TEXT_ALIGN_CENTER)
	end
end

for _, iSize in ipairs(CFG.TextSizes) do
	surface.CreateFont("Aeris:Phone:Editor:" .. iSize, {
		font = "Campton Bold",
		size = math.Round(iSize * Editor.SCALE),
		weight = 0,
	})
end

local function DrawDot(tPoint, iSize, cColor)
	local iDiameter = iSize * Editor.SCALE
	Argon.RNDX.Draw(iDiameter / 2, tPoint.x * Editor.SCALE - iDiameter / 2, tPoint.y * Editor.SCALE - iDiameter / 2,
		iDiameter, iDiameter, cColor, Argon.RNDX.SHAPE_CIRCLE)
end

local function DrawSegment(tFrom, tTo, iSize, cColor)
	local flX, flY = tTo.x - tFrom.x, tTo.y - tFrom.y
	draw.NoTexture()
	surface.SetDrawColor(cColor)
	surface.DrawTexturedRectRotated((tFrom.x + tTo.x) / 2 * Editor.SCALE, (tFrom.y + tTo.y) / 2 * Editor.SCALE,
		math.sqrt(flX * flX + flY * flY) * Editor.SCALE, iSize * Editor.SCALE, -math.deg(math.atan2(flY, flX)))
end

local function DrawStroke(tStroke)
	local tPoints = tStroke.points
	for i = tStroke.drawn + 1, #tPoints do
		if tPoints[i - 1] then DrawSegment(tPoints[i - 1], tPoints[i], tStroke.size, tStroke.color) end
		DrawDot(tPoints[i], tStroke.size, tStroke.color)
	end

	tStroke.drawn = #tPoints
end

local function DrawInto(rtTarget, fnDraw)
	render.PushRenderTarget(rtTarget)
	cam.Start2D()
	local bOk, sResult = pcall(fnDraw)
	cam.End2D()
	render.PopRenderTarget()
	if not bOk then ErrorNoHaltWithStack(sResult) end

	return bOk and sResult
end

local function DrawFull(mMaterial, iWidth, iHeight)
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(mMaterial)
	surface.DrawTexturedRect(0, 0, iWidth, iHeight)
end

local function CaptureJpeg(iWidth, iHeight)
	return render.Capture({format = "jpeg", quality = PHOTO.Quality, x = 0, y = 0, w = iWidth, h = iHeight})
end

local function UpdatePhoto()
	local mPhoto = Phone.Photos:GetFull(Editor.sName)
	if not mPhoto then return end

	local bRedraw = Editor.bRedraw
	Editor.bRedraw = false
	DrawInto(rtPhoto, function()
		if bRedraw then DrawFull(mPhoto, PHOTO.Width, PHOTO.Height) end

		for _, tItem in ipairs(Editor.tItems) do
			if tItem.points then
				if bRedraw then tItem.drawn = 0 end

				DrawStroke(tItem)
			end
		end
	end)
end

local function ExportPhoto()
	local fnDone = Editor.fnSaved
	Editor.fnSaved = nil

	local sPhoto = DrawInto(rtPhoto, function()
		for _, tItem in ipairs(Editor.tItems) do
			if tItem.text then
				Editor:DrawText(tItem, "Aeris:Phone:Editor:" .. tItem.size, 0, 0, Editor.SCALE)
			end
		end

		return CaptureJpeg(PHOTO.Width, PHOTO.Height)
	end)
	local sThumb = DrawInto(rtThumb, function()
		DrawFull(Editor.mView, PHOTO.ThumbWidth, PHOTO.ThumbHeight)

		return CaptureJpeg(PHOTO.ThumbWidth, PHOTO.ThumbHeight)
	end)
	Editor.bRedraw = true
	if sPhoto and sThumb then fnDone(Phone.Photos:Save(sPhoto, sThumb)) end
end

function Editor:Save(fnDone)
	self.fnSaved = fnDone
end

function Editor:Close()
	self.sName, self.tItems, self.tStroke, self.tSelected = nil, nil, nil, nil
end

local function CropPhoto()
	local tCrop = Editor.tCrop
	Editor.tCrop = nil

	local mPhoto = Phone.Photos:GetFull(tCrop.name)
	if not mPhoto then return end

	local flMargin = (1 - PHOTO.Width / PHOTO.Height) / 2
	local sData = DrawInto(rtAvatar, function()
		surface.SetDrawColor(255, 255, 255)
		surface.SetMaterial(mPhoto)
		surface.DrawTexturedRectUV(0, 0, PHOTO.AvatarSize, PHOTO.AvatarSize, 0, flMargin, 1, 1 - flMargin)

		return CaptureJpeg(PHOTO.AvatarSize, PHOTO.AvatarSize)
	end)
	if sData then tCrop.done(sData) end
end

function Editor:Crop(sName, fnDone)
	self.tCrop = {name = sName, done = fnDone}
end

hook.Add("PreRender", "aeris/phone/update-editor", function()
	if Editor.tCrop then CropPhoto() end
	if not Editor.sName or not Phone:IsUsing() or Phone.Screen:GetPage().app ~= "editor" then return end

	UpdatePhoto()
	if Editor.fnSaved then ExportPhoto() end
end)


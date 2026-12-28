-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/photos.lua
local Phone = Aeris.Phone
local CFG = Phone.Config.Photo
local Screen = Phone.Screen
local Camera = Phone.Camera
local D = Phone.Draw
local C = D.Colors

local LIST_BOTTOM = Screen.H - Screen.Bottom
local CELL_WIDTH, CELL_HEIGHT, CELL_GAP = 130, 173, 5
local VIEW_TOP = 92
local VIEW_HEIGHT = Screen.W * CFG.Height / CFG.Width
local BLACK = Color(10, 11, 16)
local GRID_LINE = Color(255, 255, 255, 46)

Phone:RegisterApp("photos", {
	Draw = function(tPage)
		D.Background()
		local tPhotos = Phone.Photos:GetList()
		if #tPhotos == 0 then D.Empty("photos", "Aucune photo pour l'instant") end

		local iTop = D.HeaderBottom
		local iHeight = LIST_BOTTOM - iTop
		local iRows = math.ceil(#tPhotos / 3)
		local flOffset = Screen:Scroll("photos", 0, iTop, Screen.W, iHeight, iRows * (CELL_HEIGHT + CELL_GAP))
		D.PushClip(0, iTop, Screen.W, iHeight)
		for i, sPhoto in ipairs(tPhotos) do
			local x = (i - 1) % 3 * (CELL_WIDTH + CELL_GAP)
			local y = iTop + math.floor((i - 1) / 3) * (CELL_HEIGHT + CELL_GAP) - flOffset
			local mThumb = y > iTop - CELL_HEIGHT and y < LIST_BOTTOM and Phone.Photos:GetThumb(sPhoto)
			if mThumb then
				D.Image(mThumb, x, y, CELL_WIDTH, CELL_HEIGHT)
				if Screen:Button("cell" .. sPhoto, x, y, CELL_WIDTH, CELL_HEIGHT) then
					Screen:Open("photo", {name = sPhoto, sendTo = tPage.sendTo, onPick = tPage.onPick})
				end
			end
		end
		D.PopClip()

		if D.Header((tPage.sendTo or tPage.onPick) and "Choisir une photo" or "Photos", "camera") then
			Camera:Open()
			Screen:Open("camera", {sendTo = tPage.sendTo, onPick = tPage.onPick})
		end
	end,
})

local function ViewerButton(sId, sIcon, sLabel, x)
	local y = Screen.H - 122
	local bClicked = D.IconButton(sId, sIcon, x, y, 54, ColorAlpha(C.white, 30))
	D.Text(sLabel, 12, "SemiBold", x, y + 34, C.white, TEXT_ALIGN_CENTER)

	return bClicked
end

local function SendPhoto(tPage)
	if not tPage.sendTo then return Screen:Open("contacts", {pick = true, photo = tPage.name}) end
	if not Phone.Photos:Send(tPage.name, tPage.sendTo) then return end

	Screen:Close()
	Screen:Close()
end

local function PickPhoto(tPage)
	while Screen:GetPage().app ~= tPage.onPick.app do
		if not Screen:Close() then return end
	end

	tPage.onPick.done(tPage.name)
end

local function DrawActions(tPage)
	if tPage.onPick then
		if ViewerButton("photo-pick", "check", "Choisir", 42) then return PickPhoto(tPage) end
	elseif ViewerButton("photo-send", "send", "Envoyer", 42) then
		SendPhoto(tPage)
	end

	if not tPage.onPick and not tPage.sendTo and ViewerButton("photo-publish", "share", "Publier", 121) then
		Screen:Open("social_compose", {photo = tPage.name})
	end

	if ViewerButton("photo-edit", "edit", "Modifier", 200) then
		Phone:OpenEditor(tPage.name, {sendTo = tPage.sendTo, onPick = tPage.onPick})
	end

	if ViewerButton("photo-wall", "wallpaper", tPage.applied and "Appliqué" or "Fond d'écran", 279) then
		Phone:SetOwnWallpaper(tPage.name)
		tPage.applied = true
	end

	if tPage.onPick then return end

	local bConfirm = (tPage.confirm or 0) > CurTime()
	if not ViewerButton("photo-delete", bConfirm and "check" or "trash", bConfirm and "Confirmer" or "Supprimer", 358) then
		return
	end

	tPage.confirm = CurTime() + 3
	if not bConfirm then return end

	Phone.Photos:Delete(tPage.name)
	Screen:Close()
end

Phone:RegisterApp("photo", {
	Brightness = 1,
	Draw = function(tPage)
		D.Background(BLACK)
		local mPhoto = tPage.name and Phone.Photos:GetFull(tPage.name) or tPage.received
			and Phone.Photos:GetReceived(tPage.received)
		if mPhoto then D.Image(mPhoto, 0, VIEW_TOP, Screen.W, VIEW_HEIGHT) end
		if D.IconButton("back", "back", 28, 64, 40) then Screen:Back() end

		D.Text("Photo", 19, "SemiBold", 56, 64, C.white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if tPage.name then DrawActions(tPage) end
	end,
})

local function DrawKey(sKey, sLabel, x, y)
	local flWidth = math.max(D.TextWidth(sKey, 13, "Bold") + 16, 28)
	local flTotal = flWidth + 7 + D.TextWidth(sLabel, 13, "SemiBold")
	x = x - flTotal / 2
	D.Box(7, x, y - 12, flWidth, 24, ColorAlpha(C.white, 44))
	D.Text(sKey, 13, "Bold", x + flWidth / 2, y, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	D.Text(sLabel, 13, "SemiBold", x + flWidth + 7, y, C.hint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function DrawViewfinder()
	D.Image(Camera.mView, 0, VIEW_TOP, Screen.W, VIEW_HEIGHT)
	for i = 1, 2 do
		D.Box(0, Screen.W * i / 3, VIEW_TOP, 1, VIEW_HEIGHT, GRID_LINE)
		D.Box(0, 0, VIEW_TOP + VIEW_HEIGHT * i / 3, Screen.W, 1, GRID_LINE)
	end

	if not Camera.bSelfie then
		D.Box(15, 170, VIEW_TOP + VIEW_HEIGHT - 44, 60, 30, C.veil)
		D.Text(string.format("x%.1f", Camera:GetZoom()), 15, "Bold", 200, VIEW_TOP + VIEW_HEIGHT - 29, C.white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local flFlash = Camera:GetFlash()
	if flFlash > 0 then D.Box(0, 0, VIEW_TOP, Screen.W, VIEW_HEIGHT, ColorAlpha(C.white, flFlash * 255)) end
end

local function DrawShutter(y)
	local iDiameter = 62 - Camera:GetFlash() * 14
	D.Ring(200, y, 78, C.white, 4)
	D.Circle(200, y, iDiameter, C.white)
	D.Icon("flip", 320, y, 40, C.white)

	local mLast = Camera.sLast and Phone.Photos:GetThumb(Camera.sLast)
	D.Box(12, 54, y - 30, 52, 60, ColorAlpha(C.white, 30))
	if mLast then D.Material(12, 54, y - 30, 52, 60, mLast) end
end

Phone:RegisterApp("camera", {
	Brightness = 1,
	OnBack = function()
		Camera:Close()
	end,
	Draw = function()
		if not Camera:IsOpen() and not Screen.bPassive then
			Screen:Close()
			return
		end

		D.Background(BLACK)
		DrawViewfinder()
		D.Text(Camera.bSelfie and "Selfie" or "Photo", 17, "Bold", 200, 64, C.accent, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
		DrawShutter(VIEW_TOP + VIEW_HEIGHT + 56)
		local iKeys = VIEW_TOP + VIEW_HEIGHT + 122
		DrawKey("Clic", "Photo", 52, iKeys)
		DrawKey("R", "Retourner", 146, iKeys)
		DrawKey("Molette", "Zoom", 252, iKeys)
		DrawKey("Clic D", "Fin", 346, iKeys)
		if Camera.sLast then DrawKey("E", "Modifier la photo", 200, iKeys + 26) end
	end,
})


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/home.lua
local Phone = Aeris.Phone
local CFG = Phone.Config
local KIND = Phone.KIND
local STATE = Phone.CALL_STATE
local Screen = Phone.Screen
local D = Phone.Draw
local C = D.Colors

local ICON_SIZE = 70
local COLUMNS = {61, 154, 246, 339}
local DOCK_Y = 716
local GRID_Y = 450
local GRID_ROW = 110
local SHADE = Color(20, 24, 50, 60)
local SHADE_HEIGHT = 480

local function IsNotCall(tMessage)
	return tMessage.kind ~= KIND.CALL
end

local function IsCall(tMessage)
	return tMessage.kind == KIND.CALL
end

local GRID = {
	{id = "photos", label = "Photos", icon = "photos", top = Color(255, 176, 66), bottom = Color(244, 92, 92)},
	{id = "types", label = "Types", icon = "types", top = Color(150, 112, 255), bottom = Color(96, 66, 214)},
	{id = "settings", label = "Réglages", icon = "settings", top = Color(142, 152, 172), bottom = Color(88, 97, 118)},
	{id = "emergency", label = "Urgence", icon = "emergency", top = Color(255, 92, 92), bottom = Color(206, 30, 48)},
	{id = "social", label = CFG.Social.Name, image = "aeris/pokemons/roucool.png", top = Color(120, 214, 255),
		bottom = Color(58, 138, 246), count = function() return Phone.Social.iUnread end},
	{id = "clicker", label = "Clicker", image = "aeris/pokedex_v2/pokeball.png", top = Color(255, 226, 110),
		bottom = Color(250, 172, 44)},
	{id = "weather", label = "Météo", weather = "nuageux", top = Color(110, 190, 255), bottom = Color(40, 112, 222)},
	{id = "pokepedia", label = "Poképédia", image = "aeris/pokemons/porygon.png", top = Color(96, 222, 206),
		bottom = Color(26, 142, 150)},
}

local DOCK = {
	{id = "phone", icon = "phone", top = Color(96, 222, 128), bottom = Color(30, 174, 84), badge = IsCall},
	{id = "messages", icon = "messages", top = Color(84, 178, 255), bottom = Color(34, 112, 230), badge = IsNotCall},
	{id = "camera", icon = "camera", top = Color(86, 94, 114), bottom = Color(38, 43, 58)},
	{id = "contacts", icon = "contacts", top = Color(255, 148, 100), bottom = Color(240, 88, 60)},
}

local function DrawWallpaper(iWallpaper)
	local mOwn = iWallpaper == 0 and Phone:GetOwnWallpaper()
	if mOwn then
		local iWidth = Screen.H * CFG.Photo.Width / CFG.Photo.Height
		D.Image(mOwn, (Screen.W - iWidth) / 2, 0, iWidth, Screen.H)
		return
	end

	local tWallpaper = CFG.Wallpapers[math.max(iWallpaper, 1)]
	D.Gradient(0, 0, Screen.W, Screen.H, tWallpaper.top, tWallpaper.bottom)
	D.Circle(330, 150, 330, ColorAlpha(C.white, 16))
	D.Circle(60, 470, 420, ColorAlpha(C.white, 12))
	D.Icon("types", 330, 150, 210, ColorAlpha(C.white, 20))
end

function D.Wallpaper(iWallpaper)
	DrawWallpaper(iWallpaper)
	D.Material(0, 0, 0, Screen.W, SHADE_HEIGHT, Argon:Material("vgui/gradient-u"), SHADE)
end

local function GetWallpaperCookie()
	return "aeris_phone_wallpaper_" .. Phone.State.number
end

function Phone:GetOwnWallpaper()
	local sPhoto = cookie.GetString(GetWallpaperCookie(), "")

	return sPhoto ~= "" and self.Photos:GetFull(sPhoto) or nil
end

function Phone:SetOwnWallpaper(sPhoto)
	cookie.Set(GetWallpaperCookie(), sPhoto)
	self.State.wallpaper = 0
	self:SaveSettings()
end

local function AppIcon(tApp, x, y)
	local bClicked, _, bHeld = Screen:Button("app" .. tApp.id, x - ICON_SIZE / 2, y - ICON_SIZE / 2, ICON_SIZE, ICON_SIZE)
	local iSize = ICON_SIZE * (1 - Screen:Anim("app" .. tApp.id, bHeld and 0.1 or 0, 24))
	local iX, iY = x - iSize / 2, y - iSize / 2

	D.Shadow(20, iX, iY + 3, iSize, iSize, 10)
	D.Box(20, iX, iY, iSize, iSize, tApp.bottom)
	D.Material(20, iX, iY, iSize, iSize, Argon:Material("vgui/gradient-u"), tApp.top)
	if tApp.image then
		local iImage = iSize * 0.66
		D.Image(Argon:Material(tApp.image), x - iImage / 2, y - iImage / 2, iImage, iImage)
	elseif tApp.weather then
		D.WeatherIcon(tApp.weather, x, y, iSize * 0.8)
	else
		D.Icon(tApp.icon, x, y, iSize * 0.56)
	end

	if tApp.label then D.Text(tApp.label, 14, "SemiBold", x, y + 42, C.white, TEXT_ALIGN_CENTER) end

	local iCount = tApp.count and tApp.count() or tApp.badge and Phone:CountUnread(tApp.badge) or 0
	if iCount > 0 then
		D.Circle(x + 29, y - 29, 26, C.red)
		D.Text(iCount > 9 and "9+" or iCount, 14, "Bold", x + 29, y - 29, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if not bClicked then return end
	if tApp.id == "camera" then Phone.Camera:Open() end

	Screen:Open(tApp.id)
end

local function DrawGreeting()
	local iUnread = Phone:CountUnread(IsNotCall)
	local iMissed = Phone:CountUnread(IsCall)
	local sText = "Tout est calme, bzzt !"
	if iUnread > 0 then sText = iUnread .. (iUnread > 1 and " messages non lus" or " message non lu") end
	if iMissed > 0 then sText = iMissed .. (iMissed > 1 and " appels manqués" or " appel manqué") end

	D.Box(22, 26, 262, 348, 92, ColorAlpha(C.white, 44))
	D.Circle(74, 308, 56, ColorAlpha(C.white, 235))
	D.Icon(iMissed > 0 and "phone" or iUnread > 0 and "messages" or "bell", 74, 308, 30, C.accent)
	D.Text(D.Fit(Phone.State.name, 19, "Bold", 240), 19, "Bold", 116, 285, C.white)
	D.Text(sText, 15, "Medium", 116, 311, ColorAlpha(C.white, 220))

	local bClicked = Screen:Button("greeting", 26, 262, 348, 92)
	if bClicked and iMissed > 0 then
		Screen:Open("phone")
	elseif bClicked and iUnread > 0 then
		Screen:Open("messages")
	end
end

Phone:RegisterApp("home", {
	Brightness = 0.92,
	Draw = function()
		D.Wallpaper(Phone.State.wallpaper)
		D.Text(os.date("%H:%M"), 84, "Bold", Screen.W / 2, 84, C.white, TEXT_ALIGN_CENTER)
		D.Text(D.LongDate(os.time()), 18, "Medium", Screen.W / 2, 176, C.white, TEXT_ALIGN_CENTER)
		D.Text("N° " .. Phone:FormatNumber(Phone.State.number), 15, "SemiBold", Screen.W / 2, 206,
			ColorAlpha(C.white, 210), TEXT_ALIGN_CENTER)

		DrawGreeting()
		for i, tApp in ipairs(GRID) do
			local iRow = math.floor((i - 1) / #COLUMNS)
			AppIcon(tApp, COLUMNS[i - iRow * #COLUMNS], GRID_Y + iRow * GRID_ROW)
		end

		D.Box(30, 14, DOCK_Y - 50, Screen.W - 28, 100, ColorAlpha(C.white, 52))
		for i, tApp in ipairs(DOCK) do
			AppIcon(tApp, COLUMNS[i], DOCK_Y)
		end
	end,
})

local BANNER = {x = 12, y = 40, w = 376, h = 78}
local SHEET = {x = 12, y = 580, w = 376, h = 200}

local function IsDarkPage()
	local sApp = Screen:GetPage().app

	return sApp == "home" or sApp == "camera" or sApp == "photo" or sApp == "emergency" or Phone:IsInCall()
		or Phone.Apps[sApp].Dark == true
end

local function DrawStatusBar()
	local cColor = IsDarkPage() and not Phone.bCallHidden and C.white or C.text
	D.Text(os.date("%H:%M"), 15, "Bold", 26, 19, cColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	for i = 1, 4 do
		D.Box(1, 306 + i * 6, 25 - i * 3, 4, i * 3 + 2, cColor)
	end

	D.Outline(5, 340, 12, 30, 15, cColor, 1.5)
	D.Box(3, 343, 15, 24, 9, cColor)
	D.Box(1, 371.5, 17, 2, 5, cColor)
	if Phone.State.silent then D.Icon("mute", 298, 19, 17, cColor) end
	if Phone.Call.state ~= STATE.ACTIVE or not Phone.bCallHidden then return end

	if Screen:Button("return-call", 118, 6, 164, 26) then Phone.bCallHidden = false end

	D.Box(13, 118, 6, 164, 26, C.green)
	D.Text("Appel " .. D.Duration(CurTime() - Phone.Call.since), 14, "Bold", 200, 19, C.white, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
end

local function DrawHomeBar()
	if Screen:GetPage().app == "home" then return end

	if Screen:Button("home-bar", 120, Screen.H - 24, 160, 24) then Screen:GoHome() end

	D.Box(3, 140, Screen.H - 13, 120, 5, IsDarkPage() and C.white or C.text)
end

local function DrawNotice(tNotice, iY)
	D.Card(20, BANNER.x, iY, BANNER.w, BANNER.h)
	D.Face(tNotice, BANNER.x + 42, iY + 39, 50)
	D.Text(D.Fit(tNotice.name, 17, "Bold", 280), 17, "Bold", BANNER.x + 78, iY + 17, C.text)
	D.Text(D.Fit(Phone.Social:DescribeNotice(tNotice), 15, "Medium", 280), 15, "Medium", BANNER.x + 78, iY + 41,
		C.muted)
	if not Screen:Button("banner", BANNER.x, iY, BANNER.w, BANNER.h) then return end

	Screen.tBanner = nil
	Screen:GoHome()
	Screen:Open("social")
	Phone.Social:OpenNotice(tNotice)
end

local function DrawBanner()
	local tBanner = Screen:GetBanner()
	local flShown = Screen:Anim("banner", tBanner and 1 or 0, 12)
	if not tBanner then
		if flShown < 0.02 or not Screen.tBanner then return end
		tBanner = Screen.tBanner
	end

	local tMessage = tBanner.message
	local iY = BANNER.y - (1 - flShown) * 130
	if tMessage.notice then return DrawNotice(tMessage.notice, iY) end

	local sName = Phone:GetName(tMessage.from)
	local bCall = tMessage.kind == KIND.CALL

	D.Card(20, BANNER.x, iY, BANNER.w, BANNER.h)
	D.Avatar(sName, tMessage.from, BANNER.x + 42, iY + 39, 50)
	D.Text(D.Fit(sName, 17, "Bold", 280), 17, "Bold", BANNER.x + 78, iY + 17, C.text)
	local sText = bCall and "Appel manqué" or tMessage.kind == KIND.PHOTO and "Photo" or tMessage.body
	D.Text(D.Fit(sText, 15, "Medium", 280), 15, "Medium", BANNER.x + 78, iY + 41, C.muted)

	if not Screen:Button("banner", BANNER.x, iY, BANNER.w, BANNER.h) then return end

	Screen.tBanner = nil
	Screen:GoHome()
	Screen:Open("thread", {number = tMessage.from})
end

local function DrawShare()
	local tShare = Phone:GetShare()
	if not tShare then return end

	D.Box(0, 0, 0, Screen.W, Screen.H, C.veil)
	D.Box(28, SHEET.x, SHEET.y, SHEET.w, SHEET.h, C.card)
	D.Icon("share", 200, SHEET.y + 40, 44, C.accent)
	D.Text(D.Fit(tShare.name, 19, "Bold", 330), 19, "Bold", 200, SHEET.y + 72, C.text, TEXT_ALIGN_CENTER)
	D.Text("propose d'échanger vos numéros", 15, "Medium", 200, SHEET.y + 98, C.muted, TEXT_ALIGN_CENTER)

	if D.TextButton("share-no", "Refuser", 32, SHEET.y + 134, 160, 46, C.background, C.text) then
		Phone:AnswerShare(false)
	end

	if D.TextButton("share-yes", "Accepter", 208, SHEET.y + 134, 160, 46, C.accent, C.white) then
		Phone:AnswerShare(true)
	end
end

function Phone:IsOverlayHovered()
	if self:GetShare() then return true end

	local tInput = Screen.tInput
	if Screen:GetBanner() and tInput.y > BANNER.y and tInput.y < BANNER.y + BANNER.h then return true end

	return tInput.y > Screen.H - 24 and Screen:GetPage().app ~= "home"
end

function Phone:DrawOverlay()
	if self:IsCallScreenOpen() then return DrawStatusBar() end

	DrawStatusBar()
	DrawHomeBar()
	DrawBanner()
	DrawShare()
end


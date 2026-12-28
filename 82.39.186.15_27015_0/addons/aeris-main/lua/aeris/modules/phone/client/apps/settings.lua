-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/settings.lua
local Phone = Aeris.Phone
local CFG = Phone.Config
local Screen = Phone.Screen
local D = Phone.Draw
local C = D.Colors

local LIST_BOTTOM = Screen.H - Screen.Bottom
local PREVIEW_FOV = 26
local PREVIEW_DISTANCE = 30
local PREVIEW_TIME = 9
local HOLD_TIME = 1.2
local ALERT_TOP, ALERT_BOTTOM = Color(214, 40, 56), Color(96, 10, 34)

local function DrawEntry(sId, sIcon, sLabel, sValue, y, cIcon)
	local bClicked, bHovered = Screen:Button(sId, 14, y, 372, 64)
	D.Card(18, 14, y, 372, 64)
	if bHovered then D.Box(18, 14, y, 372, 64, C.press) end

	D.Box(12, 26, y + 12, 40, 40, cIcon)
	D.Icon(sIcon, 46, y + 32, 23)
	D.Text(sLabel, 17, "Bold", 80, y + 32, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if sValue then
		D.Text(sValue, 15, "Medium", 352, y + 32, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		D.Icon("next", 368, y + 32, 14, C.hint)
	end

	return bClicked
end

local function DrawSwitch(bOn, x, y)
	local flOn = Screen:Anim("switch-silent", bOn and 1 or 0, 16)
	D.Box(14, x, y, 50, 28, bOn and C.green or C.line)
	D.Circle(x + 14 + flOn * 22, y + 14, 22, C.white)
end

Phone:RegisterApp("settings", {
	Draw = function()
		D.Background()
		local tState = Phone.State
		local iTop = D.HeaderBottom + 14
		D.Card(18, 14, iTop, 372, 92)
		D.Circle(62, iTop + 46, 60, CFG.Cases[tState.case + 1].color)
		D.Icon("contacts", 62, iTop + 46, 34)
		D.Text(D.Fit(tState.name, 20, "Bold", 260), 20, "Bold", 106, iTop + 22, C.text)
		D.Text("N° " .. Phone:FormatNumber(tState.number), 16, "Medium", 106, iTop + 50, C.muted)

		local tWallpaper = CFG.Wallpapers[tState.wallpaper]
		if DrawEntry("set-case", "case", "Coque", CFG.Cases[tState.case + 1].name, iTop + 112, C.accent) then
			Screen:Open("cases")
		end

		if DrawEntry("set-wall", "wallpaper", "Fond d'écran", tWallpaper and tWallpaper.name or "Photo", iTop + 186,
			C.blue) then
			Screen:Open("wallpapers")
		end

		if DrawEntry("set-ring", "bell", "Sonnerie", CFG.Ringtones[tState.ringtone].name, iTop + 260, C.teal) then
			Screen:Open("ringtones")
		end

		if DrawEntry("set-silent", "mute", "Mode silencieux", nil, iTop + 334, C.text) then
			tState.silent = not tState.silent
			Phone:SaveSettings()
		end
		DrawSwitch(tState.silent, 322, iTop + 352)

		D.Text("Touche pour sortir et ranger le téléphone : " .. Phone:GetToggleKey(), 14, "Medium", 200, iTop + 424,
			C.muted, TEXT_ALIGN_CENTER)
		D.Header("Réglages")
	end,
})

local eCase
local angCase = Angle()

local function DrawCasePreview(iCase, x, y, w, h)
	if not IsValid(eCase) then eCase = Phone:CreateModel() end

	angCase.y = RealTime() * 360 / PREVIEW_TIME % 360
	cam.Start3D(Vector(PREVIEW_DISTANCE, 0, 0), Angle(0, 180, 0), PREVIEW_FOV, D.Px(x + D.ox), D.Px(y), D.Px(w), D.Px(h),
		1, 100)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(0.62, 0.62, 0.66)
	render.SetModelLighting(BOX_FRONT, 0.75, 0.75, 0.75)
	render.SetModelLighting(BOX_TOP, 0.7, 0.7, 0.7)
	Phone:DrawPhone(eCase, vector_origin, angCase, iCase, false, false)
	render.SuppressEngineLighting(false)
	cam.End3D()
end

Phone:RegisterApp("cases", {
	Draw = function()
		D.Background()
		local tState = Phone.State
		local iTop = D.HeaderBottom
		D.Gradient(0, iTop, Screen.W, 340, C.card, C.line)
		D.Circle(200, iTop + 160, 270, ColorAlpha(CFG.Cases[tState.case + 1].color, 60))
		DrawCasePreview(tState.case, 40, iTop + 6, 320, 300)
		D.Text(CFG.Cases[tState.case + 1].name, 20, "Bold", 200, iTop + 306, C.text, TEXT_ALIGN_CENTER)

		for i, tCase in ipairs(CFG.Cases) do
			local x, y = 14 + (i - 1) % 4 * 94.5, iTop + 352 + math.floor((i - 1) / 4) * 110
			local bSelected = tState.case == i - 1
			if Screen:Button("case" .. i, x, y, 88, 102) and not bSelected then
				tState.case = i - 1
				Phone:SaveSettings()
				Phone.View:Spin()
				Phone:PlaySound("Open", 0.5)
			end

			D.Box(18, x, y, 88, 102, C.card)
			D.Box(13, x + 22, y + 10, 44, 60, tCase.color)
			D.Circle(x + 36, y + 32, 9, C.white)
			D.Circle(x + 52, y + 32, 9, C.white)
			D.Text(D.Fit(tCase.name, 12, "Bold", 82), 12, "Bold", x + 44, y + 78, bSelected and C.accent or C.text,
				TEXT_ALIGN_CENTER)
			if bSelected then D.Outline(18, x, y, 88, 102, C.accent, 3) end
		end

		D.Header("Coque")
	end,
})

Phone:RegisterApp("wallpapers", {
	Draw = function()
		D.Background()
		local tState = Phone.State
		local iTop = D.HeaderBottom + 14
		for i, tWallpaper in ipairs(CFG.Wallpapers) do
			local x, y = 14 + (i - 1) % 4 * 94.5, iTop + math.floor((i - 1) / 4) * 206
			if Screen:Button("wall" .. i, x, y, 88, 196) then
				tState.wallpaper = i
				Phone:SaveSettings()
			end

			D.Box(18, x, y, 88, 166, tWallpaper.bottom)
			D.Material(18, x, y, 88, 166, Argon:Material("vgui/gradient-u"), tWallpaper.top)
			if tState.wallpaper == i then
				D.Outline(18, x - 2, y - 2, 92, 170, C.accent, 3)
				D.Circle(x + 44, y + 83, 34, C.accent)
				D.Icon("check", x + 44, y + 83, 20)
			end

			D.Text(tWallpaper.name, 13, "Bold", x + 44, y + 172, C.text, TEXT_ALIGN_CENTER)
		end

		if D.TextButton("wall-photo", "Choisir une de mes photos", 14, iTop + 426, 372, 52, C.card, C.accent, "photos") then
			Screen:Open("photos")
		end

		D.Header("Fond d'écran")
	end,
})

local sndPreview

local function StopPreview()
	if sndPreview then sndPreview:Stop() end
	sndPreview = nil
end

Phone:RegisterApp("ringtones", {
	OnBack = StopPreview,
	Draw = function()
		D.Background()
		local tState = Phone.State
		for i, tRingtone in ipairs(CFG.Ringtones) do
			local y = D.HeaderBottom + 14 + (i - 1) * 74
			if DrawEntry("ring" .. i, "bell", tRingtone.name, nil, y, tState.ringtone == i and C.accent or C.hint) then
				tState.ringtone = i
				Phone:SaveSettings()
				StopPreview()
				sndPreview = CreateSound(LocalPlayer(), tRingtone.sound)
				sndPreview:PlayEx(0.5, 100)
				timer.Create("aeris/phone/stop-preview", 5, 1, StopPreview)
			end

			if tState.ringtone == i then D.Icon("check", 356, y + 32, 22, C.accent) end
		end

		D.Header("Sonnerie")
	end,
})

hook.Add("Aeris:Phone:PoseChanged", "aeris/phone/stop-ringtone-preview", StopPreview)

local function DrawAlertButton(tPage, bReady)
	local x, y = 200, 640
	local flPulse = (RealTime() * 0.8) % 1
	if bReady then D.Circle(x, y, 150 + flPulse * 60, ColorAlpha(C.white, (1 - flPulse) * 40)) end

	local _, _, bHeld = Screen:Button("alert", x - 75, y - 75, 150, 150)
	tPage.held = bReady and bHeld and (tPage.held or 0) + RealFrameTime() or 0
	D.Circle(x, y, 150, bReady and C.white or ColorAlpha(C.white, 70))
	D.Circle(x, y, 150 * math.min(tPage.held / HOLD_TIME, 1), ColorAlpha(C.accent, 120))
	D.Icon("emergency", x, y, 84, C.red)
	if tPage.held < HOLD_TIME then return end

	tPage.held = 0
	tPage.sent = true
	Screen.sHot = nil
	local sDetail = string.Trim(tPage.fields and tPage.fields.detail or "")
	Phone:SendEmergency(CFG.EmergencyReasons[tPage.reason] .. (sDetail ~= "" and " : " .. sDetail or ""))
end

Phone:RegisterApp("emergency", {
	Brightness = 0.92,
	Draw = function(tPage)
		D.Gradient(0, 0, Screen.W, Screen.H, ALERT_TOP, ALERT_BOTTOM)
		if D.IconButton("back", "back", 28, 66, 40) then Screen:Back() end

		tPage.reason = tPage.reason or 1
		local flWait = (Phone.flNextEmergency or 0) - CurTime()
		D.Text("PokéPolice", 30, "Bold", 200, 52, C.white, TEXT_ALIGN_CENTER)
		D.Text("Votre position sera envoyée", 15, "Medium", 200, 90, ColorAlpha(C.white, 200), TEXT_ALIGN_CENTER)

		for i, sReason in ipairs(CFG.EmergencyReasons) do
			local x, y = 24 + (i - 1) % 2 * 180, 136 + math.floor((i - 1) / 2) * 70
			local bSelected = tPage.reason == i
			if D.TextButton("reason" .. i, sReason, x, y, 172, 58, bSelected and C.white or ColorAlpha(C.white, 40),
				bSelected and C.red or C.white) then
				tPage.reason = i
			end
		end

		D.Text("Précisez si vous pouvez", 15, "SemiBold", 28, 364, C.white)
		D.Field("detail", 24, 390, 352, 52, {placeholder = "Ce qui se passe…", max = 120, color = C.card})
		DrawAlertButton(tPage, flWait <= 0)

		local sHint = "Maintenez pour prévenir la police"
		if flWait > 0 then sHint = "Police prévenue · nouvel appel dans " .. math.ceil(flWait) .. " s" end
		D.Text(sHint, 16, "Bold", 200, 500, C.white, TEXT_ALIGN_CENTER)
	end,
})


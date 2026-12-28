-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/titlescreen/client/main.lua
local CFG = Aeris.TitleScreen.Config
local cColors = CFG.Colors
local tAnim = CFG.Anim
local tPlanet = CFG.Planet

local BG_WIDTH = 2560
local FACE_YAW = -125
local CAMERA_DISTANCE = 1000
local LOOP_ANGLE = 1.6
local DASH_LENGTH = 18
local DASH_STEP = 32
local VISIBLE_ARC = 1.5

local tMaterials = {}
for sKey, sPath in pairs(CFG.Materials) do
	tMaterials[sKey] = Material(sPath, "smooth noclamp")
end

local mGradient = Material("vgui/gradient-r")
local vTiltAxis = Vector(1, 0, 0)
local cDraw = Color(255, 255, 255)

local tStars = {}
for i = 1, tAnim.stars do
	tStars[i] = {
		x = math.Rand(-320, 2240),
		y = math.Rand(0, 560),
		size = math.Rand(2, 6),
		alpha = math.Rand(0.4, 0.8),
		speed = math.Rand(0.8, 2.5),
		phase = math.Rand(0, math.pi * 2)
	}
end

local SPEED_LINES = {
	{250, 170, 336},
	{170, 120, 237},
	{110, 215, 178}
}

local function EaseOutCubic(fl)
	return 1 - (1 - fl) ^ 3
end

local function EaseOutBack(fl)
	local c = 1.70158

	return 1 + (c + 1) * (fl - 1) ^ 3 + c * (fl - 1) ^ 2
end

local function Progress(flTime, flDelay, flDuration)
	return math.Clamp((flTime - flDelay) / flDuration, 0, 1)
end

local function FX(x)
	return ScrW() / 2 + RY(x - 960)
end

local function PlanetPoint(flAngle, flRadius)
	return FX(tPlanet.x) + math.sin(flAngle) * RY(flRadius), RY(tPlanet.y) - math.cos(flAngle) * RY(flRadius)
end

local function WithAlpha(cBase, flAlpha)
	cDraw.r, cDraw.g, cDraw.b, cDraw.a = cBase.r, cBase.g, cBase.b, cBase.a * flAlpha

	return cDraw
end

local function DrawSpacedText(sText, sFont, x, y, cColor, iSpacing)
	surface.SetFont(sFont)
	local iTotal = surface.GetTextSize(sText) + iSpacing * (#sText - 1)
	local iX = x - iTotal / 2

	for i = 1, #sText do
		local sChar = sText:sub(i, i)
		draw.SimpleText(sChar, sFont, iX, y, cColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		iX = iX + surface.GetTextSize(sChar) + iSpacing
	end
end

local function CleanupTitleScreen()
	for _, tPoke in ipairs(Aeris.TitleScreen.tPokemons or {}) do
		if IsValid(tPoke.ent) then tPoke.ent:Remove() end
	end

	Aeris.TitleScreen.tPokemons = nil
	Aeris.TitleScreen.vMainFrame = nil
	gui.EnableScreenClicker(false)
end

function Aeris.TitleScreen:IsOpen()
	return IsValid(self.vMainFrame) and not self.vMainFrame.bClosing
end

function Aeris.TitleScreen:DeferAction(fnCallback)
	if not isfunction(fnCallback) then return end

	local bPrecaching = Aeris.Precache and Aeris.Precache:IsRunning()
	if self:IsOpen() or bPrecaching then
		self.fnPendingCallback = fnCallback
		return true
	end

	return false
end

local RUN_SEQUENCES = {"run", "run_all_01", "walk", "walk_all"}
local RUN_ACTS = {ACT_RUN, ACT_HL2MP_RUN, ACT_WALK}

local function FindSequence(eModel, sForced)
	if sForced and eModel:LookupSequence(sForced) > 0 then return eModel:LookupSequence(sForced) end

	for _, sName in ipairs(RUN_SEQUENCES) do
		local iSeq = eModel:LookupSequence(sName)
		if iSeq > 0 then return iSeq end
	end

	for _, iAct in ipairs(RUN_ACTS) do
		local iSeq = eModel:SelectWeightedSequence(iAct)
		if iSeq > 0 then return iSeq end
	end

	return 0
end

local function CreatePokemons()
	local tPokemons = {}

	for _, tCfg in ipairs(CFG.Pokemons) do
		local eModel = ClientsideModel(tCfg.model, RENDERGROUP_OPAQUE)
		if not IsValid(eModel) then continue end

		eModel:SetNoDraw(true)
		eModel:ResetSequence(FindSequence(eModel, tCfg.sequence))
		eModel:SetPlaybackRate(tAnim.animRate)
		eModel:SetPoseParameter("move_x", 1)
		eModel:SetCycle(math.Rand(0, 1))

		local vMins, vMaxs = eModel:GetModelBounds()
		local flHeight = math.max(vMaxs.z - vMins.z, 1)

		tPokemons[#tPokemons + 1] = {
			ent = eModel,
			cfg = tCfg,
			active = false,
			angle = -LOOP_ANGLE,
			scaleBase = tCfg.height / flHeight
		}
	end

	return tPokemons
end

local function DrawStars(flTime, flAlpha)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	for _, tStar in ipairs(tStars) do
		local flTwinkle = 0.55 + 0.45 * math.sin(flTime * tStar.speed + tStar.phase)
		cDraw.r, cDraw.g, cDraw.b, cDraw.a = 255, 255, 255, 255 * tStar.alpha * flTwinkle * flAlpha
		RNDX.DrawCircle(FX(tStar.x), RY(tStar.y), RY(tStar.size), cDraw)
	end
end

local function DrawOrbit(flTime, flAlpha)
	local flStep = DASH_STEP / tPlanet.orbitRadius
	local flOffset = (flTime * tAnim.orbitSpeed) % flStep
	local iDashW, iDashH = RY(DASH_LENGTH), RY(3)

	surface.SetDrawColor(WithAlpha(cColors.orbit, flAlpha))
	draw.NoTexture()

	for flAngle = -VISIBLE_ARC + flOffset, VISIBLE_ARC, flStep do
		local x, y = PlanetPoint(flAngle, tPlanet.orbitRadius)
		surface.DrawTexturedRectRotated(x, y, iDashW, iDashH, -math.deg(flAngle))
	end
end

local function DrawSpeedLines(tPoke, flTime, flAlpha)
	local flAngle = tPoke.angle
	local x, y = PlanetPoint(flAngle, tPlanet.radius + tPoke.cfg.altitude)
	local flTanX, flTanY = math.cos(flAngle), math.sin(flAngle)
	local flUpX, flUpY = math.sin(flAngle), -math.cos(flAngle)

	surface.SetMaterial(mGradient)

	for i, tLine in ipairs(SPEED_LINES) do
		local flWave = math.sin(flTime * 6 + i * 2)
		local flBack = RY(tLine[1] + flWave * 12)
		local flUp = RY(tLine[2])
		local iX = x - flTanX * flBack + flUpX * flUp
		local iY = y - flTanY * flBack + flUpY * flUp

		surface.SetDrawColor(255, 255, 255, 255 * 0.5 * flAlpha * (0.75 + 0.25 * flWave))
		surface.DrawTexturedRectRotated(iX, iY, RY(tLine[3]), RY(4), -math.deg(flAngle))
	end
end

local function SpawnPokemon(tPokemons)
	local tIdle = {}
	for _, tPoke in ipairs(tPokemons) do
		if not tPoke.active then tIdle[#tIdle + 1] = tPoke end
	end

	local tPoke = tIdle[math.random(#tIdle)]
	if not tPoke then return end

	tPoke.active = true
	tPoke.angle = -LOOP_ANGLE
end

local function DrawPokemons(tPokemons, flTime, flDelta, flAlpha)
	local w, h = ScrW(), ScrH()

	tPokemons.flNextSpawn = tPokemons.flNextSpawn or tAnim.firstSpawn
	if flTime >= tPokemons.flNextSpawn then
		SpawnPokemon(tPokemons)
		tPokemons.flNextSpawn = flTime + math.Rand(tAnim.spawnMin, tAnim.spawnMax)
	end

	for _, tPoke in ipairs(tPokemons) do
		if not tPoke.active then continue end

		local flSpeed = tPoke.cfg.fly and tAnim.flySpeed or tAnim.walkSpeed
		tPoke.angle = tPoke.angle + flSpeed * flDelta
		if tPoke.angle > LOOP_ANGLE then tPoke.active = false end

		if tPoke.cfg.fly then DrawSpeedLines(tPoke, flTime, flAlpha) end
	end

	cam.Start({
		type = "3D",
		origin = Vector(-CAMERA_DISTANCE, 0, 0),
		angles = Angle(0, 0, 0),
		ortho = {left = -w / 2, right = w / 2, top = -h / 2, bottom = h / 2},
		x = 0,
		y = 0,
		w = w,
		h = h,
		znear = 1,
		zfar = CAMERA_DISTANCE * 2
	})
		render.ClearDepth()
		render.SuppressEngineLighting(true)
		render.ResetModelLighting(0.45, 0.5, 0.6)
		render.SetModelLighting(BOX_BACK, 1, 1, 1)
		render.SetModelLighting(BOX_TOP, 0.9, 0.95, 1)
		render.SetBlend(flAlpha)

		for _, tPoke in ipairs(tPokemons) do
			local eModel = tPoke.ent
			if not tPoke.active or not IsValid(eModel) then continue end

			local x, y = PlanetPoint(tPoke.angle, tPlanet.radius + (tPoke.cfg.altitude or 0))
			local flBob = tPoke.cfg.fly and math.sin(flTime * 2.5) * RY(10) or 0
			local aModel = Angle(0, FACE_YAW, 0)
			aModel:RotateAroundAxis(vTiltAxis, math.deg(tPoke.angle))

			eModel:SetModelScale(tPoke.scaleBase * RY(1))
			eModel:SetPos(Vector(0, w / 2 - x, h / 2 - y + flBob))
			eModel:SetAngles(aModel)
			eModel:FrameAdvance(flDelta)
			eModel:InvalidateBoneCache()
			eModel:SetupBones()
			eModel:DrawModel()
		end

		render.SetBlend(1)
		render.SuppressEngineLighting(false)
	cam.End3D()
end

local function DrawTitle(flTime)
	local flWelcome = EaseOutCubic(Progress(flTime, 0.15, 0.6))
	local flTitle = EaseOutCubic(Progress(flTime, 0.25, 0.8))
	local flTagline = EaseOutCubic(Progress(flTime, 0.45, 0.7))
	local flPulse = 0.75 + 0.25 * math.sin(flTime * 1.6)
	local iCenter = ScrW() / 2

	DrawSpacedText("Bienvenue sur", Aeris:Font(27, "Bold"), iCenter, RY(130) - RY(20) * (1 - flWelcome),
		WithAlpha(cColors.sky, flWelcome), RY(1.76))

	local iTitleY = RY(160) + RY(30) * (1 - flTitle)
	local RNDX = Argon.RNDX
	local sTitleFont = Aeris:Font(125, "Bold")
	surface.SetFont(sTitleFont)
	local iTextW, iTextH = surface.GetTextSize("AERIS")
	RNDX.DrawShadows(iTextH, iCenter - iTextW / 2, iTitleY + iTextH * 0.25, iTextW, iTextH * 0.5,
		WithAlpha(cColors.glow, flTitle * flPulse * 0.6), RY(40), RY(60))
	DrawSpacedText("AERIS", sTitleFont, iCenter, iTitleY, WithAlpha(color_white, flTitle), RY(7.2))

	local sTagline = "Incarnez un dresseur, explorez la région et écrivez votre propre légende."
	draw.SimpleText(sTagline, Aeris:Font(24, "Medium"), iCenter, RY(296) + RY(14) * (1 - flTagline),
		WithAlpha(cColors.muted, flTagline), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

	local flVersion = Progress(flTime, 1, 0.6)
	draw.SimpleText(CFG.Version, Aeris:Font(17, "Medium"), ScrW() - RY(121), RY(1010),
		WithAlpha(color_white, flVersion * 0.8), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end

local function SetupAppear(vPanel, vFrame, iBaseY, flDelay)
	vPanel.flHover = 0
	vPanel:SetAlpha(0)

	vPanel.Think = function(self)
		if vFrame.bClosing then return end

		local flAppear = Progress(vFrame.flOpenTime, flDelay, 0.55)
		self:SetPos(self.x, iBaseY + RY(40) * (1 - EaseOutBack(flAppear)))
		self:SetAlpha(255 * math.min(flAppear * 2, 1))
		self.flHover = Lerp(FrameTime() * 12, self.flHover, self:IsHovered() and 1 or 0)
	end
end

local function CreatePlayButton(vFrame)
	local iW, iH = RY(358), RY(117)
	local iY = RY(580)
	local vButton = vFrame:Add("Aeris:Button")
	vButton:SetText("")
	vButton:SetSize(iW, iH)
	vButton:SetPos(FX(781), iY)
	SetupAppear(vButton, vFrame, iY, 0.55)

	vButton.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		local flHover = self.flHover
		local iLift = RY(4) * flHover
		local flTime = vFrame.flOpenTime
		local bOld = DisableClipping(true)

		RNDX.DrawShadows(h / 2, 0, RY(4) - iLift, w, h, cColors.shadowFloat, RY(12 + 8 * flHover), RY(24))
		RNDX.Draw(h / 2, 0, -iLift, w, h, color_white)

		local iDot = RY(72)
		local iDotX, iDotY = RY(16) + iDot / 2, h / 2 - iLift
		local flRing = flTime * 0.6 % 1
		local iRing = iDot * (1 + flRing * 0.6)
		RNDX.DrawCircleOutlined(iDotX, iDotY, iRing, WithAlpha(cColors.brand, (1 - flRing) * 0.6), RY(3))

		local cDot = cColors.brand:Lerp(cColors.brandHover, flHover)
		RNDX.DrawCircle(iDotX, iDotY, iDot * (1 + 0.06 * flHover), cDot)

		local iIcon = RY(32)
		local iNudge = RY(3) * flHover
		RNDX.DrawMaterial(0, iDotX - iIcon / 2 + iNudge, iDotY - iIcon / 2, iIcon, iIcon, color_white, tMaterials.play)

		DisableClipping(bOld)

		draw.SimpleText("JOUER", Aeris:Font(67, "Bold"), RY(108), RY(16) - iLift, cColors.ink, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_TOP)
		draw.SimpleText("Rejoindre l'aventure", Aeris:Font(19, "SemiBold"), RY(108), RY(84) - iLift, cColors.textSoft,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	vButton.ClickSound = "title_start"
	vButton.DoClick = function()
		Aeris.TitleScreen:Close()
	end
end

local function CreateTile(vFrame, iIndex, sLabel, mIcon, fnClick)
	local iW, iH = RY(150), RY(124)
	local iY = RY(721)
	local vTile = vFrame:Add("Aeris:Button")
	vTile:SetText("")
	vTile:SetSize(iW, iH)
	vTile:SetPos(FX(636 + (iIndex - 1) * 166), iY)
	SetupAppear(vTile, vFrame, iY, 0.7 + iIndex * 0.07)

	vTile.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		local flHover = self.flHover
		local iLift = RY(6) * flHover
		local bOld = DisableClipping(true)

		RNDX.DrawShadows(RY(22), 0, RY(4) - iLift, w, h, cColors.shadowCard, RY(4 + 8 * flHover), RY(8))
		RNDX.Draw(RY(22), 0, -iLift, w, h, cColors.tile)
		RNDX.DrawOutlined(RY(22), 0, -iLift, w, h, WithAlpha(cColors.brand, flHover * 0.5), RY(2))

		local iIcon = RY(34)
		local iBounce = math.abs(math.sin(vFrame.flOpenTime * 6)) * RY(4) * flHover
		local cIcon = cColors.ink:Lerp(cColors.brand, flHover)
		RNDX.DrawMaterial(0, w / 2 - iIcon / 2, RY(29) - iLift - iBounce, iIcon, iIcon, cIcon, mIcon)

		DisableClipping(bOld)

		draw.SimpleText(sLabel, Aeris:Font(23, "Bold"), w / 2, RY(84) - iLift, cColors.ink, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
	end

	vTile.DoClick = fnClick
end

local function OpenDisconnectModal()
	Aeris.Modals:CreateModal({
		title = "Déconnexion",
		content = "Êtes-vous sûr de vouloir quitter le serveur ?",
		confirm = "Quitter",
		callback = function()
			RunConsoleCommand("disconnect")
		end,
		type = "two-choices",
		second_choice_callback = function() end,
		second_choice_text = "Annuler",
		second_choice_text_color = Color(255, 50, 71),
		second_choice_color = Color(100, 43, 36)
	})
end

function Aeris.TitleScreen:Close(bInstant)
	if not IsValid(self.vMainFrame) then
		CleanupTitleScreen()
		return
	end

	local vFrame = self.vMainFrame
	if vFrame.bClosing then return end

	local fnPending = self.fnPendingCallback
	self.fnPendingCallback = nil

	if bInstant then
		vFrame:Remove()
		if fnPending then fnPending() end
		return
	end

	vFrame.bClosing = true
	vFrame:AlphaTo(0, 0.35, 0, function()
		if IsValid(vFrame) then vFrame:Remove() end
		if fnPending then fnPending() end
	end)
end

function Aeris.TitleScreen:Open()
	if self:IsOpen() then return end
	if IsValid(self.vMainFrame) then self.vMainFrame:Remove() end

	gui.EnableScreenClicker(true)

	self.tPokemons = CreatePokemons()
	local tPokemons = self.tPokemons

	local vFrame = vgui.Create("Aeris:Frame")
	vFrame.NoSound = true
	Aeris:PlaySound("title_open", 0.5)
	vFrame:SetSize(ScrW(), ScrH())
	vFrame:SetPos(0, 0)
	vFrame:MakePopup()
	vFrame.bClosing = false
	vFrame.flOpenTime = 0
	self.vMainFrame = vFrame

	vFrame.Close = function(_, bInstant)
		Aeris.TitleScreen:Close(bInstant)
	end

	vFrame.Think = function(pnl)
		pnl.flOpenTime = pnl.flOpenTime + FrameTime()
	end

	vFrame.Paint = function(pnl, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		local flTime = pnl.flOpenTime
		local flBg = EaseOutCubic(Progress(flTime, 0, 0.5))
		local flAlpha = pnl:GetAlpha() / 255
		local iBgW = RY(BG_WIDTH)

		surface.SetDrawColor(cColors.ink)
		surface.DrawRect(0, 0, w, h)
		RNDX.DrawMaterial(0, w / 2 - iBgW / 2, RY(30) * (1 - flBg), iBgW, h, WithAlpha(color_white, flBg),
			tMaterials.background)

		DrawStars(flTime, flBg)
		DrawOrbit(flTime, flBg)
		DrawPokemons(tPokemons, flTime, FrameTime(), EaseOutCubic(Progress(flTime, 0.3, 0.8)) * flAlpha)
		DrawTitle(flTime)
	end

	CreatePlayButton(vFrame)
	CreateTile(vFrame, 1, "Boutique", tMaterials.shop, function()
		gui.OpenURL(CFG.ShopURL)
	end)
	CreateTile(vFrame, 2, "Collection", tMaterials.steam, function()
		gui.OpenURL(CFG.SteamCollectionURL)
	end)
	CreateTile(vFrame, 3, "Paramètres", tMaterials.settings, function()
		Aeris.TitleScreen:Close(true)
		gui.ActivateGameUI()
		RunConsoleCommand("gamemenucommand", "OpenOptionsDialog")
	end)
	CreateTile(vFrame, 4, "Quitter", tMaterials.disconnect, OpenDisconnectModal)

	vFrame.OnRemove = CleanupTitleScreen
end

concommand.Add("aeris_titlescreen", function()
	Aeris.TitleScreen:Open()
end)

local bOpenedThisSession = false

hook.Add("InitPostEntity", "Aeris:TitleScreen:Open", function()
	if bOpenedThisSession then return end
	bOpenedThisSession = true

	timer.Simple(0.5, function()
		if not IsValid(LocalPlayer()) then return end

		local function fnOpen()
			Aeris.TitleScreen:Open()
		end

		if Aeris.Precache and Aeris.Precache:DeferAction(fnOpen) then return end
		fnOpen()
	end)
end)


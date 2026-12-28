-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/escape/client/scene.lua
local Escape = Aeris.Escape
local Scene = Escape.Scene or {}
Escape.Scene = Scene

local CFG = Escape.Config
local COLORS = CFG.Colors
local DISC = CFG.Disc
local ANIM = CFG.Anim
local U, X, Y = Escape.U, Escape.X, Escape.Y
local Text, PushAlpha, Progress = Escape.Text, Escape.PushAlpha, Escape.Progress
local RNDX = setmetatable({}, {__index = function(_, sKey) return Argon.RNDX[sKey] end})

local MAT_UP = Material("vgui/gradient-u")
local MAT_DOWN = Material("vgui/gradient-d")
local STAR_COUNT = 70
local FAR_ORBITS = {620, 800, 1000}
local DASH_COUNT = 88
local DASH_W, DASH_H = 16, 3
local BALL_RADIUS, BALL_WIDTH, BALL_CORE = 235, 22, 74
local BALL_UP = 40
local CARD_X, CARD_Y, CARD_W, CARD_H = 930, 822, 500, 118
local CARD_PAD = 28
local STAT_WIDTH = 250
local SHADOW_Y = 266
local REFRESH_DELAY = 0.5

local tStars = {}
for i = 1, STAR_COUNT do
	tStars[i] = {
		x = math.Rand(-0.5, 0.5),
		y = math.random(),
		size = math.Rand(2, 5),
		alpha = math.Rand(0.25, 0.7),
		speed = math.Rand(0.6, 2),
		phase = math.Rand(0, math.pi * 2)
	}
end

local STATS = {
	{
		label = "Argent",
		icon = "aeris/escape/coins.png",
		get = function() return Aeris:FormatMoney(LocalPlayer():getDarkRPVar("money") or 0) end
	},
	{
		label = "Jetons",
		icon = "aeris/escape/diamonds.png",
		get = function() return Aeris:FormatMoney(Aeris.Shop:GetDiamonds()) end
	},
	{
		label = "Joueurs connectés",
		icon = "aeris/escape/players.png",
		get = function() return player.GetCount() .. " / " .. game.MaxPlayers() end
	},
	{
		label = "Temps de jeu",
		icon = "aeris/escape/playtime.png",
		get = function() return sam.reverse_parse_length(LocalPlayer():sam_get_play_time() / 60) end
	}
}

local function getSubtitle(ply, sSurnom)
	if ply:GetCharacterType() ~= "pokemon" then return "Dresseur" end

	return sSurnom ~= "" and ply:GetCharacterPokemon().name or "Pokémon"
end

function Scene:Refresh()
	if self.flRefresh and self.flRefresh > RealTime() then return end

	local ply = LocalPlayer()
	local sSurnom = ply:GetSurnom()
	local sLevel = "Niv. " .. ply:GetAerisLevel()
	local iLevelW = Argon:GetTextWidth(sLevel, Escape.Font(22, "Bold")) + U(32)
	local iNameW = U(CARD_W - CARD_PAD * 2 - 14) - iLevelW

	self.flRefresh = RealTime() + REFRESH_DELAY
	self.sLevel, self.iLevelW = sLevel, iLevelW
	self.sName = Argon:TruncateText(sSurnom ~= "" and sSurnom or ply:Nick(), Escape.Font(30, "Bold"), iNameW)
	self.sSubtitle = getSubtitle(ply, sSurnom)
	self.tValues = {}
	for i, tStat in ipairs(STATS) do
		self.tValues[i] = Argon:TruncateText(tStat.get(), Escape.Font(28, "Bold"), U(STAT_WIDTH))
	end

	Escape.Character:Refresh()
end

function Scene:Open()
	self.flRefresh = nil
	self.flSatellite = 0
	self.flHealth = 0
	self:Refresh()
end

local function drawStars(w, h, flTime)
	surface.SetDrawColor(255, 255, 255)
	for _, tStar in ipairs(tStars) do
		local flTwinkle = 0.6 + 0.4 * math.sin(flTime * tStar.speed + tStar.phase)
		local flOld = PushAlpha(tStar.alpha * flTwinkle)
		RNDX.DrawCircle(w / 2 + tStar.x * w, tStar.y * h, U(tStar.size), color_white)
		surface.SetAlphaMultiplier(flOld)
	end
end

local function drawBackground(w, h, flTime)
	surface.SetDrawColor(COLORS.Ink)
	surface.DrawRect(0, 0, w, h)
	surface.SetDrawColor(COLORS.Deep)
	surface.SetMaterial(MAT_DOWN)
	surface.DrawTexturedRect(0, 0, w, h)
	drawStars(w, h, flTime)

	for _, iRadius in ipairs(FAR_ORBITS) do
		RNDX.DrawCircleOutlined(X(DISC.x), Y(DISC.y), U(iRadius * 2), COLORS.Line, U(3))
	end
end

local function drawBall(iX, iY, flTime)
	local flAngle = flTime * ANIM.ballSpeed
	local iInner, iOuter = U(BALL_CORE), U(BALL_RADIUS - BALL_WIDTH)
	local iLength, iMiddle = iOuter - iInner, (iOuter + iInner) / 2
	local flCos, flSin = math.cos(math.rad(flAngle)), math.sin(math.rad(flAngle))

	RNDX.DrawCircleOutlined(iX, iY, U(BALL_RADIUS * 2), COLORS.Ball, U(BALL_WIDTH))
	RNDX.DrawCircleOutlined(iX, iY, iInner * 2, COLORS.Ball, U(BALL_WIDTH))
	RNDX.DrawCircle(iX, iY, iInner * 0.7, COLORS.Ball)
	draw.NoTexture()
	surface.SetDrawColor(COLORS.Ball)
	for iSide = -1, 1, 2 do
		surface.DrawTexturedRectRotated(iX + iSide * flCos * iMiddle, iY - iSide * flSin * iMiddle, iLength,
			U(BALL_WIDTH), flAngle)
	end
end

local flDiscSize, flDiscTime = 0, 0

local function drawDiscMask()
	RNDX.DrawCircle(X(DISC.x), Y(DISC.y), flDiscSize, color_white)
end

local function drawDiscContent()
	local iX, iY, iRadius = X(DISC.x), Y(DISC.y), U(DISC.radius)
	surface.SetDrawColor(COLORS.SkyLow)
	surface.DrawRect(iX - iRadius, iY - iRadius, iRadius * 2, iRadius * 2)
	surface.SetDrawColor(COLORS.SkyTop)
	surface.SetMaterial(MAT_UP)
	surface.DrawTexturedRect(iX - iRadius, iY - iRadius, iRadius * 2, iRadius * 2)
	drawBall(iX, iY - U(BALL_UP), flDiscTime)

	local iPlanet = U(DISC.planetRadius)
	local iPlanetY = iY + U(DISC.ground) + iPlanet
	RNDX.DrawShadows(iPlanet, iX - iPlanet, iPlanetY - iPlanet, iPlanet * 2, iPlanet * 2, COLORS.Halo, U(36), U(60),
		RNDX.SHAPE_CIRCLE)
	RNDX.DrawCircle(iX, iPlanetY, iPlanet * 2, COLORS.Brand)
	RNDX.DrawCircleMaterial(iX, iPlanetY, iPlanet * 2, COLORS.PlanetLight, MAT_UP)
	RNDX.DrawCircleOutlined(iX, iPlanetY, iPlanet * 2, COLORS.PlanetRim, U(7))
	RNDX.DrawShadows(U(4), iX - U(70), iY + U(SHADOW_Y), U(140), U(8), COLORS.Ink, U(26), U(44))
end

local function drawOrbit(flTime)
	local iRadius = U(DISC.orbit)
	local iX, iY = X(DISC.x), Y(DISC.y)
	local iW, iH = U(DASH_W), math.max(1, U(DASH_H))

	draw.NoTexture()
	surface.SetDrawColor(COLORS.Orbit)
	for i = 1, DASH_COUNT do
		local flAngle = i / DASH_COUNT * 360 + flTime * ANIM.orbitSpeed
		local flRadians = math.rad(flAngle)
		surface.DrawTexturedRectRotated(iX + math.cos(flRadians) * iRadius, iY + math.sin(flRadians) * iRadius, iW, iH,
			90 - flAngle)
	end
end

local function drawSatellite(flTime)
	local iX, iY = Escape.OrbitPoint(Scene.flSatellite, -1)
	local flPulse = flTime * 0.7 % 1
	local flOld = PushAlpha((1 - flPulse) * 0.7)
	RNDX.DrawCircleOutlined(iX, iY, U(84 + 46 * flPulse), COLORS.Sky, U(4))
	surface.SetAlphaMultiplier(flOld)
end

local function drawDisc(flTime, flOpen)
	local iX, iY = X(DISC.x), Y(DISC.y)
	flDiscSize, flDiscTime = U(DISC.radius * 2) * Lerp(flOpen, 0.9, 1), flTime

	RNDX.DrawShadows(flDiscSize / 2, iX - flDiscSize / 2, iY - flDiscSize / 2, flDiscSize, flDiscSize, COLORS.Glow, U(60),
		U(110), RNDX.SHAPE_CIRCLE)
	Argon:StencilMask(drawDiscMask, drawDiscContent)
	RNDX.DrawCircleOutlined(iX, iY, flDiscSize + U(40), COLORS.GlassLight, U(20))
	RNDX.DrawCircleOutlined(iX, iY, flDiscSize + U(6), color_white, U(9))
end

local function drawStats(flTime)
	local iIcon = U(48)
	for i, tStat in ipairs(STATS) do
		local flShow = math.ease.OutCubic(Progress(flTime, ANIM.sideDelay + i * ANIM.sideStagger, ANIM.side))
		local flOld = PushAlpha(flShow)
		local iX, iY = Escape.OrbitPoint(CFG.StatAngles[i] * flShow, 1)
		RNDX.DrawCircle(iX, iY, iIcon + U(14), COLORS.Ink)
		RNDX.DrawCircle(iX, iY, iIcon + U(6), color_white)
		RNDX.DrawMaterial(0, iX - iIcon / 2, iY - iIcon / 2, iIcon, iIcon, color_white, Argon:Material(tStat.icon))
		Text(tStat.label, 20, "SemiBold", iX + U(46), iY - U(15), COLORS.Sky)
		Text(Scene.tValues[i], 28, "Bold", iX + U(46), iY + U(12), color_white)
		surface.SetAlphaMultiplier(flOld)
	end
end

local function drawHealth(iX, iY, iW)
	local ply = LocalPlayer()
	local iHealth, iMax = math.max(ply:Health(), 0), math.max(ply:GetMaxHealth(), 1)
	local iBarX, iBarH = iX + U(38), U(14)
	local iBarW = iW - U(38 + 118)
	Scene.flHealth = Lerp(math.min(1, RealFrameTime() * 8), Scene.flHealth, math.min(iHealth / iMax, 1))

	Text("PV", 20, "Bold", iX, iY, COLORS.Brand)
	RNDX.Draw(iBarH / 2, iBarX, iY - iBarH / 2, iBarW, iBarH, COLORS.Track)
	RNDX.Draw(iBarH / 2, iBarX, iY - iBarH / 2, math.max(iBarH, iBarW * Scene.flHealth), iBarH, COLORS.Health)
	Text(iHealth .. " / " .. iMax, 20, "Bold", iX + iW, iY, COLORS.Ink, TEXT_ALIGN_RIGHT)
end

local function drawCard(flTime)
	local flShow = math.ease.OutCubic(Progress(flTime, ANIM.sideDelay, ANIM.side))
	local flOld = PushAlpha(flShow)
	local iX, iY, iW, iH = X(CARD_X), Y(CARD_Y) + U(30) * (1 - flShow), U(CARD_W), U(CARD_H)
	local iInnerX, iInnerW = iX + U(CARD_PAD), iW - U(CARD_PAD * 2)
	local iLevelW, iLevelH = Scene.iLevelW, U(36)

	RNDX.DrawShadows(U(28), iX, iY + U(6), iW, iH, COLORS.Shadow, U(14), U(28))
	RNDX.Draw(U(28), iX, iY, iW, iH, color_white)
	Text(Scene.sName, 30, "Bold", iInnerX, iY + U(33), COLORS.Ink)
	Text(Scene.sSubtitle, 20, "SemiBold", iInnerX, iY + U(60), COLORS.Soft)
	RNDX.Draw(iLevelH / 2, iInnerX + iInnerW - iLevelW, iY + U(20), iLevelW, iLevelH, COLORS.Brand)
	Text(Scene.sLevel, 22, "Bold", iInnerX + iInnerW - iLevelW / 2, iY + U(38), color_white, TEXT_ALIGN_CENTER)
	drawHealth(iInnerX, iY + U(91), iInnerW)
	surface.SetAlphaMultiplier(flOld)
end

local function drawHeader(flTime)
	local flShow = math.ease.OutCubic(Progress(flTime, 0, ANIM.side))
	local flOld = PushAlpha(flShow)
	RNDX.DrawMaterial(0, X(94) - U(30) * (1 - flShow), Y(56), U(192), U(132), color_white,
		Argon:Material("aeris/escape/logo.png"))
	Text("Flèches : choisir   ·   Entrée : valider   ·   Échap : reprendre", 20, "Medium", X(96), Y(1026), COLORS.Muted)
	surface.SetAlphaMultiplier(flOld)
end

function Scene:Paint(w, h, flTime, flAlpha)
	drawBackground(w, h, flTime)
	drawOrbit(flTime)
	drawDisc(flTime, math.ease.OutBack(Progress(flTime, 0, ANIM.disc)))
	if self.bSatellite then drawSatellite(flTime) end
	Escape.Character:Draw(flAlpha * Progress(flTime, 0.1, 0.3))
	drawStats(flTime)
	drawCard(flTime)
	drawHeader(flTime)
end


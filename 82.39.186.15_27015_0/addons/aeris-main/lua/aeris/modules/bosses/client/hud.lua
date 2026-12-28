-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bosses/client/hud.lua
local BOSS_CLASS = "ent_aeris_boss"
local SHOW_DISTANCE_SQR = 4000 * 4000
local CARD_WIDTH, CARD_HEIGHT = 520, 100
local CARD_RADIUS = 22
local CARD_TOP = 24
local CARD_GAP = 12
local LOW_CARD_TOP = 194
local PAD = 16
local BADGE_SIZE = 68
local BADGE_RING = 4
local ICON_PAD = 8
local BAR_HEIGHT = 10
local TICK_WIDTH = 2
local COMBAT_PILL = 62
local WARNING_HEIGHT = 36
local TRAIL_SPEED = 2
local PULSE_SPEED = 6
local TIMER_DANGER = 60
local STAGE_BITS = 3
local COUNT_BITS = 7

local COLOR_TRACK = Color(11, 34, 82, 30)
local COLOR_RING = Color(28, 123, 236, 64)
local COLOR_TRAIL = Color(242, 176, 30, 170)
local COLOR_TICK = Color(255, 255, 255, 200)
local COLOR_HEALTH = Color(229, 72, 77)
local COLOR_PROGRESS = Color(47, 191, 113)
local COLOR_ENRAGED = Color(139, 79, 224)
local COLOR_WARNING = Color(242, 176, 30)

local fTrail = 1
local eLastBoss

local function findBoss(pLocal)
	local vPos = pLocal:GetPos()

	for _, eBoss in ipairs(Aeris.GetByClass(BOSS_CLASS)) do
		if eBoss:IsStanding() and eBoss:GetPos():DistToSqr(vPos) <= SHOW_DISTANCE_SQR then return eBoss end
	end
end

local function getWarning(eBoss)
	if eBoss:GetSlamAt() > CurTime() then return "Séisme imminent : éloignez-vous !" end

	local sAbility = eBoss:GetAbilityName()
	if sAbility ~= "" and CurTime() - eBoss:GetAbilityAt() < Aeris.Bosses.Config.AbilityBanner then
		return sAbility
	end

	if eBoss:GetCastAt() > CurTime() then return "Attaque imminente" end
end

local function getCard()
	local iW, iH = RY(CARD_WIDTH), RY(CARD_HEIGHT)
	local iFree = ScrW() - ((Aeris.HUD.iCardRight or 0) + RY(CARD_GAP)) * 2
	local iInset = Aeris.Quests.iCardInset or 0
	local iTop = iW <= iFree and CARD_TOP or LOW_CARD_TOP
	if iInset > 0 then iTop = CARD_TOP + iInset end

	Aeris.HUD.iTopInset = iTop - CARD_TOP + CARD_HEIGHT + CARD_GAP

	return (ScrW() - iW) / 2, RY(iTop), iW, iH
end

local function drawText(sText, iSize, sWeight, iX, iY, cColor, iAlign)
	draw.SimpleText(sText, Aeris.HUD.Font(iSize, sWeight), iX, iY, cColor, iAlign or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawPill(RNDX, sText, iX, iCY, cBack, cText, iAlign)
	local iW = Argon:GetTextWidth(sText, Aeris.HUD.Font(13, "Bold")) + RY(20)
	local iH = RY(26)
	iX = iAlign == TEXT_ALIGN_RIGHT and iX - iW or iX

	RNDX.Draw(iH / 2, iX, iCY - iH / 2, iW, iH, cBack)
	drawText(sText, 13, "Bold", iX + iW / 2, iCY, cText, TEXT_ALIGN_CENTER)

	return iW
end

local function drawTicks(RNDX, iX, iY, iW, iH)
	local tConfig = Aeris.Bosses.Config
	for _, fThreshold in ipairs(tConfig.MinionWaves) do
		RNDX.Draw(0, iX + iW * fThreshold - RY(TICK_WIDTH) / 2, iY, RY(TICK_WIDTH), iH, COLOR_TICK)
	end
	RNDX.Draw(0, iX + iW * tConfig.EnrageHealth - RY(TICK_WIDTH) / 2, iY, RY(TICK_WIDTH), iH, COLOR_ENRAGED)
end

local function drawHealthBar(RNDX, eBoss, fHealth, iX, iY, iW, iH)
	if eLastBoss ~= eBoss then
		eLastBoss = eBoss
		fTrail = fHealth
	end
	fTrail = fTrail > fHealth and math.Approach(fTrail, fHealth, FrameTime() * TRAIL_SPEED * (fTrail - fHealth + 0.05))
		or fHealth

	RNDX.Draw(iH / 2, iX, iY, iW, iH, COLOR_TRACK)
	RNDX.Draw(iH / 2, iX, iY, math.max(iH, iW * fTrail), iH, COLOR_TRAIL)
	RNDX.Draw(iH / 2, iX, iY, math.max(iH, iW * fHealth), iH, eBoss:IsEnraged() and COLOR_ENRAGED or COLOR_HEALTH)
	drawTicks(RNDX, iX, iY, iW, iH)
end

local function drawProgressBar(RNDX, fDone, iX, iY, iW, iH)
	RNDX.Draw(iH / 2, iX, iY, iW, iH, COLOR_TRACK)
	if fDone > 0 then
		RNDX.Draw(iH / 2, iX, iY, math.max(iH, iW * fDone), iH, COLOR_PROGRESS)
	end
end

local function drawWarning(RNDX, sWarning)
	local iW = Argon:GetTextWidth(sWarning, Aeris.HUD.Font(18, "Bold")) + RY(40)
	local iH = RY(WARNING_HEIGHT)
	local iY = RY(CARD_TOP + Aeris.HUD.iTopInset + COMBAT_PILL + CARD_GAP)
	local fPulse = 0.75 + 0.25 * math.sin(RealTime() * PULSE_SPEED)

	RNDX.Draw(iH / 2, (ScrW() - iW) / 2, iY, iW, iH, ColorAlpha(COLOR_WARNING, 240 * fPulse))
	drawText(sWarning, 18, "Bold", ScrW() / 2, iY + iH / 2, Aeris.HUD.Colors.Text, TEXT_ALIGN_CENTER)
end

local function drawCard(RNDX, tCard)
	local tColors = Aeris.HUD.Colors
	local iX, iY, iW, iH = getCard()
	local iBadge, iPad = RY(BADGE_SIZE), RY(PAD)
	local iBadgeX, iCY = iX + iPad + iBadge / 2, iY + iH / 2

	RNDX.DrawShadows(RY(CARD_RADIUS), iX, iY, iW, iH, tColors.Shadow, RY(10), RY(24))
	RNDX.Draw(RY(CARD_RADIUS), iX, iY, iW, iH, tColors.Panel)
	RNDX.DrawCircle(iBadgeX, iCY, iBadge, tColors.Surface)
	tCard.badge(RNDX, iBadgeX, iCY, iBadge)
	RNDX.DrawCircleOutlined(iBadgeX, iCY, iBadge, tCard.ring, RY(BADGE_RING))

	local iTextX, iRight = iX + iPad * 2 + iBadge, iX + iW - RY(PAD + 4)
	local iTitleY, iLineY = iY + RY(28), iY + RY(55)
	drawText(tCard.title, 19, "Bold", iTextX, iTitleY, tColors.Text)
	if tCard.level then
		local iTitleW = Argon:GetTextWidth(tCard.title, Aeris.HUD.Font(19, "Bold"))
		drawPill(RNDX, tCard.level, iTextX + iTitleW + RY(8), iTitleY, tCard.levelColor or tColors.Brand, color_white)
	end

	local iTime = math.max(0, math.ceil(tCard.endsAt - CurTime()))
	local bDanger = iTime <= TIMER_DANGER
	local cTimeBack = bDanger and COLOR_HEALTH or tColors.Surface
	local cTime = bDanger and color_white or tColors.Brand
	drawPill(RNDX, string.FormattedTime(iTime, "%02i:%02i"), iRight, iTitleY, cTimeBack, cTime, TEXT_ALIGN_RIGHT)

	drawText(tCard.left, 13, "Medium", iTextX, iLineY, tColors.Muted)
	drawText(tCard.right, 13, "Bold", iRight, iLineY, tCard.rightColor or tColors.Text, TEXT_ALIGN_RIGHT)
	tCard.bar(iTextX, iY + RY(73), iRight - iTextX, RY(BAR_HEIGHT))
end

Aeris.Bosses.DrawCard = drawCard
Aeris.Bosses.DrawProgressBar = drawProgressBar
Aeris.Bosses.DrawWarning = drawWarning
Aeris.Bosses.GetWarning = getWarning

local function drawBoss(RNDX, eBoss, tBoss)
	local bEnraged = eBoss:IsEnraged()
	local fHealth = math.Clamp(eBoss:GetCurrentHP() / math.max(eBoss:GetFullHP(), 1), 0, 1)

	drawCard(RNDX, {
		title = tBoss.name,
		level = "Niv. " .. tBoss.level,
		endsAt = eBoss:GetEndsAt(),
		ring = bEnraged and COLOR_ENRAGED or COLOR_HEALTH,
		left = string.Comma(eBoss:GetCurrentHP()) .. " / " .. string.Comma(eBoss:GetFullHP()) .. " PV",
		right = bEnraged and "Enragé" or "Soins interdits",
		rightColor = bEnraged and COLOR_ENRAGED or COLOR_HEALTH,
		badge = function(_, iCX, iCY, iSize)
			local iPad = RY(ICON_PAD)
			local iIcon = iSize - iPad * 2
			Aeris.PokemonIcon:Draw(RNDX, tBoss.pokemon, iCX - iIcon / 2, iCY - iIcon / 2, iIcon, iIcon)
		end,
		bar = function(iX, iY, iW, iH)
			drawHealthBar(RNDX, eBoss, fHealth, iX, iY, iW, iH)
		end,
	})

	local sWarning = getWarning(eBoss)
	if sWarning then
		drawWarning(RNDX, sWarning)
	end
end

local function drawProgress(RNDX, tProgress)
	local tDungeon = Aeris.Bosses:GetDungeon(tProgress.boss)
	local tRoom = tDungeon and tDungeon.rooms[tProgress.stage]
	if not tRoom then return end

	local iDone = tProgress.total - tProgress.remaining
	local bBossRoom = tRoom.boss ~= nil

	drawCard(RNDX, {
		title = tDungeon.name,
		endsAt = tProgress.endsAt,
		ring = COLOR_RING,
		left = tRoom.name,
		right = bBossRoom and "Rejoignez l'arène" or iDone .. " / " .. tProgress.total .. " vaincus",
		badge = function(_, iCX, iCY)
			drawText("Salle", 10, "Medium", iCX, iCY - RY(13), Aeris.HUD.Colors.Muted, TEXT_ALIGN_CENTER)
			drawText(tProgress.stage .. "/" .. #tDungeon.rooms, 19, "Bold", iCX, iCY + RY(7), Aeris.HUD.Colors.Brand,
				TEXT_ALIGN_CENTER)
		end,
		bar = function(iX, iY, iW, iH)
			drawProgressBar(RNDX, bBossRoom and 0 or iDone / math.max(tProgress.total, 1), iX, iY, iW, iH)
		end,
	})
end

net.Receive("aeris/bosses/progress", function()
	local sBoss = net.ReadString()
	local iStage = net.ReadUInt(STAGE_BITS)
	if iStage == 0 then
		Aeris.Bosses.Progress = nil

		return
	end

	Aeris.Bosses.Progress = {
		boss = sBoss,
		stage = iStage,
		remaining = net.ReadUInt(COUNT_BITS),
		total = net.ReadUInt(COUNT_BITS),
		endsAt = net.ReadFloat(),
	}
end)

hook.Add("HUDPaint", "aeris/bosses/draw-health", function()
	Aeris.HUD.iTopInset = Aeris.Quests.iCardInset or 0

	local RNDX = Argon.RNDX
	if not RNDX or not Aeris.HUD.ShouldDraw() then return end

	local eBoss = findBoss(LocalPlayer())
	local tBoss = eBoss and eBoss:GetBossConfig()
	if tBoss then return drawBoss(RNDX, eBoss, tBoss) end

	if Aeris.Bosses.Progress then return drawProgress(RNDX, Aeris.Bosses.Progress) end

	Aeris.MiniEvents:DrawCard(RNDX)
end)

local SLAM_CLASSES = {BOSS_CLASS, "ent_aeris_alpha"}
local SLAM_SEGMENTS = 64
local SLAM_LIFT = Vector(0, 0, 4)
local SLAM_LINE = 12
local SLAM_FILL = 40
local COLOR_SLAM = Color(229, 40, 45)
local COLOR_SLAM_FILL = Color(229, 40, 45, 120)

function Aeris.Bosses.DrawCircle(vCenter, fRadius, fWidth, cColor)
	local vLast
	for i = 0, SLAM_SEGMENTS do
		local fAngle = i / SLAM_SEGMENTS * math.pi * 2
		local vPoint = vCenter + Vector(math.cos(fAngle), math.sin(fAngle), 0) * fRadius
		if vLast then
			render.DrawBeam(vLast, vPoint, fWidth, 0, 1, cColor)
		end
		vLast = vPoint
	end
end

local function drawSlam(eBoss, tSlam)
	local fRemaining = eBoss:GetSlamAt() - CurTime()
	if fRemaining <= 0 then return end

	local fProgress = 1 - math.Clamp(fRemaining / tSlam.Windup, 0, 1)
	local vCenter = eBoss:GetPos() + SLAM_LIFT

	render.SetColorMaterial()
	Aeris.Bosses.DrawCircle(vCenter, tSlam.Radius, SLAM_LINE, COLOR_SLAM)
	Aeris.Bosses.DrawCircle(vCenter, tSlam.Radius * fProgress, SLAM_FILL, COLOR_SLAM_FILL)
end

hook.Add("PostDrawTranslucentRenderables", "aeris/bosses/draw-slam-warning", function(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	local tSlam = Aeris.Bosses.Config.Slam
	for _, sClass in ipairs(SLAM_CLASSES) do
		for _, eBoss in ipairs(Aeris.GetByClass(sClass)) do
			drawSlam(eBoss, tSlam)
		end
	end
end)


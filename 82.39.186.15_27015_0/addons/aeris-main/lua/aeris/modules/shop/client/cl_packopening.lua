-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shop/client/cl_packopening.lua
local UI = Aeris.Shop.UI
local Draw = UI.Draw
local C = UI.Colors

local HATCH_CLICKS = 5
local SHAKE_DECAY = 6
local FLASH_DURATION = 0.6
local REVEAL_DURATION = 0.7
local SPARKLE_COUNT = 8
local DEBRIS_COUNT = 14
local THUMB_SIZE = 72
local MODEL_SIZE = 460
local MODEL_FOV = 35
local ATTACK_SEQUENCES = {"attack_fist", "attack_ar1"}

local COLOR_PILL = Color(255, 255, 255, 255 * 0.85)
local COLOR_SEGMENT_OFF = Color(255, 255, 255, 255 * 0.2)
local COLOR_CRACK = Color(255, 255, 255, 255 * 0.95)
local COLOR_THUMB = Color(255, 255, 255, 255 * 0.1)

local HATCH_TITLES = {
	[0] = "Un oeuf mystérieux…",
	[1] = "Il a bougé !",
	[2] = "L'oeuf commence à bouger…",
	[3] = "L'oeuf commence à bouger…",
	[4] = "Il va éclore !"
}

local CRACKS = {
	{{0.12, 0.47}, {0.26, 0.42}, {0.34, 0.5}, {0.44, 0.4}},
	{{0.44, 0.4}, {0.55, 0.49}, {0.66, 0.38}, {0.88, 0.48}},
	{{0.55, 0.49}, {0.52, 0.6}, {0.58, 0.68}},
	{{0.66, 0.38}, {0.62, 0.28}, {0.68, 0.2}},
	{{0.26, 0.42}, {0.22, 0.32}, {0.3, 0.24}}
}

local tSparkles = {}
for i = 1, SPARKLE_COUNT do
	local flAngle = (i / SPARKLE_COUNT) * math.pi * 2 + 0.4
	tSparkles[i] = {
		angle = flAngle,
		dist = 0.75 + (i % 3) * 0.18,
		size = 14 + (i % 4) * 8,
		phase = i * 1.7
	}
end

local function GetRewardRarity(tReward, tPack)
	local flTotal = Aeris.Shop:GetPackTotalWeight(tPack)
	local flPercent = flTotal > 0 and (tReward.chance or 0) / flTotal * 100 or 0
	for _, tEntry in ipairs(Aeris.Shop:GetPackPokemons(tPack)) do
		if tEntry.id == tReward.item then
			if tEntry.rarity then return UI.Rarities[tEntry.rarity], tEntry.rarity end

			flPercent = tEntry.percent
		end
	end

	return UI.GetRarity(flPercent, "eggs")
end

local function CountUnlocked(tSnapshot)
	local iUnlocked = table.Count(tSnapshot)
	local iTotal = table.Count(Aeris.Config.Pokemons or {})

	return iUnlocked, iTotal
end

function Aeris.Shop:BuyPack(iPack, iAmount)
	iPack = tonumber(iPack)
	iAmount = tonumber(iAmount) or 1
	if not iPack or not self:IsAllowedAmount(iAmount) then return end
	if not self.Config.Packs[iPack] then return end

	self.UnlockedSnapshot = table.Copy(Aeris.PC.UnlockedPokemons or {})

	net.Start("Aeris.Shop:BuyPack")
	net.WriteUInt(iPack, 8)
	net.WriteUInt(iAmount, 8)
	net.SendToServer()
end

local function DrawCracks(cx, cy, iW, iH, iCount, flAngle)
	local flRad = math.rad(flAngle)
	local flCos, flSin = math.cos(flRad), math.sin(flRad)
	local iThick = RY(3)

	draw.NoTexture()
	surface.SetDrawColor(COLOR_CRACK)
	for i = 1, math.min(iCount, #CRACKS) do
		local tPoints = CRACKS[i]
		for j = 1, #tPoints - 1 do
			local ax, ay = (tPoints[j][1] - 0.5) * iW, (tPoints[j][2] - 0.5) * iH
			local bx, by = (tPoints[j + 1][1] - 0.5) * iW, (tPoints[j + 1][2] - 0.5) * iH
			local x1, y1 = cx + ax * flCos - ay * flSin, cy + ax * flSin + ay * flCos
			local x2, y2 = cx + bx * flCos - by * flSin, cy + bx * flSin + by * flCos
			local flLen = math.Distance(x1, y1, x2, y2)
			local flLineAngle = math.deg(math.atan2(y2 - y1, x2 - x1))
			surface.DrawTexturedRectRotated((x1 + x2) / 2, (y1 + y2) / 2, flLen + iThick, iThick, -flLineAngle)
		end
	end
end

local function DrawSparkles(cx, cy, iRadius, cColor, flBoost)
	local flTime = RealTime()
	for _, tSparkle in ipairs(tSparkles) do
		local flTwinkle = (math.sin(flTime * 2.4 + tSparkle.phase) + 1) / 2
		local flA = tSparkle.angle + flTime * 0.15
		local sx = cx + math.cos(flA) * iRadius * tSparkle.dist
		local sy = cy + math.sin(flA) * iRadius * tSparkle.dist * 0.8
		local iSize = RY(tSparkle.size) * (0.6 + flTwinkle * 0.6) * (1 + flBoost)
		UI.DrawSparkle(sx, sy, iSize, ColorAlpha(cColor, 255 * (0.35 + flTwinkle * 0.65)), flTime * 30 + tSparkle.phase * 20)
	end
end

local function SpawnDebris(tState, cx, cy, iCount, cColor)
	for _ = 1, iCount do
		local flAngle = math.Rand(0, math.pi * 2)
		local flSpeed = RY(math.Rand(250, 650))
		tState.debris[#tState.debris + 1] = {
			x = cx, y = cy,
			vx = math.cos(flAngle) * flSpeed,
			vy = math.sin(flAngle) * flSpeed - RY(200),
			size = RY(math.Rand(10, 22)),
			rot = math.Rand(0, 360),
			born = RealTime(),
			color = cColor
		}
	end
end

local function DrawDebris(tState)
	local flNow, flDt = RealTime(), FrameTime()
	for i = #tState.debris, 1, -1 do
		local tPart = tState.debris[i]
		local flAge = flNow - tPart.born
		if flAge > 1.2 then
			table.remove(tState.debris, i)
			continue
		end

		tPart.vy = tPart.vy + RY(900) * flDt
		tPart.x = tPart.x + tPart.vx * flDt
		tPart.y = tPart.y + tPart.vy * flDt
		tPart.rot = tPart.rot + 300 * flDt
		UI.DrawSparkle(tPart.x, tPart.y, tPart.size, ColorAlpha(tPart.color, 255 * (1 - flAge / 1.2)), tPart.rot)
	end
end

local function PaintHeader(w, sPill, sTitle, sSubtitle, flSlide)
	local RNDX = Argon.RNDX
	local iY = RY(150) - (1 - flSlide) * RY(30)
	local flAlpha = 255 * flSlide

	if sPill then
		Draw.Pill(RNDX, sPill, UI.Font(13, "Bold"), w / 2, iY, RY(12), RY(6), ColorAlpha(COLOR_PILL, COLOR_PILL.a * flSlide),
			ColorAlpha(C.ink, flAlpha), TEXT_ALIGN_CENTER)
	end
	draw.SimpleText(sTitle, UI.Font(46, "Bold"), w / 2, iY + RY(36), ColorAlpha(color_white, flAlpha), TEXT_ALIGN_CENTER)
	if sSubtitle then
		draw.SimpleText(sSubtitle, UI.Font(18, "Medium"), w / 2, iY + RY(108),
			ColorAlpha(C.white70, C.white70.a * flSlide), TEXT_ALIGN_CENTER)
	end
end

local function PaintThumbnails(RNDX, h, tState)
	local iCount = #tState.rewards
	if iCount < 2 then return end

	local iSize = RY(THUMB_SIZE)
	local x, y = RY(48), h - RY(48) - iSize
	draw.SimpleText("Ouverture ×" .. iCount, UI.Font(14, "SemiBold"), x, y - RY(24), color_white)

	for i, tReward in ipairs(tState.rewards) do
		local iX = x + (i - 1) * (iSize + RY(12))
		local bCurrent = i == tState.current
		if bCurrent then
			RNDX.Draw(RY(14), iX - RY(3), y - RY(3), iSize + RY(6), iSize + RY(6), C.brand)
			RNDX.Draw(RY(12), iX, y, iSize, iSize, color_white)
		else
			RNDX.Draw(RY(12), iX, y, iSize, iSize, COLOR_THUMB)
		end

		local bRevealed = i < tState.current or (bCurrent and tState.phase == "result")
		if bRevealed then
			Aeris.PokemonIcon:Draw(RNDX, tReward.item, iX + RY(4), y + RY(4), iSize - RY(8), iSize - RY(8))
		else
			UI.DrawEgg(RNDX, tState.pack, iX + iSize / 2, y + iSize - RY(10), iSize * 0.55, iSize * 0.7, color_white)
		end
	end
end

local ShowResult

local function CreatePokemonModel(vOverlay, sPokemonId)
	local tPokemon = Aeris.Config.Pokemons[sPokemonId]
	if not tPokemon or not tPokemon.model then return end

	local iSize = RY(MODEL_SIZE)
	local vModel = vOverlay:Add("DModelPanel")
	vModel:SetSize(iSize, iSize)
	vModel:SetPos(vOverlay:GetWide() / 2 - iSize / 2, RY(470) - iSize / 2)
	vModel:SetMouseInputEnabled(false)
	vModel:SetModel(tPokemon.model)

	local eModel = vModel.Entity
	if not IsValid(eModel) then
		vModel:Remove()
		return
	end

	local vMin, vMax = eModel:GetRenderBounds()
	local vCenter = (vMin + vMax) * 0.5
	local flSize = math.max(vMax.x - vMin.x, vMax.y - vMin.y, vMax.z - vMin.z, 1)
	local flDist = flSize / (2 * math.tan(math.rad(MODEL_FOV) / 2)) * 1.1

	vModel:SetFOV(MODEL_FOV)
	vModel:SetLookAt(vCenter)
	vModel:SetCamPos(vCenter + Vector(1, 0.3, 0.2):GetNormalized() * flDist)
	vModel:SetAmbientLight(Color(200, 200, 215))
	vModel:SetDirectionalLight(BOX_TOP, color_white)
	vModel:SetDirectionalLight(BOX_FRONT, Color(220, 220, 235))
	vModel:SetAnimated(true)
	vModel.Born = RealTime()

	local sAttack = ATTACK_SEQUENCES[math.random(#ATTACK_SEQUENCES)]
	local iAttack = eModel:LookupSequence(Aeris.Fight.PokemonAnimations[sAttack] or "")
	if iAttack and iAttack >= 0 then
		eModel:ResetSequence(iAttack)
		eModel:SetCycle(0)
	else
		vModel.Idle = true
	end

	vModel.LayoutEntity = function(self, eEntity)
		local flPop = UI.EaseOutBack(math.Clamp((RealTime() - self.Born) / REVEAL_DURATION, 0, 1))
		eEntity:SetModelScale(math.max(flPop, 0.01))
		eEntity:SetAngles(Angle(0, math.sin(RealTime() * 0.8) * 12, 0))
		self:RunAnimation()

		if self.Idle or eEntity:GetCycle() < 0.98 then return end

		self.Idle = true
		local iIdle = eEntity:LookupSequence("idle")
		if iIdle < 0 then iIdle = eEntity:SelectWeightedSequence(ACT_IDLE) end
		if iIdle >= 0 then eEntity:ResetSequence(iIdle) end
	end

	Aeris.Cry.PlayLocal(sPokemonId, 0.6)

	return vModel
end

local function PaintHatch(tState, w, h)
	local RNDX = Argon.RNDX
	local tPack = tState.pack
	local iClicks = tState.clicks
	local flProgress = iClicks / HATCH_CLICKS
	local cx, cy = w / 2, RY(590)

	tState.shake = UI.Approach(tState.shake, 0, SHAKE_DECAY)
	tState.squash = UI.Approach(tState.squash, 0, SHAKE_DECAY * 1.5)
	tState.glow = UI.Approach(tState.glow, flProgress, 4)

	local flIdle = math.sin(RealTime() * (2 + flProgress * 10)) * (1 + flProgress * 3)
	local flAngle = flIdle + math.sin(RealTime() * 40) * tState.shake * 14
	local iBoxW, iBoxH = RY(260) * (1 + tState.squash * 0.08), RY(340) * (1 - tState.squash * 0.06)

	local cHalo = tState.rarity.color
	local iHalo = RY(520) * (1 + tState.glow * 0.5)
	RNDX.DrawMaterial(0, cx - iHalo / 2, cy - iHalo / 2, iHalo, iHalo,
		ColorAlpha(cHalo, 255 * (0.25 + tState.glow * 0.5)), UI.Mat("glow"))
	DrawSparkles(cx, cy, RY(330), color_white, tState.glow * 0.4)

	local iBottom = cy + RY(170)
	local iEggW, iEggH = UI.DrawEgg(RNDX, tPack, cx, iBottom, iBoxW, iBoxH, color_white, flAngle)
	DrawCracks(cx, iBottom - iEggH / 2, iEggW, iEggH, iClicks, flAngle)
	tState.eggRect = {cx - iEggW / 2, iBottom - iEggH, iEggW, iEggH}

	DrawDebris(tState)

	local sPill = string.format("OEUF %d / %d · %s", tState.current, #tState.rewards, string.upper(tPack.name))
	local sTitle = HATCH_TITLES[math.min(iClicks, 4)]
	PaintHeader(w, sPill, sTitle, "Cliquez sur l'oeuf pour l'aider à éclore !",
		UI.Ease(math.Clamp((RealTime() - tState.phaseStart) / 0.4, 0, 1)))

	local iSegW, iSegGap = RY(64), RY(8)
	local iBarW = HATCH_CLICKS * iSegW + (HATCH_CLICKS - 1) * iSegGap
	local iBarY = h - RY(185)
	for i = 1, HATCH_CLICKS do
		local iX = w / 2 - iBarW / 2 + (i - 1) * (iSegW + iSegGap)
		RNDX.Draw(RY(4), iX, iBarY, iSegW, RY(8), i <= iClicks and color_white or COLOR_SEGMENT_OFF)
	end

	local iLeft = HATCH_CLICKS - iClicks
	local sLeft = iLeft > 1 and "Encore " .. iLeft .. " clics" or "Encore 1 clic"
	draw.SimpleText(iClicks .. " / " .. HATCH_CLICKS .. " · " .. sLeft, UI.Font(14, "SemiBold"),
		w / 2, iBarY + RY(24), C.white70, TEXT_ALIGN_CENTER)
end

local function GetResultTitle(tReward)
	local tPokemon = Aeris.Config.Pokemons[tReward.item]
	local sName = tPokemon and tPokemon.name or tReward.item
	local tDuplicate = tReward.duplicate
	if not tDuplicate then return sName .. " débloqué !" end

	if tDuplicate.diamonds > 0 then
		return string.format("Doublon : +%d diamants, %s est au maximum", tDuplicate.diamonds, sName)
	end

	return string.format("Doublon : +%s XP pour %s", UI.FormatNumber(tDuplicate.xp), sName)
end

local function PaintResult(tState, w, h)
	local RNDX = Argon.RNDX
	local tReward = tState.rewards[tState.current]
	local tRarity = tState.rarity
	local flT = math.Clamp((RealTime() - tState.phaseStart) / REVEAL_DURATION, 0, 1)
	local flPop = UI.EaseOutBack(flT)
	local cx, cy = w / 2, RY(470)

	local iHalo = RY(760) * (0.6 + flPop * 0.4)
	RNDX.DrawMaterial(0, cx - iHalo / 2, cy - iHalo / 2, iHalo, iHalo,
		ColorAlpha(tRarity.color, 255 * 0.55 * flT), UI.Mat("glow"))
	DrawSparkles(cx, cy, RY(300), color_white, 0.2)

	if not IsValid(tState.vModel) then
		local iSize = RY(360) * flPop
		local flBob = math.sin(RealTime() * 2) * RY(8)
		Aeris.PokemonIcon:Draw(RNDX, tReward.item, cx - iSize / 2, cy - iSize / 2 + flBob, iSize, iSize)
	end

	local flSlide = UI.Ease(math.Clamp(flT * 1.5, 0, 1))
	draw.SimpleText(GetResultTitle(tReward), UI.Font(52, "Bold"), cx,
		RY(160) - (1 - flSlide) * RY(30), ColorAlpha(color_white, 255 * flSlide), TEXT_ALIGN_CENTER)

	local sStars = string.rep("★ ", tState.rarityIndex) .. string.upper(tRarity.name)
	Draw.Pill(RNDX, sStars, UI.Font(15, "Bold"), cx, RY(232), RY(16), RY(6), ColorAlpha(tRarity.color, 255 * flSlide),
		ColorAlpha(color_white, 255 * flSlide), TEXT_ALIGN_CENTER)

	DrawDebris(tState)
end

local function PaintFlash(tState, w, h)
	local flAge = RealTime() - (tState.flash or 0)
	if flAge > FLASH_DURATION then return end

	surface.SetDrawColor(255, 255, 255, 255 * (1 - flAge / FLASH_DURATION))
	surface.DrawRect(0, 0, w, h)
end

local function CreateResultCard(vOverlay, tState)
	local RNDX = Argon.RNDX
	local tReward = tState.rewards[tState.current]
	local w, h = vOverlay:GetSize()
	local iCardW, iCardH = RY(760), RY(176)
	local tDuplicate = tReward.duplicate
	tState.snapshot[tReward.item] = true

	local iUnlocked, iTotal = CountUnlocked(tState.snapshot)
	local tInfos = {
		{"Statut", tDuplicate and "Doublon" or "Nouveau Pokémon jouable"},
		{"Oeuf", tState.pack.name},
		{"Collection", iUnlocked .. " / " .. iTotal .. " Pokémon"}
	}

	if tDuplicate then
		local iGained = tDuplicate.level - tDuplicate.oldLevel
		local bLevelUp = iGained > 0
		local sLevel = bLevelUp and string.format("%d (+%d)", tDuplicate.level, iGained) or tostring(tDuplicate.level)
		table.insert(tInfos, 2, {"Niveau", sLevel, bLevelUp and C.green})
	end

	local vCard = vOverlay:Add("DPanel")
	vCard:SetSize(iCardW, iCardH)
	vCard:SetPos(w / 2 - iCardW / 2, RY(700))
	UI.AnimateIn(vCard, REVEAL_DURATION * 0.6)

	vCard.Paint = function(_, cw, ch)
		if not RNDX then return end

		RNDX.Draw(RY(24), 0, 0, cw, ch, color_white)

		local iColW = (cw - RY(64)) / #tInfos
		for i, tInfo in ipairs(tInfos) do
			local iX = RY(32) + (i - 1) * iColW
			draw.SimpleText(tInfo[1], UI.Font(12, "Medium"), iX, RY(28), C.textSoft)
			draw.SimpleText(tInfo[2], UI.Font(15, "Bold"), iX, RY(46), tInfo[3] or C.ink)
		end
	end

	local bLast = tState.current >= #tState.rewards
	local sLabel = bLast and "Terminer" or string.format("Oeuf suivant (%d / %d)", tState.current + 1, #tState.rewards)
	local vNext = UI.CreateButton(vCard, {
		text = sLabel,
		onClick = function() tState.Next() end
	})
	vNext:SetPos(iCardW / 2 - vNext:GetWide() / 2, iCardH - RY(28) - RY(52))
	tState.vCard = vCard
end

local function StartHatch(tState)
	local tReward = tState.rewards[tState.current]
	tState.phase = "hatch"
	tState.phaseStart = RealTime()
	tState.clicks = 0
	tState.shake, tState.squash, tState.glow = 0, 0, 0
	tState.rarity, tState.rarityIndex = GetRewardRarity(tReward, tState.pack)
	tState.vOverlay.RaysColor = Color(120, 180, 255)
	tState.vOverlay.RaysY = RY(590)

	if IsValid(tState.vCard) then tState.vCard:Remove() end
	if IsValid(tState.vModel) then tState.vModel:Remove() end
end

ShowResult = function(tState)
	if tState.phase == "result" then return end

	tState.phase = "result"
	tState.phaseStart = RealTime()
	tState.flash = RealTime()
	tState.vOverlay.RaysColor = tState.rarity.color
	tState.vOverlay.RaysY = RY(470)

	SpawnDebris(tState, tState.vOverlay:GetWide() / 2, RY(500), DEBRIS_COUNT, tState.rarity.color)
	Aeris:PlaySound(tState.rarityIndex >= 4 and "case_reward" or "gift/open", 0.6)
	tState.vModel = CreatePokemonModel(tState.vOverlay, tState.rewards[tState.current].item)
	CreateResultCard(tState.vOverlay, tState)
end

local function HitEgg(tState)
	if tState.phase ~= "hatch" or not tState.eggRect then return end

	local mx, my = tState.vOverlay:CursorPos()
	local tRect = tState.eggRect
	if mx < tRect[1] or mx > tRect[1] + tRect[3] or my < tRect[2] or my > tRect[2] + tRect[4] then return end

	tState.clicks = tState.clicks + 1
	tState.shake = 1
	tState.squash = 1
	SpawnDebris(tState, mx, my, 4, color_white)
	Aeris:PlaySound("gift/click", 0.5, 90 + tState.clicks * 8)

	if tState.clicks >= HATCH_CLICKS then
		ShowResult(tState)
	end
end

function Aeris.Shop:OpenPackRewards(iPack, tRewards)
	local tPack = self.Config.Packs[iPack]
	if not tPack or not istable(tRewards) or #tRewards == 0 then return end

	local tState = {
		pack = tPack,
		rewards = tRewards,
		current = 1,
		debris = {},
		snapshot = self.UnlockedSnapshot or table.Copy(Aeris.PC.UnlockedPokemons or {})
	}
	self.UnlockedSnapshot = nil

	local vOverlay = UI.CreateOverlay()
	if not vOverlay then return end

	tState.vOverlay = vOverlay

	function tState.Next()
		if tState.current >= #tState.rewards then
			vOverlay:Close(function()
				if Aeris.Shop:GetCurrentPage() == "eggs" then Aeris.Shop:RefreshPage({pack = iPack}) end
			end)
			return
		end

		tState.current = tState.current + 1
		StartHatch(tState)
	end

	vOverlay.PaintContent = function(_, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		if tState.phase == "hatch" then
			PaintHatch(tState, w, h)
		else
			PaintResult(tState, w, h)
		end

		PaintThumbnails(RNDX, h, tState)
		PaintFlash(tState, w, h)
	end

	vOverlay.OnMousePressed = function(_, iCode)
		if iCode == MOUSE_LEFT then HitEgg(tState) end
	end

	vOverlay:SetCursor("hand")
	StartHatch(tState)
end

local BUY_ERRORS = {
	not_pokemon = "Vous devez jouer un Pokémon pour ouvrir un oeuf.",
	not_enough_diamonds = "Vous n'avez pas assez de diamants.",
	diamonds_loading = "Vos diamants sont encore en chargement.",
	cannot_use = "Cet oeuf est réservé aux VIP."
}

net.Receive("Aeris.Shop:BuyPackResult", function()
	if not net.ReadBool() then
		local sError = BUY_ERRORS[net.ReadString()] or "L'achat a échoué."
		UI.Toast(sError, "icons/close", C.red)
		Aeris:PlaySound("error", 0.4)
		return
	end

	local iPack = net.ReadUInt(8)
	local iCount = net.ReadUInt(8)
	local tRewards = {}

	for _ = 1, iCount do
		local tReward = {
			item = net.ReadString(),
			chance = net.ReadUInt(16)
		}
		if net.ReadBool() then
			tReward.duplicate = {
				xp = net.ReadUInt(16),
				diamonds = net.ReadUInt(16),
				oldLevel = net.ReadUInt(8),
				level = net.ReadUInt(8)
			}
		end
		tRewards[#tRewards + 1] = tReward
	end

	Aeris.Shop:OpenPackRewards(iPack, tRewards)
end)

net.Receive("Aeris.Shop:SyncPacks", function()
	local iCount = net.ReadUInt(8)
	local tOwned = {}

	for _ = 1, iCount do
		local iPack = net.ReadUInt(8)
		tOwned[iPack] = net.ReadUInt(16)
	end

	Aeris.Shop.OwnedPacks = tOwned
	hook.Run("Aeris:Shop:OwnedPacksUpdated")
end)


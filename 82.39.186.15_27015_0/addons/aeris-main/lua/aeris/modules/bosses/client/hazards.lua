-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bosses/client/hazards.lua
local SMOKE_SPRITE = "particle/particle_smokegrenade"
local CHIP_SPRITE = "effects/fleck_cement1"
local EMIT_INTERVAL = 0.03
local JET_GRAVITY = Vector(0, 0, -500)
local CHIP_COUNT = 24
local CHIP_GRAVITY = Vector(0, 0, -600)
local CIRCLE_LIFT = Vector(0, 0, 5)
local CIRCLE_WIDTH = 6
local SHAKE = 3
local GROW_TIME = 1.5
local SOUND_LEVEL = 75

local tStates = {}
local fNextEmit = 0
local oEmitter

local function getRoomHazards()
	local tProgress = Aeris.Bosses.Progress
	local tDungeon = tProgress and Aeris.Bosses:GetDungeon(tProgress.boss)
	if not tDungeon then return end

	return tDungeon, tProgress.stage
end

local function eachHazard(fnDraw)
	local tDungeon, iStage = getRoomHazards()
	if not tDungeon then return end

	local tHazards = Aeris.Bosses.Config.Hazards
	local iMaxSqr = tHazards.ShowDistance ^ 2
	for iRoom = 1, iStage do
		for iHazard, vHazard in ipairs(tDungeon.rooms[iRoom].hazards or {}) do
			local vPos = tDungeon.origin + vHazard
			if vPos:DistToSqr(EyePos()) > iMaxSqr then continue end

			fnDraw(vPos, Aeris.Bosses:GetHazardTime(iHazard), tDungeon, iRoom * 10 + iHazard)
		end
	end
end

local function addSmoke(vPos, cSmoke)
	local oSmoke = oEmitter:Add(SMOKE_SPRITE, vPos + VectorRand() * 40)
	if not oSmoke then return end

	oSmoke:SetVelocity(Vector(0, 0, math.Rand(20, 60)))
	oSmoke:SetDieTime(math.Rand(0.5, 0.9))
	oSmoke:SetStartAlpha(70)
	oSmoke:SetEndAlpha(0)
	oSmoke:SetStartSize(14)
	oSmoke:SetEndSize(46)
	oSmoke:SetColor(cSmoke.r, cSmoke.g, cSmoke.b)
end

local function addJet(vPos, tKind)
	local fRadius = Aeris.Bosses.Config.Hazards.Radius * 0.6

	for _ = 1, tKind.JetCount do
		local vOffset = Vector(math.Rand(-1, 1) * fRadius, math.Rand(-1, 1) * fRadius, 0)
		local oJet = oEmitter:Add(tKind.Sprites[math.random(#tKind.Sprites)], vPos + vOffset)
		if not oJet then return end

		local cJet = tKind.JetColor
		oJet:SetVelocity(Vector(0, 0, math.Rand(420, 620)))
		oJet:SetGravity(JET_GRAVITY)
		oJet:SetDieTime(math.Rand(0.5, 0.8))
		oJet:SetStartAlpha(255)
		oJet:SetEndAlpha(0)
		oJet:SetStartSize(math.Rand(0.8, 1.2) * tKind.JetStartSize)
		oJet:SetEndSize(tKind.JetEndSize)
		oJet:SetRoll(math.Rand(0, 360))
		oJet:SetColor(cJet.r, math.random(cJet.g - tKind.JetTint, cJet.g + tKind.JetTint), cJet.b)
	end
end

local function addChips(vPos, cChip)
	if not IsValid(oEmitter) then return end

	for _ = 1, CHIP_COUNT do
		local oChip = oEmitter:Add(CHIP_SPRITE, vPos + Vector(0, 0, 10))
		if not oChip then break end

		oChip:SetVelocity(VectorRand() * 220 + Vector(0, 0, 160))
		oChip:SetGravity(CHIP_GRAVITY)
		oChip:SetDieTime(math.Rand(0.7, 1.3))
		oChip:SetStartSize(math.Rand(4, 9))
		oChip:SetEndSize(2)
		oChip:SetRoll(math.Rand(0, 360))
		oChip:SetColor(cChip.r, cChip.g, cChip.b)
	end
end

local function playSounds(vPos, fTime, iKey, tKind)
	local tHazards = Aeris.Bosses.Config.Hazards
	local bWarn = fTime > tHazards.Period - tHazards.Warn
	local bHit = fTime < tKind.Active
	local sState = bWarn and "warn" or bHit and "hit" or "idle"
	if tStates[iKey] == sState then return end

	tStates[iKey] = sState
	if bWarn then sound.Play(tKind.WarnSound, vPos, SOUND_LEVEL, 110, 0.5) end
	if not bHit then return end

	sound.Play(tKind.HitSound, vPos, SOUND_LEVEL, 100, 0.7)
	if tKind.Model then addChips(vPos, tKind.ChipColor) end
end

local function updateHazard(bEmit, vPos, fTime, tDungeon, iKey)
	local tHazards = Aeris.Bosses.Config.Hazards
	local tKind = tHazards[tDungeon.hazard]
	playSounds(vPos, fTime, iKey, tKind)
	if not bEmit then return end

	if fTime > tHazards.Period - tHazards.Warn then
		addSmoke(vPos, tKind.Model and tDungeon.dust or tKind.Color)
	elseif not tKind.Model and fTime < tKind.Active then
		addJet(vPos, tKind)
	end
end

hook.Add("Think", "aeris/bosses/update-hazards", function()
	if not Aeris.Bosses.Progress then
		if IsValid(oEmitter) then oEmitter:Finish() end

		return
	end

	local bEmit = CurTime() >= fNextEmit
	if bEmit then
		fNextEmit = CurTime() + EMIT_INTERVAL
		oEmitter = IsValid(oEmitter) and oEmitter or ParticleEmitter(EyePos())
	end

	eachHazard(function(vPos, fTime, tDungeon, iKey)
		updateHazard(bEmit and IsValid(oEmitter), vPos, fTime, tDungeon, iKey)
	end)
end)

local eStalactite

local function getStalactite(sModel)
	if not IsValid(eStalactite) then
		eStalactite = ClientsideModel(sModel, RENDERGROUP_OPAQUE)
		eStalactite:SetNoDraw(true)
	end
	if eStalactite:GetModel() ~= sModel then eStalactite:SetModel(sModel) end

	return eStalactite
end

local function getDrop(fTime, tHazards, tKind)
	local fLeft = tHazards.Period - fTime

	return fLeft > tKind.FallTime and tKind.Drop or tKind.Drop * (1 - (1 - fLeft / tKind.FallTime) ^ 2)
end

local function drawStalactite(vPos, fTime, tHazards, tKind)
	if fTime < tKind.Active then return end
	if tKind.HiddenUntilFall and fTime < tHazards.Period - tKind.FallTime then return end

	local eModel = getStalactite(tKind.Model)
	local bWarn = fTime > tHazards.Period - tHazards.Warn
	local vShake = bWarn and VectorRand() * SHAKE or vector_origin
	local fScale = math.Clamp((fTime - tKind.Active) / GROW_TIME, 0.01, 1)
	vShake.z = 0

	eModel:SetPos(vPos + vShake + Vector(0, 0, getDrop(fTime, tHazards, tKind) + tKind.Length))
	eModel:SetModelScale(fScale)
	eModel:SetupBones()
	eModel:DrawModel()
end

hook.Add("PostDrawOpaqueRenderables", "aeris/bosses/draw-stalactites", function(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	eachHazard(function(vPos, fTime, tDungeon)
		local tHazards = Aeris.Bosses.Config.Hazards
		local tKind = tHazards[tDungeon.hazard]
		if tKind.Model then drawStalactite(vPos, fTime, tHazards, tKind) end
	end)
end)

hook.Add("PostDrawTranslucentRenderables", "aeris/bosses/draw-hazard-circles", function(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	eachHazard(function(vPos, fTime, tDungeon)
		local tHazards = Aeris.Bosses.Config.Hazards
		local fWarn = (fTime - tHazards.Period + tHazards.Warn) / tHazards.Warn
		if fWarn <= 0 then return end

		local cColor = tHazards[tDungeon.hazard].Color
		render.SetColorMaterial()
		Aeris.Bosses.DrawCircle(vPos + CIRCLE_LIFT, tHazards.Radius, CIRCLE_WIDTH, cColor)
		Aeris.Bosses.DrawCircle(vPos + CIRCLE_LIFT, tHazards.Radius * fWarn, CIRCLE_WIDTH, cColor)
	end)
end)


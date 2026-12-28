-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/quests/client/kinds/neiges.lua
local Quests = Aeris.Quests
local EVENTS, FX = Quests.EVENTS, Quests.FX
local CFG = Quests.Config.List.neiges
local FLAME = Color(255, 150, 60)
local HIDDEN = "engine/occlusionproxy"
local FLAME_MATERIAL = "brasero_flamme"
local FIRE_LIFT = Vector(0, 0, 58)
local MARKER_LIFT = Vector(0, 0, 100)
local PILLAR_HEIGHT, PILLAR_WIDTH = 700, 46
local LIGHT_DISTANCE = 1600
local SPARK_INTERVAL = 0.05
local FLAKES = 5
local FLAKE_SPEED = 1150
local FLAKE_REACH = 260
local IGNITE_SOUND, OUT_SOUND = "ambient/fire/ignite.wav", "ambient/fire/mtov_flame2.wav"
local WIND_SOUND = "ambient/wind/wind_hit2.wav"
local matPillar = Material("trails/laser")

local gustStart, gustEnd, gustYaw = 0, 0, 0
local flNextSpark = 0

local function isLit(iBrazier)
	local tRun = Quests.Run

	return tRun ~= nil and tRun.id == "neiges" and bit.band(tRun.bits, bit.lshift(1, iBrazier - 1)) ~= 0
end

local function getFlameSlot(eModel)
	if eModel.iFlameSlot then return eModel.iFlameSlot end

	for iSlot, sMaterial in ipairs(eModel:GetMaterials()) do
		if string.EndsWith(sMaterial, FLAME_MATERIAL) then eModel.iFlameSlot = iSlot - 1 end
	end
	eModel.iFlameSlot = eModel.iFlameSlot or -1

	return eModel.iFlameSlot
end

local function isGusting()
	return CurTime() >= gustStart and CurTime() < gustEnd
end

local function blowSnow()
	local vWind = Angle(0, gustYaw, 0):Forward()
	local vRight = Angle(0, gustYaw, 0):Right()
	for _ = 1, FLAKES do
		local vPos = LocalPlayer():EyePos() - vWind * FLAKE_REACH + vRight * math.Rand(-FLAKE_REACH, FLAKE_REACH)
			+ Vector(0, 0, math.Rand(-70, 90))
		local oFlake = FX.Spawn("particle/particle_glow_04", vPos, 0.5, 190, math.Rand(1.2, 2.6), 1)
		if not oFlake then return end

		oFlake:SetVelocity(vWind * FLAKE_SPEED * math.Rand(0.8, 1.2) + VectorRand(-40, 40))
		oFlake:SetStartLength(math.Rand(16, 42))
		oFlake:SetEndLength(20)
		oFlake:SetColor(235, 245, 255)
	end
end

hook.Add("Think", "aeris/quests/blow-snow", function()
	if isGusting() and FrameTime() > 0 then blowSnow() end
end)

local function sparkle(vFire)
	if CurTime() < flNextSpark then return end

	flNextSpark = CurTime() + SPARK_INTERVAL
	local oSpark = FX.Spawn("particle/particle_glow_04", vFire + VectorRand(-10, 10), math.Rand(0.8, 1.6), 255, 2.4, 0)
	if not oSpark then return end

	oSpark:SetVelocity(VectorRand(-18, 18) + Vector(0, 0, math.Rand(50, 110)))
	oSpark:SetColor(255, math.random(130, 200), 60)
end

local function findNearest()
	local tPlace = Quests:GetPlace("neiges")
	local vNearest, flNearest
	for iBrazier, vBrazier in ipairs(tPlace.Braziers) do
		local flDistance = LocalPlayer():GetPos():Distance(vBrazier)
		if isLit(iBrazier) == false and (not flNearest or flDistance < flNearest) then
			vNearest, flNearest = vBrazier, flDistance
		end
	end

	return vNearest
end

Quests.Kinds.neiges = {
	GetMarker = function()
		local eTool = Quests:GetTool(LocalPlayer())
		if eTool and eTool:GetLevel() == 0 then
			return Quests:GetPlace("neiges").Fire + MARKER_LIFT, "Rallume ta torche"
		end

		local vNearest = findNearest()

		return vNearest and vNearest + MARKER_LIFT
	end,

	GetHint = function()
		local eTool = Quests:GetTool(LocalPlayer())
		if eTool and eTool:GetLevel() == 0 then return "Éteinte ! Rallume-la à un feu allumé" end
		if CurTime() < gustEnd then return "Rafale ! Protège la flamme : clic droit" end
	end,

	GetGauge = function()
		local eTool = Quests:GetTool(LocalPlayer())

		return eTool and eTool:GetLevel() or 0, FLAME
	end,

	IsAlert = function()
		return CurTime() < gustEnd and Quests:IsSheltering(LocalPlayer()) == false
	end,

	Leave = function()
		gustEnd = 0
	end,

	Decor = {
		model = "models/aeris/import/brasero.mdl",

		GetPositions = function()
			return Quests:GetPlace("neiges").Braziers
		end,

		Draw = function(iBrazier, eModel)
			local iSlot = getFlameSlot(eModel)
			if iSlot >= 0 then eModel:SetSubMaterial(iSlot, isLit(iBrazier) and "" or HIDDEN) end
			eModel:DrawModel()
		end,

		DrawGlow = function(iBrazier, eModel)
			if not isLit(iBrazier) then return end

			local vFire = eModel:GetPos() + FIRE_LIFT
			FX.DrawGlow(vFire, 150 + math.Rand(0, 14), FLAME, 0.6)
			render.SetMaterial(matPillar)
			render.StartBeam(3)
			render.AddBeam(vFire, PILLAR_WIDTH, 0.5, Color(255, 150, 60, 130))
			render.AddBeam(vFire + Vector(0, 0, PILLAR_HEIGHT * 0.4), PILLAR_WIDTH, 0.5, Color(255, 150, 60, 60))
			render.AddBeam(vFire + Vector(0, 0, PILLAR_HEIGHT), PILLAR_WIDTH * 0.5, 0.5, Color(255, 150, 60, 0))
			render.EndBeam()
			if vFire:DistToSqr(EyePos()) > LIGHT_DISTANCE ^ 2 then return end

			FX.Light(10 + iBrazier, vFire, FLAME, 420, 3)
			sparkle(vFire)
		end,
	},

	Events = {
		[EVENTS.Gust] = function()
			gustStart = CurTime() + CFG.GustWarning
			gustEnd = gustStart + CFG.GustTime
			gustYaw = math.Rand(0, 360)
			surface.PlaySound(WIND_SOUND)
		end,

		[EVENTS.Out] = function()
			surface.PlaySound(OUT_SOUND)
		end,

		[EVENTS.Lit] = function(vPos)
			FX.Burst(vPos + FIRE_LIFT, 50, FLAME, 240)
			FX.Ring(vPos, 260, FLAME, 0.9)
			sound.Play(IGNITE_SOUND, vPos, 80, 100, 1)
			surface.PlaySound("buttons/bell1.wav")
		end,
	},
}


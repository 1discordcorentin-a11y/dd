-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/quests/client/kinds/desert.lua
local Quests = Aeris.Quests
local EVENTS, FX = Quests.EVENTS, Quests.FX
local SAND = Color(214, 176, 118)
local AMBER = Color(255, 176, 70)
local DIG_SOUNDS = {"player/footsteps/sand1.wav", "player/footsteps/sand2.wav", "player/footsteps/sand3.wav"}
local BONES = {
	{model = "models/aeris/etage2/squelette_crane.mdl", scale = 0.06},
	{model = "models/aeris/etage2/squelette_cotes.mdl", scale = 0.045},
	{model = "models/aeris/etage2/squelette_colonne.mdl", scale = 0.055},
	{model = "models/aeris/etage2/squelette_crane.mdl", scale = 0.045},
}
local RISE_TIME, SHOW_TIME = 0.7, 2.1
local RISE_START, RISE_END = -26, 38
local SPIN = 130
local GAUGE = {{0.05, "Aucun signal : cherche ailleurs"}, {0.4, "Signal faible"}, {0.7, "Tu chauffes"},
	{0.88, "Tu brûles !"}, {2, "Creuse ici !"}}

local bone

local function dig(vPos, iDust)
	FX.Dust(vPos, iDust, 90, SAND)
	for _ = 1, iDust do
		local oGrain = FX.Spawn("effects/fleck_cement1", vPos, math.Rand(0.6, 1.1), 255, math.Rand(1.5, 4), 1)
		if not oGrain then break end

		oGrain:SetVelocity(VectorRand(-70, 70) + Vector(0, 0, math.Rand(120, 260)))
		oGrain:SetGravity(Vector(0, 0, -600))
		oGrain:SetColor(SAND.r, SAND.g, SAND.b)
	end
	for iSound, sSound in ipairs(DIG_SOUNDS) do
		timer.Simple((iSound - 1) * 0.1, function() sound.Play(sSound, vPos, 70, 90, 0.8) end)
	end
end

local function removeBone()
	if bone and IsValid(bone.entity) then bone.entity:Remove() end
	bone = nil
end

local function showBone(vPos, iStep)
	removeBone()

	local tBone = BONES[(iStep - 1) % #BONES + 1]
	local eBone = ClientsideModel(tBone.model)
	if IsValid(eBone) == false then return end

	eBone:SetNoDraw(true)
	eBone:SetModelScale(tBone.scale)
	bone = {entity = eBone, pos = vPos, start = CurTime()}
end

hook.Add("PostDrawOpaqueRenderables", "aeris/quests/draw-bone", function(bDepth, bSkybox)
	if bDepth or bSkybox or not bone then return end

	local flAge = CurTime() - bone.start
	if flAge > SHOW_TIME or IsValid(bone.entity) == false then return removeBone() end

	local flRise = math.ease.OutBack(math.min(flAge / RISE_TIME, 1))
	local flAway = math.ease.InCubic(math.Clamp((flAge - SHOW_TIME + 0.4) / 0.4, 0, 1))
	local vShown = bone.pos + Vector(0, 0, Lerp(flRise, RISE_START, RISE_END))
	vShown = LerpVector(flAway, vShown, LocalPlayer():WorldSpaceCenter())
	bone.entity:SetPos(vShown)
	bone.entity:SetAngles(Angle(0, flAge * SPIN, 0))
	bone.entity:SetupBones()
	bone.entity:DrawModel()
	FX.DrawGlow(vShown + Vector(0, 0, 10), 90 * (1 - flAway), AMBER, 0.4)
	FX.Light(1, vShown, AMBER, 160, 2)
end)

Quests.Kinds.desert = {
	GetHint = function()
		local eTool = Quests:GetTool(LocalPlayer())
		local flLevel = eTool and eTool:GetLevel() or 0
		for _, tMark in ipairs(GAUGE) do
			if flLevel <= tMark[1] then return tMark[2] end
		end
	end,

	GetGauge = function()
		local eTool = Quests:GetTool(LocalPlayer())

		return eTool and eTool:GetLevel() or 0
	end,

	Events = {
		[EVENTS.Empty] = function(vPos)
			dig(vPos, 9)
		end,

		[EVENTS.Found] = function(vPos, iStep)
			dig(vPos, 18)
			showBone(vPos, iStep)
			FX.Burst(vPos + Vector(0, 0, 20), 40, AMBER, 210)
			FX.Ring(vPos, 170, AMBER, 0.8)
			surface.PlaySound("buttons/bell1.wav")
		end,
	},
}


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fishing/client/effects.lua
local SPLASH_SOUNDS = {
	"ambient/water/water_splash1.wav",
	"ambient/water/water_splash2.wav",
	"ambient/water/water_splash3.wav",
}
local STRAIN_SOUNDS = {
	"physics/wood/wood_strain2.wav",
	"physics/wood/wood_strain3.wav",
	"physics/wood/wood_strain4.wav",
}
local LAND_SOUND = "garrysmod/content_downloaded.wav"
local SNAP_SOUND = "weapons/tripwire/ropeshoot.wav"
local SPARKLE_SPRITE = "sprites/light_glow02_add"

local SOUND_LEVEL = 70
local SPLASH_BITE = 8
local SPLASH_STRUGGLE = 3
local SPLASH_SURGE = 5
local SPLASH_CATCH = 11
local SPLASH_ESCAPE = 6
local STRAIN_VOLUME = 0.4
local SPARKLE_COUNT = 24
local SPARKLE_DISTANCE = 60
local SPARKLE_SPEED = 55
local SPARKLE_GRAVITY = Vector(0, 0, -60)

local EDGE_LEFT = Material("vgui/gradient-l")
local EDGE_RIGHT = Material("vgui/gradient-r")
local EDGE_TOP = Material("vgui/gradient-u")
local EDGE_BOTTOM = Material("vgui/gradient-d")
local EDGE_WATER = Color(40, 150, 220)
local EDGE_CATCH = Color(255, 205, 80)
local EDGE_ESCAPE = Color(170, 35, 35)
local EDGE_MAX_ALPHA = 170
local EDGE_LONG = 0.9

local LENS_MATERIAL = "effects/water_warp01"
local LENS = Material(LENS_MATERIAL)
local LENS_DEFAULT_WARP = LENS:GetFloat("$refractamount") or 0
local LENS_DURATION = 0.7

local tPulse
local flLensAt = -LENS_DURATION

local function playSplash(vPos, flScale, flVolume)
	local tEffect = EffectData()
	tEffect:SetOrigin(vPos)
	tEffect:SetScale(flScale)
	util.Effect("watersplash", tEffect)
	util.Effect("waterripple", tEffect)

	if not flVolume then return end

	sound.Play(SPLASH_SOUNDS[math.random(#SPLASH_SOUNDS)], vPos, SOUND_LEVEL, math.random(95, 108), flVolume)
end

local function playStrain(flVolume)
	LocalPlayer():EmitSound(
		STRAIN_SOUNDS[math.random(#STRAIN_SOUNDS)],
		SOUND_LEVEL,
		math.random(105, 120),
		flVolume
	)
end

local function punchView(flPitch, flYaw)
	local flIntensity = Aeris.Fishing.flIntensity or 1
	Viewpunch(Angle(flPitch * flIntensity, flYaw * flIntensity, 0))
end

local function shakeView(flAmount)
	punchView(flAmount, math.Rand(-flAmount, flAmount) * 0.5)
end

local function pulseEdges(cEdge, iSide, flDuration)
	local flAlpha = Aeris.Fishing.Config.Effects.EdgeAlpha * (Aeris.Fishing.flIntensity or 1)
	tPulse = {
		cEdge = cEdge,
		iSide = iSide,
		flAt = CurTime(),
		flDuration = flDuration,
		flAlpha = math.min(flAlpha, EDGE_MAX_ALPHA),
	}
end

local function playSparkles(vPos)
	local eEmitter = ParticleEmitter(vPos)
	if not eEmitter then return end

	for _ = 1, SPARKLE_COUNT do
		local eParticle = eEmitter:Add(SPARKLE_SPRITE, vPos)
		if eParticle then
			eParticle:SetVelocity(VectorRand() * SPARKLE_SPEED)
			eParticle:SetGravity(SPARKLE_GRAVITY)
			eParticle:SetDieTime(math.Rand(0.5, 1))
			eParticle:SetStartAlpha(255)
			eParticle:SetEndAlpha(0)
			eParticle:SetStartSize(math.Rand(2, 4))
			eParticle:SetEndSize(0)
			eParticle:SetColor(255, 215, 90)
		end
	end

	eEmitter:Finish()
end

function Aeris.Fishing:OnBite(sRarity)
	local tEffects = self.Config.Effects

	self.flIntensity = tEffects.Intensity[sRarity] or 1
	self.flBiteAt = CurTime()
	self.flProgress = 0
	self.flSurgeAt = nil

	flLensAt = CurTime()
	pulseEdges(EDGE_WATER, 0, EDGE_LONG)
	shakeView(tEffects.BiteShake)
	playStrain(1)
end

function Aeris.Fishing:GetSurge(flSurgeAt, iSide)
	if not flSurgeAt then return 0 end

	local flFraction = (CurTime() - flSurgeAt) / self.Config.Effects.SurgeDuration
	if flFraction < 0 or flFraction > 1 then return 0 end

	return math.sin(flFraction * math.pi) * iSide
end

function Aeris.Fishing:OnFishAppeared(eFish)
	playSplash(eFish.vSplash, SPLASH_BITE, 1)
end

function Aeris.Fishing:StartSurge(eFish, bLocal)
	local tEffects = self.Config.Effects
	local iSide = bLocal and self.iZoneSide or math.random(0, 1) * 2 - 1

	eFish.flSurgeAt = CurTime()
	eFish.iSurgeSide = iSide
	playSplash(eFish.vSplash, SPLASH_SURGE)

	if not bLocal then return end

	self.flSurgeAt = eFish.flSurgeAt
	self.iSurgeSide = iSide
	punchView(tEffects.SurgeDip, -iSide * tEffects.SurgePull)
	pulseEdges(EDGE_WATER, iSide, tEffects.SurgeDuration)
	playStrain(STRAIN_VOLUME)
end

function Aeris.Fishing:OnFishStruggle(eFish, bSplashdown)
	local tEffects = self.Config.Effects
	local flNow = CurTime()
	local bLocal = eFish.pOwner == LocalPlayer() and IsValid(self.vInterface)

	if bSplashdown then
		playSplash(eFish.vSplash, SPLASH_STRUGGLE)
	end

	if bSplashdown and bLocal then
		punchView(tEffects.LeapShake, 0)
	end

	eFish.flNextSurge = eFish.flNextSurge or flNow + tEffects.SurgeDelayMin
	if eFish.flNextSurge > flNow then return end

	eFish.flNextSurge = flNow + math.Rand(tEffects.SurgeDelayMin, tEffects.SurgeDelayMax)
	self:StartSurge(eFish, bLocal)
end

function Aeris.Fishing:OnFishCaught(eFish)
	playSplash(eFish.vSplash, SPLASH_CATCH, 1)

	if eFish.pOwner ~= LocalPlayer() then return end

	flLensAt = CurTime()
	pulseEdges(EDGE_CATCH, 0, EDGE_LONG)
	shakeView(-self.Config.Effects.CatchShake)
end

function Aeris.Fishing:OnFishLanded(eFish)
	local pOwner = eFish.pOwner
	playSparkles(pOwner:GetShootPos() + pOwner:GetAimVector() * SPARKLE_DISTANCE)

	if pOwner ~= LocalPlayer() then return end

	surface.PlaySound(LAND_SOUND)
end

function Aeris.Fishing:OnFishEscaped(eFish)
	playSplash(eFish.vSplash, SPLASH_ESCAPE, 0.7)

	if eFish.pOwner ~= LocalPlayer() then return end

	pulseEdges(EDGE_ESCAPE, 0, EDGE_LONG)
	shakeView(-self.Config.Effects.EscapeShake)
	LocalPlayer():EmitSound(SNAP_SOUND, SOUND_LEVEL, 140, 0.5)
end

hook.Add("HUDPaintBackground", "aeris/fishing/edge-pulse", function()
	if not tPulse then return end

	local flFade = 1 - (CurTime() - tPulse.flAt) / tPulse.flDuration
	if flFade <= 0 then
		tPulse = nil
		return
	end

	local iW, iH = ScrW(), ScrH()
	local iWide = iW * Aeris.Fishing.Config.Effects.EdgeSize
	local iTall = iH * Aeris.Fishing.Config.Effects.EdgeSize
	local cEdge = tPulse.cEdge
	surface.SetDrawColor(cEdge.r, cEdge.g, cEdge.b, tPulse.flAlpha * flFade * flFade)

	if tPulse.iSide <= 0 then
		surface.SetMaterial(EDGE_LEFT)
		surface.DrawTexturedRect(0, 0, iWide, iH)
	end

	if tPulse.iSide >= 0 then
		surface.SetMaterial(EDGE_RIGHT)
		surface.DrawTexturedRect(iW - iWide, 0, iWide, iH)
	end

	if tPulse.iSide ~= 0 then return end

	surface.SetMaterial(EDGE_TOP)
	surface.DrawTexturedRect(0, 0, iW, iTall)
	surface.SetMaterial(EDGE_BOTTOM)
	surface.DrawTexturedRect(0, iH - iTall, iW, iTall)
end)

hook.Add("RenderScreenspaceEffects", "aeris/fishing/lens-splash", function()
	local flFade = 1 - (CurTime() - flLensAt) / LENS_DURATION
	if flFade <= 0 then return end

	DrawMaterialOverlay(LENS_MATERIAL, Aeris.Fishing.Config.Effects.LensWarp * flFade)
	LENS:SetFloat("$refractamount", LENS_DEFAULT_WARP)
end)


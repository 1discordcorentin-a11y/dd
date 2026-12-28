-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_quest_tool/cl_init.lua
include("shared.lua")

local Quests = Aeris.Quests
local FX, Shapes = Quests.FX, Quests.Shapes

local HAND_BONE = "ValveBiped.Bip01_R_Hand"
local PALM_FORWARD, PALM_RIGHT = 3.4, 1.4
local EYE_FORWARD, EYE_RIGHT, EYE_DOWN = 24, 11, 13
local SWING_BACK, SWING_AHEAD, SWING_TIME = 25, 85, 0.5
local DETECTOR_PITCH, DETECTOR_TURN = 38, 16
local TORCH_TILT = 12
local FISH_MODEL, FISH_SCALE = "models/aeris/swsh/magicarpe.mdl", 0.42
local FISH_DROP = Vector(0, 0, -9)
local FLAME_INTERVAL = 0.022
local FLAME_SPRITES = {"particles/flamelet1", "particles/flamelet2", "particles/flamelet3", "particles/flamelet4"}
local COLOR_FLAME = Color(255, 150, 60)
local COLOR_COLD, COLOR_HOT = Color(255, 70, 50), Color(90, 255, 120)
local BEEP_SOUND = "buttons/blip1.wav"
local BEEP_SLOW, BEEP_FAST = 1.5, 0.1
local BEEP_VOLUME = 0.35
local BLINK_TIME = 0.12

local eFish

local function getSwing(eTool)
	local flPart = (CurTime() - eTool:GetSwingAt()) / SWING_TIME
	if flPart < 0 or flPart > 1 then return 0 end
	if flPart < 0.25 then return -SWING_BACK * math.ease.OutSine(flPart / 0.25) end
	if flPart < 0.5 then return Lerp(math.ease.InQuad((flPart - 0.25) / 0.25), -SWING_BACK, SWING_AHEAD) end

	return Lerp(math.ease.InOutSine((flPart - 0.5) / 0.5), SWING_AHEAD, 0)
end

local function getHand(pOwner, aView)
	if pOwner == LocalPlayer() and pOwner:ShouldDrawLocalPlayer() == false then
		local vEye = EyePos() + aView:Forward() * EYE_FORWARD + aView:Right() * EYE_RIGHT - aView:Up() * EYE_DOWN

		return vEye, aView:Up()
	end

	local iBone = pOwner:LookupBone(HAND_BONE)
	local mHand = iBone and pOwner:GetBoneMatrix(iBone)
	if not mHand then return pOwner:WorldSpaceCenter(), vector_up end

	return mHand:GetTranslation() + mHand:GetForward() * PALM_FORWARD + mHand:GetRight() * PALM_RIGHT, -mHand:GetUp()
end

local AXES = {
	desert = function(aFlat)
		return Angle(DETECTOR_PITCH, aFlat.y - DETECTOR_TURN, 0):Forward()
	end,
	neiges = function(aFlat)
		local aTilt = Angle(aFlat)
		aTilt:RotateAroundAxis(aFlat:Right(), -TORCH_TILT)

		return aTilt:Up()
	end,
}

function SWEP:GetPlace()
	local pOwner = self:GetOwner()
	local aFlat = Angle(0, pOwner:EyeAngles().y, 0)
	local vHand, vUp = getHand(pOwner, pOwner:EyeAngles())
	local fnAxis = AXES[self:GetKind()]
	if fnAxis then vUp = fnAxis(aFlat) end

	local vRight = aFlat:Right()
	local aTurn = vUp:Angle()
	aTurn:RotateAroundAxis(vRight, -getSwing(self))
	vUp = aTurn:Forward()

	local vForward = vUp:Cross(vRight):GetNormalized()
	local mPlace = Matrix()
	mPlace:SetForward(vForward)
	mPlace:SetRight(vForward:Cross(vUp))
	mPlace:SetUp(vUp)
	mPlace:SetTranslation(vHand)

	return mPlace
end

local function drawCaught(eTool, mPlace)
	if eTool:GetLevel() < 1 then return end

	if IsValid(eFish) == false then
		eFish = ClientsideModel(FISH_MODEL)
		eFish:SetNoDraw(true)
		eFish:SetModelScale(FISH_SCALE)
		Aeris.Shiny:Apply(eFish, "shiny")
	end

	local vPos = mPlace * Shapes.NetBag + FISH_DROP
	local flWiggle = math.sin(CurTime() * 14) * 12
	local aFish = Angle(flWiggle, eTool:GetOwner():EyeAngles().y + 90, flWiggle)
	eFish:SetPos(vPos)
	eFish:SetAngles(aFish)
	eFish:SetupBones()
	eFish:DrawModel()
end

local function drawLamp(eTool, mPlace)
	local flLevel = eTool:GetLevel()
	local bBlink = CurTime() - (eTool.flBeepAt or 0) < BLINK_TIME
	local cLamp = COLOR_COLD:Lerp(COLOR_HOT, flLevel)
	FX.DrawGlow(mPlace * Shapes.DetectorLamp, bBlink and 13 or 6, cLamp, bBlink and 1 or 0.45)
	FX.DrawGlow(mPlace * Shapes.DetectorCoil, bBlink and 46 or 20, cLamp, bBlink and 0.55 or 0.12)
end

local function drawFlame(eTool, mPlace)
	local flLevel = eTool:GetLevel()
	if flLevel <= 0 then return end

	local vFire = mPlace * Shapes.TorchFire
	local flFlicker = 0.85 + math.Rand(0, 0.15)
	FX.DrawGlow(vFire, (18 + 34 * flLevel) * flFlicker, COLOR_FLAME, 0.75)
	FX.Light(eTool:EntIndex(), vFire, COLOR_FLAME, 90 + 260 * flLevel, 1 + 2 * flLevel)
	if CurTime() < (eTool.flNextFlame or 0) then return end

	eTool.flNextFlame = CurTime() + FLAME_INTERVAL
	local sFlame = FLAME_SPRITES[math.random(#FLAME_SPRITES)]
	local flSize = 3 + 7 * flLevel
	local oFlame = FX.Spawn(sFlame, vFire + VectorRand(-1.4, 1.4), math.Rand(0.2, 0.42), 235, flSize, flSize * 0.25)
	if not oFlame then return end

	oFlame:SetVelocity(Vector(0, 0, 34 + 46 * flLevel) + eTool:GetOwner():GetVelocity() * 0.75)
	oFlame:SetRoll(math.Rand(0, 360))
	oFlame:SetRollDelta(math.Rand(-3, 3))
	oFlame:SetColor(255, 235, 200)
end

local EXTRAS = {mer = drawCaught, desert = drawLamp, neiges = drawFlame}

function SWEP:DrawTool()
	local sKind, pOwner = self:GetKind(), self:GetOwner()
	if sKind == "" or IsValid(pOwner) == false or pOwner:GetNoDraw() then return end

	local mPlace = self:GetPlace()
	Shapes.Draw(sKind, mPlace, mPlace:GetTranslation())
	if EXTRAS[sKind] then EXTRAS[sKind](self, mPlace) end
end

function SWEP:DrawWorldModel()
	self:UpdateHold()
	self:DrawTool()
end

function SWEP:PreDrawViewModel()
	return true
end

function SWEP:UpdateHold()
	local tQuest = Quests.Config.List[self:GetKind()]
	if tQuest and self:GetHoldType() ~= tQuest.hold then self:SetHoldType(tQuest.hold) end
end

function SWEP:Think()
	self:UpdateHold()
	local tRun = Quests.Run
	if self:GetKind() ~= "desert" or not tRun or tRun.ready then return end

	local flLevel = self:GetLevel()
	local flDelay = Lerp(flLevel ^ 0.7, BEEP_SLOW, BEEP_FAST)
	if flLevel == 0 or CurTime() - (self.flBeepAt or 0) < flDelay then return end

	self.flBeepAt = CurTime()
	self:EmitSound(BEEP_SOUND, 60, 85 + 70 * flLevel, BEEP_VOLUME)
end

hook.Add("PostDrawTranslucentRenderables", "aeris/quests/draw-first-person", function(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	local ply = LocalPlayer()
	local eTool = ply:GetActiveWeapon()
	if ply:ShouldDrawLocalPlayer() or IsValid(eTool) == false or not eTool.DrawTool then return end

	eTool:DrawTool()
end)


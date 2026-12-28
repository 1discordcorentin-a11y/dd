-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fishing/client/caught_pokemon.lua
local TARGET_SIZE = 45
local REEL_DURATION = 0.9
local REEL_HEIGHT = 70
local HAND_OFFSET = Vector(0, 0, -20)
local SHAKE_SPEED = 14
local SHAKE_ANGLE = 28
local LEAP_SPEED = 3
local LEAP_HEIGHT = 14
local BITE_PITCH = -25
local REEL_PITCH = -70
local SEQUENCES = {"Run", "Walk", "Idle"}

local tCaught = {}

local function createFish(eBobber, sPokemon)
	local tPokemon = Aeris.Config.Pokemons[sPokemon]
	if not tPokemon then return end

	local eFish = ClientsideModel(tPokemon.model)
	if not IsValid(eFish) then return end

	local vMins, vMaxs = eFish:GetModelBounds()
	local vSize = vMaxs - vMins
	local fScale = TARGET_SIZE / math.max(vSize.x, vSize.y, vSize.z, 1)

	eFish:SetModelScale(fScale)
	eFish.vCenter = (vMins + vMaxs) * 0.5 * fScale
	eFish.fMouth = vMaxs.x * fScale

	for _, sSequence in ipairs(SEQUENCES) do
		local iSequence = eFish:LookupSequence(sSequence)
		if iSequence >= 0 then
			eFish:ResetSequence(iSequence)
			break
		end
	end

	eFish.vSplash = eBobber:GetPos()
	tCaught[eBobber] = eFish

	if not eBobber:IsDormant() then
		Aeris.Fishing:OnFishAppeared(eFish)
	end

	return eFish
end

local function placeFish(eFish, eBobber, vCenter, aFish)
	eFish:SetAngles(aFish)
	eFish:SetPos(vCenter - LocalToWorld(eFish.vCenter, angle_zero, vector_origin, aFish))
	eFish:FrameAdvance()
	eBobber.vFishMouth = vCenter + aFish:Forward() * (eFish.fMouth - eFish.vCenter.x)
end

local function updateEffects(pOwner, eBobber, eFish, fReel)
	eFish.pOwner = pOwner

	if eBobber:IsDormant() then
		eFish.bCaught = eFish.bCaught or fReel > 0
		return
	end

	if fReel <= 0 then
		eFish.vSplash = eBobber:GetPos()

		local iLeap = math.floor(CurTime() * LEAP_SPEED / math.pi)
		local bSplashdown = eFish.iLeap ~= nil and eFish.iLeap ~= iLeap
		eFish.iLeap = iLeap
		Aeris.Fishing:OnFishStruggle(eFish, bSplashdown)

		return
	end

	if not eFish.bCaught then
		eFish.bCaught = true
		Aeris.Fishing:OnFishCaught(eFish)
	end

	if fReel >= 1 and not eFish.bLanded then
		eFish.bLanded = true
		Aeris.Fishing:OnFishLanded(eFish)
	end
end

local function updateFish(pOwner, eBobber)
	local sPokemon = eBobber:GetNWString("FishPokemon", "")
	if sPokemon == "" then return end

	local eFish = tCaught[eBobber]
	if not IsValid(eFish) then
		eFish = createFish(eBobber, sPokemon)
	end
	if not eFish then return end

	local fCaughtAt = eBobber:GetNWFloat("FishCaughtAt", 0)
	local fReel = fCaughtAt > 0 and math.Clamp((CurTime() - fCaughtAt) / REEL_DURATION, 0, 1) or 0
	eFish:SetNoDraw(eBobber:IsDormant() or fReel >= 1)
	updateEffects(pOwner, eBobber, eFish, fReel)

	local vWater = eBobber:GetPos()
	local aFish = (pOwner:GetPos() - vWater):Angle()
	aFish.p = Lerp(fReel, BITE_PITCH, REEL_PITCH)
	aFish.y = aFish.y + math.sin(CurTime() * SHAKE_SPEED) * SHAKE_ANGLE * (1 - fReel * 0.5)
	aFish.r = 0

	local flSurge = Aeris.Fishing:GetSurge(eFish.flSurgeAt, eFish.iSurgeSide) * (1 - fReel)
	local vSide = (vWater - pOwner:GetPos()):Angle():Right()
	vWater = vWater + vSide * flSurge * Aeris.Fishing.Config.Effects.SurgeDistance
	vWater.z = vWater.z + math.abs(math.sin(CurTime() * LEAP_SPEED)) * LEAP_HEIGHT

	local vCenter = LerpVector(fReel, vWater, pOwner:GetShootPos() + HAND_OFFSET)
	vCenter.z = vCenter.z + math.sin(fReel * math.pi) * REEL_HEIGHT
	placeFish(eFish, eBobber, vCenter, aFish)
end

hook.Add("Think", "aeris/fishing/show-caught-pokemon", function()
	for eBobber, eFish in pairs(tCaught) do
		if not IsValid(eBobber) then
			if IsValid(eFish) and not eFish.bCaught then
				Aeris.Fishing:OnFishEscaped(eFish)
			end

			SafeRemoveEntity(eFish)
			tCaught[eBobber] = nil
		end
	end

	for _, pPlayer in player.Iterator() do
		local eWeapon = pPlayer:GetActiveWeapon()
		if not IsValid(eWeapon) or eWeapon:GetClass() ~= "aeris_fishingrod" then continue end

		local eBobber = eWeapon:GetNWEntity("Bobber")
		if IsValid(eBobber) then
			updateFish(pPlayer, eBobber)
		end
	end
end)


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/fly.lua
local tFly = Aeris.Fight.Config.Fly

local UP = Vector(0, 0, 1)
local FLY_BUTTON = IN_GRENADE2
local HALF = 0.5
local MAX_PITCH = 90
local GROUND_MASK = bit.bor(MASK_PLAYERSOLID, MASK_WATER)
local BOOST_RATIO = 1.1
local FOV_TIME = 0.35
local DEFAULT_FOV = 75
local PREDICTION_MARGIN = 0.15
local PREDICTION_TIMEOUT = 0.5

local TAKEOFF_TIME = 0.5
local FORWARD_SPEED = 130
local CLIMB_SPEED = 150
local DIVE_SPEED = -260
local GLIDE_RATE = 0.35
local BOOST_RATE = 1.35

local cvGravity = GetConVar("sv_gravity")

Aeris.Fight.FlyButton = FLY_BUTTON

local function HasFlyType(tTypes)
	if istable(tTypes) then return table.HasValue(tTypes, tFly.Type) end

	return tTypes == tFly.Type
end

function Aeris.Fight:PlayerCanFly(pPlayer)
	if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return false end
	if not pPlayer:Alive() or pPlayer:GetCharacterType() ~= "pokemon" then return false end

	local tPokemon = pPlayer:GetCharacterPokemon()
	if not tPokemon then return false end

	local tMount = Aeris.Montures:GetRiddenMount(pPlayer)
	if tMount then return tMount.kind == "fly" end

	return tFly.ExtraPokemons[tPokemon.id] == true or HasFlyType(tPokemon.type)
end

function Aeris.Fight:HasFlyStamina(pPlayer)
	if not IsValid(pPlayer) then return false end
	if not pPlayer:InPVP() then return true end

	return pPlayer:GetFlyStamina() > 0 and not self:IsFlyExhausted(pPlayer)
end

function Aeris.Fight:IsFlyExhausted(pPlayer)
	return pPlayer:InPVP() and pPlayer:GetNWBool("AerisFlyExhausted", false)
end

local function IsStunned(pPlayer)
	return (pPlayer.stunned or 0) > 0
end

local function IsInGroundedTrial(pPlayer)
	return AerisArenes.GAMES[Aeris.Epreuve.GetZone(pPlayer)] ~= nil
end

local function IsRestrained(pPlayer)
	if pPlayer:InVehicle() or pPlayer:GetMoveType() == MOVETYPE_NOCLIP then return true end
	if Aeris.Interaction.IsCuffed(pPlayer) or IsInGroundedTrial(pPlayer) then return true end
	if Aeris.PoliceStun.IsParalyzed(pPlayer) or Aeris.Portage:GetTrainer(pPlayer) then return true end

	if Aeris.Balloon.IsAboard(pPlayer) then return true end

	local tCatch = Aeris.PokemonCatch

	return tCatch:IsPokemonInBall(pPlayer) or tCatch:IsPokemonFainting(pPlayer) or tCatch:IsPokemonCapturing(pPlayer)
end

function Aeris.Fight:CanStartFlying(pPlayer)
	return self:PlayerCanFly(pPlayer) and self:HasFlyStamina(pPlayer)
		and not IsRestrained(pPlayer) and not IsStunned(pPlayer)
end

local function ShouldLand(pPlayer, mv)
	if pPlayer:IsOnGround() or IsRestrained(pPlayer) then return true end

	local iWater = pPlayer:WaterLevel()

	return iWater > 1 or iWater == 1 and mv:GetVelocity().z <= 0
end

local function WantsToggle(pPlayer, mv, bFlying)
	if mv:KeyPressed(FLY_BUTTON) then return true end
	if bFlying or not mv:KeyPressed(IN_JUMP) then return false end

	return not pPlayer:IsOnGround() and pPlayer:WaterLevel() <= 1
end

local function GetNextState(pPlayer, mv, bFlying)
	local bToggle = WantsToggle(pPlayer, mv, bFlying)
	if bFlying then return not bToggle and not ShouldLand(pPlayer, mv) end

	return bToggle and Aeris.Fight:CanStartFlying(pPlayer)
end

local function IsPredictionOver(tPrediction, bNetworked, pPlayer)
	local flDelay = RealTime() - tPrediction.time - pPlayer:Ping() / 1000
	if flDelay > PREDICTION_TIMEOUT then return true end

	return bNetworked == tPrediction.flying and flDelay > PREDICTION_MARGIN
end

local function UpdatePredictedState(pPlayer, mv, cmd)
	local iCommand = cmd:CommandNumber()
	local bNetworked = pPlayer:GetNWBool("AerisFlying", false)

	if IsFirstTimePredicted() then
		local tPrevious = pPlayer.AerisFlyPrediction
		if tPrevious and IsPredictionOver(tPrevious, bNetworked, pPlayer) then
			pPlayer.AerisFlyPrediction = nil
		end

		local bFlying = pPlayer:GetIsFlying()
		local bNext = GetNextState(pPlayer, mv, bFlying)
		if bNext ~= bFlying then
			pPlayer.AerisFlyPrediction = {flying = bNext, command = iCommand, time = RealTime()}
		end
	end

	local tPrediction = pPlayer.AerisFlyPrediction
	if not tPrediction then return bNetworked, false end
	if iCommand < tPrediction.command then return not tPrediction.flying, false end

	return tPrediction.flying, tPrediction.flying and iCommand == tPrediction.command
end

local function UpdateServerState(pPlayer, mv)
	local bFlying = pPlayer:GetIsFlying()
	local bNext = GetNextState(pPlayer, mv, bFlying)
	if bNext == bFlying then return bFlying, false end

	bNext = Aeris.Fight:SetPlayerFlying(pPlayer, bNext)

	return bNext, bNext
end

local function SetFlyFov(pPlayer, bWide)
	if (pPlayer.AerisFlyWide or false) == bWide then return end
	if CLIENT and not IsFirstTimePredicted() then return end

	pPlayer.AerisFlyWide = bWide
	pPlayer:SetFOV(bWide and pPlayer:GetInfoNum("fov_desired", DEFAULT_FOV) + tFly.FovBonus or 0, FOV_TIME)
end

local function GetFlyPitch(flPitch)
	flPitch = math.NormalizeAngle(flPitch)

	local flSteep = math.max(math.abs(flPitch) - tFly.LevelPitch, 0) / (MAX_PITCH - tFly.LevelPitch)

	return flSteep * MAX_PITCH * (flPitch < 0 and -1 or 1)
end

local function GetAxis(mv, flSpeed, iPositive, iNegative)
	if flSpeed == 0 then return 0 end

	return (mv:KeyDown(iPositive) and 1 or 0) - (mv:KeyDown(iNegative) and 1 or 0)
end

local function GetWishVelocity(pPlayer, mv)
	local flForward = GetAxis(mv, mv:GetForwardSpeed(), IN_FORWARD, IN_BACK)
	local flSide = GetAxis(mv, mv:GetSideSpeed(), IN_MOVERIGHT, IN_MOVELEFT)
	local flVertical = (mv:KeyDown(IN_JUMP) and 1 or 0) - (mv:KeyDown(IN_DUCK) and 1 or 0)
	local angMove = Aeris.Fight.GetMoveAngles(pPlayer, mv)
	angMove.p = GetFlyPitch(angMove.p)
	angMove.r = 0

	local vWish = angMove:Forward() * flForward + angMove:Right() * flSide
	vWish:Normalize()

	local flSpeed = mv:KeyDown(IN_SPEED) and tFly.BoostSpeed or tFly.CruiseSpeed
	flSpeed = flSpeed * Aeris.Hunger:GetSpeedMultiplier(pPlayer)
	if flForward < 0 then
		flSpeed = flSpeed * tFly.BackRatio
	end

	vWish:Mul(flSpeed * (1 + math.max(-vWish.z, 0) * tFly.DiveBonus))
	vWish.z = vWish.z + flVertical * tFly.VerticalSpeed

	return vWish
end

local function Approach(vCurrent, vTarget, flStep)
	local vDelta = vTarget - vCurrent
	local flLength = vDelta:Length()
	if flLength <= flStep then return vTarget end

	return vCurrent + vDelta * (flStep / flLength)
end

local function GetGroundDistance(pPlayer, vOrigin)
	local vMins, vMaxs = pPlayer:GetHull()
	local trGround = util.TraceHull({
		start = vOrigin,
		endpos = vOrigin - UP * tFly.GroundSearch,
		mins = vMins,
		maxs = vMaxs,
		mask = GROUND_MASK,
		filter = function(eEnt) return eEnt ~= pPlayer and not Aeris.Camps.IsPassable(eEnt) end
	})

	return trGround.Fraction * tFly.GroundSearch
end

local function CushionGround(pPlayer, mv, vVelocity, bDescend)
	local flDistance = GetGroundDistance(pPlayer, mv:GetOrigin())
	if flDistance >= tFly.GroundSearch then return end

	if bDescend then
		vVelocity.z = math.max(vVelocity.z, -math.max(flDistance * tFly.LandStiffness, tFly.LandSpeed))
		return
	end

	vVelocity.z = math.max(vVelocity.z, (tFly.Clearance - flDistance) * tFly.HoverStiffness)
end

local function RemoveDuck(mv)
	mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_DUCK)))
end

local function FlyMove(pPlayer, mv, bTakeoff)
	if IsStunned(pPlayer) then return end

	local flDelta = engine.TickInterval()
	local flGravity = cvGravity:GetFloat() * flDelta * HALF
	local vVelocity = mv:GetVelocity()
	vVelocity.z = vVelocity.z + flGravity

	if bTakeoff then
		vVelocity.z = tFly.TakeoffSpeed
		pPlayer:SetGroundEntity(NULL)
	else
		local vWish = GetWishVelocity(pPlayer, mv)
		local flRate = vWish:IsZero() and tFly.Brake or tFly.Accel
		vVelocity = Approach(vVelocity, vWish, flRate * flDelta)
		CushionGround(pPlayer, mv, vVelocity, vWish.z < 0)
	end

	SetFlyFov(pPlayer, vVelocity:Length() > tFly.CruiseSpeed * BOOST_RATIO)

	vVelocity.z = vVelocity.z + flGravity
	mv:SetVelocity(vVelocity)
	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)
	mv:SetUpSpeed(0)
end

local function KeepStandingAfterLanding(pPlayer, mv)
	if not pPlayer.AerisFlyHoldDuck then return end

	if mv:KeyDown(IN_DUCK) == false then
		pPlayer.AerisFlyHoldDuck = nil
		return
	end

	RemoveDuck(mv)
end

hook.Add("SetupMove", "Aeris.Fight:Fly", function(pPlayer, mv, cmd)
	local bFlying, bTakeoff
	local bDuck = mv:KeyDown(IN_DUCK)
	if SERVER then
		bFlying, bTakeoff = UpdateServerState(pPlayer, mv)
	else
		bFlying, bTakeoff = UpdatePredictedState(pPlayer, mv, cmd)
	end

	if bFlying then
		pPlayer.AerisFlyHoldDuck = bDuck
		FlyMove(pPlayer, mv, bTakeoff)
		RemoveDuck(mv)
		return
	end

	SetFlyFov(pPlayer, false)
	KeepStandingAfterLanding(pPlayer, mv)
end)

local function GetSequence(pPlayer, sName)
	local iSequence = pPlayer:LookupSequence(sName)

	return iSequence and iSequence >= 0 and iSequence or nil
end

local function GetFlyPose(pPlayer, vVelocity)
	local plyTable = pPlayer:GetTable()
	plyTable.AerisFlyAnimStart = plyTable.AerisFlyAnimStart or CurTime()

	local flForward = vVelocity:Length2D()
	local bTakeoff = CurTime() - plyTable.AerisFlyAnimStart < TAKEOFF_TIME
	if flForward < FORWARD_SPEED then
		return (bTakeoff or math.abs(vVelocity.z) > CLIMB_SPEED) and "Jump" or "Idle_Swim", 1
	end

	if vVelocity.z < DIVE_SPEED then return "Swim", GLIDE_RATE end

	return "Swim", flForward > tFly.CruiseSpeed * BOOST_RATIO and BOOST_RATE or 1
end

local function GetPokemonPose(sId, sPose)
	if tFly.JumpAnims[sId] then return "Jump" end
	if tFly.SwimAnims[sId] then return "Swim" end
	if tFly.HoverAnims[sId] then return "Idle_Swim" end

	return sPose
end

hook.Add("CalcMainActivity", "Aeris.Fight:Fly", function(pPlayer, vVelocity)
	if not pPlayer:GetIsFlying() or pPlayer:IsOnGround() then
		pPlayer.AerisFlyAnimStart = nil
		pPlayer.AerisFlyAnimRate = nil
		return
	end

	local tPokemon = pPlayer:GetCharacterPokemon()
	if pPlayer.seqOverride or not tPokemon then return end

	local sPose, flRate = GetFlyPose(pPlayer, vVelocity)
	pPlayer.AerisFlyAnimRate = flRate

	local iSequence = GetSequence(pPlayer, GetPokemonPose(tPokemon.id, sPose))
	if iSequence then return ACT_MP_SWIM, iSequence end
end)

hook.Add("UpdateAnimation", "Aeris.Fight:Fly", function(pPlayer)
	if pPlayer.seqOverride or not pPlayer.AerisFlyAnimRate then return end

	pPlayer:SetPlaybackRate(pPlayer.AerisFlyAnimRate)

	return true
end)

hook.Add("GetFallDamage", "Aeris.Fight:Fly", function(pPlayer)
	if Aeris.Fight:PlayerCanFly(pPlayer) then return 0 end
end)


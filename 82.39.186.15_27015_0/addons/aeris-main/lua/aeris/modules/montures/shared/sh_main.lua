-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/montures/shared/sh_main.lua
local tConfig = Aeris.Montures.Config

local NW_POKEMON = "Aeris.Montures.Pokemon"
local NW_RIDER = "Aeris.Montures.Rider"
local NW_CLIMB_END = "Aeris.Montures.ClimbEnd"
local NW_LEAVING = "Aeris.Montures.Leaving"
local HULL_HALF_WIDTH = 16
local MAX_LAND_WATER_LEVEL = 1
local SADDLE_RARITY = 4
local ROOM_STEP = 18
local ROOM_MARGIN = Vector(1, 1, 1)

Aeris.Montures.NW_POKEMON = NW_POKEMON
Aeris.Montures.NW_RIDER = NW_RIDER
Aeris.Montures.NW_CLIMB_END = NW_CLIMB_END
Aeris.Montures.NW_LEAVING = NW_LEAVING

for _, tSaddle in pairs(tConfig.Saddles) do
	Aeris.Items[tSaddle.item] = {
		name = tSaddle.name,
		description = tSaddle.description,
		icon = tSaddle.icon,
		category = "keys",
		rarity = SADDLE_RARITY,
		preventDrop = true
	}
end

local function GetLinked(ply, sKey)
	local pLinked = ply:GetNWEntity(sKey)

	return IsValid(pLinked) and pLinked or nil
end

function Aeris.Montures:GetPokemon(ply)
	return GetLinked(ply, NW_POKEMON)
end

function Aeris.Montures:GetRider(pPokemon)
	return GetLinked(pPokemon, NW_RIDER)
end

function Aeris.Montures:GetMountId(ply)
	local pPokemon = self:GetPokemon(ply)
	local tPokemon = pPokemon and pPokemon:GetCharacterPokemon()

	return tPokemon and tPokemon.id or ""
end

function Aeris.Montures:GetMount(ply)
	return tConfig.Mounts[self:GetMountId(ply)]
end

function Aeris.Montures:GetPokemonMount(pPokemon)
	local tPokemon = pPokemon:GetCharacterPokemon()

	return tPokemon and tConfig.Mounts[tPokemon.id]
end

function Aeris.Montures:GetRiddenMount(pPokemon)
	return self:GetRider(pPokemon) and self:GetPokemonMount(pPokemon)
end

function Aeris.Montures:GetClimbTime(tMount)
	return tConfig.ClimbTime + tMount.height * tConfig.ClimbTimePerUnit
end

function Aeris.Montures:IsLeaving(ply)
	return ply:GetNWBool(NW_LEAVING)
end

function Aeris.Montures:IsClimbing(ply)
	return self:IsLeaving(ply) or ply:GetNWFloat(NW_CLIMB_END) > CurTime()
end

function Aeris.Montures:GetClimb(ply, tMount)
	if self:IsClimbing(ply) == false then return end

	local flLeft = (ply:GetNWFloat(NW_CLIMB_END) - CurTime()) / self:GetClimbTime(tMount)
	local flDone = 1 - math.Clamp(flLeft, 0, 1)

	return self:IsLeaving(ply) and 1 - flDone or flDone
end

function Aeris.Montures:GetSide(tMount)
	return math.max(tMount.side, tConfig.MinSide)
end

function Aeris.Montures:GetLift(tMount)
	return tMount.height + tConfig.RiderLift
end

function Aeris.Montures:GetCameraScale(ply)
	return self:GetMount(ply) and tConfig.CameraScale or 1
end

function Aeris.Montures:GetHull(tMount)
	local iHeight = tConfig.HullHeight + self:GetLift(tMount)

	return Vector(-HULL_HALF_WIDTH, -HULL_HALF_WIDTH, 0), Vector(HULL_HALF_WIDTH, HULL_HALF_WIDTH, iHeight)
end

local function IsObstacle(eEntity)
	return eEntity:IsPlayer() == false and eEntity:IsNextBot() == false
end

function Aeris.Montures:HasRoom(pPokemon, tMount)
	local vMins, vMaxs = self:GetHull(tMount)
	vMins.z = ROOM_STEP
	local vPos = pPokemon:GetPos()

	return util.TraceHull({
		start = vPos,
		endpos = vPos,
		mins = vMins + ROOM_MARGIN,
		maxs = vMaxs - ROOM_MARGIN,
		mask = MASK_PLAYERSOLID,
		collisiongroup = COLLISION_GROUP_PLAYER_MOVEMENT,
		filter = IsObstacle
	}).Hit == false
end

function Aeris.Montures:HasSaddle(ply, tMount)
	local sItem = tConfig.Saddles[tMount.kind].item
	if SERVER then return Aeris.Inventory:HasItem(ply, sItem) end

	return (Aeris.Inventory.Client.items[sItem] or 0) > 0
end

function Aeris.Montures:IsInReach(ply, pPokemon, tMount)
	local flReach = tConfig.MountDistance + self:GetSide(tMount)

	return ply:GetPos():DistToSqr(pPokemon:GetPos()) <= flReach ^ 2
end

local function IsUnavailable(ply)
	if ply:Alive() == false or ply:InVehicle() or ply:IsFlagSet(FL_FROZEN) then return true end
	if ply:GetNW2Bool("Aeris:Carried") or ply:GetNW2Bool("Aeris:Carrying") then return true end

	return Aeris.Interaction.IsCuffed(ply)
end

function Aeris.Montures:GetBlockReason(ply, pPokemon)
	local tMount = self:GetPokemonMount(pPokemon)
	if not tMount then return "Ce Pokémon ne peut pas servir de monture." end
	if ply:GetCharacterType() ~= "trainer" then return "Seuls les dresseurs peuvent utiliser une monture." end

	if IsUnavailable(ply) or IsUnavailable(pPokemon) or pPokemon:GetMoveType() ~= MOVETYPE_WALK then
		return "Impossible de monter sur ce Pokémon maintenant."
	end

	if ply:InPVP() or pPokemon:InPVP() then return "Impossible d'utiliser une monture en combat." end

	if Aeris.Epreuve.IsInTrial(ply) or Aeris.Epreuve.IsInTrial(pPokemon) then
		return "Les montures sont interdites pendant une épreuve."
	end

	if tMount.kind ~= "swim" and pPokemon:WaterLevel() > MAX_LAND_WATER_LEVEL then
		return "Ce Pokémon ne peut pas vous porter dans l'eau profonde."
	end
end

function Aeris.Montures:GetMountReason(ply, pPokemon)
	local sReason = self:GetBlockReason(ply, pPokemon)
	if sReason then return sReason end

	if ply:GetMoveType() ~= MOVETYPE_WALK then return "Impossible de monter sur ce Pokémon maintenant." end

	if pPokemon:IsOnGround() == false and pPokemon:WaterLevel() == 0 then
		return "Votre Pokémon doit d'abord se poser."
	end

	if self:HasRoom(pPokemon, self:GetPokemonMount(pPokemon)) == false then
		return "Il n'y a pas assez de place ici pour monter."
	end
end

local function ApplyHull(pPokemon, tMount)
	if not tMount then
		pPokemon:ResetHull()
		return
	end

	local vMins, vMaxs = Aeris.Montures:GetHull(tMount)
	pPokemon:SetHull(vMins, vMaxs)
	pPokemon:SetHullDuck(vMins, vMaxs)
end

function Aeris.Montures:SyncHull(pPokemon)
	local tMount = self:GetRiddenMount(pPokemon)
	if pPokemon.AerisMountHull == tMount then return end

	pPokemon.AerisMountHull = tMount
	ApplyHull(pPokemon, tMount)
end


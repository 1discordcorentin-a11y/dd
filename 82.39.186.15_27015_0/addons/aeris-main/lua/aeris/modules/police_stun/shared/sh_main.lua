-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police_stun/shared/sh_main.lua
local CFG = Aeris.PoliceStun.Config

local NW_END = "Aeris.PoliceStun.End"
local NW_IMMUNE = "Aeris.PoliceStun.Immune"
local NW_FULL = "Aeris.PoliceStun.FullAt"

local HAND_FORWARD, HAND_RIGHT, HAND_DOWN = 14, 7, 5
local GROUND_SEARCH = Vector(0, 0, 4096)

Aeris.PoliceStun.NW_END = NW_END
Aeris.PoliceStun.NW_IMMUNE = NW_IMMUNE
Aeris.PoliceStun.NW_FULL = NW_FULL

Aeris.PoliceStun.REFUSE_PROTECTED = 1
Aeris.PoliceStun.REFUSE_TYPE = 2
Aeris.PoliceStun.REFUSE_IMMUNE = 3

function Aeris.PoliceStun.IsOfficer(ply)
	if not Aeris.Police or not Aeris.Police.IsOfficer then return Aeris:IsAdmin(ply) end

	return Aeris.Police.IsOfficer(ply)
end

function Aeris.PoliceStun.GetTimeLeft(ply)
	return math.max(ply:GetNWFloat(NW_END) - CurTime(), 0)
end

function Aeris.PoliceStun.IsParalyzed(ply)
	return ply:GetNWFloat(NW_END) > CurTime()
end

function Aeris.PoliceStun.GetImmunityLeft(ply)
	return math.max(ply:GetNWFloat(NW_IMMUNE) - CurTime(), 0)
end

function Aeris.PoliceStun.IsLocked(ply)
	local flLeft = Aeris.PoliceStun.GetTimeLeft(ply)
	if flLeft == 0 then return false end

	local flElapsed = CFG.Duration - flLeft
	if flElapsed < CFG.FirstLock then return true end

	return (flElapsed - CFG.FirstLock) % CFG.LockInterval > CFG.LockInterval - CFG.LockLength
end

function Aeris.PoliceStun.GetCharges(ply)
	local flMissing = math.max(ply:GetNWFloat(NW_FULL) - CurTime(), 0) / CFG.RechargeTime

	return CFG.MaxCharges - math.ceil(flMissing), flMissing
end

local function isProtected(pTarget)
	if not pTarget:Alive() or Aeris.Fight.IsStaffOnDuty(pTarget) then return true end
	if Aeris.Bosses:IsPvPProtected(pTarget) then return true end
	if Aeris.Epreuve.IsInTrial(pTarget) then return true end
	if pTarget:GetMoveType() == MOVETYPE_NOCLIP and not pTarget:InVehicle() then return true end

	if pTarget:GetCharacterType() == "trainer" then
		return Aeris.Interaction.IsCuffed(pTarget) or Aeris.PoliceStun.IsOfficer(pTarget)
	end

	return not Aeris.Fight.IsValidDamageTarget(pTarget, true)
end

local function isTypeImmune(pTarget)
	local tPokemon = pTarget:GetCharacterPokemon()
	if not tPokemon then return false end

	local tTypes = istable(tPokemon.type) and tPokemon.type or {tPokemon.type}

	return table.HasValue(tTypes, "electrik") or Aeris.Fight:GetTypeEffectiveness("electrik", tTypes) == 0
end

function Aeris.PoliceStun.GetRefusal(pTarget)
	if not pTarget:GetCharacterType() or isProtected(pTarget) then return Aeris.PoliceStun.REFUSE_PROTECTED end
	if isTypeImmune(pTarget) then return Aeris.PoliceStun.REFUSE_TYPE end
	if Aeris.PoliceStun.GetImmunityLeft(pTarget) > 0 then return Aeris.PoliceStun.REFUSE_IMMUNE end
end

function Aeris.PoliceStun.FindTarget(vImpact, pOfficer, pDirect)
	local pBest, iBestRefusal
	local flBest = math.huge

	for _, ply in player.Iterator() do
		if ply == pOfficer then continue end

		local flDistance = ply == pDirect and 0 or ply:NearestPoint(vImpact):DistToSqr(vImpact)
		if flDistance > CFG.ImpactRadius * CFG.ImpactRadius then continue end

		local trSight = util.TraceLine({start = vImpact, endpos = ply:WorldSpaceCenter(), mask = MASK_SOLID_BRUSHONLY})
		if trSight.Hit and ply ~= pDirect then continue end

		local iRefusal = Aeris.PoliceStun.GetRefusal(ply)
		if iRefusal then flDistance = flDistance + CFG.ImpactRadius * CFG.ImpactRadius end
		if flDistance >= flBest then continue end

		pBest, iBestRefusal, flBest = ply, iRefusal, flDistance
	end

	return pBest, iBestRefusal
end

function Aeris.PoliceStun.TraceBall(vStart, vEnd, pOfficer)
	local flHull = CFG.Throw.HullSize
	local iMask = MASK_SHOT_HULL
	if bit.band(util.PointContents(vStart), CONTENTS_WATER) == 0 then iMask = bit.bor(iMask, CONTENTS_WATER) end

	return util.TraceHull({
		start = vStart,
		endpos = vEnd,
		mins = Vector(-flHull, -flHull, -flHull),
		maxs = Vector(flHull, flHull, flHull),
		filter = {pOfficer, pOfficer:GetVehicle()},
		mask = iMask,
	})
end

function Aeris.PoliceStun.GetArcPos(vStart, vEnd, flHeight, flProgress)
	local vPos = LerpVector(flProgress, vStart, vEnd)
	vPos.z = vPos.z + 4 * flProgress * (1 - flProgress) * flHeight

	return vPos
end

function Aeris.PoliceStun.GetArc(ply)
	local tThrow = CFG.Throw
	local vEyes, aEyes = ply:GetShootPos(), ply:EyeAngles()

	local vHand = vEyes + aEyes:Forward() * HAND_FORWARD + aEyes:Right() * HAND_RIGHT - aEyes:Up() * HAND_DOWN
	local vStart = Aeris.PoliceStun.TraceBall(vEyes, vHand, ply).HitPos

	local trAim = Aeris.PoliceStun.TraceBall(vEyes, vEyes + aEyes:Forward() * tThrow.Range, ply)
	local vEnd = trAim.HitPos
	if not trAim.Hit then
		vEnd = Aeris.PoliceStun.TraceBall(vEnd, vEnd - GROUND_SEARCH, ply).HitPos
	end

	local flDistance = vStart:Distance(vEnd)
	local flHeight = math.Clamp(flDistance * tThrow.HeightScale, tThrow.MinHeight, tThrow.MaxHeight)
	local flDuration = math.max(flDistance / tThrow.Speed, tThrow.MinDuration)

	return vStart, vEnd, flHeight, flDuration
end

Aeris.Items[CFG.Item] = {
	name = "Voltorbe de service",
	description = "Réservé à la PokéPolice. Lancez-le : sa Cage-Éclair paralyse la cible sans la blesser, "
		.. "le temps de lui passer les menottes. Sans effet sur les types Électrik et Sol.",
	icon = CFG.Icon,
	useType = "police_voltorbe",
	category = "keys",
	rarity = 5,
	preventDrop = true,
}

Aeris.Inventory.Config.UseTypeAllowedCharacter["police_voltorbe"] = "trainer"

Aeris.Inventory.Config.UseTypes["police_voltorbe"] = function(ply)
	if ply:HasWeapon(CFG.Weapon) then
		ply:StripWeapon(CFG.Weapon)
		ply:SelectWeapon("keys")

		return false
	end

	if not Aeris.PoliceStun.IsOfficer(ply) then
		DarkRP.notify(ply, 1, 5, "Seule la PokéPolice peut utiliser ce Voltorbe.")

		return false
	end

	ply:Give(CFG.Weapon)
	ply:SelectWeapon(CFG.Weapon)

	return false
end


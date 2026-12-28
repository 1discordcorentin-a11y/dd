-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/damage.lua
DAMAGE_BLEU = DAMAGE_BLEU or DMG_CLUB
DAMAGE_ORANGE = DAMAGE_ORANGE or DMG_SLASH

function Aeris.Fight.IsPokemonPlayer(pPlayer)
	return IsValid(pPlayer) and pPlayer:IsPlayer() and pPlayer.GetCharacterType
		and pPlayer:GetCharacterType() == "pokemon"
end

function Aeris.Fight.IsTrainerPlayer(pPlayer)
	return IsValid(pPlayer) and pPlayer:IsPlayer() and pPlayer.GetCharacterType
		and pPlayer:GetCharacterType() == "trainer"
end

function Aeris.Fight.IsStaffOnDuty(pPlayer)
	return IsValid(pPlayer) and pPlayer:IsPlayer() and pPlayer:GetNWBool("Aeris.Admin:OnDuty", false)
end

function Aeris.Fight.IsUntouchable(pPlayer)
	return Aeris.Fight.IsTrainerPlayer(pPlayer) or Aeris.Fight.IsStaffOnDuty(pPlayer)
		or Aeris.SafeZones.IsProtected(pPlayer)
end

function Aeris.Fight.AreTeammates(pAttacker, eTarget)
	if Aeris.Camps:IsOutleveled(pAttacker, eTarget) or Aeris.Camps:IsOutleveled(eTarget, pAttacker) then return true end
	if CLIENT or pAttacker == eTarget then return false end
	if Aeris.Bosses:BlocksPvP(pAttacker, eTarget) then return true end
	if Aeris.MiniEvents:BlocksPvP(pAttacker, eTarget) then return true end
	if Aeris.Rivals:BlocksDamage(pAttacker, eTarget) then return true end
	if Aeris.SafeZones.IsAttackerInside(pAttacker, eTarget) then return true end
	if not Aeris.Fight.IsPokemonPlayer(pAttacker) or not Aeris.Fight.IsPokemonPlayer(eTarget) then return false end
	if Aeris.Party.AreTogether(pAttacker, eTarget) then return true end

	local tAttackerOwner = Aeris.PokemonCatch:GetPokemonOwnerInfo(pAttacker)
	local tTargetOwner = Aeris.PokemonCatch:GetPokemonOwnerInfo(eTarget)
	if not tAttackerOwner or not tTargetOwner then return false end

	return tAttackerOwner.trainer_steamid == tTargetOwner.trainer_steamid
		and tAttackerOwner.trainer_slot == tTargetOwner.trainer_slot
end

function Aeris.Fight.AreRaidAllies(pAttacker, eTarget)
	if not IsValid(pAttacker) or not IsValid(eTarget) or not eTarget.tBossSession then return false end

	return pAttacker.tBossSession == eTarget.tBossSession
end

function Aeris.Fight.IsFriendly(pAttacker, eTarget)
	if pAttacker == eTarget or Aeris.Fight.IsUntouchable(eTarget) then return true end
	if Aeris.Fight.IsWildPokemon(pAttacker) and Aeris.Fight.IsWildPokemon(eTarget) then return true end

	local PokemonCatch = Aeris.PokemonCatch
	if PokemonCatch:IsPokemonInBall(eTarget) or PokemonCatch:IsPokemonCapturing(eTarget) then return true end

	return Aeris.Fight.AreTeammates(pAttacker, eTarget) or Aeris.Fight.AreRaidAllies(pAttacker, eTarget)
end

function Aeris.Fight.IsValidDamageTarget(pPlayer, bIgnoreSafeZone)
	if not Aeris.Fight.IsTarget(pPlayer) or not pPlayer:Alive() then
		return false
	end

	if Aeris.Fight.IsTrainerPlayer(pPlayer) or Aeris.Fight.IsStaffOnDuty(pPlayer) then
		return false
	end

	if not bIgnoreSafeZone and Aeris.SafeZones.IsProtected(pPlayer) then
		return false
	end

	local PokemonCatch = Aeris.PokemonCatch
	if not PokemonCatch then
		return true
	end

	if PokemonCatch.IsPokemonFainting and PokemonCatch:IsPokemonFainting(pPlayer) then
		return false
	end

	if PokemonCatch.IsPokemonFainted and PokemonCatch:IsPokemonFainted(pPlayer) then
		return false
	end

	if PokemonCatch.IsPokemonInBall and PokemonCatch:IsPokemonInBall(pPlayer) then
		return false
	end

	return not PokemonCatch:IsPokemonCapturing(pPlayer)
end

function Aeris.Fight.RegisterResidueTimer(pTarget, sTimer)
	if not IsValid(pTarget) or not sTimer then return end

	pTarget.AerisResidueTimers = pTarget.AerisResidueTimers or {}
	pTarget.AerisResidueTimers[sTimer] = true
end

function Aeris.Fight.UnregisterResidueTimer(pTarget, sTimer)
	local tTimers = IsValid(pTarget) and pTarget.AerisResidueTimers
	if not tTimers or not sTimer then return end

	tTimers[sTimer] = nil
	if not next(tTimers) then pTarget.AerisResidueTimers = nil end
end

function Aeris.Fight.ClearResidueTimers(pTarget)
	local tTimers = IsValid(pTarget) and pTarget.AerisResidueTimers
	if not tTimers then return end

	for sTimer in pairs(tTimers) do
		timer.Remove(sTimer)
	end

	pTarget.AerisResidueTimers = nil
end

function Aeris.Fight.ResolveAttackType(pAttacker, eInflictor)
	if IsValid(eInflictor) and not eInflictor:IsWorld() then
		if isstring(eInflictor.AerisAttackType) and eInflictor.AerisAttackType ~= "" then
			return eInflictor.AerisAttackType
		end
	end

	if Aeris.Fight.IsPokemonPlayer(pAttacker)
		and isstring(pAttacker.AerisFightAttackType)
		and pAttacker.AerisFightAttackType ~= ""
	then
		return pAttacker.AerisFightAttackType
	end

	return nil
end

function Aeris.Fight.IsAerisFightDamage(pAttacker, eInflictor, nDamageType)
	if Aeris.Fight.ResolveAttackType(pAttacker, eInflictor) then
		return true
	end

	if not nDamageType or bit.band(nDamageType, DAMAGE_ORANGE) == 0 then
		return false
	end

	return Aeris.Fight.IsPokemonPlayer(pAttacker)
end

hook.Add("EntityEmitSound", "Aeris.Fight:NoFallDamageSound", function(tData)
	local sOriginal = tData.OriginalSoundName or ""
	if sOriginal == "Player.FallDamage" then
		return false
	end

	local sSound = tData.SoundName or ""
	if sSound:find("pl_fallpain", 1, true) then
		return false
	end
end)


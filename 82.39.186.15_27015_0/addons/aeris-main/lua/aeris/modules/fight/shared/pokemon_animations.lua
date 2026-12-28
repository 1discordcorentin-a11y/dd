-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/pokemon_animations.lua
Aeris.Fight = Aeris.Fight or {}

Aeris.Fight.PokemonAnimations = {
	attack_fist = "attack_FIST",
	attack_ar1 = "attack_AR1",
}

local MAX_SKIP = 0.5

function Aeris.Fight:PlayPokemonAnimation(pPlayer, sKey, nSkip)
	if not SERVER then return end
	if not IsValid(pPlayer) then return end

	local sSequence = self.PokemonAnimations[sKey]
	if not sSequence then return end

	if pPlayer:LookupSequence(sSequence) < 0 then
		sSequence = self.PokemonAnimations.attack_fist
		if pPlayer:LookupSequence(sSequence) < 0 then return end
	end

	local nDuration = pPlayer:SequenceDuration(pPlayer:LookupSequence(sSequence))
	pPlayer:Animation(sSequence, {startFloat = nSkip and nDuration > 0 and math.min(nSkip / nDuration, MAX_SKIP) or 0})
end


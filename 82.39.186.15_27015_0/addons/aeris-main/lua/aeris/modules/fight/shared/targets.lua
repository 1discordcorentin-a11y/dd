-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/targets.lua
Aeris.Fight = Aeris.Fight or {}

local WILD_CLASSES = {
	"ent_aeris_wild_pokemon",
	"ent_aeris_boss",
	"ent_aeris_alpha",
	"ent_aeris_mimic",
	"ent_aeris_rival_pokemon",
	"ent_aeris_dummy_*",
}

local iTargetsTick, tTargets

function Aeris.Fight.IsWildPokemon(eEnt)
	return IsValid(eEnt) and eEnt.AerisWildPokemon == true
end

function Aeris.Fight.IsTarget(eEnt)
	if not IsValid(eEnt) then return false end

	if eEnt:IsPlayer() then return Aeris.PokemonCatch:IsPokemonFainting(eEnt) == false end

	return eEnt.AerisWildPokemon == true and eEnt:IsStanding()
end

function Aeris.Fight.IsPokemonFighter(eEnt)
	return Aeris.Fight.IsPokemonPlayer(eEnt) or Aeris.Fight.IsWildPokemon(eEnt)
end

function Aeris.Fight.GetTargets()
	local iTick = engine.TickCount()
	if iTargetsTick == iTick then return tTargets end

	iTargetsTick, tTargets = iTick, player.GetAll()
	for _, sClass in ipairs(WILD_CLASSES) do
		for _, eWild in ipairs(ents.FindByClass(sClass)) do
			if eWild.IsStanding and eWild:IsStanding() then
				tTargets[#tTargets + 1] = eWild
			end
		end
	end

	return tTargets
end


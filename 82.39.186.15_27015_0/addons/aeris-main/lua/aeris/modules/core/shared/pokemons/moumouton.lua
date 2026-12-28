-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/moumouton.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "moumouton"
POKEMON.name = "Moumouton"
POKEMON.model = "models/aeris/swsh/moumouton.mdl"
POKEMON.description = "Son pelage frisé est doux et rebondi comme un coussin. Une telle toison le protègerait même s’il chutait d’une falaise."
POKEMON.tall = 0.6
POKEMON.weight = 6.0
POKEMON.hp = 121
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Mouton"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kadabra.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kadabra"
POKEMON.name = "Kadabra"
POKEMON.model = "models/aeris/pokemon/kadabra/kadabra.mdl"
POKEMON.description = "Il fixe sa cuillère d’argent afin de concentrer son esprit et d’émettre un maximum d’ondes alpha."
POKEMON.tall = 1.3
POKEMON.weight = 56.5
POKEMON.hp = 120
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Psy"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["insect"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


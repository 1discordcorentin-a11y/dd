-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cerbyllin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cerbyllin"
POKEMON.name = "Cerbyllin"
POKEMON.model = "models/aeris/pokemon/cerbyllin/cerbyllin.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.8
POKEMON.weight = 95.1
POKEMON.hp = 152
POKEMON.type = {"neutral", "psychic"}
POKEMON.species = "Pokémon Maxi Corne"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


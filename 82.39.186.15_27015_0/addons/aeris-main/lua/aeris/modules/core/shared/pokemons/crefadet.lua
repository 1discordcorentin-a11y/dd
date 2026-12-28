-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crefadet.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crefadet"
POKEMON.name = "Créfadet"
POKEMON.model = "models/aeris/pokemon/crefadet/crefadet.mdl"
POKEMON.description = "Quand il prit son envol, les hommes acquirent la détermination. La volonté était née."
POKEMON.tall = 0.3
POKEMON.weight = 0.3
POKEMON.hp = 138
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Volonté"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


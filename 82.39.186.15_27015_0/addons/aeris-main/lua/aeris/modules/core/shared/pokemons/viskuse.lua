-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/viskuse.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "viskuse"
POKEMON.name = "Viskuse"
POKEMON.model = "models/aeris/swsh/viskuse.mdl"
POKEMON.description = "Il s’enfonce dans les profondeurs de la mer en emmenant son ennemi, qu’il ligote avec ses bras fins comme des voiles."
POKEMON.tall = 1.2
POKEMON.weight = 33.0
POKEMON.hp = 128
POKEMON.type = {"water", "ghost"}
POKEMON.species = "Pokémon Flottaison"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


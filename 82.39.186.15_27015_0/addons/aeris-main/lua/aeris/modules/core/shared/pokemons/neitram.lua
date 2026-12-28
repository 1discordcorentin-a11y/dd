-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/neitram.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "neitram"
POKEMON.name = "Neitram"
POKEMON.model = "models/aeris/swsh/neitram.mdl"
POKEMON.description = "Il peut manipuler les souvenirs de ses ennemis et fait clignoter ses doigts tricolores pour discuter avec ses amis."
POKEMON.tall = 1.0
POKEMON.weight = 34.5
POKEMON.hp = 138
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Cerveau"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


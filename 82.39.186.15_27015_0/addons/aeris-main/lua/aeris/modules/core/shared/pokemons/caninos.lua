-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/caninos.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "caninos"
POKEMON.name = "Caninos"
POKEMON.model = "models/aeris/swsh/caninos.mdl"
POKEMON.description = "Il est courageux et fiable. Il se dresse vaillamment devant ses ennemis même s’ils sont plus puissants."
POKEMON.tall = 0.7
POKEMON.weight = 19.0
POKEMON.hp = 128
POKEMON.type = "fire"
POKEMON.species = "Pokémon Chiot"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


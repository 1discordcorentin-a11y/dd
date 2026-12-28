-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chovsourir.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chovsourir"
POKEMON.name = "Chovsourir"
POKEMON.model = "models/aeris/swsh/chovsourir.mdl"
POKEMON.description = "Il vit dans les forêts sombres et les grottes. Il émet des ultrasons par le nez pour se diriger."
POKEMON.tall = 0.4
POKEMON.weight = 2.1
POKEMON.hp = 132
POKEMON.type = {"psychic", "air"}
POKEMON.species = "Pokémon Chovsouris"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["psychic"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


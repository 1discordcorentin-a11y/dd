-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/togedemaru.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "togedemaru"
POKEMON.name = "Togedemaru"
POKEMON.model = "models/aeris/swsh/togedemaru.mdl"
POKEMON.description = "Les épines de ce Pokémon sont normalement baissées, mais quand il s’énerve, elles se dressent afin de pourfendre ses agresseurs."
POKEMON.tall = 0.3
POKEMON.weight = 3.3
POKEMON.hp = 132
POKEMON.type = {"electrik", "steel"}
POKEMON.species = "Pokémon Roulenboule"
POKEMON.defenses = {
    ["fire"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["air"] = true,
    ["ice"] = true,
    ["neutral"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


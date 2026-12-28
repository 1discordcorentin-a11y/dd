-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/apireine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "apireine"
POKEMON.name = "Apireine"
POKEMON.model = "models/aeris/swsh/apireine.mdl"
POKEMON.description = "Ce Pokémon utilise des phéromones pour donner des ordres de combat aux larves dans son abdomen."
POKEMON.tall = 1.2
POKEMON.weight = 38.5
POKEMON.hp = 135
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon Ruche"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


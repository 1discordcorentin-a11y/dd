-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rhinolove.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rhinolove"
POKEMON.name = "Rhinolove"
POKEMON.model = "models/aeris/swsh/rhinolove.mdl"
POKEMON.description = "Il émet des ondes sonores de différentes fréquences par le nez. Certaines peuvent briser des rochers."
POKEMON.tall = 0.9
POKEMON.weight = 10.5
POKEMON.hp = 134
POKEMON.type = {"psychic", "air"}
POKEMON.species = "Pokémon Cupidon"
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


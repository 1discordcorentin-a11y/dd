-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/registeel.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "registeel"
POKEMON.name = "Registeel"
POKEMON.model = "models/aeris/pokemon/registeel/registeel.mdl"
POKEMON.description = "Son corps invulnérable fut forgé par la pression souterraine durant des dizaines de milliers d’années."
POKEMON.tall = 1.9
POKEMON.weight = 205.0
POKEMON.hp = 140
POKEMON.type = "steel"
POKEMON.species = "Pokémon Fer"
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


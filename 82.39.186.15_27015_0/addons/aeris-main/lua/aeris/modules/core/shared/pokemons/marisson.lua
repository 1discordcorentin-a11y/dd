-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/marisson.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "marisson"
POKEMON.name = "Marisson"
POKEMON.model = "models/aeris/pokemon/marisson/marisson.mdl"
POKEMON.description = "Lorsqu’il rassemble ses forces, les piquants souples qui recouvrent sa tête deviennent si durs et acérés qu’ils pourraient transpercer un rocher."
POKEMON.tall = 0.4
POKEMON.weight = 9.0
POKEMON.hp = 128
POKEMON.type = "plant"
POKEMON.species = "Pokémon Bogue"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


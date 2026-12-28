-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cotovol.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cotovol"
POKEMON.name = "Cotovol"
POKEMON.model = "models/aeris/pokemon/cotovol/cotovol.mdl"
POKEMON.description = "Poussé par les vents saisonniers, il fait le tour du globe en semant des spores de coton."
POKEMON.tall = 0.8
POKEMON.weight = 3.0
POKEMON.hp = 138
POKEMON.type = {"plant", "air"}
POKEMON.species = "Pokémon Pissenlit"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["ground"] = true,
    ["plant"] = true,
    ["water"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


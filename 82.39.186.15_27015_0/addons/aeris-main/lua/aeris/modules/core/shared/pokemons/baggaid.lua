-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/baggaid.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "baggaid"
POKEMON.name = "Baggaïd"
POKEMON.model = "models/aeris/swsh/baggaid.mdl"
POKEMON.description = "Ils se regroupent pour rosser ceux qui pénètrent sur leur territoire. Ils crachent un venin corrosif."
POKEMON.tall = 1.1
POKEMON.weight = 30.0
POKEMON.hp = 132
POKEMON.type = {"dark", "fight"}
POKEMON.species = "Pokémon Gang"
POKEMON.defenses = {
    ["fight"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["rock"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


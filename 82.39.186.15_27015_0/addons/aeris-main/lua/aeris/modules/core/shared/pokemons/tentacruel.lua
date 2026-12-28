-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tentacruel.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tentacruel"
POKEMON.name = "Tentacruel"
POKEMON.model = "models/aeris/pokemon/tentacruel/tentacruel.mdl"
POKEMON.description = "Ses 80 tentacules lui permettent d’emprisonner ses adversaires dans un redoutable filet venimeux."
POKEMON.tall = 1.6
POKEMON.weight = 55.0
POKEMON.hp = 140
POKEMON.type = {"water", "poison"}
POKEMON.species = "Pokémon Mollusque"
POKEMON.defenses = {
    ["electrik"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["ice"] = true,
    ["poison"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


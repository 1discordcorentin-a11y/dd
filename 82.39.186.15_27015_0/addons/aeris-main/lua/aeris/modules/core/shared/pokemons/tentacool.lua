-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tentacool.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tentacool"
POKEMON.name = "Tentacool"
POKEMON.model = "models/aeris/pokemon/tentacool/tentacool.mdl"
POKEMON.description = "Presque entièrement composé d’eau, son corps a tendance à se dessécher sur la terre ferme."
POKEMON.tall = 0.9
POKEMON.weight = 45.5
POKEMON.hp = 120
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


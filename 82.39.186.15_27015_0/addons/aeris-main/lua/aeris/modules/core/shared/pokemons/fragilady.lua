-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fragilady.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fragilady"
POKEMON.name = "Fragilady"
POKEMON.model = "models/aeris/pokemon/fragilady/fragilady.mdl"
POKEMON.description = "Même les Dresseurs confirmés ont du mal à faire éclore sa belle fleur. Un Pokémon apprécié des célébrités."
POKEMON.tall = 1.1
POKEMON.weight = 16.3
POKEMON.hp = 135
POKEMON.type = "plant"
POKEMON.species = "Pokémon Chef-Fleur"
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


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pingoleon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pingoleon"
POKEMON.name = "Pingoléon"
POKEMON.model = "models/aeris/pokemon/pingoleon/pingoleon.mdl"
POKEMON.description = "S’il voit son honneur bafoué, il est capable de faire des ravages avec ses ailes tranchantes."
POKEMON.tall = 1.7
POKEMON.weight = 84.5
POKEMON.hp = 142
POKEMON.type = {"water", "steel"}
POKEMON.species = "Pokémon Empereur"
POKEMON.defenses = {
    ["fight"] = false,
    ["ground"] = false,
    ["electrik"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


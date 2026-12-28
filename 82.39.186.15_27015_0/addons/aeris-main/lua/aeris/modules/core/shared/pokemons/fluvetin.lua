-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fluvetin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fluvetin"
POKEMON.name = "Fluvetin"
POKEMON.model = "models/aeris/swsh/fluvetin.mdl"
POKEMON.description = "Son corps dégage un parfum qui envoûte ceux qui le respirent et change en fonction de son alimentation."
POKEMON.tall = 0.2
POKEMON.weight = 0.5
POKEMON.hp = 139
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Fragrance"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


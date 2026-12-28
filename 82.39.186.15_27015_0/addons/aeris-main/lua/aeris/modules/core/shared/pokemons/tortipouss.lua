-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tortipouss.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tortipouss"
POKEMON.name = "Tortipouss"
POKEMON.model = "models/aeris/pokemon/tortipouss/tortipouss.mdl"
POKEMON.description = "La coquille sur son dos est faite de terre. Plus il est en bonne santé, plus elle est humide."
POKEMON.tall = 0.4
POKEMON.weight = 10.2
POKEMON.hp = 128
POKEMON.type = "plant"
POKEMON.species = "Pokémon Minifeuille"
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


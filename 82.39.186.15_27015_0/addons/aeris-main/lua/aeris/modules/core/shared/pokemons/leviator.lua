-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/leviator.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "leviator"
POKEMON.name = "Léviator"
POKEMON.model = "models/aeris/swsh/leviator.mdl"
POKEMON.description = "Quand il se laisse emporter par la rage, il ne se calme qu’après avoir détruit tout ce qui l’entoure."
POKEMON.tall = 6.5
POKEMON.weight = 235.0
POKEMON.hp = 148
POKEMON.type = {"water", "air"}
POKEMON.species = "Pokémon Terrifiant"
POKEMON.defenses = {
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


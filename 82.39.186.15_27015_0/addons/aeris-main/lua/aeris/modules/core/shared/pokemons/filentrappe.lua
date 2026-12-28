-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/filentrappe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "filentrappe"
POKEMON.name = "Filentrappe"
POKEMON.model = "models/aeris/pokemon/filentrappe/filentrappe.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.0
POKEMON.weight = 16.5
POKEMON.hp = 130
POKEMON.type = "insect"
POKEMON.species = "Piège"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


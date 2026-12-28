-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/terracool.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "terracool"
POKEMON.name = "Terracool"
POKEMON.model = "models/aeris/pokemon/terracool/terracool.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.9
POKEMON.weight = 33.0
POKEMON.hp = 120
POKEMON.type = {"ground", "plant"}
POKEMON.species = "Champiméduse"
POKEMON.defenses = {
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["fire"] = false,
    ["electrik"] = true,
    ["ground"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/matourgeon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "matourgeon"
POKEMON.name = "Matourgeon"
POKEMON.model = "models/aeris/pokemon/matourgeon/matourgeon.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.9
POKEMON.weight = 12.2
POKEMON.hp = 130
POKEMON.type = "plant"
POKEMON.species = "Chat Plante"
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


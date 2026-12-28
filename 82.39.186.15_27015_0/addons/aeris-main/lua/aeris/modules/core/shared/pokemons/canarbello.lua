-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/canarbello.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "canarbello"
POKEMON.name = "Canarbello"
POKEMON.model = "models/aeris/pokemon/canarbello/canarbello.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.2
POKEMON.weight = 21.5
POKEMON.hp = 135
POKEMON.type = "water"
POKEMON.species = "Leçon"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


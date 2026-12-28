-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/forgerette.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "forgerette"
POKEMON.name = "Forgerette"
POKEMON.model = "models/aeris/pokemon/forgerette/forgerette.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.4
POKEMON.weight = 8.9
POKEMON.hp = 125
POKEMON.type = {"fairy", "steel"}
POKEMON.species = "Forge"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["dragon"] = true,
    ["air"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


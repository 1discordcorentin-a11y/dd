-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/embrylex.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "embrylex"
POKEMON.name = "Embrylex"
POKEMON.model = "models/aeris/swsh/embrylex.mdl"
POKEMON.description = "Un Pokémon qui se nourrit de terre. Après avoir dévoré une montagne, il s’endort pour grandir."
POKEMON.tall = 0.6
POKEMON.weight = 72.0
POKEMON.hp = 125
POKEMON.type = {"rock", "ground"}
POKEMON.species = "Pokémon Peaupierre"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["ground"] = false,
    ["electrik"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rexillius.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rexillius"
POKEMON.name = "Rexillius"
POKEMON.model = "models/aeris/pokemon/rexillius/rexillius.mdl"
POKEMON.description = "Dans les temps anciens, aucun Pokémon ne pouvait rivaliser avec lui. Ses puissantes mâchoires peuvent réduire une épaisse plaque de métal en confettis."
POKEMON.tall = 2.5
POKEMON.weight = 270.0
POKEMON.hp = 141
POKEMON.type = {"rock", "dragon"}
POKEMON.species = "Pokémon Tyran"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["ice"] = false,
    ["ground"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


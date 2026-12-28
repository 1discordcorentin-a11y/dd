-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/metalosse.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "metalosse"
POKEMON.name = "Métalosse"
POKEMON.model = "models/aeris/pokemon/metalosse/metalosse.mdl"
POKEMON.description = "Il est né de la fusion de plusieurs Métang. Ses quatre cerveaux en font l’égal d’un superordinateur."
POKEMON.tall = 1.6
POKEMON.weight = 550.0
POKEMON.hp = 140
POKEMON.type = {"steel", "psychic"}
POKEMON.species = "Pokémon Pattefer"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


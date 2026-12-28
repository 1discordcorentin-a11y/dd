-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hippodocus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hippodocus"
POKEMON.name = "Hippodocus"
POKEMON.model = "models/aeris/swsh/hippodocus.mdl"
POKEMON.description = "Facilement irritable, il ouvre ses mâchoires au maximum pour intimider ses adversaires."
POKEMON.tall = 2.0
POKEMON.weight = 300.0
POKEMON.hp = 154
POKEMON.type = "ground"
POKEMON.species = "Pokémon Poids Lourd"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


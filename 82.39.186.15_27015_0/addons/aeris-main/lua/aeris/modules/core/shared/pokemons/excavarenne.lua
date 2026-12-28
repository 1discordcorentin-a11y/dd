-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/excavarenne.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "excavarenne"
POKEMON.name = "Excavarenne"
POKEMON.model = "models/aeris/swsh/excavarenne.mdl"
POKEMON.description = "Ses grandes oreilles sont si musclées qu’il peut soulever un rocher d’une tonne sans broncher. Ce Pokémon est souvent utilisé sur les chantiers."
POKEMON.tall = 1.0
POKEMON.weight = 42.4
POKEMON.hp = 142
POKEMON.type = {"neutral", "ground"}
POKEMON.species = "Pokémon Fouisseur"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["plant"] = false,
    ["electrik"] = true,
    ["ghost"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/clamiral.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "clamiral"
POKEMON.name = "Clamiral"
POKEMON.model = "models/aeris/pokemon/clamiral/clamiral.mdl"
POKEMON.description = "Il peut terrasser ses ennemis d’un coup de la lame enchâssée dans son armure, et les faire taire d’un seul regard."
POKEMON.tall = 1.5
POKEMON.weight = 94.6
POKEMON.hp = 148
POKEMON.type = "water"
POKEMON.species = "Pokémon Dignitaire"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


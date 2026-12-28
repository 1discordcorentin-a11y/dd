-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/laporeille.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "laporeille"
POKEMON.name = "Laporeille"
POKEMON.model = "models/aeris/pokemon/laporeille/laporeille.mdl"
POKEMON.description = "Ses oreilles repliées se déroulent avec une force capable de briser un gros rocher."
POKEMON.tall = 0.4
POKEMON.weight = 5.5
POKEMON.hp = 128
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Lapin"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


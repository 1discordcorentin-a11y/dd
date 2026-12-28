-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mangriff.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mangriff"
POKEMON.name = "Mangriff"
POKEMON.model = "models/aeris/pokemon/mangriff/mangriff.mdl"
POKEMON.description = "C’est le rival de Séviper depuis des générations. Ses griffes aiguisées sont son meilleur atout."
POKEMON.tall = 1.3
POKEMON.weight = 40.3
POKEMON.hp = 136
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Chat Furet"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


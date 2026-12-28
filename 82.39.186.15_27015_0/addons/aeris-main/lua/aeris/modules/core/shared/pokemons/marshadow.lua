-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/marshadow.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "marshadow"
POKEMON.name = "Marshadow"
POKEMON.model = "models/aeris/swsh/marshadow.mdl"
POKEMON.description = "Il dissimule son apparence aux autres en se tapissant dans l’ombre. Son existence pourrait se révéler n’être qu’une fable."
POKEMON.tall = 0.7
POKEMON.weight = 22.2
POKEMON.hp = 145
POKEMON.type = {"fight", "ghost"}
POKEMON.species = "Pokémon Ombrefuge"
POKEMON.defenses = {
    ["air"] = false,
    ["ghost"] = false,
    ["fairy"] = false,
    ["psychic"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


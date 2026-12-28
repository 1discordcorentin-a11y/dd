-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/foretress.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "foretress"
POKEMON.name = "Foretress"
POKEMON.model = "models/aeris/pokemon/foretress/foretress.mdl"
POKEMON.description = "Il est prisonnier d’une coquille d’acier. Ses yeux vigilants sont la seule partie visible de son corps."
POKEMON.tall = 1.2
POKEMON.weight = 125.8
POKEMON.hp = 138
POKEMON.type = {"insect", "steel"}
POKEMON.species = "Pokémon Ver Caché"
POKEMON.defenses = {
    ["fire"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


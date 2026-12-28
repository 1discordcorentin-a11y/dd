-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sarmurai.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sarmurai"
POKEMON.name = "Sarmuraï"
POKEMON.model = "models/aeris/swsh/sarmurai.mdl"
POKEMON.description = "Il fait miroiter ses énormes griffes acérées avant d’attaquer. Elles sont assez puissantes pour fendre en deux l’air comme la mer."
POKEMON.tall = 2.0
POKEMON.weight = 108.0
POKEMON.hp = 138
POKEMON.type = {"insect", "water"}
POKEMON.species = "Pokémon Blindé"
POKEMON.defenses = {
    ["electrik"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ice"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


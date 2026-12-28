-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/loupio.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "loupio"
POKEMON.name = "Loupio"
POKEMON.model = "models/aeris/swsh/loupio.mdl"
POKEMON.description = "Il envoie des décharges électriques positives et négatives du bout des antennes pour paralyser sa proie."
POKEMON.tall = 0.5
POKEMON.weight = 12.0
POKEMON.hp = 138
POKEMON.type = {"water", "electrik"}
POKEMON.species = "Pokémon Poisson"
POKEMON.defenses = {
    ["plant"] = false,
    ["ground"] = false,
    ["ice"] = true,
    ["water"] = true,
    ["fire"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


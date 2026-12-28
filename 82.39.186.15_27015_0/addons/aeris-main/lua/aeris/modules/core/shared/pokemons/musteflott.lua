-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/musteflott.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "musteflott"
POKEMON.name = "Mustéflott"
POKEMON.model = "models/aeris/pokemon/musteflott/musteflott.mdl"
POKEMON.description = "Il chasse souvent près des ports de pêche où il sauve parfois les gens tombés à la mer."
POKEMON.tall = 1.1
POKEMON.weight = 33.5
POKEMON.hp = 142
POKEMON.type = "water"
POKEMON.species = "Pokémon Aquabelette"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


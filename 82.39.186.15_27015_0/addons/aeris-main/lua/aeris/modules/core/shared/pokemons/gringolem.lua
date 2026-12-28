-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gringolem.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gringolem"
POKEMON.name = "Gringolem"
POKEMON.model = "models/aeris/swsh/gringolem.mdl"
POKEMON.description = "Il se meut grâce à l’énergie stockée dans son corps. Personne ne sait d’où vient cette énergie mystérieuse."
POKEMON.tall = 1.0
POKEMON.weight = 92.0
POKEMON.hp = 130
POKEMON.type = {"ground", "ghost"}
POKEMON.species = "Pokémon Golem Ancien"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["water"] = false,
    ["plant"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["electrik"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/flingouste.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "flingouste"
POKEMON.name = "Flingouste"
POKEMON.model = "models/aeris/pokemon/flingouste/flingouste.mdl"
POKEMON.description = "Sa pince projette un jet d’eau sous pression suffisamment puissant pour abattre ses proies en plein vol."
POKEMON.tall = 0.5
POKEMON.weight = 8.3
POKEMON.hp = 125
POKEMON.type = "water"
POKEMON.species = "Pokémon Lance à Eau"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


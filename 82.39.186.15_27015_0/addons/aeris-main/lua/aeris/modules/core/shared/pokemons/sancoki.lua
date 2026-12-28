-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sancoki.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sancoki"
POKEMON.name = "Sancoki"
POKEMON.model = "models/aeris/swsh/sancoki.mdl"
POKEMON.description = "Un étrange liquide mauve s’échappe de son corps, ne lui appuyez pas dessus."
POKEMON.tall = 0.3
POKEMON.weight = 6.3
POKEMON.hp = 138
POKEMON.type = "water"
POKEMON.species = "Pokémon Aqualimace"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


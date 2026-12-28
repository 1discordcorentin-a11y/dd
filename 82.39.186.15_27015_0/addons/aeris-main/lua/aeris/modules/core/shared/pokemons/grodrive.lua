-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grodrive.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grodrive"
POKEMON.name = "Grodrive"
POKEMON.model = "models/aeris/swsh/grodrive.mdl"
POKEMON.description = "Des nuées de Grodrive dérivent dans le ciel au crépuscule. Ils disparaissent dès qu’on les voit."
POKEMON.tall = 1.2
POKEMON.weight = 15.0
POKEMON.hp = 175
POKEMON.type = {"ghost", "air"}
POKEMON.species = "Pokémon Ballon"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


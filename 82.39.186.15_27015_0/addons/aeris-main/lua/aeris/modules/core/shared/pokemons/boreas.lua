-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/boreas.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "boreas"
POKEMON.name = "Boréas"
POKEMON.model = "models/aeris/pokemon/boreas/boreas.mdl"
POKEMON.description = "Le bas de son corps est entouré d’une masse d’énergie semblable à un nuage. Il vole dans le ciel à 300 km/h."
POKEMON.tall = 1.5
POKEMON.weight = 63.0
POKEMON.hp = 140
POKEMON.type = "air"
POKEMON.species = "Pokémon Tornade"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


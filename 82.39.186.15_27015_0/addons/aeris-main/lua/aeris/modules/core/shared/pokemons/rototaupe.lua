-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rototaupe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rototaupe"
POKEMON.name = "Rototaupe"
POKEMON.model = "models/aeris/swsh/rototaupe.mdl"
POKEMON.description = "Il peut creuser à plus de 50 km/h et faire la course avec une voiture roulant sur le terrain qu’il creuse."
POKEMON.tall = 0.3
POKEMON.weight = 8.5
POKEMON.hp = 130
POKEMON.type = "ground"
POKEMON.species = "Pokémon Taupe"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


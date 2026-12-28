-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/wailmer.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "wailmer"
POKEMON.name = "Wailmer"
POKEMON.model = "models/aeris/swsh/wailmer.mdl"
POKEMON.description = "Par beau temps, il se pose sur les plages pour jouer et rebondir. Il expulse de l’eau par son évent."
POKEMON.tall = 2.0
POKEMON.weight = 130.0
POKEMON.hp = 165
POKEMON.type = "water"
POKEMON.species = "Pokémon Baleinboule"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


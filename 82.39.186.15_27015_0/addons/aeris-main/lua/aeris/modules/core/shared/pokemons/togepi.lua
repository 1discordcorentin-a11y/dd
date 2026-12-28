-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/togepi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "togepi"
POKEMON.name = "Togepi"
POKEMON.model = "models/aeris/swsh/togepi.mdl"
POKEMON.description = "Il transforme les émotions positives des autres en bonheur qu’il stocke dans sa coquille."
POKEMON.tall = 0.3
POKEMON.weight = 1.5
POKEMON.hp = 118
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Balle Pic"
POKEMON.defenses = {
    ["poison"] = false,
    ["steel"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


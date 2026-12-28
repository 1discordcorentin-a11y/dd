-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/melo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "melo"
POKEMON.name = "Mélo"
POKEMON.model = "models/aeris/swsh/melo.mdl"
POKEMON.description = "On dit qu’il se déplace à dos d’étoile filante. Il se montre souvent quand on en voit."
POKEMON.tall = 0.3
POKEMON.weight = 3.0
POKEMON.hp = 125
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Étoile"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


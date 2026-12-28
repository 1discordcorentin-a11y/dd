-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/insolourdo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "insolourdo"
POKEMON.name = "Insolourdo"
POKEMON.model = "models/aeris/pokemon/insolourdo/insolourdo.mdl"
POKEMON.description = "Son nid est un véritable labyrinthe qu’il creuse à l’aide de sa queue. Il sait à peine voler."
POKEMON.tall = 1.5
POKEMON.weight = 14.0
POKEMON.hp = 150
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Serpent"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


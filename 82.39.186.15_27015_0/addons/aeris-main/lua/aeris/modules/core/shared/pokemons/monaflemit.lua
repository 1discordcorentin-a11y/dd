-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/monaflemit.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "monaflemit"
POKEMON.name = "Monaflèmit"
POKEMON.model = "models/aeris/pokemon/monaflemit/monaflemit.mdl"
POKEMON.description = "Le Pokémon le plus fainéant du monde. Il s’allonge pour économiser ses forces et contre-attaquer."
POKEMON.tall = 2.0
POKEMON.weight = 130.5
POKEMON.hp = 175
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Fainéant"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


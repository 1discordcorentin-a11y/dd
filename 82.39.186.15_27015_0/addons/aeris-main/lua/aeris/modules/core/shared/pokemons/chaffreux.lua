-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chaffreux.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chaffreux"
POKEMON.name = "Chaffreux"
POKEMON.model = "models/aeris/pokemon/chaffreux/chaffreux.mdl"
POKEMON.description = "Il plaque ses queues contre son dos pour paraître plus grand. Il soutient un regard des heures."
POKEMON.tall = 1.0
POKEMON.weight = 43.8
POKEMON.hp = 136
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Chatigre"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


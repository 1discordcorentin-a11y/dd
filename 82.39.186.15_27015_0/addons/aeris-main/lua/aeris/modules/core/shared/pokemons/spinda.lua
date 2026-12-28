-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/spinda.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "spinda"
POKEMON.name = "Spinda"
POKEMON.model = "models/aeris/pokemon/spinda/spinda.mdl"
POKEMON.description = "Les motifs sur leur fourrure sont propres à chaque Spinda. Son pas chancelant le rend difficile à viser."
POKEMON.tall = 1.1
POKEMON.weight = 5.0
POKEMON.hp = 130
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Panda Tache"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


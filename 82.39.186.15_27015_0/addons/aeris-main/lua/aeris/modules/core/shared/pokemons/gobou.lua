-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gobou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gobou"
POKEMON.name = "Gobou"
POKEMON.model = "models/aeris/pokemon/gobou/gobou.mdl"
POKEMON.description = "Il analyse le courant grâce à la nageoire sur sa tête. Il est assez fort pour soulever des rochers."
POKEMON.tall = 0.4
POKEMON.weight = 7.6
POKEMON.hp = 125
POKEMON.type = "water"
POKEMON.species = "Pokémon Poissonboue"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


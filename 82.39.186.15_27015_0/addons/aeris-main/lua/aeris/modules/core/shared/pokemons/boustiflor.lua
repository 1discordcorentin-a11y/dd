-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/boustiflor.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "boustiflor"
POKEMON.name = "Boustiflor"
POKEMON.model = "models/aeris/pokemon/boustiflor/boustiflor.mdl"
POKEMON.description = "Un Pokémon végétal. Il capture les proies étourdies en les endormant à l’aide d’une poudre toxique."
POKEMON.tall = 1.0
POKEMON.weight = 6.4
POKEMON.hp = 132
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Carnivore"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["fairy"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/magicarpe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "magicarpe"
POKEMON.name = "Magicarpe"
POKEMON.model = "models/aeris/swsh/magicarpe.mdl"
POKEMON.description = "Un vénérable Magicarpe peut franchir une montagne en utilisant Trempette. Mais c’est tout..."
POKEMON.tall = 0.9
POKEMON.weight = 10.0
POKEMON.hp = 110
POKEMON.type = "water"
POKEMON.species = "Pokémon Poisson"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


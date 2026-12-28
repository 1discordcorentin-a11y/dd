-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fulgudog.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fulgudog"
POKEMON.name = "Fulgudog"
POKEMON.model = "models/aeris/swsh/fulgudog.mdl"
POKEMON.description = "Il produit de l’électricité puis la transfère dans ses pattes pour mieux courir. Ainsi, il peut foncer pendant trois jours et trois nuits."
POKEMON.tall = 1.0
POKEMON.weight = 34.0
POKEMON.hp = 134
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Chien"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


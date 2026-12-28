-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/darumacho.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "darumacho"
POKEMON.name = "Darumacho"
POKEMON.model = "models/aeris/swsh/darumacho.mdl"
POKEMON.description = "Il entretient des flammes à 1 400 °C dans son corps. De quoi détruire un camion-benne d’un coup de poing!"
POKEMON.tall = 1.3
POKEMON.weight = 92.9
POKEMON.hp = 152
POKEMON.type = "fire"
POKEMON.species = "Pokémon Enflammé"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["insect"] = true,
    ["steel"] = true,
    ["fire"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


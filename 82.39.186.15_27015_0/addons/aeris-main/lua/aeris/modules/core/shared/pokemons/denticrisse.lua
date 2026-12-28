-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/denticrisse.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "denticrisse"
POKEMON.name = "Denticrisse"
POKEMON.model = "models/aeris/pokemon/denticrisse/denticrisse.mdl"
POKEMON.description = "Lorsqu’il utilise l’appendice sur sa tête pour projeter ses pouvoirs psychiques, il émet un bruit aussi irritant qu’un grincement de dents."
POKEMON.tall = 0.9
POKEMON.weight = 19.0
POKEMON.hp = 134
POKEMON.type = {"water", "psychic"}
POKEMON.species = "Pokémon Grincedent"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["electrik"] = false,
    ["plant"] = false,
    ["psychic"] = true,
    ["ice"] = true,
    ["water"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


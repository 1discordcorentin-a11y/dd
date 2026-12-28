-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rafflesia.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rafflesia"
POKEMON.name = "Rafflesia"
POKEMON.model = "models/aeris/swsh/rafflesia.mdl"
POKEMON.description = "Ses pétales sont les plus grands du monde. Il marche en répandant un pollen extrêmement allergène."
POKEMON.tall = 1.2
POKEMON.weight = 18.6
POKEMON.hp = 138
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Fleur"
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


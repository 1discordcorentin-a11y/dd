-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chetiflor.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chetiflor"
POKEMON.name = "Chétiflor"
POKEMON.model = "models/aeris/pokemon/chetiflor/chetiflor.mdl"
POKEMON.description = "Il préfère les climats chauds et humides. Ses lianes peuvent capturer une proie en un clin d’œil."
POKEMON.tall = 0.7
POKEMON.weight = 4.0
POKEMON.hp = 125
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


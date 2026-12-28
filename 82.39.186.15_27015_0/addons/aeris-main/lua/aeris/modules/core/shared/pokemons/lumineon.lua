-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lumineon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lumineon"
POKEMON.name = "Luminéon"
POKEMON.model = "models/aeris/pokemon/lumineon/lumineon.mdl"
POKEMON.description = "Il vit au plus profond de l’océan. Il attire sa proie en illuminant les motifs de ses quatre nageoires."
POKEMON.tall = 1.2
POKEMON.weight = 24.0
POKEMON.hp = 134
POKEMON.type = "water"
POKEMON.species = "Pokémon Néon"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


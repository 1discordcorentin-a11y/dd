-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/migalos.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "migalos"
POKEMON.name = "Migalos"
POKEMON.model = "models/aeris/pokemon/migalos/migalos.mdl"
POKEMON.description = "Il attache un fil à sa proie avant de la libérer. Il s’en servira pour la retrouver, elle et ses amis."
POKEMON.tall = 1.1
POKEMON.weight = 33.5
POKEMON.hp = 135
POKEMON.type = {"insect", "poison"}
POKEMON.species = "Pokémon Long-Patte"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["rock"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


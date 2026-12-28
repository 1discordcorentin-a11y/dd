-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dardargnan.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dardargnan"
POKEMON.name = "Dardargnan"
POKEMON.model = "models/aeris/pokemon/dardargnan/dardargnan.mdl"
POKEMON.description = "Il virevolte rapidement autour de l’ennemi et frappe de son dard empoisonné avant de décamper."
POKEMON.tall = 1.0
POKEMON.weight = 29.5
POKEMON.hp = 132
POKEMON.type = {"insect", "poison"}
POKEMON.species = "Pokémon Guêpoison"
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


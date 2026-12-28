-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kravarech.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kravarech"
POKEMON.name = "Kravarech"
POKEMON.model = "models/aeris/pokemon/kravarech/kravarech.mdl"
POKEMON.description = "Il asperge tous ceux qui osent pénétrer sur son territoire d’un poison assez corrosif pour dissoudre la coque d’un pétrolier."
POKEMON.tall = 1.8
POKEMON.weight = 81.5
POKEMON.hp = 132
POKEMON.type = {"poison", "dragon"}
POKEMON.species = "Pokémon Simulalgue"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


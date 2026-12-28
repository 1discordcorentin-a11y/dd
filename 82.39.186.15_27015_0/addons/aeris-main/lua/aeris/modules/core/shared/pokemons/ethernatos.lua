-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ethernatos.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ethernatos"
POKEMON.name = "Éthernatos"
POKEMON.model = "models/aeris/swsh/ethernatos.mdl"
POKEMON.description = "Il devient actif en absorbant l’énergie qui émerge du sol de Galar grâce au noyau situé sur sa poitrine."
POKEMON.tall = 20.0
POKEMON.weight = 950.0
POKEMON.hp = 170
POKEMON.type = {"poison", "dragon"}
POKEMON.species = "Pokémon Giga"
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


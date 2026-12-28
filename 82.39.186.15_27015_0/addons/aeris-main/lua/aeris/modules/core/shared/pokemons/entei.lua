-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/entei.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "entei"
POKEMON.name = "Entei"
POKEMON.model = "models/aeris/pokemon/entei/entei.mdl"
POKEMON.description = "On raconte qu’à chaque fois qu’il rugit, un volcan entre en éruption quelque part."
POKEMON.tall = 2.1
POKEMON.weight = 198.0
POKEMON.hp = 158
POKEMON.type = "fire"
POKEMON.species = "Pokémon Volcan"
POKEMON.defenses = {
    ["rock"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["ice"] = true,
    ["steel"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


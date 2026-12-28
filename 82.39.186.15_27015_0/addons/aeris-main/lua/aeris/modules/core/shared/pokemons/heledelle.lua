-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/heledelle.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "heledelle"
POKEMON.name = "Hélédelle"
POKEMON.model = "models/aeris/pokemon/heledelle/heledelle.mdl"
POKEMON.description = "Il vole en cercle en quête d’une proie. Dès qu’il l’a repérée, il fond sur elle en un éclair."
POKEMON.tall = 0.7
POKEMON.weight = 19.8
POKEMON.hp = 130
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Hirondelle"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


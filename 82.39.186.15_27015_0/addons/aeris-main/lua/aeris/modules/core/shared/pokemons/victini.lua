-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/victini.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "victini"
POKEMON.name = "Victini"
POKEMON.model = "models/aeris/pokemon/victini/victini.mdl"
POKEMON.description = "Un Pokémon qui amène la victoire. On dit que les Dresseurs qui le possèdent peuvent gagner n’importe quel combat."
POKEMON.tall = 0.4
POKEMON.weight = 4.0
POKEMON.hp = 150
POKEMON.type = {"psychic", "fire"}
POKEMON.species = "Pokémon Victoire"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["rock"] = false,
    ["water"] = false,
    ["ice"] = true,
    ["steel"] = true,
    ["psychic"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


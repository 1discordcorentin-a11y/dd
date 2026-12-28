-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/leopardus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "leopardus"
POKEMON.name = "Léopardus"
POKEMON.model = "models/aeris/swsh/leopardus.mdl"
POKEMON.description = "Un Pokémon insaisissable. Son style et son pelage magnifique attirent de nombreux Dresseurs."
POKEMON.tall = 1.1
POKEMON.weight = 37.5
POKEMON.hp = 132
POKEMON.type = "dark"
POKEMON.species = "Pokémon Implacable"
POKEMON.defenses = {
    ["fight"] = false,
    ["insect"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


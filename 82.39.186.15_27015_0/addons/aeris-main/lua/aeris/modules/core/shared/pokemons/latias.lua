-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/latias.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "latias"
POKEMON.name = "Latias"
POKEMON.model = "models/aeris/pokemon/latias/latias.mdl"
POKEMON.description = "Son corps est recouvert d’un  duvet qui reflète la lumière et le rend invisible."
POKEMON.tall = 1.4
POKEMON.weight = 40.0
POKEMON.hp = 140
POKEMON.type = {"dragon", "psychic"}
POKEMON.species = "Pokémon Éon"
POKEMON.defenses = {
    ["ice"] = false,
    ["ghost"] = false,
    ["insect"] = false,
    ["dragon"] = false,
    ["psychic"] = true,
    ["fight"] = true,
    ["electrik"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/brasegali.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "brasegali"
POKEMON.name = "Braségali"
POKEMON.model = "models/aeris/pokemon/brasegali/brasegali.mdl"
POKEMON.description = "Des flammes fusent de ses poignets et ses coups brûlent l’ennemi."
POKEMON.tall = 1.9
POKEMON.weight = 52.0
POKEMON.hp = 140
POKEMON.type = {"fire", "fight"}
POKEMON.species = "Pokémon Ardent"
POKEMON.defenses = {
    ["air"] = false,
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["dark"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


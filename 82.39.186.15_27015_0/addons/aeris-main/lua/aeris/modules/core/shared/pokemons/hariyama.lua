-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hariyama.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hariyama"
POKEMON.name = "Hariyama"
POKEMON.model = "models/aeris/pokemon/hariyama/hariyama.mdl"
POKEMON.description = "Il aime mesurer sa force à celle des plus grands Pokémon. Ses coups de paume peuvent projeter un camion."
POKEMON.tall = 2.3
POKEMON.weight = 253.8
POKEMON.hp = 172
POKEMON.type = "fight"
POKEMON.species = "Pokémon Cogneur"
POKEMON.defenses = {
    ["air"] = false,
    ["fairy"] = false,
    ["psychic"] = false,
    ["rock"] = true,
    ["dark"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


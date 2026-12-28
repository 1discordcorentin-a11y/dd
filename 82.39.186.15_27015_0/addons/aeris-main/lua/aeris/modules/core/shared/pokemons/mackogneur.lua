-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mackogneur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mackogneur"
POKEMON.name = "Mackogneur"
POKEMON.model = "models/aeris/swsh/mackogneur.mdl"
POKEMON.description = "La puissance et la rapidité de ses quatre bras puissants font des ravages sur ses adversaires."
POKEMON.tall = 1.6
POKEMON.weight = 130.0
POKEMON.hp = 145
POKEMON.type = "fight"
POKEMON.species = "Pokémon Colosse"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


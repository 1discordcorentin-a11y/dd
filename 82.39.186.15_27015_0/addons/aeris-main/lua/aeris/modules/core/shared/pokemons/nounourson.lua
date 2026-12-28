-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nounourson.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nounourson"
POKEMON.name = "Nounourson"
POKEMON.model = "models/aeris/swsh/nounourson.mdl"
POKEMON.description = "Il est à croquer, sauf lorsqu’il s’énerve et frappe à tout va. Dans ce cas, laissez-le tranquille ou vous finirez à coup sûr dans le décor."
POKEMON.tall = 0.5
POKEMON.weight = 6.8
POKEMON.hp = 135
POKEMON.type = {"neutral", "fight"}
POKEMON.species = "Pokémon Gigoteur"
POKEMON.defenses = {
    ["fight"] = false,
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["ghost"] = true,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


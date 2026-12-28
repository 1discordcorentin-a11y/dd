-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/flobio.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "flobio"
POKEMON.name = "Flobio"
POKEMON.model = "models/aeris/pokemon/flobio/flobio.mdl"
POKEMON.description = "Ses jambes robustes lui donnent un bon appui, même dans la boue. Il dort enfoui dans la saleté."
POKEMON.tall = 0.7
POKEMON.weight = 28.0
POKEMON.hp = 135
POKEMON.type = {"water", "ground"}
POKEMON.species = "Pokémon Poissonboue"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = true,
    ["steel"] = true,
    ["poison"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


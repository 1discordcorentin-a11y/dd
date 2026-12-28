-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/roselia.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "roselia"
POKEMON.name = "Rosélia"
POKEMON.model = "models/aeris/swsh/roselia.mdl"
POKEMON.description = "Plus le Rosélia est en bonne santé et plus son parfum est agréable et relaxant pour son entourage."
POKEMON.tall = 0.3
POKEMON.weight = 2.0
POKEMON.hp = 125
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Épine"
POKEMON.defenses = {
    ["air"] = false,
    ["fire"] = false,
    ["psychic"] = false,
    ["ice"] = false,
    ["fight"] = true,
    ["electrik"] = true,
    ["fairy"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


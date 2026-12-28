-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/courrousinge.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "courrousinge"
POKEMON.name = "Courrousinge"
POKEMON.model = "models/aeris/pokemon/courrousinge/courrousinge.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.2
POKEMON.weight = 56.0
POKEMON.hp = 155
POKEMON.type = {"fight", "ghost"}
POKEMON.species = "Singe Furax"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


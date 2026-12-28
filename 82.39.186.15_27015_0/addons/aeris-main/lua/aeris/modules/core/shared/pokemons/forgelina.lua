-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/forgelina.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "forgelina"
POKEMON.name = "Forgelina"
POKEMON.model = "models/aeris/pokemon/forgelina/forgelina.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.7
POKEMON.weight = 112.8
POKEMON.hp = 142
POKEMON.type = {"fairy", "steel"}
POKEMON.species = "Marteau"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["dragon"] = true,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


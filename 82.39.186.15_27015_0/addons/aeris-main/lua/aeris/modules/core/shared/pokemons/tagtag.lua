-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tagtag.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tagtag"
POKEMON.name = "Tag-Tag"
POKEMON.model = "models/aeris/pokemon/tagtag/tagtag.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.7
POKEMON.weight = 27.2
POKEMON.hp = 132
POKEMON.type = {"poison", "neutral"}
POKEMON.species = "Singe Venin"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["ghost"] = true,
    ["plant"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


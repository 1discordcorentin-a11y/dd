-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rampeailes.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rampeailes"
POKEMON.name = "Rampe-Ailes"
POKEMON.model = "models/aeris/pokemon/rampeailes/rampeailes.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 3.2
POKEMON.weight = 92.0
POKEMON.hp = 142
POKEMON.type = {"insect", "fight"}
POKEMON.species = "Paradoxe"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["fairy"] = false,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


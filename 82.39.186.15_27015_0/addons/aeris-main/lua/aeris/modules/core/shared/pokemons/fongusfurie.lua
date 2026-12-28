-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fongusfurie.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fongusfurie"
POKEMON.name = "Fongus-Furie"
POKEMON.model = "models/aeris/pokemon/fongusfurie/fongusfurie.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.2
POKEMON.weight = 21.0
POKEMON.hp = 156
POKEMON.type = {"plant", "dark"}
POKEMON.species = "Paradoxe"
POKEMON.defenses = {
    ["poison"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["fight"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


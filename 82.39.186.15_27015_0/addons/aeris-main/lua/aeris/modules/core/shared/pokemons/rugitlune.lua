-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rugitlune.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rugitlune"
POKEMON.name = "Rugit-Lune"
POKEMON.model = "models/aeris/pokemon/rugitlune/rugitlune.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.0
POKEMON.weight = 380.0
POKEMON.hp = 152
POKEMON.type = {"dragon", "dark"}
POKEMON.species = "Paradoxe"
POKEMON.defenses = {
    ["fairy"] = false,
    ["ice"] = false,
    ["fight"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["water"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


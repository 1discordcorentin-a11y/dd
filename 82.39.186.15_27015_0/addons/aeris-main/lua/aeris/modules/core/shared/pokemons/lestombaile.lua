-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lestombaile.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lestombaile"
POKEMON.name = "Lestombaile"
POKEMON.model = "models/aeris/pokemon/lestombaile/lestombaile.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.5
POKEMON.weight = 42.9
POKEMON.hp = 135
POKEMON.type = {"air", "dark"}
POKEMON.species = "Délesteur"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["fairy"] = false,
    ["rock"] = false,
    ["psychic"] = true,
    ["ground"] = true,
    ["plant"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


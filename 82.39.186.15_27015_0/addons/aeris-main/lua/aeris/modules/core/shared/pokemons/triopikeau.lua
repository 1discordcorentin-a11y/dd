-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/triopikeau.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "triopikeau"
POKEMON.name = "Triopikeau"
POKEMON.model = "models/aeris/pokemon/triopikeau/triopikeau.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.2
POKEMON.weight = 5.4
POKEMON.hp = 118
POKEMON.type = "water"
POKEMON.species = "Congre"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


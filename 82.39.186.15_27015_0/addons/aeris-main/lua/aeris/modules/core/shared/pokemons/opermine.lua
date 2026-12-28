-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/opermine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "opermine"
POKEMON.name = "Opermine"
POKEMON.model = "models/aeris/swsh/opermine.mdl"
POKEMON.description = "Chaque rocher abrite deux Opermine. S’ils se disputent, l’un d’entre eux part à la recherche d’un nouveau logis."
POKEMON.tall = 0.5
POKEMON.weight = 31.0
POKEMON.hp = 121
POKEMON.type = {"rock", "water"}
POKEMON.species = "Pokémon Bimane"
POKEMON.defenses = {
    ["fight"] = false,
    ["electrik"] = false,
    ["ground"] = false,
    ["plant"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["ice"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


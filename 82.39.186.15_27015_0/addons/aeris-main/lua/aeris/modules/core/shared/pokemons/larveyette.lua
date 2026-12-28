-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/larveyette.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "larveyette"
POKEMON.name = "Larveyette"
POKEMON.model = "models/aeris/pokemon/larveyette/larveyette.mdl"
POKEMON.description = "Quand il éclot, Manternel lui coud son vêtement. Il dort en cachant son visage sous sa capuche."
POKEMON.tall = 0.3
POKEMON.weight = 2.5
POKEMON.hp = 122
POKEMON.type = {"insect", "plant"}
POKEMON.species = "Pokémon Couture"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["fight"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


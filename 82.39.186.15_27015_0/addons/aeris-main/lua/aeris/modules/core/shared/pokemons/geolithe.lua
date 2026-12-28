-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/geolithe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "geolithe"
POKEMON.name = "Géolithe"
POKEMON.model = "models/aeris/swsh/geolithe.mdl"
POKEMON.description = "Quand il est gonflé à bloc, ses cristaux orangés scintillent. Il cherche de l’eau souterraine dans les grottes."
POKEMON.tall = 0.9
POKEMON.weight = 102.0
POKEMON.hp = 135
POKEMON.type = "rock"
POKEMON.species = "Pokémon Minerai"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["steel"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


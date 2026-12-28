-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hachecateur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hachecateur"
POKEMON.name = "Hachécateur"
POKEMON.model = "models/aeris/pokemon/hachecateur/hachecateur.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.8
POKEMON.weight = 89.0
POKEMON.hp = 135
POKEMON.type = {"insect", "rock"}
POKEMON.species = "Pokémon Hache"
POKEMON.defenses = {
    ["steel"] = false,
    ["water"] = false,
    ["rock"] = false,
    ["neutral"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


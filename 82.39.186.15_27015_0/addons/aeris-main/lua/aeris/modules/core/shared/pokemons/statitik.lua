-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/statitik.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "statitik"
POKEMON.name = "Statitik"
POKEMON.model = "models/aeris/swsh/statitik.mdl"
POKEMON.description = "Les Statitik qui vivent en ville ont appris à aspirer le courant depuis les prises électriques des maisons."
POKEMON.tall = 0.1
POKEMON.weight = 0.6
POKEMON.hp = 125
POKEMON.type = {"insect", "electrik"}
POKEMON.species = "Pokémon Crampon"
POKEMON.defenses = {
    ["fire"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["steel"] = true,
    ["electrik"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


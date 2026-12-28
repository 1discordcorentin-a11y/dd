-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/froussardine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "froussardine"
POKEMON.name = "Froussardine"
POKEMON.model = "models/aeris/swsh/froussardine.mdl"
POKEMON.description = "Quand il est dans le pétrin, ses yeux deviennent luisants. Ses semblables accourent alors et forment avec lui un banc de combat."
POKEMON.tall = 0.2
POKEMON.weight = 0.3
POKEMON.hp = 122
POKEMON.type = "water"
POKEMON.species = "Pokémon Minipoisson"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["water"] = true,
    ["steel"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


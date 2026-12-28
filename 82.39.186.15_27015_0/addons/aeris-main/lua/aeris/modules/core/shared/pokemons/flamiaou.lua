-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/flamiaou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "flamiaou"
POKEMON.name = "Flamiaou"
POKEMON.model = "models/aeris/swsh/flamiaou.mdl"
POKEMON.description = "Les poils qu’il avale pendant sa toilette brûlent et forment une flamme dans son ventre. Celle-ci change selon la façon dont il la recrache."
POKEMON.tall = 0.4
POKEMON.weight = 4.3
POKEMON.hp = 122
POKEMON.type = "fire"
POKEMON.species = "Pokémon Chat Feu"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


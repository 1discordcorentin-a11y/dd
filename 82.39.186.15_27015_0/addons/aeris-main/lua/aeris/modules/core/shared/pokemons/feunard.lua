-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/feunard.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "feunard"
POKEMON.name = "Feunard"
POKEMON.model = "models/aeris/swsh/feunard.mdl"
POKEMON.description = "On raconte que ses neuf queues détiennent un pouvoir mystique. Il peut vivre pendant mille ans."
POKEMON.tall = 1.1
POKEMON.weight = 19.9
POKEMON.hp = 136
POKEMON.type = "fire"
POKEMON.species = "Pokémon Renard"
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


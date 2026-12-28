-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/batracne.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "batracne"
POKEMON.name = "Batracné"
POKEMON.model = "models/aeris/swsh/batracne.mdl"
POKEMON.description = "Quand il fait vibrer la bosse sur sa tête, il provoque des ondulations dans l’eau, mais aussi des tremblements de terre."
POKEMON.tall = 0.8
POKEMON.weight = 17.0
POKEMON.hp = 138
POKEMON.type = {"water", "ground"}
POKEMON.species = "Pokémon Vibration"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = true,
    ["steel"] = true,
    ["poison"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


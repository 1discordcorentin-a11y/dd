-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/milobellus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "milobellus"
POKEMON.name = "Milobellus"
POKEMON.model = "models/aeris/swsh/milobellus.mdl"
POKEMON.description = "Ses splendides écailles aux couleurs de l’arc-en-ciel changent de teinte selon l’angle de vue."
POKEMON.tall = 6.2
POKEMON.weight = 162.0
POKEMON.hp = 148
POKEMON.type = "water"
POKEMON.species = "Pokémon Tendre"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


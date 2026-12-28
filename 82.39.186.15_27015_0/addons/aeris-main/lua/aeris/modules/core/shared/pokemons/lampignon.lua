-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lampignon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lampignon"
POKEMON.name = "Lampignon"
POKEMON.model = "models/aeris/swsh/lampignon.mdl"
POKEMON.description = "Il est risqué de s’aventurer la nuit dans un bois peuplé de Lampignon. Attirés par leur lumière envoûtante, certains n’en sont jamais revenus."
POKEMON.tall = 1.0
POKEMON.weight = 11.5
POKEMON.hp = 130
POKEMON.type = {"plant", "fairy"}
POKEMON.species = "Pokémon Luminescent"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


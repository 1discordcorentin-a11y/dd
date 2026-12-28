-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/goupix.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "goupix"
POKEMON.name = "Goupix"
POKEMON.model = "models/aeris/swsh/goupix.mdl"
POKEMON.description = "Il envoie des boules de feu. Avec l’âge, ses six queues en forment de nouvelles."
POKEMON.tall = 0.6
POKEMON.weight = 9.9
POKEMON.hp = 119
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


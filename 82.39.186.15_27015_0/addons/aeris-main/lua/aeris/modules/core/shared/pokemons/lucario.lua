-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lucario.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lucario"
POKEMON.name = "Lucario"
POKEMON.model = "models/aeris/swsh/lucario.mdl"
POKEMON.description = "Un spécimen bien entraîné peut sentir et identifier les émotions de quelqu’un à plus d’un kilomètre."
POKEMON.tall = 1.2
POKEMON.weight = 54.0
POKEMON.hp = 135
POKEMON.type = {"fight", "steel"}
POKEMON.species = "Pokémon Aura"
POKEMON.defenses = {
    ["fire"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["ice"] = true,
    ["neutral"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


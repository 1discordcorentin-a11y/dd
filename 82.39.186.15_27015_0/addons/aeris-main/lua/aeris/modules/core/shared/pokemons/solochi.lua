-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/solochi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "solochi"
POKEMON.name = "Solochi"
POKEMON.model = "models/aeris/swsh/solochi.mdl"
POKEMON.description = "Il mord tout ce qui bouge, et mange tout ce qu’il trouve. Il vaut mieux éviter de s’en approcher."
POKEMON.tall = 0.8
POKEMON.weight = 17.3
POKEMON.hp = 126
POKEMON.type = {"dark", "dragon"}
POKEMON.species = "Pokémon Rude"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["water"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


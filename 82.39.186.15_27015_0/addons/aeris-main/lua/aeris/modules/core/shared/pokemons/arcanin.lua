-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/arcanin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "arcanin"
POKEMON.name = "Arcanin"
POKEMON.model = "models/aeris/swsh/arcanin.mdl"
POKEMON.description = "Son port altier et son attitude fière ont depuis longtemps conquis le cœur des hommes."
POKEMON.tall = 1.9
POKEMON.weight = 155.0
POKEMON.hp = 145
POKEMON.type = "fire"
POKEMON.species = "Pokémon Légendaire"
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


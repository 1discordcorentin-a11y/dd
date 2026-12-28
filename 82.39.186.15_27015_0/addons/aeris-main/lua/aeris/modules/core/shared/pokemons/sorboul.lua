-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sorboul.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sorboul"
POKEMON.name = "Sorboul"
POKEMON.model = "models/aeris/swsh/sorboul.mdl"
POKEMON.description = "Un Pokémon qui vit dans les montagnes enneigées. Il a émigré au sud durant l’ère glaciaire, il y a bien longtemps."
POKEMON.tall = 1.1
POKEMON.weight = 41.0
POKEMON.hp = 126
POKEMON.type = "ice"
POKEMON.species = "Pokémon Grêle"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


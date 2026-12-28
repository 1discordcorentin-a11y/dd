-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/matoufeu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "matoufeu"
POKEMON.name = "Matoufeu"
POKEMON.model = "models/aeris/swsh/matoufeu.mdl"
POKEMON.description = "Il porte à son cou une cloche de feu. Lorsqu’il crache des flammes, cette dernière se met à tinter bruyamment."
POKEMON.tall = 0.7
POKEMON.weight = 25.0
POKEMON.hp = 132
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


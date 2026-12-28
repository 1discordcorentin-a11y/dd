-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/stari.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "stari"
POKEMON.name = "Stari"
POKEMON.model = "models/aeris/pokemon/stari/stari.mdl"
POKEMON.description = "Même amoché, son corps se régénère tant que le noyau rouge est intact. Le noyau s’illumine à minuit."
POKEMON.tall = 0.8
POKEMON.weight = 34.5
POKEMON.hp = 115
POKEMON.type = "water"
POKEMON.species = "Pokémon Étoile"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


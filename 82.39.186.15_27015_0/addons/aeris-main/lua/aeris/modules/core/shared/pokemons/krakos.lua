-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/krakos.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "krakos"
POKEMON.name = "Krakos"
POKEMON.model = "models/aeris/swsh/krakos.mdl"
POKEMON.description = "Son corps est un amas de muscles. La puissance des prises d’étranglement qu’il exécute avec ses tentacules est saisissante."
POKEMON.tall = 1.6
POKEMON.weight = 39.0
POKEMON.hp = 140
POKEMON.type = "fight"
POKEMON.species = "Pokémon Jujitsu"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


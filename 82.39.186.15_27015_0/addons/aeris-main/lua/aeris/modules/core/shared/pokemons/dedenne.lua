-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dedenne.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dedenne"
POKEMON.name = "Dedenne"
POKEMON.model = "models/aeris/pokemon/dedenne/dedenne.mdl"
POKEMON.description = "Ses moustaches lui servent d’antennes, et lui permettent d’envoyer et de recevoir des signaux pour communiquer à distance avec ses congénères."
POKEMON.tall = 0.2
POKEMON.weight = 2.2
POKEMON.hp = 134
POKEMON.type = {"electrik", "fairy"}
POKEMON.species = "Pokémon Antenne"
POKEMON.defenses = {
    ["poison"] = false,
    ["ground"] = false,
    ["dragon"] = true,
    ["air"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


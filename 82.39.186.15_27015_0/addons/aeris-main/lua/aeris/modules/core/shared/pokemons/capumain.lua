-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/capumain.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "capumain"
POKEMON.name = "Capumain"
POKEMON.model = "models/aeris/pokemon/capumain/capumain.mdl"
POKEMON.description = "Sa queue est aussi agile que ses mains. Il vit en haut des grands arbres."
POKEMON.tall = 0.8
POKEMON.weight = 11.5
POKEMON.hp = 128
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Longqueue"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


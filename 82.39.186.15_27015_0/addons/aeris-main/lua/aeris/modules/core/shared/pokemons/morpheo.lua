-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/morpheo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "morpheo"
POKEMON.name = "Morphéo"
POKEMON.model = "models/aeris/pokemon/morpheo/morpheo.mdl"
POKEMON.description = "Son aspect change avec la météo. On a récemment découvert que ses molécules étaient pareilles à l’eau."
POKEMON.tall = 0.3
POKEMON.weight = 0.8
POKEMON.hp = 135
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Climat"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


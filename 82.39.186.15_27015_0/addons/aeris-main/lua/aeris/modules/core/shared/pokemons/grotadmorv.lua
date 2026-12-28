-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grotadmorv.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grotadmorv"
POKEMON.name = "Grotadmorv"
POKEMON.model = "models/aeris/pokemon/grotadmorv/grotadmorv.mdl"
POKEMON.description = "Son corps exsude un fluide toxique qui tue instantanément les plantes et les arbres au contact."
POKEMON.tall = 1.2
POKEMON.weight = 30.0
POKEMON.hp = 152
POKEMON.type = "poison"
POKEMON.species = "Pokémon Dégueu"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


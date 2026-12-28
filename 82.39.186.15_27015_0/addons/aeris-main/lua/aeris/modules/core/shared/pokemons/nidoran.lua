-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nidoran.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nidoran"
POKEMON.name = "Nidoran"
POKEMON.model = "models/aeris/pokemon/nidoran/nidoran.mdl"
POKEMON.description = "Il jauge le terrain en laissant ses oreilles dépasser de l’herbe. Il se défend avec sa corne toxique."
POKEMON.tall = 0.5
POKEMON.weight = 9.0
POKEMON.hp = 123
POKEMON.type = "poison"
POKEMON.species = "Pokémon Vénépic"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


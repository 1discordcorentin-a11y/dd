-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/abo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "abo"
POKEMON.name = "Abo"
POKEMON.model = "models/aeris/pokemon/abo/abo.mdl"
POKEMON.description = "Il se faufile dans l’herbe sans un bruit et frappe dans le dos quand sa proie s’y attend le moins."
POKEMON.tall = 2.0
POKEMON.weight = 6.9
POKEMON.hp = 118
POKEMON.type = "poison"
POKEMON.species = "Pokémon Serpent"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


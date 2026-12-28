-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hypnomade.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hypnomade"
POKEMON.name = "Hypnomade"
POKEMON.model = "models/aeris/pokemon/hypnomade/hypnomade.mdl"
POKEMON.description = "La vue de son pendule oscillant endort en trois secondes, même quand on vient de se réveiller."
POKEMON.tall = 1.6
POKEMON.weight = 75.6
POKEMON.hp = 142
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Hypnose"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


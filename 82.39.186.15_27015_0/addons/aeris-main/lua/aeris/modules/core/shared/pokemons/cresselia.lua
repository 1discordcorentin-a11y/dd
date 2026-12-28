-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cresselia.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cresselia"
POKEMON.name = "Cresselia"
POKEMON.model = "models/aeris/pokemon/cresselia/cresselia.mdl"
POKEMON.description = "Les nuits où le premier croissant de lune est visible, l’arc de sa queue se déploie de façon superbe."
POKEMON.tall = 1.5
POKEMON.weight = 85.6
POKEMON.hp = 160
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Lunaire"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["insect"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


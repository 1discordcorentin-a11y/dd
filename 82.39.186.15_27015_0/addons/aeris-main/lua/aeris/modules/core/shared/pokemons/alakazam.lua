-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/alakazam.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "alakazam"
POKEMON.name = "Alakazam"
POKEMON.model = "models/aeris/pokemon/alakazam/alakazam.mdl"
POKEMON.description = "On dit que les cuillères qu’il tient en permanence ont été créées par la puissance de son esprit."
POKEMON.tall = 1.5
POKEMON.weight = 48.0
POKEMON.hp = 128
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Psy"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["insect"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


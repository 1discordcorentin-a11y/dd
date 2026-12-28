-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/roublenard.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "roublenard"
POKEMON.name = "Roublenard"
POKEMON.model = "models/aeris/swsh/roublenard.mdl"
POKEMON.description = "Il marque sa victime pour la suivre à l’odeur. Sitôt qu’elle est distraite, il s’empresse de lui voler ses biens."
POKEMON.tall = 1.2
POKEMON.weight = 19.9
POKEMON.hp = 135
POKEMON.type = "dark"
POKEMON.species = "Pokémon Renard"
POKEMON.defenses = {
    ["fight"] = false,
    ["insect"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


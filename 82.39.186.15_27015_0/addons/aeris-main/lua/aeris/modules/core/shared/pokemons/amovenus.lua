-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/amovenus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "amovenus"
POKEMON.name = "Amovénus"
POKEMON.model = "models/aeris/pokemon/amovenus/amovenus.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.6
POKEMON.weight = 48.0
POKEMON.hp = 137
POKEMON.type = {"fairy", "air"}
POKEMON.species = "Pokémon Hainamour"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["electrik"] = false,
    ["steel"] = false,
    ["dragon"] = true,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


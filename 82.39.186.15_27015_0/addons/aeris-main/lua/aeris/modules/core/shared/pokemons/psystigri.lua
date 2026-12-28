-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/psystigri.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "psystigri"
POKEMON.name = "Psystigri"
POKEMON.model = "models/aeris/swsh/psystigri.mdl"
POKEMON.description = "Il couvre la source de ses pouvoirs psychiques hors du commun avec ses oreilles afin d’éviter les accidents."
POKEMON.tall = 0.3
POKEMON.weight = 3.5
POKEMON.hp = 131
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Retenue"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


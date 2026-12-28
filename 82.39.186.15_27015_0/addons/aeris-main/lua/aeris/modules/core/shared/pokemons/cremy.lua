-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cremy.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cremy"
POKEMON.name = "Crèmy"
POKEMON.model = "models/aeris/swsh/cremy.mdl"
POKEMON.description = "Son corps de crème s’est composé à partir de particules au parfum sucré flottant dans l’air."
POKEMON.tall = 0.2
POKEMON.weight = 0.3
POKEMON.hp = 122
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Crème"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


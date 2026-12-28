-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/azurill.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "azurill"
POKEMON.name = "Azurill"
POKEMON.model = "models/aeris/pokemon/azurill/azurill.mdl"
POKEMON.description = "Sa queue est plus rebondissante qu’une balle du même nom. C’est aussi une massue très puissante."
POKEMON.tall = 0.2
POKEMON.weight = 2.0
POKEMON.hp = 125
POKEMON.type = {"neutral", "fairy"}
POKEMON.species = "Pokémon Point Polka"
POKEMON.defenses = {
    ["poison"] = false,
    ["steel"] = false,
    ["ghost"] = true,
    ["dragon"] = true,
    ["dark"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


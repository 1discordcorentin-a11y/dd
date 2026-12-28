-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/paragruel.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "paragruel"
POKEMON.name = "Paragruel"
POKEMON.model = "models/aeris/pokemon/paragruel/paragruel.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 3.0
POKEMON.weight = 110.0
POKEMON.hp = 160
POKEMON.type = {"water", "ghost"}
POKEMON.species = "Pokémon Poissigrand"
POKEMON.defenses = {
    ["ghost"] = false,
    ["plant"] = false,
    ["dark"] = false,
    ["electrik"] = false,
    ["neutral"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chrysacier.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chrysacier"
POKEMON.name = "Chrysacier"
POKEMON.model = "models/aeris/swsh/chrysacier.mdl"
POKEMON.description = "Son corps frêle est protégé par sa carapace d’acier. Il encaisse les coups durs en attendant d’évoluer."
POKEMON.tall = 0.7
POKEMON.weight = 9.9
POKEMON.hp = 125
POKEMON.type = "insect"
POKEMON.species = "Pokémon Cocon"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


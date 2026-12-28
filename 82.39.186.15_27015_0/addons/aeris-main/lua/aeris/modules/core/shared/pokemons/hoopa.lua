-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hoopa.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hoopa"
POKEMON.name = "Hoopa"
POKEMON.model = "models/aeris/pokemon/hoopa/hoopa.mdl"
POKEMON.description = "Ce fauteur de troubles est doté d’anneaux qui déforment l’espace et lui permettent d’expédier au loin n’importe quel objet."
POKEMON.tall = 0.5
POKEMON.weight = 9.0
POKEMON.hp = 140
POKEMON.type = {"psychic", "ghost"}
POKEMON.species = "Pokémon Chenapan"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


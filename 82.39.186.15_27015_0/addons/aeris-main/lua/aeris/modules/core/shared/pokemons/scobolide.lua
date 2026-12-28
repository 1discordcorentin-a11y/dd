-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/scobolide.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "scobolide"
POKEMON.name = "Scobolide"
POKEMON.model = "models/aeris/pokemon/scobolide/scobolide.mdl"
POKEMON.description = "Protégé par sa solide carapace, il fonce sur ses ennemis en roulant comme un pneu."
POKEMON.tall = 1.2
POKEMON.weight = 58.5
POKEMON.hp = 120
POKEMON.type = {"insect", "poison"}
POKEMON.species = "Pokémon Coconplopode"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["rock"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


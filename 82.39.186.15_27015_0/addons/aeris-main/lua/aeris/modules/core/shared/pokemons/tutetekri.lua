-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tutetekri.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tutetekri"
POKEMON.name = "Tutétékri"
POKEMON.model = "models/aeris/swsh/tutetekri.mdl"
POKEMON.description = "Les motifs antiques qui ont été gravés en y incorporant une puissante malédiction ont aspiré l’âme de Tutafeh avant de prendre vie."
POKEMON.tall = 1.6
POKEMON.weight = 66.6
POKEMON.hp = 129
POKEMON.type = {"ground", "ghost"}
POKEMON.species = "Pokémon Rancune"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["water"] = false,
    ["plant"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["electrik"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


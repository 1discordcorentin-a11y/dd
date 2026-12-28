-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dimocles.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dimocles"
POKEMON.name = "Dimoclès"
POKEMON.model = "models/aeris/swsh/dimocles.mdl"
POKEMON.description = "En évoluant, Monorpale se divise en deux épées qui communiquent par télépathie pour mieux découper leur adversaire en morceaux."
POKEMON.tall = 0.8
POKEMON.weight = 4.5
POKEMON.hp = 130
POKEMON.type = {"steel", "ghost"}
POKEMON.species = "Pokémon Glaive"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/clic.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "clic"
POKEMON.name = "Clic"
POKEMON.model = "models/aeris/swsh/clic.mdl"
POKEMON.description = "Ils communiquent entre eux en changeant leur sens de rotation. Plus ils sont en colère, plus ils tournent vite."
POKEMON.tall = 0.6
POKEMON.weight = 51.0
POKEMON.hp = 130
POKEMON.type = "steel"
POKEMON.species = "Pokémon Engrenage"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


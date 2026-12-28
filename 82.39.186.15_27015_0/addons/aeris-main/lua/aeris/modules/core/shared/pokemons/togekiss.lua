-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/togekiss.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "togekiss"
POKEMON.name = "Togekiss"
POKEMON.model = "models/aeris/swsh/togekiss.mdl"
POKEMON.description = "Il apprécie particulièrement les gens qui respectent les autres et évitent les conflits inutiles."
POKEMON.tall = 1.5
POKEMON.weight = 38.0
POKEMON.hp = 142
POKEMON.type = {"fairy", "air"}
POKEMON.species = "Pokémon Célébration"
POKEMON.defenses = {
    ["ice"] = false,
    ["poison"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["dragon"] = true,
    ["ground"] = true,
    ["plant"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


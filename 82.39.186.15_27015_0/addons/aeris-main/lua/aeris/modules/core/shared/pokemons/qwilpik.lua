-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/qwilpik.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "qwilpik"
POKEMON.name = "Qwilpik"
POKEMON.model = "models/aeris/pokemon/qwilpik/qwilpik.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.5
POKEMON.weight = 60.5
POKEMON.hp = 142
POKEMON.type = {"dark", "poison"}
POKEMON.species = "Pokémon Épineux"
POKEMON.defenses = {
    ["ground"] = false,
    ["psychic"] = true,
    ["plant"] = true,
    ["poison"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


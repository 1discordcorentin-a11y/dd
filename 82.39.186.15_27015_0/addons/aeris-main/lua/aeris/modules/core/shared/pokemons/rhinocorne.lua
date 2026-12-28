-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rhinocorne.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rhinocorne"
POKEMON.name = "Rhinocorne"
POKEMON.model = "models/aeris/swsh/rhinocorne.mdl"
POKEMON.description = "Ses puissantes charges pourraient démolir n’importe quel bâtiment. Dommage qu’il soit stupide."
POKEMON.tall = 1.0
POKEMON.weight = 115.0
POKEMON.hp = 140
POKEMON.type = {"ground", "rock"}
POKEMON.species = "Pokémon Piquant"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["neutral"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


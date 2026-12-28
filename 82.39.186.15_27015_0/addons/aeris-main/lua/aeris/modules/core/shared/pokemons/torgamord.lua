-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/torgamord.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "torgamord"
POKEMON.name = "Torgamord"
POKEMON.model = "models/aeris/swsh/torgamord.mdl"
POKEMON.description = "De nature très violente, il mord fermement ses proies avec sa mâchoire, assez puissante pour broyer une barre de fer."
POKEMON.tall = 1.0
POKEMON.weight = 115.5
POKEMON.hp = 145
POKEMON.type = {"water", "rock"}
POKEMON.species = "Pokémon Morsure"
POKEMON.defenses = {
    ["plant"] = false,
    ["ground"] = false,
    ["fight"] = false,
    ["electrik"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["ice"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


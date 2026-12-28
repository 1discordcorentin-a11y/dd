-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mysdibule.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mysdibule"
POKEMON.name = "Mysdibule"
POKEMON.model = "models/aeris/swsh/mysdibule.mdl"
POKEMON.description = "Ses cornes forment une grande mâchoire attachée à sa tête. Elle peut broyer des barres de fer."
POKEMON.tall = 0.6
POKEMON.weight = 11.5
POKEMON.hp = 125
POKEMON.type = {"steel", "fairy"}
POKEMON.species = "Pokémon Trompeur"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["dragon"] = true,
    ["fairy"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


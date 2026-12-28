-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/wailord.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "wailord"
POKEMON.name = "Wailord"
POKEMON.model = "models/aeris/swsh/wailord.mdl"
POKEMON.description = "Le plus grand des Pokémon. Il peut plonger à une profondeur de  3 000 m en retenant son souffle."
POKEMON.tall = 14.5
POKEMON.weight = 398.0
POKEMON.hp = 185
POKEMON.type = "water"
POKEMON.species = "Pokémon Cachabouée"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/triopikeur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "triopikeur"
POKEMON.name = "Triopikeur"
POKEMON.model = "models/aeris/swsh/triopikeur.mdl"
POKEMON.description = "Ses trois têtes creusent le sol à tour de rôle. Il peut atteindre des profondeurs de 100 kilomètres."
POKEMON.tall = 0.7
POKEMON.weight = 33.3
POKEMON.hp = 118
POKEMON.type = "ground"
POKEMON.species = "Pokémon Taupe"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


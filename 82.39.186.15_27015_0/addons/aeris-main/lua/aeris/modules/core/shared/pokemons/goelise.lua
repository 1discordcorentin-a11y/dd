-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/goelise.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "goelise"
POKEMON.name = "Goélise"
POKEMON.model = "models/aeris/swsh/goelise.mdl"
POKEMON.description = "Il utilise les courants ascendants pour planer en altitude. Son bec lui sert à transporter la nourriture."
POKEMON.tall = 0.6
POKEMON.weight = 9.5
POKEMON.hp = 120
POKEMON.type = {"water", "air"}
POKEMON.species = "Pokémon Mouette"
POKEMON.defenses = {
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


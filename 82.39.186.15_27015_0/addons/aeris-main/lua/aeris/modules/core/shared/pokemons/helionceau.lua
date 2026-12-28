-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/helionceau.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "helionceau"
POKEMON.name = "Hélionceau"
POKEMON.model = "models/aeris/pokemon/helionceau/helionceau.mdl"
POKEMON.description = "Plus l’adversaire auquel il est confronté est fort, plus la température de sa crinière augmente, l’énergie générée se diffusant alors dans tout son corps."
POKEMON.tall = 0.6
POKEMON.weight = 13.5
POKEMON.hp = 131
POKEMON.type = {"fire", "neutral"}
POKEMON.species = "Pokémon Lionceau"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["ghost"] = true,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


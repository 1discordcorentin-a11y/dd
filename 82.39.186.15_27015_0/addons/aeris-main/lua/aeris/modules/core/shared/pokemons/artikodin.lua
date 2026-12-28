-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/artikodin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "artikodin"
POKEMON.name = "Artikodin"
POKEMON.model = "models/aeris/pokemon/artikodin/artikodin.mdl"
POKEMON.description = "Un Pokémon Oiseau légendaire. Il peut provoquer des blizzards en gelant l’humidité de l’air."
POKEMON.tall = 1.7
POKEMON.weight = 55.4
POKEMON.hp = 145
POKEMON.type = {"ice", "air"}
POKEMON.species = "Pokémon Glaciaire"
POKEMON.defenses = {
    ["steel"] = false,
    ["electrik"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


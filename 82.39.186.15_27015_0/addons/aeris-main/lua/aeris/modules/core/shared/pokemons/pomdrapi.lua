-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pomdrapi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pomdrapi"
POKEMON.name = "Pomdrapi"
POKEMON.model = "models/aeris/swsh/pomdrapi.mdl"
POKEMON.description = "Il a évolué après avoir mangé une pomme acide. Il concentre dans ses joues un liquide si corrosif qu’il peut provoquer des brûlures."
POKEMON.tall = 0.3
POKEMON.weight = 1.0
POKEMON.hp = 135
POKEMON.type = {"plant", "dragon"}
POKEMON.species = "Pokémon Ailes Pomme"
POKEMON.defenses = {
    ["poison"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


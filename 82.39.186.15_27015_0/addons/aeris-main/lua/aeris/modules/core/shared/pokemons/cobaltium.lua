-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cobaltium.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cobaltium"
POKEMON.name = "Cobaltium"
POKEMON.model = "models/aeris/swsh/cobaltium.mdl"
POKEMON.description = "Un Pokémon légendaire qui a combattu les humains pour protéger les Pokémon. Il est d’un naturel calme et posé."
POKEMON.tall = 2.1
POKEMON.weight = 250.0
POKEMON.hp = 146
POKEMON.type = {"steel", "fight"}
POKEMON.species = "Pokémon Cœur de Fer"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["dark"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


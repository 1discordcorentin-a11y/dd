-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/etouraptor.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "etouraptor"
POKEMON.name = "Étouraptor"
POKEMON.model = "models/aeris/pokemon/etouraptor/etouraptor.mdl"
POKEMON.description = "Il combattra sans relâche, même blessé. Il prend grand soin de sa mèche."
POKEMON.tall = 1.2
POKEMON.weight = 24.9
POKEMON.hp = 142
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Rapace"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


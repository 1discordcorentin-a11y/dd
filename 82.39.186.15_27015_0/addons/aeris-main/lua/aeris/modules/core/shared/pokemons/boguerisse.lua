-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/boguerisse.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "boguerisse"
POKEMON.name = "Boguérisse"
POKEMON.model = "models/aeris/pokemon/boguerisse/boguerisse.mdl"
POKEMON.description = "La carapace qui recouvre son corps le protège des attaques adverses, et ses piquants lui permettent de contre-attaquer."
POKEMON.tall = 0.7
POKEMON.weight = 29.0
POKEMON.hp = 130
POKEMON.type = "plant"
POKEMON.species = "Pokémon Épinarmure"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


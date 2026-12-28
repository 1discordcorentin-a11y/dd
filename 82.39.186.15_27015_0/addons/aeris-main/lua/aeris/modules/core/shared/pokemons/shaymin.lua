-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/shaymin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "shaymin"
POKEMON.name = "Shaymin"
POKEMON.model = "models/aeris/pokemon/shaymin/shaymin.mdl"
POKEMON.description = "Les fleurs qui couvrent son corps s’ouvrent quand il est câliné avec amour et perçoit de la gratitude."
POKEMON.tall = 0.2
POKEMON.weight = 2.1
POKEMON.hp = 150
POKEMON.type = "plant"
POKEMON.species = "Pokémon Gratitude"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["poison"] = false,
    ["insect"] = false,
    ["plant"] = true,
    ["electrik"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


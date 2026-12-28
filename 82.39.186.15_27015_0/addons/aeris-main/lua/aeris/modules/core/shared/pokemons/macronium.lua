-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/macronium.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "macronium"
POKEMON.name = "Macronium"
POKEMON.model = "models/aeris/pokemon/macronium/macronium.mdl"
POKEMON.description = "Le collier de bourgeons à son cou répand un arôme épicé qui vous donne du tonus."
POKEMON.tall = 1.2
POKEMON.weight = 15.8
POKEMON.hp = 130
POKEMON.type = "plant"
POKEMON.species = "Pokémon Feuille"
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


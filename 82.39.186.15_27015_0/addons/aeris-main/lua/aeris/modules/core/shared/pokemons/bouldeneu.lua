-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bouldeneu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bouldeneu"
POKEMON.name = "Bouldeneu"
POKEMON.model = "models/aeris/pokemon/bouldeneu/bouldeneu.mdl"
POKEMON.description = "Ses bras sont en fait des plantes qui s’attachent à tout ce qu’elles touchent et peuvent repousser."
POKEMON.tall = 2.0
POKEMON.weight = 128.6
POKEMON.hp = 150
POKEMON.type = "plant"
POKEMON.species = "Pokémon Vigne"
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


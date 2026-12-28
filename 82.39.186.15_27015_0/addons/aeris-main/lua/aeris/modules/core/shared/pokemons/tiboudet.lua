-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tiboudet.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tiboudet"
POKEMON.name = "Tiboudet"
POKEMON.model = "models/aeris/swsh/tiboudet.mdl"
POKEMON.description = "La boue qui lui colle aux pattes lui sert de semelle antidérapante. Il peut ainsi courir à toute allure avec vigueur et assurance."
POKEMON.tall = 1.0
POKEMON.weight = 110.0
POKEMON.hp = 135
POKEMON.type = "ground"
POKEMON.species = "Pokémon Âne"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


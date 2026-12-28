-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kraknoix.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kraknoix"
POKEMON.name = "Kraknoix"
POKEMON.model = "models/aeris/swsh/kraknoix.mdl"
POKEMON.description = "Il creuse un trou conique dans le sable du désert et se terre en attendant qu’une proie trébuche."
POKEMON.tall = 0.7
POKEMON.weight = 15.0
POKEMON.hp = 122
POKEMON.type = "ground"
POKEMON.species = "Pokémon Piégeur"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


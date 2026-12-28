-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bourrinos.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bourrinos"
POKEMON.name = "Bourrinos"
POKEMON.model = "models/aeris/swsh/bourrinos.mdl"
POKEMON.description = "Une fois sèche, la boue qu’il crache reste solide même sous le vent et la pluie. Elle était autrefois très utilisée dans les revêtements muraux."
POKEMON.tall = 2.5
POKEMON.weight = 920.0
POKEMON.hp = 150
POKEMON.type = "ground"
POKEMON.species = "Pokémon Cheval Trait"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


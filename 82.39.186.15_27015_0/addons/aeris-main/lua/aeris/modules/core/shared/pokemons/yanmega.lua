-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/yanmega.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "yanmega"
POKEMON.name = "Yanmega"
POKEMON.model = "models/aeris/pokemon/yanmega/yanmega.mdl"
POKEMON.description = "Doté de mandibules à la force colossale, il excelle pour mordre ses ennemis en plein vol."
POKEMON.tall = 1.9
POKEMON.weight = 51.5
POKEMON.hp = 143
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon Libellogre"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


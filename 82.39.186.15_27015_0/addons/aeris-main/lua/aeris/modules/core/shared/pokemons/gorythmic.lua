-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gorythmic.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gorythmic"
POKEMON.name = "Gorythmic"
POKEMON.model = "models/aeris/pokemon/gorythmic/gorythmic.mdl"
POKEMON.description = "Il contrôle le pouvoir de sa souche singulière en tapant en rythme dessus. Il se bat en manipulant des racines."
POKEMON.tall = 2.1
POKEMON.weight = 90.0
POKEMON.hp = 150
POKEMON.type = "plant"
POKEMON.species = "Pokémon Batteur"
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


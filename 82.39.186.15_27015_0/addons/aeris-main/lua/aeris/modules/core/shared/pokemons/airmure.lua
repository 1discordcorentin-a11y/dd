-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/airmure.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "airmure"
POKEMON.name = "Airmure"
POKEMON.model = "models/aeris/pokemon/airmure/airmure.mdl"
POKEMON.description = "Son corps est prisonnier d’une armure dure comme l’acier, mais il vole à plus de 300 km/h."
POKEMON.tall = 1.7
POKEMON.weight = 50.5
POKEMON.hp = 132
POKEMON.type = {"steel", "air"}
POKEMON.species = "Pokémon Armoiseau"
POKEMON.defenses = {
    ["fire"] = false,
    ["electrik"] = false,
    ["poison"] = true,
    ["ground"] = true,
    ["air"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


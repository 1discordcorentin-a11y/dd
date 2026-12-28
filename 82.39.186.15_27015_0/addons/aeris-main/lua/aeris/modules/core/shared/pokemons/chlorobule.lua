-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chlorobule.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chlorobule"
POKEMON.name = "Chlorobule"
POKEMON.model = "models/aeris/pokemon/chlorobule/chlorobule.mdl"
POKEMON.description = "Les feuilles sur sa tête sont très amères, mais elles remettent d’aplomb les corps les plus éreintés."
POKEMON.tall = 0.5
POKEMON.weight = 6.6
POKEMON.hp = 122
POKEMON.type = "plant"
POKEMON.species = "Pokémon Racine"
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


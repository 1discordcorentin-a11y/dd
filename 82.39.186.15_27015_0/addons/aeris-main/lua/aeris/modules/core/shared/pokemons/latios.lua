-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/latios.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "latios"
POKEMON.name = "Latios"
POKEMON.model = "models/aeris/pokemon/latios/latios.mdl"
POKEMON.description = "Un Pokémon très intelligent. Il peut voler plus vite qu’un avion à réaction en repliant ses ailes."
POKEMON.tall = 2.0
POKEMON.weight = 60.0
POKEMON.hp = 140
POKEMON.type = {"dragon", "psychic"}
POKEMON.species = "Pokémon Éon"
POKEMON.defenses = {
    ["ice"] = false,
    ["ghost"] = false,
    ["insect"] = false,
    ["dragon"] = false,
    ["psychic"] = true,
    ["fight"] = true,
    ["electrik"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


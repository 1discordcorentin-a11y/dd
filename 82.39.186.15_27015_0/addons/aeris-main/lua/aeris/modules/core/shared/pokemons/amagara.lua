-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/amagara.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "amagara"
POKEMON.name = "Amagara"
POKEMON.model = "models/aeris/pokemon/amagara/amagara.mdl"
POKEMON.description = "Pokémon ancien, ramené à la vie après la découverte d’une partie de son corps conservée dans la glace pendant 100 millions d’années."
POKEMON.tall = 1.3
POKEMON.weight = 25.2
POKEMON.hp = 138
POKEMON.type = {"rock", "ice"}
POKEMON.species = "Pokémon Toundra"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["steel"] = false,
    ["ice"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


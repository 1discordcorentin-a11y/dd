-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mamanbo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mamanbo"
POKEMON.name = "Mamanbo"
POKEMON.model = "models/aeris/pokemon/mamanbo/mamanbo.mdl"
POKEMON.description = "La membrane spéciale qui entoure son corps a la capacité de guérir les blessures."
POKEMON.tall = 1.2
POKEMON.weight = 31.6
POKEMON.hp = 182
POKEMON.type = "water"
POKEMON.species = "Pokémon Soigneur"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tropius.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tropius"
POKEMON.name = "Tropius"
POKEMON.model = "models/aeris/pokemon/tropius/tropius.mdl"
POKEMON.description = "À force de toujours manger le même fruit succulent, il en pousse à la base de son cou."
POKEMON.tall = 2.0
POKEMON.weight = 100.0
POKEMON.hp = 150
POKEMON.type = {"plant", "air"}
POKEMON.species = "Pokémon Fruit"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["poison"] = false,
    ["fire"] = false,
    ["ground"] = true,
    ["water"] = true,
    ["fight"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


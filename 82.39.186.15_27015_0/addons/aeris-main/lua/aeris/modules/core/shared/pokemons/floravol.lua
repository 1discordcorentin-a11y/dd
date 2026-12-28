-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/floravol.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "floravol"
POKEMON.name = "Floravol"
POKEMON.model = "models/aeris/pokemon/floravol/floravol.mdl"
POKEMON.description = "Il fleurit lorsque les températures remontent. Il flotte dans le ciel pour absorber les rayons du soleil."
POKEMON.tall = 0.6
POKEMON.weight = 1.0
POKEMON.hp = 128
POKEMON.type = {"plant", "air"}
POKEMON.species = "Pokémon Pissenlit"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["ground"] = true,
    ["plant"] = true,
    ["water"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


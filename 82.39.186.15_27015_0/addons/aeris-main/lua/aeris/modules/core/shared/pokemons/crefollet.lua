-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crefollet.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crefollet"
POKEMON.name = "Créfollet"
POKEMON.model = "models/aeris/pokemon/crefollet/crefollet.mdl"
POKEMON.description = "Quand il prit son envol, les hommes apprirent à ressentir la joie et la peine. L’émotion était née."
POKEMON.tall = 0.3
POKEMON.weight = 0.3
POKEMON.hp = 140
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Émotion"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


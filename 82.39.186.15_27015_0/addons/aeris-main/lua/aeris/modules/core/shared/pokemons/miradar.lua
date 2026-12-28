-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/miradar.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "miradar"
POKEMON.name = "Miradar"
POKEMON.model = "models/aeris/pokemon/miradar/miradar.mdl"
POKEMON.description = "Il attaque en crachant les graines des Baies qu’il accumule dans ses bajoues. S’il voit un ennemi, il dresse la queue."
POKEMON.tall = 1.1
POKEMON.weight = 27.0
POKEMON.hp = 130
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Vigilant"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


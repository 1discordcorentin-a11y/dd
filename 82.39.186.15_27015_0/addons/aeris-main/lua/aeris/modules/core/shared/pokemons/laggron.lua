-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/laggron.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "laggron"
POKEMON.name = "Laggron"
POKEMON.model = "models/aeris/pokemon/laggron/laggron.mdl"
POKEMON.description = "Il peut traîner un grand bateau en nageant. Il assomme l’ennemi d’un grand coup de ses bras épais."
POKEMON.tall = 1.5
POKEMON.weight = 81.9
POKEMON.hp = 150
POKEMON.type = {"water", "ground"}
POKEMON.species = "Pokémon Poissonboue"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = true,
    ["steel"] = true,
    ["poison"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


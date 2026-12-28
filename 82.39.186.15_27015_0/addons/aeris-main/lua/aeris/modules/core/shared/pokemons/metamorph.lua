-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/metamorph.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "metamorph"
POKEMON.name = "Métamorph"
POKEMON.model = "models/aeris/swsh/metamorph.mdl"
POKEMON.description = "Il a la capacité de modifier sa structure cellulaire pour prendre l’apparence de ce qu’il voit."
POKEMON.tall = 0.3
POKEMON.weight = 4.0
POKEMON.hp = 124
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Morphing"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/flambino.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "flambino"
POKEMON.name = "Flambino"
POKEMON.model = "models/aeris/swsh/flambino.mdl"
POKEMON.description = "Il court pour augmenter sa température et faire circuler l’énergie incandescente dans son corps. Il peut ainsi déployer toute sa puissance."
POKEMON.tall = 0.3
POKEMON.weight = 4.5
POKEMON.hp = 125
POKEMON.type = "fire"
POKEMON.species = "Pokémon Lapin"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/goupilou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "goupilou"
POKEMON.name = "Goupilou"
POKEMON.model = "models/aeris/swsh/goupilou.mdl"
POKEMON.description = "Il vit en subtilisant la nourriture des autres Pokémon. Grâce à ses coussinets moelleux, il ne fait aucun bruit quand il marche."
POKEMON.tall = 0.6
POKEMON.weight = 8.9
POKEMON.hp = 120
POKEMON.type = "dark"
POKEMON.species = "Pokémon Renard"
POKEMON.defenses = {
    ["fight"] = false,
    ["insect"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


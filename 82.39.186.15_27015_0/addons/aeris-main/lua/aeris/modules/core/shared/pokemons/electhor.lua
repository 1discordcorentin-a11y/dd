-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/electhor.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "electhor"
POKEMON.name = "Électhor"
POKEMON.model = "models/aeris/pokemon/electhor/electhor.mdl"
POKEMON.description = "Un Pokémon Oiseau légendaire dont on dit qu’il vit dans les nuages d’orage. Il contrôle la foudre."
POKEMON.tall = 1.6
POKEMON.weight = 52.6
POKEMON.hp = 145
POKEMON.type = {"electrik", "air"}
POKEMON.species = "Pokémon Électrique"
POKEMON.defenses = {
    ["ice"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


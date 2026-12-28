-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rattatac.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rattatac"
POKEMON.name = "Rattatac"
POKEMON.model = "models/aeris/pokemon/rattatac/rattatac.mdl"
POKEMON.description = "Ses pattes arrière lui permettent de traverser les rivières. Il est toujours en quête de nourriture."
POKEMON.tall = 0.7
POKEMON.weight = 18.5
POKEMON.hp = 128
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Souris"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


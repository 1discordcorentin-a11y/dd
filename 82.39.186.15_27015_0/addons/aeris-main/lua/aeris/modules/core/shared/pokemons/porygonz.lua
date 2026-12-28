-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/porygonz.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "porygonz"
POKEMON.name = "Porygon-Z"
POKEMON.model = "models/aeris/pokemon/porygonz/porygonz.mdl"
POKEMON.description = "Il a été modifié pour être capable de travailler dans des dimensions parallèles, mais c’est un échec."
POKEMON.tall = 0.9
POKEMON.weight = 34.0
POKEMON.hp = 142
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Virtuel"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


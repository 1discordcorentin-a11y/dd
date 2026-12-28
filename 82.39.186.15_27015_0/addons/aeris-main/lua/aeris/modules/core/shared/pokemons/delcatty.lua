-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/delcatty.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "delcatty"
POKEMON.name = "Delcatty"
POKEMON.model = "models/aeris/pokemon/delcatty/delcatty.mdl"
POKEMON.description = "Les femmes Dresseurs raffolent de sa sublime fourrure. Il ne possède pas de nid."
POKEMON.tall = 1.1
POKEMON.weight = 32.6
POKEMON.hp = 135
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Guindé"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


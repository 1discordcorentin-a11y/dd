-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/racaillou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "racaillou"
POKEMON.name = "Racaillou"
POKEMON.model = "models/aeris/pokemon/racaillou/racaillou.mdl"
POKEMON.description = "Au repos, rien ne le distingue d’un vulgaire caillou. Malheur à ceux qui lui marchent dessus par mégarde!"
POKEMON.tall = 0.4
POKEMON.weight = 20.0
POKEMON.hp = 120
POKEMON.type = {"rock", "ground"}
POKEMON.species = "Pokémon Roche"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["ground"] = false,
    ["electrik"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


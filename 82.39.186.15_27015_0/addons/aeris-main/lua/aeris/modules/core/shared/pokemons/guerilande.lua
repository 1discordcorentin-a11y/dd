-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/guerilande.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "guerilande"
POKEMON.name = "Guérilande"
POKEMON.model = "models/aeris/pokemon/guerilande/guerilande.mdl"
POKEMON.description = "Sa liane gluante diffuse des nutriments dans les fleurs qu’elle happe. Ces dernières dégagent alors un léger parfum."
POKEMON.tall = 0.1
POKEMON.weight = 0.3
POKEMON.hp = 126
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Tressefleur"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


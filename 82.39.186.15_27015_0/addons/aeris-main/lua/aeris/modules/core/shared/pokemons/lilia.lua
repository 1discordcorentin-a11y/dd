-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lilia.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lilia"
POKEMON.name = "Lilia"
POKEMON.model = "models/aeris/pokemon/lilia/lilia.mdl"
POKEMON.description = "Il vivait au fond de la mer il y a 100 millions d’années. La science a permis de le ressusciter."
POKEMON.tall = 1.0
POKEMON.weight = 23.8
POKEMON.hp = 133
POKEMON.type = {"rock", "plant"}
POKEMON.species = "Pokémon Lis d’Eau"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["insect"] = false,
    ["ice"] = false,
    ["neutral"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


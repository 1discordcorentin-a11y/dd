-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/picassaut.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "picassaut"
POKEMON.name = "Picassaut"
POKEMON.model = "models/aeris/pokemon/picassaut/picassaut.mdl"
POKEMON.description = "Il creuse les arbres à raison de seize coups de bec par seconde. Le trou creusé lui sert ensuite à stocker des provisions ou à faire son nid."
POKEMON.tall = 0.3
POKEMON.weight = 1.2
POKEMON.hp = 118
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Pivert"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


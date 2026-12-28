-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lombre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lombre"
POKEMON.name = "Lombre"
POKEMON.model = "models/aeris/swsh/lombre.mdl"
POKEMON.description = "C’est un mauvais plaisantin. Quand il repère un pêcheur, il tire sur sa ligne pour le déranger."
POKEMON.tall = 1.2
POKEMON.weight = 32.5
POKEMON.hp = 130
POKEMON.type = {"water", "plant"}
POKEMON.species = "Pokémon Jovial"
POKEMON.defenses = {
    ["air"] = false,
    ["poison"] = false,
    ["insect"] = false,
    ["water"] = true,
    ["ground"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


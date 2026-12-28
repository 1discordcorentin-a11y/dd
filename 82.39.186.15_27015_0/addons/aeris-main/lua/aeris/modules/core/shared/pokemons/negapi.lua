-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/negapi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "negapi"
POKEMON.name = "Négapi"
POKEMON.model = "models/aeris/pokemon/negapi/negapi.mdl"
POKEMON.description = "Il encourage ses amis. Son corps produit plus d’étincelles quand il est en mauvaise posture."
POKEMON.tall = 0.4
POKEMON.weight = 4.2
POKEMON.hp = 130
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Acclameur"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


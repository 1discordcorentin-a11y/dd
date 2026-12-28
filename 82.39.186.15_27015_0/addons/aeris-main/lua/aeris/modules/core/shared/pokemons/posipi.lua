-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/posipi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "posipi"
POKEMON.name = "Posipi"
POKEMON.model = "models/aeris/pokemon/posipi/posipi.mdl"
POKEMON.description = "Il absorbe l’énergie des poteaux électriques et encourage ses amis avec des pompons d’étincelles."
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


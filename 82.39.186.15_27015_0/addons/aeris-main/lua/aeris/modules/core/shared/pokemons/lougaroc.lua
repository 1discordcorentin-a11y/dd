-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lougaroc.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lougaroc"
POKEMON.name = "Lougaroc"
POKEMON.model = "models/aeris/pokemon/lougaroc/lougaroc.mdl"
POKEMON.description = "Il fait tourner en bourrique ses ennemis à cause de sa vitesse. Outre ses crocs et ses griffes, il peut compter sur le roc acéré de sa crinière."
POKEMON.tall = 0.8
POKEMON.weight = 25.0
POKEMON.hp = 138
POKEMON.type = "rock"
POKEMON.species = "Pokémon Loup"
POKEMON.defenses = {
    ["steel"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["plant"] = false,
    ["neutral"] = true,
    ["air"] = true,
    ["poison"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/golemastoc.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "golemastoc"
POKEMON.name = "Golemastoc"
POKEMON.model = "models/aeris/swsh/golemastoc.mdl"
POKEMON.description = "Il vole à la vitesse du son. Si le sceau sur sa poitrine est retiré, il perd tout contrôle de lui-même."
POKEMON.tall = 2.8
POKEMON.weight = 330.0
POKEMON.hp = 144
POKEMON.type = {"ground", "ghost"}
POKEMON.species = "Pokémon Golem Ancien"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["water"] = false,
    ["plant"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["electrik"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


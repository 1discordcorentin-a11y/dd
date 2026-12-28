-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/regieleki.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "regieleki"
POKEMON.name = "Regieleki"
POKEMON.model = "models/aeris/pokemon/regieleki/regieleki.mdl"
POKEMON.description = "Son corps est un véritable concentré d’énergie électrique. On raconte que si on lui retire ses anneaux, sa puissance cachée se libère."
POKEMON.tall = 1.2
POKEMON.weight = 145.0
POKEMON.hp = 140
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Électron"
POKEMON.defenses = {
    ["ground"] = false,
    ["air"] = true,
    ["electrik"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pachirisu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pachirisu"
POKEMON.name = "Pachirisu"
POKEMON.model = "models/aeris/pokemon/pachirisu/pachirisu.mdl"
POKEMON.description = "Il arrive que deux Pachirisu se frottent les joues pour partager l’électricité qu’ils ont accumulée."
POKEMON.tall = 0.4
POKEMON.weight = 3.9
POKEMON.hp = 130
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Écurélec"
POKEMON.defenses = {
    ["ground"] = false,
    ["air"] = true,
    ["electrik"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


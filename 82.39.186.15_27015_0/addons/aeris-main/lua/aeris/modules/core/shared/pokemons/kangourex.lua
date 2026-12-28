-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kangourex.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kangourex"
POKEMON.name = "Kangourex"
POKEMON.model = "models/aeris/pokemon/kangourex/kangourex.mdl"
POKEMON.description = "Il élève ses petits dans sa poche ventrale. Il attend d’être en lieu sûr pour les laisser jouer dehors."
POKEMON.tall = 2.2
POKEMON.weight = 80.0
POKEMON.hp = 152
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Maternel"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


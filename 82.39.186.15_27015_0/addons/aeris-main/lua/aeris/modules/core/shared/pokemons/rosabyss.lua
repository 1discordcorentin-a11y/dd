-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rosabyss.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rosabyss"
POKEMON.name = "Rosabyss"
POKEMON.model = "models/aeris/pokemon/rosabyss/rosabyss.mdl"
POKEMON.description = "Au printemps, son corps rose se fait plus vif sans que l’on sache pourquoi. Il vit au fond de la mer."
POKEMON.tall = 1.8
POKEMON.weight = 22.6
POKEMON.hp = 128
POKEMON.type = "water"
POKEMON.species = "Pokémon Mer du Sud"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


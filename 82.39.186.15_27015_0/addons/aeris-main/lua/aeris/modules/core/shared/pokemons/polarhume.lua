-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/polarhume.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "polarhume"
POKEMON.name = "Polarhume"
POKEMON.model = "models/aeris/swsh/polarhume.mdl"
POKEMON.description = "Quand il est malade, sa goutte au nez dégèle et ses capacités de type Glace deviennent moins efficaces."
POKEMON.tall = 0.5
POKEMON.weight = 8.5
POKEMON.hp = 128
POKEMON.type = "ice"
POKEMON.species = "Pokémon Gelé"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/maraiste.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "maraiste"
POKEMON.name = "Maraiste"
POKEMON.model = "models/aeris/swsh/maraiste.mdl"
POKEMON.description = "De nature placide, il a tendance à se cogner la tête contre les récifs et autres bateaux de passage."
POKEMON.tall = 1.4
POKEMON.weight = 75.0
POKEMON.hp = 148
POKEMON.type = {"water", "ground"}
POKEMON.species = "Pokémon Poisson"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = true,
    ["steel"] = true,
    ["poison"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


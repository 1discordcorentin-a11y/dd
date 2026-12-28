-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hippopotas.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hippopotas"
POKEMON.name = "Hippopotas"
POKEMON.model = "models/aeris/swsh/hippopotas.mdl"
POKEMON.description = "Il peut obturer ses narines et traverser le sable comme un ver. Il vit en colonies de 10 individus."
POKEMON.tall = 0.8
POKEMON.weight = 49.5
POKEMON.hp = 134
POKEMON.type = "ground"
POKEMON.species = "Pokémon Hippo"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["plant"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


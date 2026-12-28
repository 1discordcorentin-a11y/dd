-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ptitard.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ptitard"
POKEMON.name = "Ptitard"
POKEMON.model = "models/aeris/pokemon/ptitard/ptitard.mdl"
POKEMON.description = "Sa peau est si mince qu’on voit ses organes internes. Il tient à peine sur ses nouveaux pieds."
POKEMON.tall = 0.6
POKEMON.weight = 12.4
POKEMON.hp = 120
POKEMON.type = "water"
POKEMON.species = "Pokémon Têtard"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


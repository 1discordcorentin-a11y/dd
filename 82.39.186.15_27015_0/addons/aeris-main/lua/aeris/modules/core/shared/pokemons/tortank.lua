-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tortank.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tortank"
POKEMON.name = "Tortank"
POKEMON.model = "models/aeris/swsh/tortank.mdl"
POKEMON.description = "Les trombes d’eau projetées par les canons de sa carapace peuvent percer le métal le plus résistant."
POKEMON.tall = 1.6
POKEMON.weight = 85.5
POKEMON.hp = 140
POKEMON.type = "water"
POKEMON.species = "Pokémon Carapace"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


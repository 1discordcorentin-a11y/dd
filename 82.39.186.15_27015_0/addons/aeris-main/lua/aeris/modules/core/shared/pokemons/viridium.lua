-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/viridium.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "viridium"
POKEMON.name = "Viridium"
POKEMON.model = "models/aeris/swsh/viridium.mdl"
POKEMON.description = "Il a défié les humains pour protéger les siens. Son nom est resté dans la légende."
POKEMON.tall = 2.0
POKEMON.weight = 200.0
POKEMON.hp = 146
POKEMON.type = {"plant", "fight"}
POKEMON.species = "Pokémon Plaine Verte"
POKEMON.defenses = {
    ["poison"] = false,
    ["psychic"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["dark"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/psykokwak.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "psykokwak"
POKEMON.name = "Psykokwak"
POKEMON.model = "models/aeris/pokemon/psykokwak/psykokwak.mdl"
POKEMON.description = "Ses pouvoirs déconcertants et mystérieux lui font subir de constantes migraines."
POKEMON.tall = 0.8
POKEMON.weight = 19.6
POKEMON.hp = 125
POKEMON.type = "water"
POKEMON.species = "Pokémon Canard"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


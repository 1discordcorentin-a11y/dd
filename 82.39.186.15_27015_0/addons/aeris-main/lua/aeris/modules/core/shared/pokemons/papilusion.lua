-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/papilusion.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "papilusion"
POKEMON.name = "Papilusion"
POKEMON.model = "models/aeris/swsh/papilusion.mdl"
POKEMON.description = "Il raffole du nectar des fleurs. Il est capable de repérer la plus petite quantité de pollen."
POKEMON.tall = 1.1
POKEMON.weight = 32.0
POKEMON.hp = 130
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon Papillon"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


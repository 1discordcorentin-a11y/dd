-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gallame.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gallame"
POKEMON.name = "Gallame"
POKEMON.model = "models/aeris/swsh/gallame.mdl"
POKEMON.description = "Comme il peut lire les pensées de ses adversaires, il frappe toujours en premier."
POKEMON.tall = 1.6
POKEMON.weight = 52.0
POKEMON.hp = 134
POKEMON.type = {"psychic", "fight"}
POKEMON.species = "Pokémon Lame"
POKEMON.defenses = {
    ["air"] = false,
    ["fairy"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


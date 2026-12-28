-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/incisache.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "incisache"
POKEMON.name = "Incisache"
POKEMON.model = "models/aeris/swsh/incisache.mdl"
POKEMON.description = "Comme ses crocs brisés ne repoussent pas, il les aiguise après le combat grâce à une pierre ramassée près d’un fleuve."
POKEMON.tall = 1.0
POKEMON.weight = 36.0
POKEMON.hp = 133
POKEMON.type = "dragon"
POKEMON.species = "Pokémon Hachomenton"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["fire"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


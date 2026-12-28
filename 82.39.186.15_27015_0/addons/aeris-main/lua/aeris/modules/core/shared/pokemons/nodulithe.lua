-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nodulithe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nodulithe"
POKEMON.name = "Nodulithe"
POKEMON.model = "models/aeris/swsh/nodulithe.mdl"
POKEMON.description = "Il a une oreille hexagonale. Son corps, compressé dans des strates profondes, est dur comme de l’acier."
POKEMON.tall = 0.4
POKEMON.weight = 18.0
POKEMON.hp = 128
POKEMON.type = "rock"
POKEMON.species = "Pokémon Manteau"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["steel"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crikzik.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crikzik"
POKEMON.name = "Crikzik"
POKEMON.model = "models/aeris/pokemon/crikzik/crikzik.mdl"
POKEMON.description = "Quand il tombe du haut de ses petites pattes, ses antennes font un bruit de xylophone."
POKEMON.tall = 0.3
POKEMON.weight = 2.2
POKEMON.hp = 118
POKEMON.type = "insect"
POKEMON.species = "Pokémon Criquet"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


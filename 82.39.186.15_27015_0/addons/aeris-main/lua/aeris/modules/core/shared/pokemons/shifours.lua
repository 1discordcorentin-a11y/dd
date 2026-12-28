-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/shifours.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "shifours"
POKEMON.name = "Shifours"
POKEMON.model = "models/aeris/pokemon/shifours/shifours.mdl"
POKEMON.description = "Adepte des techniques pouvant mettre K.O. en un seul coup, il se jette sur son adversaire et le frappe de son poing robuste."
POKEMON.tall = 1.9
POKEMON.weight = 105.0
POKEMON.hp = 150
POKEMON.type = {"fight", "dark"}
POKEMON.species = "Pokémon Kung-fu"
POKEMON.defenses = {
    ["air"] = false,
    ["fairy"] = false,
    ["fight"] = false,
    ["psychic"] = true,
    ["ghost"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


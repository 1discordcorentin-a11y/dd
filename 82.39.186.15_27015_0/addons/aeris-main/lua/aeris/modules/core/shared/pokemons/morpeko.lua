-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/morpeko.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "morpeko"
POKEMON.name = "Morpeko"
POKEMON.model = "models/aeris/swsh/morpeko.mdl"
POKEMON.description = "Il a toujours un petit creux. Il grignote les graines qu’il a mises dans ses sortes de poches pour produire de l’électricité."
POKEMON.tall = 0.3
POKEMON.weight = 3.0
POKEMON.hp = 129
POKEMON.type = {"electrik", "dark"}
POKEMON.species = "Pokémon Volt Face"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["insect"] = false,
    ["ground"] = false,
    ["psychic"] = true,
    ["air"] = true,
    ["ghost"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


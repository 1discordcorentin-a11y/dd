-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/phyllali.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "phyllali"
POKEMON.name = "Phyllali"
POKEMON.model = "models/aeris/swsh/phyllali.mdl"
POKEMON.description = "Il utilise la photosynthèse comme une plante et a aussi tendance à éviter le combat à tout prix."
POKEMON.tall = 1.0
POKEMON.weight = 25.5
POKEMON.hp = 132
POKEMON.type = "plant"
POKEMON.species = "Pokémon Verdoyant"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


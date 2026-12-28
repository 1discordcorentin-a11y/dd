-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/magneti.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "magneti"
POKEMON.name = "Magnéti"
POKEMON.model = "models/aeris/pokemon/magneti/magneti.mdl"
POKEMON.description = "Plus la rotation de ses extrémités est rapide, plus la force du champ magnétique qu’il génère est grande."
POKEMON.tall = 0.3
POKEMON.weight = 6.0
POKEMON.hp = 112
POKEMON.type = {"electrik", "steel"}
POKEMON.species = "Pokémon Magnétique"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


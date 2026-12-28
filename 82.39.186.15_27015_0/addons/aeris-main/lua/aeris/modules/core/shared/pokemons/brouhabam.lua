-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/brouhabam.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "brouhabam"
POKEMON.name = "Brouhabam"
POKEMON.model = "models/aeris/pokemon/brouhabam/brouhabam.mdl"
POKEMON.description = "Son hurlement s’entend à 10 km à la ronde. Ses orifices émettent toutes sortes de bruits."
POKEMON.tall = 1.5
POKEMON.weight = 84.0
POKEMON.hp = 152
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Bruit Sourd"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


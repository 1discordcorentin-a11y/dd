-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hexadron.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hexadron"
POKEMON.name = "Hexadron"
POKEMON.model = "models/aeris/swsh/hexadron.mdl"
POKEMON.description = "C’est une entité unique composée d’un chef et de cinq cadets. Ces derniers obéissent sans sourciller à leur supérieur hiérarchique."
POKEMON.tall = 3.0
POKEMON.weight = 62.0
POKEMON.hp = 132
POKEMON.type = "fight"
POKEMON.species = "Pokémon Escadron"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


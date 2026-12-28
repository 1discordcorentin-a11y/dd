-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/joliflor.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "joliflor"
POKEMON.name = "Joliflor"
POKEMON.model = "models/aeris/swsh/joliflor.mdl"
POKEMON.description = "À la fin de la saison des pluies, il sort danser en plein air, attiré par la chaleur du soleil."
POKEMON.tall = 0.4
POKEMON.weight = 5.8
POKEMON.hp = 138
POKEMON.type = "plant"
POKEMON.species = "Pokémon Fleur"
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


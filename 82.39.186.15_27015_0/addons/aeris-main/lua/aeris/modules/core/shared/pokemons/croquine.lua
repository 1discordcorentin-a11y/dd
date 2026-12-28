-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/croquine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "croquine"
POKEMON.name = "Croquine"
POKEMON.model = "models/aeris/swsh/croquine.mdl"
POKEMON.description = "Une odeur terriblement appétissante émane du corps des Croquine. Alléchés, les Bazoucan rappliquent et les gobent goulument."
POKEMON.tall = 0.3
POKEMON.weight = 3.2
POKEMON.hp = 121
POKEMON.type = "plant"
POKEMON.species = "Pokémon Fruit"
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


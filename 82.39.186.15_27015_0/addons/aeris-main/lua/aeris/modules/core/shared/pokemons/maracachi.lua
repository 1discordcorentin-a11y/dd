-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/maracachi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "maracachi"
POKEMON.name = "Maracachi"
POKEMON.model = "models/aeris/swsh/maracachi.mdl"
POKEMON.description = "Avec une danse et des sons saccadés, il fait fuir ses prédateurs, les Pokémon Oiseaux dévoreurs de graines de fleur."
POKEMON.tall = 1.0
POKEMON.weight = 28.0
POKEMON.hp = 138
POKEMON.type = "plant"
POKEMON.species = "Pokémon Cactus"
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


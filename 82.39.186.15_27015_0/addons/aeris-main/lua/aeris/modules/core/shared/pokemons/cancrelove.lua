-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cancrelove.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cancrelove"
POKEMON.name = "Cancrelove"
POKEMON.model = "models/aeris/pokemon/cancrelove/cancrelove.mdl"
POKEMON.description = "L’une des dangereuses Ultra-Chimères. On l’aurait aperçue en train de courir à une vitesse prodigieuse."
POKEMON.tall = 1.8
POKEMON.weight = 25.0
POKEMON.hp = 136
POKEMON.type = {"insect", "fight"}
POKEMON.species = "Pokémon Gracile"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["fairy"] = false,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


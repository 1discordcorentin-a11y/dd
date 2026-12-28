-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ekaiser.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ekaiser"
POKEMON.name = "Ékaïser"
POKEMON.model = "models/aeris/swsh/ekaiser.mdl"
POKEMON.description = "Quand il voit un ennemi, il cherche à l’intimider en faisant sonner les écailles de sa queue. Les plus faibles perdent contenance et s’enfuient."
POKEMON.tall = 1.6
POKEMON.weight = 78.2
POKEMON.hp = 138
POKEMON.type = {"dragon", "fight"}
POKEMON.species = "Pokémon Écailles"
POKEMON.defenses = {
    ["psychic"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["air"] = false,
    ["dark"] = true,
    ["water"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


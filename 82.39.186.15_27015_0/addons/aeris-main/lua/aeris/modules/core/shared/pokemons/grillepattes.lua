-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grillepattes.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grillepattes"
POKEMON.name = "Grillepattes"
POKEMON.model = "models/aeris/swsh/grillepattes.mdl"
POKEMON.description = "Il produit de la chaleur grâce au gaz inflammable qu’il emmagasine dans son corps. La partie jaune de son abdomen est particulièrement brûlante."
POKEMON.tall = 0.7
POKEMON.weight = 1.0
POKEMON.hp = 125
POKEMON.type = {"fire", "insect"}
POKEMON.species = "Pokémon Calorifère"
POKEMON.defenses = {
    ["water"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


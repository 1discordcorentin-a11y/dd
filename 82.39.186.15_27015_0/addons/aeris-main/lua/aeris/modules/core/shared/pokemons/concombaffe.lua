-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/concombaffe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "concombaffe"
POKEMON.name = "Concombaffe"
POKEMON.model = "models/aeris/swsh/concombaffe.mdl"
POKEMON.description = "Il vit en bord de mer, ou en eaux peu profondes. Ses organes peuvent sortir de son corps pour saisir de la nourriture ou frapper l’ennemi."
POKEMON.tall = 0.3
POKEMON.weight = 1.2
POKEMON.hp = 128
POKEMON.type = "water"
POKEMON.species = "Pokémon Holothurie"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


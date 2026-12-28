-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/carabaffe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "carabaffe"
POKEMON.name = "Carabaffe"
POKEMON.model = "models/aeris/swsh/carabaffe.mdl"
POKEMON.description = "On prétend qu’il vit 10 000 ans. Sa queue duveteuse est un symbole de longévité populaire."
POKEMON.tall = 1.0
POKEMON.weight = 22.5
POKEMON.hp = 130
POKEMON.type = "water"
POKEMON.species = "Pokémon Tortue"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


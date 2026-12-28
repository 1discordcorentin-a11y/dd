-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/prismillon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "prismillon"
POKEMON.name = "Prismillon"
POKEMON.model = "models/aeris/pokemon/prismillon/prismillon.mdl"
POKEMON.description = "Les ailes des Prismillon arborent différents motifs en fonction de leur aire d’origine. Il est possible que le climat y soit pour quelque chose."
POKEMON.tall = 1.2
POKEMON.weight = 17.0
POKEMON.hp = 140
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon Lépidécaille"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


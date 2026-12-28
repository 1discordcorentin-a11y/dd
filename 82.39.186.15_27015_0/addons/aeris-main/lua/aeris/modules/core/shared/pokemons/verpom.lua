-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/verpom.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "verpom"
POKEMON.name = "Verpom"
POKEMON.model = "models/aeris/swsh/verpom.mdl"
POKEMON.description = "Il vit toujours dans sa pomme. S’il croise un Pokémon oiseau, son prédateur naturel, il se fait passer pour un simple fruit pour se protéger."
POKEMON.tall = 0.2
POKEMON.weight = 0.5
POKEMON.hp = 120
POKEMON.type = {"plant", "dragon"}
POKEMON.species = "Pokémon Nid Pomme"
POKEMON.defenses = {
    ["poison"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


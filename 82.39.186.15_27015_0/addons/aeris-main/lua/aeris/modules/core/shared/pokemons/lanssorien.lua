-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lanssorien.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lanssorien"
POKEMON.name = "Lanssorien"
POKEMON.model = "models/aeris/pokemon/lanssorien/lanssorien.mdl"
POKEMON.description = "Il vit en compagnie de Fantyrm qui logent dans les trous de ses cornes. Quand il passe à l’attaque, il les propulse à la vitesse du son."
POKEMON.tall = 3.0
POKEMON.weight = 50.0
POKEMON.hp = 144
POKEMON.type = {"dragon", "ghost"}
POKEMON.species = "Pokémon Furtif"
POKEMON.defenses = {
    ["dark"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["dragon"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


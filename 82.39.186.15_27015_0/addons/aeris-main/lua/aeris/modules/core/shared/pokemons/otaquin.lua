-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/otaquin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "otaquin"
POKEMON.name = "Otaquin"
POKEMON.model = "models/aeris/swsh/otaquin.mdl"
POKEMON.description = "Connu pour son tempérament de battant, il rassemble l’eau de son corps au bout de son museau en un ballon qu’il projette sur l’ennemi."
POKEMON.tall = 0.4
POKEMON.weight = 7.5
POKEMON.hp = 125
POKEMON.type = "water"
POKEMON.species = "Pokémon Otarie"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


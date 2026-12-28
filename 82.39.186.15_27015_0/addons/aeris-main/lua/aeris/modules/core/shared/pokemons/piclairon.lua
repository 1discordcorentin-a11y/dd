-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/piclairon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "piclairon"
POKEMON.name = "Piclairon"
POKEMON.model = "models/aeris/pokemon/piclairon/piclairon.mdl"
POKEMON.description = "Il garde toujours dans son bec les pépins des fruits qu’il mange, ce qui lui permet de faire feu dès qu’un ennemi se présente."
POKEMON.tall = 0.6
POKEMON.weight = 14.8
POKEMON.hp = 128
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Bec Clairon"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


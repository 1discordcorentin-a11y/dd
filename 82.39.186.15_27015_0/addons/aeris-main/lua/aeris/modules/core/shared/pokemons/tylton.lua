-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tylton.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tylton"
POKEMON.name = "Tylton"
POKEMON.model = "models/aeris/pokemon/tylton/tylton.mdl"
POKEMON.description = "Il ne se sent à l’aise que dans un milieu propre et repousse la poussière avec ses ailes."
POKEMON.tall = 0.4
POKEMON.weight = 1.2
POKEMON.hp = 122
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Oiseaucoton"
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


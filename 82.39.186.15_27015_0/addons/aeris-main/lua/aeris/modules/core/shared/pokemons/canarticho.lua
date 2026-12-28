-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/canarticho.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "canarticho"
POKEMON.name = "Canarticho"
POKEMON.model = "models/aeris/swsh/canarticho.mdl"
POKEMON.description = "Il ne peut pas vivre sans son légume, c’est pourquoi il le protégera au péril de sa vie."
POKEMON.tall = 0.8
POKEMON.weight = 15.0
POKEMON.hp = 126
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Canard Fou"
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


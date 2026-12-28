-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pitrouille.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pitrouille"
POKEMON.name = "Pitrouille"
POKEMON.model = "models/aeris/swsh/pitrouille.mdl"
POKEMON.description = "Ce Pokémon est né du mariage d’un esprit piégé dans le monde des vivants et d’une citrouille. Il commence à s’animer au coucher du soleil."
POKEMON.tall = 0.4
POKEMON.weight = 5.0
POKEMON.hp = 124
POKEMON.type = {"ghost", "plant"}
POKEMON.species = "Pokémon Citrouille"
POKEMON.defenses = {
    ["ghost"] = false,
    ["air"] = false,
    ["fire"] = false,
    ["dark"] = false,
    ["neutral"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


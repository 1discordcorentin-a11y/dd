-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/insecateur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "insecateur"
POKEMON.name = "Insécateur"
POKEMON.model = "models/aeris/pokemon/insecateur/insecateur.mdl"
POKEMON.description = "À force de trancher des objets solides, les faux de ses bras sont très aiguisées."
POKEMON.tall = 1.5
POKEMON.weight = 56.0
POKEMON.hp = 135
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon Mante"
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


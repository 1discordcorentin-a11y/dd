-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/vivaldaim.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "vivaldaim"
POKEMON.name = "Vivaldaim"
POKEMON.model = "models/aeris/pokemon/vivaldaim/vivaldaim.mdl"
POKEMON.description = "Son pelage prend la même couleur et la même odeur que les hautes herbes. S’il sent un ennemi, il court s’y réfugier."
POKEMON.tall = 0.6
POKEMON.weight = 19.5
POKEMON.hp = 130
POKEMON.type = {"neutral", "plant"}
POKEMON.species = "Pokémon Saison"
POKEMON.defenses = {
    ["poison"] = false,
    ["fight"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["ghost"] = true,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


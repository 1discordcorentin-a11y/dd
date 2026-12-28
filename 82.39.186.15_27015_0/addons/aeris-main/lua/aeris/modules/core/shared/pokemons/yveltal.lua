-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/yveltal.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "yveltal"
POKEMON.name = "Yveltal"
POKEMON.model = "models/aeris/pokemon/yveltal/yveltal.mdl"
POKEMON.description = "Lorsque les plumes de sa queue et de ses ailes sont déployées et virent au rouge, ce Pokémon légendaire absorbe l’énergie vitale de ce qui l’entoure."
POKEMON.tall = 5.8
POKEMON.weight = 203.0
POKEMON.hp = 163
POKEMON.type = {"dark", "air"}
POKEMON.species = "Pokémon Annihilation"
POKEMON.defenses = {
    ["ice"] = false,
    ["fairy"] = false,
    ["rock"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["psychic"] = true,
    ["ghost"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


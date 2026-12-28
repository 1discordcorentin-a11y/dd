-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/empiflor.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "empiflor"
POKEMON.name = "Empiflor"
POKEMON.model = "models/aeris/pokemon/empiflor/empiflor.mdl"
POKEMON.description = "Sa bouche sécrète un fluide à l’odeur de miel, qui s’avère être un acide extrêmement corrosif."
POKEMON.tall = 1.7
POKEMON.weight = 15.5
POKEMON.hp = 140
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Carnivore"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["fairy"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


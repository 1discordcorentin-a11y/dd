-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/simiabraz.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "simiabraz"
POKEMON.name = "Simiabraz"
POKEMON.model = "models/aeris/pokemon/simiabraz/simiabraz.mdl"
POKEMON.description = "Ses techniques de combat inédites à base de pieds et poings enflammés sont redoutables."
POKEMON.tall = 1.2
POKEMON.weight = 55.0
POKEMON.hp = 138
POKEMON.type = {"fire", "fight"}
POKEMON.species = "Pokémon Flamme"
POKEMON.defenses = {
    ["air"] = false,
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["dark"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


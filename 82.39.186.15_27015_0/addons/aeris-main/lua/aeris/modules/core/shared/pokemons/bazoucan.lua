-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bazoucan.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bazoucan"
POKEMON.name = "Bazoucan"
POKEMON.model = "models/aeris/pokemon/bazoucan/bazoucan.mdl"
POKEMON.description = "Pendant le combat, son bec chauffe et dépasse allègrement les 100 °C. Ses adversaires repartent généralement avec de graves brûlures."
POKEMON.tall = 1.1
POKEMON.weight = 26.0
POKEMON.hp = 140
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Canon"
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


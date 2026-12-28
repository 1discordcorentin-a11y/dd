-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/arrozard.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "arrozard"
POKEMON.name = "Arrozard"
POKEMON.model = "models/aeris/swsh/arrozard.mdl"
POKEMON.description = "Il crée des bombes à eau grâce au liquide qu’il sécrète avec la paume de ses mains. Il s’en sert dans les combats où la stratégie prime."
POKEMON.tall = 0.7
POKEMON.weight = 11.5
POKEMON.hp = 132
POKEMON.type = "water"
POKEMON.species = "Pokémon Lézard’Eau"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


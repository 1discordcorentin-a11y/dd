-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bombydou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bombydou"
POKEMON.name = "Bombydou"
POKEMON.model = "models/aeris/swsh/bombydou.mdl"
POKEMON.description = "Il se nourrit du nectar et du pollen des fleurs. Ayant la capacité de percevoir l’aura des choses, il sait quelles fleurs vont bientôt éclore."
POKEMON.tall = 0.1
POKEMON.weight = 0.2
POKEMON.hp = 120
POKEMON.type = {"insect", "fairy"}
POKEMON.species = "Pokémon Bombyle"
POKEMON.defenses = {
    ["poison"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["steel"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


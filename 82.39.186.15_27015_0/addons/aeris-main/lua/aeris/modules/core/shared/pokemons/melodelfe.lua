-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/melodelfe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "melodelfe"
POKEMON.name = "Mélodelfe"
POKEMON.model = "models/aeris/swsh/melodelfe.mdl"
POKEMON.description = "Il est très farouche et se laisse rarement approcher. De plus, il détecte les sons à plus d’1 km."
POKEMON.tall = 1.3
POKEMON.weight = 40.0
POKEMON.hp = 148
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Fée"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


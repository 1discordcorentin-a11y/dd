-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/siderella.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "siderella"
POKEMON.name = "Sidérella"
POKEMON.model = "models/aeris/swsh/siderella.mdl"
POKEMON.description = "Ses pouvoirs psychiques plient l’espace aux alentours. On y voit des étoiles éloignées de millions d’années-lumière."
POKEMON.tall = 1.5
POKEMON.weight = 44.0
POKEMON.hp = 135
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Cosmique"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


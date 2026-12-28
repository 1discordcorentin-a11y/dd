-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cosmovum.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cosmovum"
POKEMON.name = "Cosmovum"
POKEMON.model = "models/aeris/swsh/cosmovum.mdl"
POKEMON.description = "La carapace qui le recouvre est plus dure que tout ce qui est connu par l’Homme. Il grandit en absorbant la lumière des étoiles."
POKEMON.tall = 0.1
POKEMON.weight = 999.9
POKEMON.hp = 122
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Proto-Étoile"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["insect"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


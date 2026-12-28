-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/qwilfish.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "qwilfish"
POKEMON.name = "Qwilfish"
POKEMON.model = "models/aeris/swsh/qwilfish.mdl"
POKEMON.description = "Il envoie ses piquants empoisonnés à la ronde. Sa forme sphérique en fait un piètre nageur."
POKEMON.tall = 0.5
POKEMON.weight = 3.9
POKEMON.hp = 132
POKEMON.type = {"water", "poison"}
POKEMON.species = "Pokémon Bouboule"
POKEMON.defenses = {
    ["electrik"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["ice"] = true,
    ["poison"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zeraora.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zeraora"
POKEMON.name = "Zeraora"
POKEMON.model = "models/aeris/swsh/zeraora.mdl"
POKEMON.description = "Il déchiquette son adversaire avec ses griffes chargées d’électricité. Même si sa cible évite l’attaque, elle reçoit un coup de jus."
POKEMON.tall = 1.5
POKEMON.weight = 44.5
POKEMON.hp = 144
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Vif Éclair"
POKEMON.defenses = {
    ["ground"] = false,
    ["air"] = true,
    ["electrik"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


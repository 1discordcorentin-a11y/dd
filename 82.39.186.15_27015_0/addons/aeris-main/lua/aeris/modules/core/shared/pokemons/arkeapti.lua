-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/arkeapti.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "arkeapti"
POKEMON.name = "Arkéapti"
POKEMON.model = "models/aeris/pokemon/arkeapti/arkeapti.mdl"
POKEMON.description = "On dit qu’il serait l’ancêtre de tous les Pokémon Oiseaux. Il ne sait pas voler et se déplace en sautant d’arbre en arbre."
POKEMON.tall = 0.5
POKEMON.weight = 9.5
POKEMON.hp = 128
POKEMON.type = {"rock", "air"}
POKEMON.species = "Pokémon Oisancien"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["electrik"] = false,
    ["steel"] = false,
    ["ground"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON


-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pc/client/main.lua
game.AddParticles( "particles/pcf_aeris_v1.pcf" )

Aeris.PC.UnlockedPokemons = Aeris.PC.UnlockedPokemons or {}
Aeris.PC.PokemonCharacters = Aeris.PC.PokemonCharacters or {}
Aeris.PC.ActivePokemonUid = Aeris.PC.ActivePokemonUid or 0

net.Receive("Aeris.PC:SyncUnlocked", function()
    local iCount = net.ReadUInt(16)
    local tByUid = {}
    local tBySpecies = {}

    for _ = 1, iCount do
        local iUid = net.ReadUInt(32)
        local sPokemonId = net.ReadString()
        local iLevel = net.ReadUInt(8)
        tByUid[iUid] = {
            id = iUid,
            pokemon_id = sPokemonId,
            level = iLevel,
        }
        tBySpecies[sPokemonId] = iUid
    end

    Aeris.PC.ActivePokemonUid = net.ReadUInt(32)
    Aeris.PC.PokemonCharacters = tByUid
    Aeris.PC.UnlockedPokemons = tBySpecies
end)


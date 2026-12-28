-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pc/client/model_rt.lua
Aeris.PC = Aeris.PC or {}
Aeris.PC.ModelRT = Aeris.PC.ModelRT or {}

local ModelRT = Aeris.PC.ModelRT

function ModelRT:Update(_sPokemonId)
end

function ModelRT:UpdateList(_tPokemonIds)
end

function ModelRT:Draw(sPokemonId, iX, iY, iW, iH, cColor)
    local RNDX = Argon and Argon.RNDX
    if not RNDX or not Aeris.PokemonIcon then return end

    Aeris.PokemonIcon:Draw(RNDX, sPokemonId, iX, iY, iW, iH, cColor)
end


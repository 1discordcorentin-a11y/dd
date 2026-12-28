-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/client/pokemon_icon.lua
Aeris.PokemonIcon = Aeris.PokemonIcon or {}

function Aeris.PokemonIcon:GetPath(sPokemonId)
    if not sPokemonId or sPokemonId == "" then return end

    return "aeris/pokemons/" .. sPokemonId .. ".png"
end

function Aeris.PokemonIcon:GetMaterial(sPokemonId)
    local sPath = self:GetPath(sPokemonId)
    if not sPath or not Argon or not Argon.Material then return end

    local mMat = Argon:Material(sPath)
    if not mMat or mMat:IsError() then return end

    return mMat
end

function Aeris.PokemonIcon:Draw(RNDX, sPokemonId, iX, iY, iW, iH, cColor)
    if not RNDX or not sPokemonId then return false end

    local mMat = self:GetMaterial(sPokemonId)
    if not mMat then return false end

    RNDX.DrawMaterial(0, iX, iY, iW, iH, cColor or color_white, mMat)
    return true
end


function Aeris.PokemonIcon:SetupPanel(vParent, tOptions)
    tOptions = tOptions or {}

    local sKey = tOptions.key or "vPokemonIcon"
    local vPanel

    if IsValid(vParent) then
        vPanel = vParent:Add("DPanel")
        vParent[sKey] = vPanel
    else
        vPanel = vgui.Create("DPanel")
    end

    vPanel:SetPaintBackground(false)
    vPanel.sPokemonId = tOptions.pokemonId
    vPanel.flIconPadding = tOptions.padding
    vPanel.iIconPaddingPx = tOptions.paddingPx

    if tOptions.paintedManually then
        vPanel:SetPaintedManually(true)
    end

    if tOptions.size then
        vPanel:SetSize(tOptions.size[1], tOptions.size[2])
    end

    if tOptions.pos then
        vPanel:SetPos(tOptions.pos[1], tOptions.pos[2])
    end

    if tOptions.think then
        vPanel.PokemonIconThink = tOptions.think
        vPanel.Think = function(self)
            self:PokemonIconThink(vParent)
        end
    end

    vPanel.SetPokemonId = function(self, sPokemonId)
        self.sPokemonId = sPokemonId
    end

    vPanel.Paint = function(self, w, h)
        if not self.sPokemonId then return end

        local RNDX = Argon and Argon.RNDX
        if not RNDX then return end

        local iPad = self.iIconPaddingPx
        if not iPad and self.flIconPadding then
            iPad = math.floor(math.min(w, h) * self.flIconPadding)
        end
        iPad = iPad or 0

        local iSize = math.min(w, h) - iPad * 2
        if iSize <= 0 then return end

        local iX = (w - iSize) / 2
        local iY = (h - iSize) / 2

        Aeris.PokemonIcon:Draw(RNDX, self.sPokemonId, iX, iY, iSize, iSize, self.cIconColor)
    end

    return vPanel
end


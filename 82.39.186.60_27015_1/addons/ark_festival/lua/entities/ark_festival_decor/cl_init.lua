-- oink.industries
-- lua source: addons/ark_festival/lua/entities/ark_festival_decor/cl_init.lua
include("shared.lua")

-- Un joueur sans l'article du jour ne voit pas le modèle : rien plutôt qu'un « ERROR » rouge.
function ENT:Initialize()
    local m = self:GetModel()
    if not m or m == "models/error.mdl" or not file.Exists(m, "GAME") then self:SetNoDraw(true) end
end


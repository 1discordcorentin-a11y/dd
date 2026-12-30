-- oink.industries
-- lua source: addons/ark_webshop/lua/entities/ark_shop_vendor/shared.lua
ENT.Type = 'anim'
ENT.Base = 'base_anim'
ENT.PrintName = 'Vendeur configurable'
ENT.Category = 'Ark Shop'
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IsArkaiaVendor = true
-- Sans cela le modele reste fige sur sa premiere image : l'animation de repos
-- ne tourne pas et le vendeur garde les bras ecartes.
ENT.AutomaticFrameAdvance = true
function ENT:SetupDataTables()
    self:NetworkVar('String', 0, 'VendorType')
    self:NetworkVar('String', 1, 'VendorLabel')
end

-- Un modele sans sequence jouee reste dans sa pose de reference, bras en croix
-- (position en T). On cherche donc une animation de repos, d'abord celle que le
-- modele declare lui-meme, sinon les noms utilises par nos modeles de PNJ.
-- A rappeler apres tout changement de modele : le vendeur en change quand on le
-- reconfigure, et la sequence ne suit pas.
function ENT:ArkPoseRepos()
    local idle = self:SelectWeightedSequence(ACT_IDLE)
    if idle and idle >= 0 then
        self:ResetSequence(idle)
        self:SetCycle(0)
        self:SetPlaybackRate(1)
    end
    for _, nom in ipairs({'idle_all_01', 'idle_all', 'Idle01', 'idle', 'idle_subtle'}) do
        local seq = self:LookupSequence(nom)
        if seq and seq >= 0 then
            self:ResetSequence(seq)
            self:SetCycle(0)
            self:SetPlaybackRate(1)
            return
        end
    end
end


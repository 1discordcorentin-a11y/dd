-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/entities/frptc_security_leaf/shared.lua
ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="Battant de grille Florida RP"
ENT.Category="Florida RP"
ENT.Spawnable=false
ENT.AdminSpawnable=false
ENT.DisableDuplicator=true
ENT.RenderGroup=RENDERGROUP_OPAQUE
function ENT:SetupDataTables()
    self:NetworkVar("Entity",0,"GateFrame")
    self:NetworkVar("Float",0,"LeafWidth")
    self:NetworkVar("Float",1,"LeafHeight")
end

function ENT:TestCollision(startpos,delta,isbox,extents,mask)
    if FRPToolContext and FRPToolContext.Gates then
        return FRPToolContext.Gates.TestCollision(self,startpos,delta,isbox,extents)
    end
    return true
end


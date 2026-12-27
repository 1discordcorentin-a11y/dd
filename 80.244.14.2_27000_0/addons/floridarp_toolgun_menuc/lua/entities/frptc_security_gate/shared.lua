-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/entities/frptc_security_gate/shared.lua
ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="Grille de securite Florida RP"
ENT.Category="Florida RP"
ENT.Spawnable=false
ENT.AdminSpawnable=false
ENT.DisableDuplicator=true
ENT.RenderGroup=RENDERGROUP_OPAQUE
function ENT:SetupDataTables()
    self:NetworkVar("Float",0,"GateWidth")
    self:NetworkVar("Float",1,"GateHeight")
    self:NetworkVar("Entity",0,"GateOwner")
    self:NetworkVar("Entity",1,"GateDoor")
    self:NetworkVar("Entity",2,"GateLeaf")
    self:NetworkVar("Entity",3,"GateLeaf2")
    self:NetworkVar("Bool",0,"GateGarage")
    self:NetworkVar("Bool",1,"GateOpen")
    self:NetworkVar("Bool",2,"GateMoving")
    self:NetworkVar("Int",0,"RamDamage")
end

function ENT:TestCollision(startpos,delta,isbox,extents,mask)
    if FRPToolContext and FRPToolContext.Gates then
        return FRPToolContext.Gates.TestCollision(self,startpos,delta,isbox,extents)
    end
    return true
end


-- oink.industries
-- lua source: addons/aeris-main/lua/entities/heal_entity/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Dials: Axe Slash"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Particle")
    self:NetworkVar("Int", 0, "TimerRestart")
    self:NetworkVar("Angle", 0, "AnglesParticle")
end



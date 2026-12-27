-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_crate/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Caisse"
ENT.Category = "Jailbreak"
ENT.Spawnable = false

-- Warehouse crate (gamemode/warehouse). On a shelf: an escaped player takes it with E.
-- Dropped (G or death): lies on the floor, any escaped can take it back, else goes back to its shelf after 15 s.
function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "Sealed")
    self:NetworkVar("Bool", 1, "Dropped")
end


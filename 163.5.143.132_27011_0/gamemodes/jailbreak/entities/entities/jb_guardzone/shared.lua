-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_guardzone/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Zone interdite aux gardiens"
ENT.Category = "Jailbreak"
ENT.Spawnable = false

-- Invisible box the guards cannot enter, placed with !jbedit. No physics and no collision at all: it only carries
-- the box to the clients, the guards are stopped in gamemode/mapedit/sh_guard_zone.lua.
-- Whole numbers only: the network rounds the rest, and server and client must work with the very same box.
function ENT:SetupDataTables()
    self:NetworkVar("Vector", 0, "ZonePos")   -- middle of the bottom face
    self:NetworkVar("Vector", 1, "ZoneSize")  -- x = depth, y = width, z = height
    self:NetworkVar("Int", 0, "ZoneYaw")
end

function ENT:Initialize()
    if SERVER then
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
    end
    self:DrawShadow(false)
    JailBreak:RegisterGuardZone(self)
end


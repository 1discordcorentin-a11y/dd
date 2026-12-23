-- oink.industries
-- lua source: addons/ld_pretorien/lua/entities/ld_pretorien_pod/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Garde Prétorien — Socle au sol GP-01"
ENT.Category = "LockDown - Divers"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.Duration = 8
ENT.HalfSize = 42
ENT.Height = 2
ENT.Dock = Vector(0, 0, ENT.Height + 1)

-- Réplique l'occupant et l'horloge du cycle. Aucun retour.
function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Guard")
    self:NetworkVar("Float", 0, "ChargeEnd")
    self:NetworkVar("Float", 1, "ReleaseEnd")
end

-- Seule la dalle est solide, pour conserver l'interaction native avec E.
-- Crée la même collision côté serveur et client. Retourne un booléen.
function ENT:BuildFrame()
    local r = self.HalfSize
    self:PhysicsInitBox(Vector(-r, -r, 0), Vector(r, r, self.Height))
    self:EnableCustomCollisions(true)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_VPHYSICS)
    local phys = self:GetPhysicsObject()
    if not IsValid(phys) then return false end
    phys:EnableMotion(false)
    if CLIENT then self:SetRenderBounds(Vector(-r, -r, -1), Vector(r, r, self.Height + 1)) end
    self.LDGroundPad = true
    return true
end

-- Remplace la collision des anciennes cabines après actualisation des scripts.
-- Conserve le garde et la progression du cycle. Aucun retour.
hook.Add("OnReloaded", "LD_Pretorien.GroundPad", function()
    for _, ent in ipairs(ents.FindByClass("ld_pretorien_pod")) do
        if IsValid(ent) and not ent.LDGroundPad then ent:BuildFrame() end
    end
end)


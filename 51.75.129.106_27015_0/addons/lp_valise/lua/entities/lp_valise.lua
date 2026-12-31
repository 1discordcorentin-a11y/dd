-- oink.industries
-- lua source: addons/lp_valise/lua/entities/lp_valise.lua
--[[-------------------------------------------------------------------------
    lp_valise : la valise (posée par lp_valise_poser). Ne prend pas de dégâts, ne se ramasse pas.
    NW2 : LPValiseFin (CurTime de l'explosion), LPValiseFinie (désamorcée / fausse alerte terminée).
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Valise"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:Initialize()
    if SERVER then
        local cfg = LPValise and LPValise.Config or {}
        local m = cfg.Modele
        if not m or not util.IsValidModel(m) then m = cfg.ModeleSecours or "models/props_c17/suitcase001a.mdl" end
        self:SetModel(m)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
    end
end

if SERVER then
    function ENT:Use(ply) if LPValise and LPValise.Utiliser then LPValise.Utiliser(ply, self) end end
    function ENT:OnTakeDamage() end
    function ENT:CanTool() return false end
    function ENT:PhysgunPickup(ply) return IsValid(ply) and ply:IsSuperAdmin() end
    function ENT:GravGunPickupAllowed() return false end
else
    local lueur = Material("sprites/light_glow02_add")
    function ENT:Draw()
        self:DrawModel()
    end
    function ENT:DrawTranslucent()
        if self:GetNW2Bool("LPValiseFinie") then return end
        local restant = self:GetNW2Float("LPValiseFin", 0) - CurTime()
        if restant <= 0 then return end
        local periode = restant > 60 and 1.5 or (restant > 20 and 0.8 or 0.35)
        if (CurTime() % periode) < periode * 0.35 then
            render.SetMaterial(lueur)
            render.DrawSprite(self:LocalToWorld(self:OBBCenter() + Vector(0, 0, self:OBBMaxs().z - self:OBBCenter().z + 1)), 14, 14, Color(255, 40, 30))
        end
    end
    -- bips, de plus en plus rapides (joués seulement chez les joueurs proches)
    function ENT:Think()
        if self:GetNW2Bool("LPValiseFinie") then return end
        local restant = self:GetNW2Float("LPValiseFin", 0) - CurTime()
        if restant <= 0 then return end
        if EyePos():DistToSqr(self:GetPos()) > 700 * 700 then return end
        local periode = restant > 60 and 1.5 or (restant > 20 and 0.8 or 0.35)
        if CurTime() >= (self.LPProchainBip or 0) then
            self.LPProchainBip = CurTime() + periode
            self:EmitSound(LPValise and LPValise.Config.Sons.Bip or "buttons/blip1.wav", 60, 115, 0.6)
        end
    end
end


-- oink.industries
-- lua source: addons/lp_inventaire/lua/entities/lp_sac/shared.lua
--[[-------------------------------------------------------------------------
    lp_sac : sac à dos laissé à la mort (tout son contenu + armes en main), lp_inventaire. E : fouiller.
    Supprimé quand il est vide ou à l'heure de fin (NW2 « LPInv.Fin », posée à la création) :
    un Think toutes les 2 s vérifie l'heure (en plus du minuteur), l'étiquette affiche le temps restant.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Sac"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

if SERVER then
    function ENT:Initialize()
        local cfg = LPInv and LPInv.Config or {}
        local m = cfg.SacModele
        if not m or not util.IsValidModel(m) then m = cfg.SacModeleSecours or "models/props_c17/BriefCase001a.mdl" end
        self:SetModel(m)
        if not self:PhysicsInit(SOLID_VPHYSICS) then self:PhysicsInitBox(Vector(-10, -10, -6), Vector(10, 10, 10)) end
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
    end

    function ENT:Think()
        local fin = self:GetNW2Float("LPInv.Fin", 0)
        if fin > 0 and CurTime() >= fin then self:Remove() return end
        self:NextThink(CurTime() + 2)
        return true
    end

    function ENT:Use(activator)
        if LPInv and LPInv.OuvrirSac then LPInv.OuvrirSac(activator, self) end
    end
else
    local DIST = 160 * 160
    function ENT:Draw()
        self:DrawModel()
        if EyePos():DistToSqr(self:GetPos()) > DIST or not LPInv or not LPInv.DessinerEtiquette then return end
        local reste = self:GetNW2Float("LPInv.Fin", 0) - CurTime()
        local sous = "E : fouiller"
        if reste > 0 then sous = sous .. string.format(" · %d:%02d", math.floor(reste / 60), math.floor(reste % 60)) end
        LPInv.DessinerEtiquette(self, "Sac", sous)
    end
end


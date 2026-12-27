-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/entities/sunseteasy_casino.lua
-- Casino Sunset : un morceau du décor. Posé par lua/autorun/sunseteasy_casino.lua.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Casino (décor)"
ENT.Author = "Sunset EasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

if SERVER then
    -- self.Modele est donné avant Spawn()
    function ENT:Initialize()
        self:SetModel(self.Modele)
        self:DrawShadow(false)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
            phys:Sleep()
        else
            print("[Casino] pas de collision pour " .. self.Modele)
        end
    end

    function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end
    function ENT:CanProperty() return false end
    function ENT:CanTool() return false end
else
    -- "facade", "haut", "hall", "salle", "jeuxhall", "jeuxsalle", "jeuxtables", "accueil" ou "verre", lu dans le nom du modèle
    function ENT:Morceau()
        local z = self.Zone
        if not z then
            z = string.match(self:GetModel() or "", "casino_(%a+)%.mdl$") or ""
            if z ~= "" then self.Zone = z end
        end
        return z
    end

    function ENT:Draw(flags)
        if not SunsetCasinoBati or not SunsetCasinoBati.Visible(self:Morceau()) then return end
        self:DrawModel(flags)
        local z = self.Zone
        if z == "jeuxhall" or z == "jeuxsalle" then
            local f = SunsetCasinoBati.DessinerMachines
            if f then f(z) end
        elseif z == "jeuxtables" then
            for _, f in pairs(SunsetCasinoBati.DessinsTables) do f() end
        end
    end
end


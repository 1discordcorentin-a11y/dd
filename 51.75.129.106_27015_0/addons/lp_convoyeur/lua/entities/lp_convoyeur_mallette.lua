-- oink.industries
-- lua source: addons/lp_convoyeur/lua/entities/lp_convoyeur_mallette.lua
--[[-------------------------------------------------------------------------
    lp_convoyeur_mallette : mallette de fonds posée au sol (lp_convoyeur). Le serveur garde le contenu (ent.LPConvM) ;
    le client ne connaît que « volée » (NW2Bool) et l'ouverture en cours (NW2Float LPConv_OuvreFin).
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Mallette de fonds"
ENT.Spawnable = false

function ENT:Initialize()
    if SERVER then
        local c = LPConv and LPConv.Config.Modeles or {}
        self:SetModel(LPConv and LPConv.Modele(c.Mallette, c.MalletteSecours) or "models/props_c17/BriefCase001a.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
        local ph = self:GetPhysicsObject()
        if IsValid(ph) then ph:Wake() end
        self:SetUseType(CONTINUOUS_USE)          -- 1.0.6 : maintenir E pour forcer une mallette volée
    end
end

if SERVER then
    function ENT:OnTakeDamage() return 0 end
    function ENT:Use(activator)
        if LPConv and LPConv.UtiliserMallette then LPConv.UtiliserMallette(activator, self) end
    end
else
    function ENT:Draw()
        self:DrawModel()
        if LPConv and LPConv.DessinerMallette then LPConv.DessinerMallette(self) end
    end
end


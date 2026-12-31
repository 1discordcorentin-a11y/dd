-- oink.industries
-- lua source: addons/lp_enceinte/lua/entities/lp_enceinte_achat.lua
--[[ Liberty Paris : enceinte vendue au F4 (lp_enceinte 2). Simple emballage : dès l'achat, lp_enceinte la remplace
     par une radio « 3D Stream Radio » appartenant au joueur. Elle n'existe que le temps d'une image. ]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Enceinte portable"
ENT.Author = "Liberty Paris"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")         -- renseigné par DarkRP à l'achat
end

if SERVER then
    function ENT:Initialize()
        self:SetModel(LPEnceinte and LPEnceinte.Config.Modele or "models/props_lab/citizenradio.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        -- filet de sécurité : si rien ne l'a remplacée (achat hors F4), elle disparaît
        timer.Simple(2, function() if IsValid(self) then self:Remove() end end)
    end
end


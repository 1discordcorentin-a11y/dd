-- oink.industries
-- lua source: addons/radio_ww2_fixe_linked/lua/entities/ww2_radio_fixe/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Radio Fixe WW2"
ENT.Author = "ChatGPT"
ENT.Category = "Radio WW2"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.RenderGroup = RENDERGROUP_BOTH

-- Partage : l'outil d'emplacement (gred_emp_tool) lit ENT.Model cote client pour
-- dessiner le fantome de placement. Sans lui, c'etait un panneau ERROR.
ENT.Model = "models/props_supplies/german/field-radio03.mdl"

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "RadioChannel")
    self:NetworkVar("Bool", 0, "Powered")
    self:NetworkVar("String", 0, "RadioName")
end

-- Un poste construit par les pionniers / le genie (gred_emp_tool) n'est qu'un
-- chantier tant que BuildPercentage n'a pas atteint 100. Un poste pose par le
-- staff n'a jamais de chantier : la NWFloat n'existe pas et vaut 100.
function ENT:IsBuilt()
    return self:GetNWFloat("BuildPercentage", 100) >= 100
end

-- Allume ET construit : seule condition pour emettre ou recevoir.
function ENT:IsOperational()
    return self:GetPowered() and self:IsBuilt()
end


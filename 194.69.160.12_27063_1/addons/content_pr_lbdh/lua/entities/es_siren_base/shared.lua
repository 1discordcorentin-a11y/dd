-- oink.industries
-- lua source: addons/content_pr_lbdh/lua/entities/es_siren_base/shared.lua
ENT.Type                = 'anim';
ENT.Base                = 'base_gmodentity';
 
ENT.PrintName           = 'Siren - Attaque de base';
ENT.Author              = 'MR.REX';
ENT.Contact             = 'steamcommunity.com/id/ImMrREX';
ENT.Category            = 'Sirène';

ENT.Spawnable           = false;
ENT.AdminSpawnable      = false;

ENT.EmergencySiren      = {};

function ENT:SetupDataTables()
    self:NetworkVar('Bool', 0, 'State');
end

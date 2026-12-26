-- oink.industries
-- lua source: addons/content_pr_lbdh/lua/entities/es_siren_airraid.lua
AddCSLuaFile();
DEFINE_BASECLASS('es_siren_base');

ENT.Type                = 'anim';
ENT.Base                = 'es_siren_base';
 
ENT.PrintName           = 'Attaque de base';
ENT.Author              = 'MR.REX';
ENT.Contact             = 'steamcommunity.com/id/ImMrREX';
ENT.Category            = 'Sirène';

ENT.Spawnable           = true;
ENT.AdminSpawnable      = true;

ENT.EmergencySiren      = {
    UniqueID = 'ES2.AirRaid',
    Name = 'Attaque de base',
    Type = 'STH-10',
    Sound = 'es_airraid.mp3',
    Duration = 60 + 27
};

function ENT:Initialize()
    BaseClass.Initialize(self);
end

function ENT:SetupDataTables()
    BaseClass.SetupDataTables(self);
end

-- oink.industries
-- lua source: addons/lp_artifice/lua/weapons/lp_monocoup.lua
--[[-------------------------------------------------------------------------
    lp_artifice 1.2.1 : la chandelle monocoup a été RETIRÉE (10/11/2026).
    Ce fichier remplace l'ancien lp_monocoup.lua s'il est resté sur le serveur (dossier fusionné au lieu d'être
    remplacé) : l'arme n'est plus listée et disparaît dès qu'un joueur l'a en main. Rien d'autre.
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName  = "Chandelle monocoup (retirée)"
SWEP.Spawnable  = false
SWEP.AdminOnly  = true
SWEP.ViewModel  = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.Primary.ClipSize, SWEP.Primary.DefaultClip, SWEP.Primary.Automatic, SWEP.Primary.Ammo = -1, -1, false, "none"
SWEP.Secondary.ClipSize, SWEP.Secondary.DefaultClip, SWEP.Secondary.Automatic, SWEP.Secondary.Ammo = -1, -1, false, "none"

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:DrawWorldModel() end
function SWEP:Think()
    if SERVER and not self.LPRetrait then
        self.LPRetrait = true
        timer.Simple(0, function() if IsValid(self) then self:Remove() end end)
    end
end


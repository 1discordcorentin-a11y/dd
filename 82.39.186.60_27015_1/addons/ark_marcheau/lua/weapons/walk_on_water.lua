-- oink.industries
-- lua source: addons/ark_marcheau/lua/weapons/walk_on_water.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

// Made by Hackcraft STEAM_0:1:50714411
SWEP.PrintName			= "Walk On Water!"
SWEP.Author			= "Hackcraft"
SWEP.Instructions		= "Left click to enable, right click to disable!"

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo		= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo		= "none"

SWEP.Weight			= 5
SWEP.AutoSwitchTo		= false
SWEP.AutoSwitchFrom		= false

SWEP.Slot			= 1
SWEP.SlotPos			= 2
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= false

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:Deploy()
    return true
end

function SWEP:DrawWorldModel() end

function SWEP:PreDrawViewModel(viewmodel)
    return true
end

function SWEP:PrimaryAttack()
	if SERVER then
		if self.Owner:CanWaterEnt() then self.Owner:WalkonWaterMessage(2) return end
		self.Owner:EnableWaterEnt()
		self.Owner:WalkonWaterMessage(1)
	end
		//chat.AddText(Color(255,91,0), "Walk on Water enabled my lord!")
end

function SWEP:SecondaryAttack()
	if SERVER then
		if !self.Owner:CanWaterEnt() then self.Owner:WalkonWaterMessage(4) return end
		self.Owner:DisableWaterEnt()
		self.Owner:WalkonWaterMessage(3)
	end
		//chat.AddText(Color(255,91,0), "Walk on Water disabled my lord!")
end

if SERVER then
	function SWEP:Equip( NewOwner )
		if NewOwner:IsPlayer() then
			NewOwner:EnableCanWalkOnWater()
			self.Owner:WalkonWaterMessage(5)
		end
	end
	function SWEP:OnDrop()
		if self.Owner:IsPlayer() then
			self.Owner:DisableCanWalkOnWater()
		end
	end
end


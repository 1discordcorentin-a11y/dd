-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/common/akimbo.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable

SWEP.AnimCycle = SWEP.ViewModelFlip and 0 or 1

function SWEP:FixAkimbo()
	local self2 = GetTable(self)
	if not self2.GetStatL(self, "IsAkimbo") or self2.Secondary_TFA.ClipSize <= 0 then return end

	self2.Primary_TFA.ClipSize = self2.Primary_TFA.ClipSize + self2.Secondary_TFA.ClipSize
	self2.Secondary_TFA.ClipSize = -1
	self2.Primary_TFA.RPM = self2.Primary_TFA.RPM * 2
	self2.Akimbo_Inverted = self2.ViewModelFlip
	self2.ResetAnimCycle(self)
	self2.ClearStatCache(self)

	timer.Simple(FrameTime(), function()
		timer.Simple(0.01, function()
			if IsValid(self) and self:OwnerIsValid() then
				self:SetClip1(self.Primary_TFA.ClipSize)
			end
		end)
	end)
end

function SWEP:ResetAnimCycle()
	local self2 = GetTable(self)
	self2.SetAnimCycle(self, self2.Akimbo_Inverted and 0 or 1)
	self2.AnimCycle = self2.GetAnimCycle(self)
end

function SWEP:ToggleAkimbo(arg1)
	local self2 = GetTable(self)
	if self2.GetStatL(self, "IsAkimbo") then
		self2.SetAnimCycle(self, 1 - self2.GetAnimCycle(self))
		self2.AnimCycle = self2.GetAnimCycle(self)
	end
end


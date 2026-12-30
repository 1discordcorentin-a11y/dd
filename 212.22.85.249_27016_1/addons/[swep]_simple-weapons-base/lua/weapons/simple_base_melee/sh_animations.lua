-- oink.industries
-- lua source: addons/[swep]_simple-weapons-base/lua/weapons/simple_base_melee/sh_animations.lua
AddCSLuaFile()

function SWEP:TranslateWeaponAnim(act)
	return act
end

function SWEP:SendTranslatedWeaponAnim(act)
	act = self:TranslateWeaponAnim(act)

	if not act then
		return
	end

	self:SendWeaponAnim(act)
end


-- oink.industries
-- lua source: addons/[core][swep]_simple_weapons_dynamic_spread/lua/autorun/sh_dynamic_spread.lua
local function init()
	---@diagnostic disable-next-line: unnecessary-assert
	local simple_base = assert(weapons.GetStored("simple_base")) --[[@as SWEP]]

	simple_base.__DynamicSpread_oGetSpread = simple_base.__DynamicSpread_oGetSpread or simple_base.GetSpread

	function simple_base:GetSpread()
		local owner = self:GetOwner()
		local spread = self:__DynamicSpread_oGetSpread()

		local maxSpreadVel

		if not owner:IsPlayer() then
			maxSpreadVel = 200
		else
			---@cast owner Player

			maxSpreadVel = owner:GetWalkSpeed()
		end

		local mul = (owner:GetVelocity():Length() / maxSpreadVel)

		return spread * mul
	end
end

if GAMEMODE then
	init()
else
	hook.Add("Initialize", "SimpleWeaponBase_DynamicSpread", init)
end


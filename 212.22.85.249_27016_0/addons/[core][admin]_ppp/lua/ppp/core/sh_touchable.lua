-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/core/sh_touchable.lua
--[[
    Purpose: Control what entities player can control and own

    Author: chuwurny

    08.08.2026
]]

---@class (partial) PPP
---@field touchClassWhitelist string[]
---@field protected _touchClassCache { [string]: boolean }

PPP.touchClassWhitelist = {
	"^prop_",
	"^func_door",
	"^func_button",
	"npc_grenade_frag", -- hl2 grenade
	"npc_satchel", -- slam
}

PPP._touchClassCache = {}

---@param class string
---@return boolean
function PPP:CanTouchClass(class)
	local cached = self._touchClassCache[class]

	if cached ~= nil then
		return cached
	end

	for _, pattern in ipairs(self.touchClassWhitelist) do
		if string.match(class, pattern) then
			self._touchClassCache[class] = true

			return true
		end
	end

	self._touchClassCache[class] = false

	return false
end

---@param ent Entity
---@return boolean
function PPP:CanTouch(ent)
	if ent:IsWorld() then
		return true
	end

	if self:CanTouchClass(ent:GetClass()) then
		return true
	end

	if ent:CreatedByMap() then
		return false
	end

	if SERVER and ent:IsConstraint() then
		return false
	end

	if ent:IsNPC() then
		return true
	end

	if ent:IsScripted() then
		local class = ent:GetClass()

		if list.HasEntry("SpawnableEntities", class) then
			self._touchClassCache[class] = true

			return true
		end

		do
			local info = list.GetEntry("Weapon", class)

			if info and info.Spawnable then
				self._touchClassCache[class] = true

				return true
			end
		end
	end

	return true
end


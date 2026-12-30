-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/sh_cppi.lua
CPPI = {}

---@alias PPP.CPPI_DEFER "\0PPP_NO_DATA"
---@alias PPP.CPPI_NOTIMPLEMENTED "\0PPP_NO_IMPL"

CPPI.CPPI_DEFER = "PPP_NO_DATA"
CPPI.CPPI_NOTIMPLEMENTED = "PPP_NO_IMPL"

function CPPI.GetName()
	return "PPP"
end

function CPPI.GetVersion()
	return "1.0"
end

function CPPI.GetInterfaceVersion()
	return 1.3
end

function CPPI.GetNameFromUID(_)
	return CPPI.CPPI_NOTIMPLEMENTED
end

CPPI.OwnershipCheckRunGmodHooks = true

---@class (partial) Player
local PLAYER = FindMetaTable("Player")
---@class (partial) Entity
local ENTITY = FindMetaTable("Entity")

---@diagnostic disable-next-line: unused
function PLAYER:CPPIGetFriends()
	return CPPI.CPPI_NOTIMPLEMENTED
end

function ENTITY:CPPIGetOwner()
	if SERVER then
		return self.PPP and self.PPP.Player or NULL
	else
		local query = PPP:QueryOwner(self)

		if query == CPPI.CPPI_DEFER then
			-- HACK: addons dont respect that
			--return query
			return NULL
		end

		return query.Player
	end
end

if SERVER then
	function ENTITY:CPPISetOwner(ply)
		return PPP:SetOwner(self, ply) == nil
	end

	---@param uid string
	---@return boolean|PPP.CPPI_NOTIMPLEMENTED
	---@diagnostic disable-next-line: unused
	function ENTITY:CPPISetOwnerUID(uid)
		local sid64 = PPP:UniqueIdToSteamId64(uid)

		if not sid64 then
			return CPPI.CPPI_NOTIMPLEMENTED
		end

		return PPP:SetOwner(self, sid64) == nil
	end

	function ENTITY:CPPICanTool(ply, tool)
		if tool == "remove" then
			return PPP:CanAlter(self, ply, CPPI.OwnershipCheckRunGmodHooks)
		else
			return PPP:CanModify(self, ply, CPPI.OwnershipCheckRunGmodHooks)
		end
	end

	function ENTITY:CPPICanPhysgun(ply)
		return PPP:CanModify(self, ply, CPPI.OwnershipCheckRunGmodHooks)
	end

	function ENTITY:CPPICanPickup(ply)
		return PPP:CanInteract(self, ply, CPPI.OwnershipCheckRunGmodHooks)
	end

	function ENTITY:CPPICanPunt(ply)
		return PPP:CanInteract(self, ply, CPPI.OwnershipCheckRunGmodHooks)
	end

	function ENTITY:CPPICanUse(ply)
		return PPP:CanInteract(self, ply, CPPI.OwnershipCheckRunGmodHooks)
	end

	function ENTITY:CPPICanDamage(ply)
		return PPP:CanInteract(self, ply, CPPI.OwnershipCheckRunGmodHooks)
	end

	function ENTITY:CPPIDrive(ply)
		if not PPP:CanModify(self, ply) then
			return false
		end

		if CPPI.OwnershipCheckRunGmodHooks then
			PPP.ignoreOwnershipCheckHooks = true
			local ok, can = xpcall(hook.Run, ErrorNoHaltWithStack, "CanDrive", ply, self)
			PPP.ignoreOwnershipCheckHooks = false

			if not ok or can == false then
				return false
			end
		end

		return true
	end

	function ENTITY:CPPICanProperty(ply, property)
		if property == "remove" then -- TODO: hardcode
			if not PPP:CanAlter(self, ply) then
				return false
			end
		else
			if not PPP:CanModify(self, ply) then
				return false
			end
		end

		if CPPI.OwnershipCheckRunGmodHooks then
			PPP.ignoreOwnershipCheckHooks = true
			local ok, can = xpcall(hook.Run, ErrorNoHaltWithStack, "CanProperty", ply, property, self)
			PPP.ignoreOwnershipCheckHooks = false

			if not ok or can == false then
				return false
			end
		end

		return true
	end

	function ENTITY:CPPICanEditVariable(ply, key, val, edit)
		if not PPP:CanModify(self, ply) then
			return false
		end

		if CPPI.OwnershipCheckRunGmodHooks then
			PPP.ignoreOwnershipCheckHooks = true
			local ok, can = xpcall(hook.Run, ErrorNoHaltWithStack, "CanEditVariable", ply, self, key, val, edit)
			PPP.ignoreOwnershipCheckHooks = false

			if not ok or can == false then
				return false
			end
		end

		return true
	end
end


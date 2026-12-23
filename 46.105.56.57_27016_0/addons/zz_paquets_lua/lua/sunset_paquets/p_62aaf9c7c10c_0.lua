-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_62aaf9c7c10c.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_bkeypads/lua/","bkeypads/sh_custom_access.lua",[=[
bKeypads.CustomAccess = {}

function bKeypads.CustomAccess:Reset()
	bKeypads.CustomAccess.UserConfig = {}
	bKeypads.CustomAccess.UserConfig.Enabled = false
	bKeypads.CustomAccess.UserConfig.TeamGroups = {}
	bKeypads.CustomAccess.UserConfig.LuaFunctions = {}
end
bKeypads.CustomAccess:Reset()

function bKeypads:AddTeamGroup(name, teamGroup)
	if not isstring(name) then
		error("Tried to create a custom access team group with an invalid name: (" .. tostring(name) .. ") Name must be a string, but you put a " .. type(name) .. "!")
		return
	end

	local unenumeratedName = name
	local i = 2
	while bKeypads.CustomAccess.UserConfig.TeamGroups[name] do
		name = unenumeratedName .. " (" .. i .. ")"
		i = i + 1
	end

	if isnumber(teamGroup) then
		bKeypads.CustomAccess.UserConfig.TeamGroups[name] = { [teamGroup] = true }
	elseif istable(teamGroup) then
		for _, teamIndex in pairs(teamGroup) do
			bKeypads.CustomAccess.UserConfig.TeamGroups[name] = bKeypads.CustomAccess.UserConfig.TeamGroups[name] or {}
			bKeypads.CustomAccess.UserConfig.TeamGroups[name][teamIndex] = true
		end
	else
		error("Invalid custom access team group: (" .. tostring(teamGroup) .. ") You did not supply a table, TEAM_NAME or team index.")
		return
	end

	bKeypads.CustomAccess.UserConfig.Enabled = true
end

function bKeypads:AddCustomGroup(name, func)
	if not isstring(name) then
		error("Tried to create a custom access Lua function with an invalid name: (" .. tostring(name) .. ") Name must be a string, but you put a " .. type(name) .. "!")
		return
	elseif not isfunction(func) then
		error("Tried to create a custom access Lua function with an invalid function: (" .. tostring(func) .. ") How did you even manage that? The second argument must be a function, but you put a " .. type(func) .. "!")
		return
	end

	local unenumeratedName = name
	local i = 2
	while bKeypads.CustomAccess.UserConfig.LuaFunctions[name] do
		name = unenumeratedName .. " (" .. i .. ")"
		i = i + 1
	end

	bKeypads.CustomAccess.UserConfig.LuaFunctions[name] = func

	bKeypads.CustomAccess.UserConfig.Enabled = true
end

local function LoadConfig()
	if SERVER and bKeypads.simplerr then
		local succ, err = bKeypads.simplerr.runFile("bkeypads_custom_access.lua")
		if not succ then
			MsgC("\n")
			ErrorNoHalt(err or "[ERROR] UNKNOWN error in \"bkeypads_custom_access.lua\"")
		end
	else
		include("bkeypads_custom_access.lua")
	end
end
hook.Add("bKeypads.ConfigUpdated", "bKeypads.CustomAccess", LoadConfig)
LoadConfig()

--## Addons ##--

bKeypads.CustomAccess.Addons = {}
bKeypads.CustomAccess.Addons.Enabled = false
bKeypads.CustomAccess.Addons.Registry = {}
bKeypads.CustomAccess.Addons.KeyTable = {}

function bKeypads.CustomAccess.Addons:IsValid(path)
	return bKeypads.CustomAccess.AddonFunctions[path] ~= nil
end

function bKeypads.CustomAccess.Addons:Test(path, ply, keypad)
	return bKeypads.CustomAccess.Addons.KeyTable[path] ~= nil and bKeypads.CustomAccess.Addons.KeyTable[path].Function ~= nil and bKeypads.CustomAccess.Addons.KeyTable[path].Function(
		ply, keypad,
		keypad:GetAuthMode() == bKeypads.AUTH_MODE.KEYCARD and (IsValid(ply:GetWeapon("bkeycard")) and ply:GetWeapon("bkeycard")) or nil
	) or false
end

local function ID(str)
	return (str:lower():gsub("[^a-z0-9]", "-"))
end

local customAccessMeta = {}
customAccessMeta.__index = customAccessMeta
function customAccessMeta:__call(parent, icon, name, id, func)
	assert(icon ~= nil, "Missing icon")
	assert(name ~= nil, "Missing name")
	assert(id == nil or isstring(id), "ID should be a string or nil")
	assert(func == nil or isfunction(func), "Member function should be a function or nil")

	self.ID = (parent and (parent.ID .. "/") or "") .. ID(id or name)
	self.Name = name
	self.Icon = icon

	if func then
		self.Function = func
	else
		self.Members = {}
	end

	if parent then
		self.Parent = parent
		self.Addon = self.Parent.Addon or self.Parent
	else
		bKeypads.CustomAccess.Addons.Registry[self.ID] = self
	end

	bKeypads.CustomAccess.Addons.KeyTable[self.ID] = self

	return self
end
function customAccessMeta:AddCategory(icon, name, id)
	assert(self.Members ~= nil, "You can't add a category to a member, use :AddCategory() instead")
	return self.Members[table.insert(self.Members, setmetatable({}, customAccessMeta)(self, icon, name, id))]
end
function customAccessMeta:AddMember(icon, name, func, id)
	return self.Members[table.insert(self.Members, setmetatable({}, customAccessMeta)(self, icon, name, id, func))]
end

function bKeypads.CustomAccess:AddAddon(icon, name, id)
	bKeypads.CustomAccess.Addons.Enabled = true
	return setmetatable({}, customAccessMeta)(nil, icon, name, id)
end

for _, f in ipairs((file.Find("bkeypads/custom/*.lua", "LUA"))) do
	if SERVER then
		AddCSLuaFile("bkeypads/custom/" .. f)
	end
	include("bkeypads/custom/" .. f)
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_destruction.lua",[=[
hook.Add("loadCustomDarkRPItems", "bKeypads.DestructionItems", function()

	local batteryConfig = table.Copy(bKeypads.Config.KeypadDestruction.DarkRP.Battery)
	if not batteryConfig.Disabled then
		local batteryItemName = batteryConfig.Name
		batteryConfig.Disabled = nil
		batteryConfig.Name = nil

		batteryConfig.ent = "bkeypads_repair"
		batteryConfig.model = "models/items/battery.mdl"
		batteryConfig.price = batteryConfig.price or 500
		batteryConfig.max = batteryConfig.max or 0
		batteryConfig.cmd = batteryConfig.cmd or "buykeypadbattery"

		DarkRP.createEntity(batteryItemName, batteryConfig)
	end

	local shieldBatteryConfig = table.Copy(bKeypads.Config.KeypadDestruction.DarkRP.ShieldBattery)
	if not shieldBatteryConfig.Disabled then
		local shieldBatteryItemName = shieldBatteryConfig.Name
		shieldBatteryConfig.Disabled = nil
		shieldBatteryConfig.Name = nil

		shieldBatteryConfig.ent = "bkeypads_shield"
		shieldBatteryConfig.model = "models/items/battery.mdl"
		shieldBatteryConfig.price = shieldBatteryConfig.price or 1000
		shieldBatteryConfig.max = shieldBatteryConfig.max or 0
		shieldBatteryConfig.cmd = shieldBatteryConfig.cmd or "buykeypadshield"

		DarkRP.createEntity(shieldBatteryItemName, shieldBatteryConfig)
	end

end)]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_economy.lua",[=[
bKeypads.Economy = {}

local plyMeta = FindMetaTable("Player")
function bKeypads.Economy:HasCashSystem()
	return bKeypads.Config.Payments.Economy.CustomEconomy or (DarkRP and (CLIENT or plyMeta.addMoney) and plyMeta.canAfford and true) or false
end

function bKeypads.Economy:addMoney(ply, amount)
	assert(IsValid(ply), "Tried to use a NULL player!")
	if bKeypads.Config.Payments.Economy.CustomEconomy then
		return bKeypads.Config.Payments.Economy.addMoney(ply, amount)
	elseif DarkRP and ply.addMoney then
		return ply:addMoney(amount)
	end
end

function bKeypads.Economy:canAfford(ply, amount)
	assert(IsValid(ply), "Tried to use a NULL player!")
	if bKeypads.Config.Payments.Economy.CustomEconomy then
		return bKeypads.Config.Payments.Economy.canAfford(ply, amount)
	elseif DarkRP and ply.canAfford then
		return ply:canAfford(amount)
	end
end

function bKeypads.Economy:formatMoney(amount)
	if bKeypads.Config.Payments.Economy.CustomEconomy then
		return bKeypads.Config.Payments.Economy.formatMoney(amount)
	elseif DarkRP and DarkRP.formatMoney then
		return DarkRP.formatMoney(amount)
	end
end

game.AddParticles("particles/bkeypads_cash.pcf")
PrecacheParticleSystem("bkeypads_cash")
function bKeypads.Economy:CashEffect(keypad)
	ParticleEffect("bkeypads_cash", keypad:LocalToWorld(keypad:OBBCenter()), angle_zero, keypad)
end

if SERVER then
	util.AddNetworkString("bKeypads.Economy.RequiresPayment")

	local requiresPaymentQueue = {}
	local function PlayerTick(ply)
		if requiresPaymentQueue[ply] then
			local EyePos, AimVector = ply:EyePos(), ply:GetAimVector()
			for keypad in pairs(requiresPaymentQueue[ply]) do
				if not IsValid(keypad) then continue end

				local keypadCenter = keypad:WorldSpaceCenter()

				local intersect = util.IntersectRayWithPlane(EyePos, AimVector, keypadCenter, (EyePos - keypadCenter):Angle():Forward())
				if not intersect then return end

				local dist = intersect:Distance(keypadCenter)

				local maxs, mins = keypad:OBBMaxs(), keypad:OBBMins()
				local tolerance = math.max(maxs.x - mins.x, maxs.y - mins.y, maxs.z - mins.z) * 2

				if dist > tolerance then continue end

				net.Start("bKeypads.Economy.RequiresPayment")
					net.WriteEntity(keypad)
					net.WriteBool(keypad:PlayerRequiresPayment(ply))
				net.Send(ply)
			end
			requiresPaymentQueue[ply] = nil

			if table.IsEmpty(requiresPaymentQueue) then
				hook.Remove("PlayerTick", "bKeypads.Economy.RequiresPayment")
			end
		end
	end

	local antispam = {}
	net.Receive("bKeypads.Economy.RequiresPayment", function(_, ply)
		local keypad = net.ReadEntity()

		if antispam[ply] and antispam[ply] > SysTime() then return end

		if not IsValid(keypad) or keypad:GetPaymentAmount() == 0 or not keypad:GetChargeUnauthorized() then return end

		antispam[ply] = SysTime() + 1

		requiresPaymentQueue[ply] = requiresPaymentQueue[ply] or {}
		requiresPaymentQueue[ply][keypad] = true

		hook.Add("PlayerTick", "bKeypads.Economy.RequiresPayment", PlayerTick) -- the lengths I go to to oppress skids
	end)
else
	local requiresPayment = {}
	net.Receive("bKeypads.Economy.RequiresPayment", function()
		requiresPayment[net.ReadEntity()] = net.ReadBool()
	end)

	function bKeypads.Economy:RequiresPayment(keypad, transmit)
		if keypad:GetKeypadOwner() == LocalPlayer() then return false end
		if not keypad:GetChargeUnauthorized() then return true end

		if transmit and keypad:GetChargeUnauthorized() then
			net.Start("bKeypads.Economy.RequiresPayment")
				net.WriteEntity(keypad)
			net.SendToServer()
		end

		if IsValid(keypad) and requiresPayment[keypad] ~= nil then
			return requiresPayment[keypad]
		else
			return true
		end
	end
end

-- Linus says: 1 SEK = 0.088 GBP]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_fading_doors.lua",[=[
-- NOTE : a l'origine, ce fichier SUPPRIMAIT ici toutes les entites de lien keypad <->
-- fading door presentes sur la carte. Au chargement de la carte c'est sans effet (aucune
-- n'existe encore), mais quand le fichier est recharge a chaud -- ce qui arrive des qu'on
-- l'uploade sur un serveur allume -- cela effacait TOUS les liens de la carte : les portes
-- ne repondaient plus a leurs keypads et il fallait tout relier a la main.
-- Les liens sont desormais simplement remis dans le registre, plus bas dans ce fichier.

if SERVER then util.AddNetworkString("bKeypads.FadingDoors.Fade") end

local L = bKeypads.L

bKeypads.FadingDoors = {}

cleanup.Register("_bkeypads_fading_doors")

hook.Add("canLockpick", "bKeypads.FadingDoors.canLockpick", function(ply, ent)
	if not bKeypads.Config.FadingDoors.Lockpick and IsValid(ent) and bKeypads.FadingDoors:IsFadingDoor(ent) then
		return false
	end
end)

function bKeypads.FadingDoors:IsFaded(fading_door)
	local controller = bKeypads.FadingDoors:GetController(fading_door)
	if IsValid(controller) then
		if controller:GetReversed() then
			return not fading_door.fadeActive
		else
			return fading_door.fadeActive
		end
	end
	return false
end

function bKeypads.FadingDoors:DoFade(fading_door)
	if not bKeypads.FadingDoors:IsFadingDoor(fading_door) then return end

	local controller = bKeypads.FadingDoors:GetController(fading_door)
	local config = controller:GetConfig()

	local shouldOpen = fading_door.fadeActive
	if config.Reversed then shouldOpen = not shouldOpen end

	if shouldOpen then

		if controller:GetRestoreData() then return end

		if controller.m_FadingDoorData.GetCustomCollisionCheck ~= nil then
			fading_door:SetCustomCollisionCheck(controller.m_FadingDoorData.GetCustomCollisionCheck)
			controller.m_FadingDoorData.GetCustomCollisionCheck = nil
		end
		controller.m_FadingDoorData.stuckPlys = nil
		if SERVER then timer.Remove(controller.StuckTickTimer) end

		controller:SaveRestoreData()

		fading_door:SetMaterial(config.FadeMaterial)
		fading_door:DrawShadow(false)
		fading_door:SetSolidFlags(FSOLID_CUSTOMRAYTEST)
		fading_door:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)

		local phys = fading_door:GetPhysicsObject()
		if IsValid(phys) then
			phys:EnableMotion(false)
		end

		if SERVER and (not IsValid(fading_door:GetCreator()) or bKeypads.Permissions:Check(fading_door:GetCreator(), "fading_doors/sounds")) then
			if config.OpenSound then
				fading_door:EmitSound(config.OpenSound, 350, 100)
			end
			if config.ActiveSound then
				fading_door.FadeDoorSound = CreateSound(fading_door, config.ActiveSound)
				fading_door.FadeDoorSound:Play()
				fading_door.FadeDoorSound:ChangeVolume(.25)
			end
		end

	elseif SERVER then

		if not controller:GetRestoreData() then return end

		if bKeypads.Config.FadingDoors.KeepOpen then
			local stuckPlys = bKeypads.FadingDoors:GetStuckPlayers(fading_door)
			if #stuckPlys > 0 then
				local timerName = controller.StuckTickTimer
				if not timer.Exists(timerName) then
					timer.Create(timerName, engine.TickInterval() * bKeypads.Config.FadingDoors.TickIntervalMul, 0, function()
						if not IsValid(fading_door) or not IsValid(controller) or not bKeypads.FadingDoors:IsFadingDoor(fading_door) then
							timer.Remove(timerName)
							return
						end

						local doorMins, doorMaxs = fading_door:GetCollisionBounds()
						for i = #stuckPlys, 1, -1 do
							local ply = stuckPlys[i]
							if not IsValid(ply) or not bKeypads.FadingDoors:IsPlayerStuck(doorMins, doorMaxs, fading_door, ply) then
								table.remove(stuckPlys, i)
							end
						end

						if #stuckPlys == 0 then
							timer.Remove(timerName)

							if config.Reversed then
								fading_door:fadeActivate()
							else
								fading_door:fadeDeactivate()
							end
						end
					end)

					return
				end
			end
		end

		-- La porte se referme : elle n'est plus maintenue ouverte par un crack
		local crackOwner = bKeypads.FadingDoors:ClearCrackOwner(fading_door)
		if crackOwner and crackOwner.ForgetCrackedOpen then
			crackOwner:ForgetCrackedOpen(fading_door)
		end

		if not IsValid(fading_door:GetCreator()) or bKeypads.Permissions:Check(fading_door:GetCreator(), "fading_doors/sounds") then
			if config.CloseSound then
				fading_door:EmitSound(config.CloseSound, 350, 100)
			end
			if fading_door.FadeDoorSound then
				fading_door.FadeDoorSound:Stop()
				fading_door.FadeDoorSound = nil
			end
		end

		controller:Restore()

		--[[
		if SERVER and (not IsValid(fading_door:GetCreator()) or bKeypads.Permissions:Check(fading_door:GetCreator(), "fading_doors/sounds")) then
			if config.CloseSound then
				fading_door:EmitSound(config.CloseSound, 350, 100)
			end
			if fading_door.FadeDoorSound then
				fading_door.FadeDoorSound:Stop()
				fading_door.FadeDoorSound = nil
			end
		end

		if bKeypads.FadingDoors.PickedUp[fading_door] then
			bKeypads.FadingDoors.PickedUp[fading_door] = nil
		end

		controller:Restore()

		local stuckPlys = bKeypads.FadingDoors:GetStuckPlayers(fading_door)
		if #stuckPlys > 0 then
			controller.m_FadingDoorData.stuckPlys = stuckPlys
			controller.m_FadingDoorData.stuckPlysDict = {}

			controller.m_FadingDoorData.GetCustomCollisionCheck = fading_door:GetCustomCollisionCheck()
			fading_door:SetCustomCollisionCheck(true)

			if SERVER then
				net.Start("bKeypads.FadingDoors.StuckPlayers")
					net.WriteEntity(fading_door)
					for _, stuckPly in ipairs(stuckPlys) do
						controller.m_FadingDoorData.stuckPlysDict[stuckPly] = true

						net.WriteBool(true)
						net.WriteEntity(stuckPly)
					end
					net.WriteBool(false)
				net.Broadcast()

				local timerName = controller.StuckTickTimer
				timer.Create(controller.StuckTickTimer, engine.TickInterval() * 8, 0, function()
					if not IsValid(fading_door) or not IsValid(controller) or not bKeypads.FadingDoors:IsFadingDoor(fading_door) or not controller.m_FadingDoorData.stuckPlys then
						timer.Remove(timerName)
						return
					end

					local stuckPlys = bKeypads.FadingDoors:GetStuckPlayers(fading_door, controller.m_FadingDoorData.stuckPlys)
					if #stuckPlys == 0 then

						controller.m_FadingDoorData.stuckPlys = nil
						controller.m_FadingDoorData.stuckPlysDict = nil

						net.Start("bKeypads.FadingDoors.StuckPlayers")
							net.WriteEntity(fading_door)
							net.WriteBool(false)
						net.Broadcast()

					elseif #stuckPlys ~= #controller.m_FadingDoorData.stuckPlys then

						controller.m_FadingDoorData.stuckPlys = stuckPlys
						controller.m_FadingDoorData.stuckPlysDict = {}

						net.Start("bKeypads.FadingDoors.StuckPlayers")
							net.WriteEntity(fading_door)
							for _, stuckPly in ipairs(stuckPlys) do
								controller.m_FadingDoorData.stuckPlysDict[stuckPly] = true

								net.WriteBool(true)
								net.WriteEntity(stuckPly)
							end
							net.WriteBool(false)
						net.Broadcast()

					end
				end)
			end
		end
		]]
	end

	if CLIENT and IsValid(LocalPlayer():GetActiveWeapon()) and LocalPlayer():GetActiveWeapon():GetClass() == "gmod_tool" then
		bKeypads.ESP:Refresh()
	end
end

do
	if SERVER then
		function bKeypads.FadingDoors:IsPlayerStuck(doorMins, doorMaxs, fading_door, ply)
			local plyPosRel = fading_door:WorldToLocal(ply:GetPos())

			local plyMins, plyMaxs = ply:GetCollisionBounds()
			plyMins:Mul(1.5) plyMaxs:Mul(1.5)
			plyMins:Add(plyPosRel) plyMaxs:Add(plyPosRel)

			return (doorMins[1] <= plyMaxs[1] and doorMaxs[1] >= plyMins[1])
			   and (doorMins[2] <= plyMaxs[2] and doorMaxs[2] >= plyMins[2])
			   and (doorMins[3] <= plyMaxs[3] and doorMaxs[3] >= plyMins[3])
		end

		function bKeypads.FadingDoors:GetStuckPlayers(fading_door)
			local stuckPlys = {}

			local doorMins, doorMaxs = fading_door:GetCollisionBounds()
			for _, ply in ipairs(player.GetAll()) do
				if bKeypads.FadingDoors:IsPlayerStuck(doorMins, doorMaxs, fading_door, ply) then
					table.insert(stuckPlys, ply)
				end
			end

			return stuckPlys
		end
	end

	-- FIXME https://github.com/Facepunch/garrysmod-issues/issues/642
	--[[local stuckTrOutput = {}
	local stuckTrData = {
		collisiongroup = COLLISION_GROUP_PLAYER,
		ignoreworld = true,
		output = stuckTrOutput
	}
	function bKeypads.FadingDoors:GetStuckPlayers(fading_door, checkPlys)
		fading_door:CollisionRulesChanged()

		local stuckPlys = {}
		local m_stuckPlys = checkPlys
		if not m_stuckPlys then
			local boxMins, boxMaxs = fading_door:GetCollisionBounds()
			boxMins, boxMaxs = fading_door:LocalToWorld(boxMins), fading_door:LocalToWorld(boxMaxs)
			m_stuckPlys = ents.FindInBox(boxMins, boxMaxs)
		end
		for _, ent in ipairs(m_stuckPlys) do
			local ply
			if ent:IsPlayer() then
				ply = ent
			elseif CLIENT and ent:IsWeapon() then
				-- Issue #4480
				local prnt = ent:GetParent()
				if prnt == LocalPlayer() then
					ply = prnt
				end
			end
			if IsValid(ply) then
				local mins, maxs = ply:GetCollisionBounds()
				local filter = { ply }
				stuckTrData.start = ply:GetPos()
				stuckTrData.endpos = ply:GetPos()
				stuckTrData.mins = mins
				stuckTrData.maxs = maxs
				stuckTrData.filter = filter
				while true do
					util.TraceHull(stuckTrData)
					if not stuckTrOutput.Hit or not IsValid(stuckTrOutput.Entity) then break end
					if stuckTrOutput.Entity == fading_door then
						table.insert(stuckPlys, ply)
						ply:CollisionRulesChanged()
						break
					end
					table.insert(filter, stuckTrOutput.Entity)
				end
			end
		end
		return stuckPlys
	end

	if SERVER then
		util.AddNetworkString("bKeypads.FadingDoors.StuckPlayers")
	else
		net.Receive("bKeypads.FadingDoors.StuckPlayers", function()
			local fading_door = net.ReadEntity()
			if not IsValid(fading_door) or not bKeypads.FadingDoors:IsFadingDoor(fading_door) then return end

			local controller = bKeypads.FadingDoors:GetController(fading_door)
			controller.m_FadingDoorData.stuckPlys = {}
			controller.m_FadingDoorData.stuckPlysDict = {}
			while net.ReadBool() do
				local ply = net.ReadEntity()
				table.insert(controller.m_FadingDoorData.stuckPlys, ply)
				controller.m_FadingDoorData.stuckPlysDict[ply] = true
			end
			if #controller.m_FadingDoorData.stuckPlys == 0 then
				controller.m_FadingDoorData.stuckPlys = nil
				controller.m_FadingDoorData.stuckPlysDict = nil
			end
		end)
	end
	hook.Add("ShouldCollide", "bKeypads.FadingDoors.StuckPlayers", function(ent1, ent2)
		local fading_door, ply
		if bKeypads.FadingDoors:IsFadingDoor(ent1) then
			fading_door = ent1
			ply = ent2
		elseif bKeypads.FadingDoors:IsFadingDoor(ent2) then
			fading_door = ent2
			ply = ent1
		end
		if not fading_door or not ply then return end

		local controller = bKeypads.FadingDoors:GetController(fading_door)
		if not controller or not controller.m_FadingDoorData.stuckPlysDict or not controller.m_FadingDoorData.stuckPlysDict[ply] then return end

		return false
	end)]]
end

function bKeypads.FadingDoors:CanFadingDoor(ent)
	return IsValid(ent) and ent:GetClass():lower():StartWith("prop_") and not ent:IsVehicle() and not bKeypads.MapLinking:IsDoor(ent)
end

function bKeypads.FadingDoors:GetController(fading_door)
	if IsValid(fading_door) and IsValid(fading_door.bKeypads_FadingDoor) then
		local controller = fading_door.bKeypads_FadingDoor
		if controller:GetParent() ~= fading_door then
			controller:ParentTo(fading_door) -- prevents weird error probably caused by NetworkVar being shit
		end
		return controller
	end
end

function bKeypads.FadingDoors:IsFadingDoor(ent)
	return IsValid(ent) and bKeypads.FadingDoors:GetController(ent) ~= nil
end

function bKeypads.FadingDoors:GetConfig(fading_door)
	return bKeypads.FadingDoors:IsFadingDoor(fading_door) and bKeypads.FadingDoors:GetController(fading_door):GetConfig()
end

if SERVER then
	function bKeypads.FadingDoors:Create(ply, ent, toggle, reversed, mat, opensound, activesound, closesound, key)
		if IsValid(ply) and not bKeypads.Permissions:Check(ply, "fading_doors/create") then return end

		if not list.Contains("bKeypads_FDoorMaterials", mat) then return end

		local opensound = bKeypads.Config.FadingDoors.EnableSounds and opensound ~= "" and opensound ~= 0 and list.Contains("bKeypads_FDoorSounds", opensound) and opensound or ""
		local activesound = bKeypads.Config.FadingDoors.EnableSounds and activesound ~= "" and activesound ~= 0 and list.Contains("bKeypads_FDoorLoopSounds", activesound) and activesound or ""
		local closesound = bKeypads.Config.FadingDoors.EnableSounds and closesound ~= "" and closesound ~= 0 and list.Contains("bKeypads_FDoorSounds", closesound) and closesound or ""

		local controller = bKeypads.FadingDoors:GetController(ent)
		if controller then
			ent:fadeCancel()
		else
			controller = ents.Create("bkeypads_fading_door")
			controller:SetCreator(ply)
			controller:ParentTo(ent)
			controller:Spawn()

			bKeypads_FadingDoors_Registry[ent] = controller

			if IsValid(ply) then
				ply:AddCount("_bkeypads_fading_doors", controller)
				ply:AddCleanup("_bkeypads_fading_doors", controller)

				undo.Create("bKeypads_FadingDoor")
					undo.AddEntity(controller)
					undo.SetPlayer(ply)
				undo.Finish()
			end
		end

		controller:SetToggle(toggle)
		controller:SetReversed(bKeypads.Config.FadingDoors.Reversible and reversed)
		controller:SetFadeMaterial(mat)
		if (not IsValid(ply) or bKeypads.Permissions:Check(ply, "fading_doors/keyboard")) and key > 0 then
			controller:SetKeyboardButton(key)
		end
		if not IsValid(ply) or bKeypads.Permissions:Check(ply, "fading_doors/sounds") then
			controller:SetOpenSound(opensound)
			controller:SetActiveSound(activesound)
			controller:SetCloseSound(closesound)
		end

		if controller.m_FadingDoorData.GetCustomCollisionCheck then
			bKeypads.FadingDoors:SetCustomCollisionCheck(controller.m_FadingDoorData.GetCustomCollisionCheck)
		end
		bKeypads.FadingDoors:DoFade(ent)
	end
	duplicator.RegisterEntityModifier("bKeypads.FadingDoor", function(ply, ent, data)
		bKeypads.FadingDoors:Create(ply, ent, data.Toggle, data.Reversed, data.FadeMaterial, data.OpenSound, data.ActiveSound, data.CloseSound, data.KeyboardButton)
	end)

	function bKeypads.FadingDoors:Remove(ent)
		local controller = bKeypads.FadingDoors:GetController(ent)
		if IsValid(controller) then
			controller:Remove()
		end
	end
else
	net.Receive("bKeypads.FadingDoors.Fade", function()
		local ent = net.ReadEntity()
		local bFade = net.ReadBool()
		if not IsValid(ent) then return end -- porte inconnue de ce client
		ent.fadeActive = bFade
		bKeypads.FadingDoors:DoFade(ent)
	end)
end

--## Linking ##--

bKeypads.FadingDoors.Links = {}
bKeypads.FadingDoors.LinkEnts = {}

function bKeypads.FadingDoors:GetLinks(keypad_or_fading_door)
	return bKeypads.FadingDoors.Links[keypad_or_fading_door] or bKeypads.FadingDoors.Links[keypad_or_fading_door] or nil
end

function bKeypads.FadingDoors:IsLinked(keypad, fading_door)
	return IsValid(keypad) and IsValid(fading_door) and bKeypads.FadingDoors.Links[fading_door] and bKeypads.FadingDoors.Links[fading_door][keypad] and next(bKeypads.FadingDoors.Links[fading_door][keypad]) ~= nil
end

function bKeypads.FadingDoors:RegisterLink(link, keypad, fading_door, accessType)
	bKeypads.FadingDoors.Links[keypad] = bKeypads.FadingDoors.Links[keypad] or {}
	bKeypads.FadingDoors.Links[keypad][fading_door] = bKeypads.FadingDoors.Links[keypad][fading_door] or {}
	bKeypads.FadingDoors.Links[keypad][fading_door][accessType] = link

	bKeypads.FadingDoors.Links[fading_door] = bKeypads.FadingDoors.Links[fading_door] or {}
	bKeypads.FadingDoors.Links[fading_door][keypad] = bKeypads.FadingDoors.Links[fading_door][keypad] or {}
	bKeypads.FadingDoors.Links[fading_door][keypad][accessType] = link
end

function bKeypads.FadingDoors:DeregisterLink(keypad, fading_door, accessType)
	if bKeypads.FadingDoors.Links[fading_door] and bKeypads.FadingDoors.Links[fading_door][keypad] and bKeypads.FadingDoors.Links[fading_door][keypad][accessType] then
		bKeypads.FadingDoors.Links[fading_door][keypad] = nil
		if table.IsEmpty(bKeypads.FadingDoors.Links[fading_door]) then
			bKeypads.FadingDoors.Links[fading_door] = nil
		end
	end
	if bKeypads.FadingDoors.Links[keypad] and bKeypads.FadingDoors.Links[keypad][fading_door] and bKeypads.FadingDoors.Links[keypad][fading_door][accessType] then
		bKeypads.FadingDoors.Links[keypad][fading_door] = nil
		if table.IsEmpty(bKeypads.FadingDoors.Links[keypad]) then
			bKeypads.FadingDoors.Links[keypad] = nil
		end
	end
end

if SERVER then
	function bKeypads.FadingDoors:Link(keypad, fading_door, accessType, ply)
		if not IsValid(fading_door) or not IsValid(keypad) then return end

		bKeypads.FadingDoors:Unlink(keypad, fading_door)

		local link = ents.Create("bkeypads_fading_door_link")
		link:SetKeypad(keypad)
		link:SetLinkedEnt(fading_door)
		link:SetAccessType(accessType)

		bKeypads.FadingDoors:RegisterLink(link, keypad, fading_door, accessType)

		-- Les keypads lies a celui-ci heritent de cette porte : ils changent d'utilite aussi
		keypad:RefreshCanKeypadCrackNetwork()

		if SERVER then
			if IsValid(ply) then
				undo.Create("bKeypads_FadingDoor_Link")
					undo.SetPlayer(ply)
					undo.AddEntity(link)
				undo.Finish()

				hook.Run("bKeypads.Link.FadingDoor", ply, keypad, fading_door, accessType)
			end
		else
			bKeypads.ESP:Refresh()
		end
	end

	function bKeypads.FadingDoors:Unlink(keypad, fading_door, ply)
		local link = bKeypads.FadingDoors.Links[keypad] and bKeypads.FadingDoors.Links[keypad][fading_door] and (bKeypads.FadingDoors.Links[keypad][fading_door][true] or bKeypads.FadingDoors.Links[keypad][fading_door][false])
		if IsValid(link) then
			if IsValid(link:GetLinkedEnt()) then
				link:GetLinkedEnt():fadeCancel()
			end

			if IsValid(ply) and IsValid(keypad) and IsValid(fading_door) then
				hook.Run("bKeypads.Unlink.FadingDoor", ply, keypad, fading_door, link:GetAccessType())
			end

			link:Remove()

			if IsValid(keypad) and keypad.RefreshCanKeypadCrackNetwork then
				keypad:RefreshCanKeypadCrackNetwork()
			end
		end
	end
end

function bKeypads.FadingDoors:BuildLinksTable()
	bKeypads.FadingDoors.RebuildLinkTable = nil

	bKeypads.FadingDoors.Links = {}

	for link in pairs(bKeypads.FadingDoors.LinkEnts) do
		if not IsValid(link) then
			bKeypads.FadingDoors.LinkEnts[link] = nil
			continue
		end

		local keypad, fading_door, accessType = link:GetKeypad(), link:GetLinkedEnt(), link:GetAccessType()
		if IsValid(fading_door) and IsValid(keypad) then
			bKeypads.FadingDoors:RegisterLink(link, keypad, fading_door, accessType)
		end
	end

	if CLIENT then bKeypads.ESP:Refresh() end
end

-- Rechargement a chaud de ce fichier (upload sur un serveur allume) : les entites de lien
-- existent toujours sur la carte, mais le registre vient d'etre vide quelques lignes plus
-- haut. On le reconstruit a partir des liens en place, au lieu de les detruire.
-- Au chargement normal de la carte, aucun lien n'existe encore : cette boucle ne fait rien.
-- ents.GetAll() et non ents.FindByClass() : ces entites de lien sont creees sans Spawn()
-- (voir FadingDoors:Link) et la recherche par classe du moteur peut les manquer.
if SERVER then
	for _, ent in ipairs(ents.GetAll()) do
		if ent:GetClass() == "bkeypads_fading_door_link" then
			bKeypads.FadingDoors.LinkEnts[ent] = true
		end
	end

	bKeypads.FadingDoors:BuildLinksTable()
end

--## Crack : portes maintenues ouvertes ##--

-- Quand un keypad est cracke, la porte liee reste ouverte (fairplay pendant un assaut).
-- Sans garde-fou, n'importe quel autre keypad lie a la meme porte (pose tres loin, hors
-- de portee des assaillants) pouvait la refermer et annuler completement le crack.
-- On retient donc quel keypad maintient chaque porte ouverte : tant que ce crack dure,
-- seuls les keypads COLLES au prop de la porte peuvent encore agir dessus.

-- [porte] = keypad qui la maintient ouverte
bKeypads.FadingDoors.CrackedOpen = bKeypads.FadingDoors.CrackedOpen or setmetatable({}, { __mode = "k" })

--## Mode debug ##--
-- Active avec "bkeypads_crack_debug 1" : chaque decision du systeme est ecrite dans la
-- console du joueur qui l'a active (voir sunset_doorram/server/sv_crack_tools.lua)

function bKeypads.FadingDoors:DebugEnabled()
	local tDebug = bKeypads.FadingDoors.DebugTo
	if not tDebug then return false end

	-- Coupure automatique : on ne laisse pas le debug tourner indefiniment
	if CurTime() > tDebug.expires or (tDebug.player ~= true and not IsValid(tDebug.player)) then
		bKeypads.FadingDoors.DebugTo = nil
		return false
	end

	return true
end

function bKeypads.FadingDoors:Debug(sFormat, ...)
	if not bKeypads.FadingDoors:DebugEnabled() then return end

	local sLine = "[bKeypads crack] " .. string.format(sFormat, ...)
	local pPlayer = bKeypads.FadingDoors.DebugTo.player

	if pPlayer == true then
		print(sLine)
	else
		pPlayer:PrintMessage(HUD_PRINTCONSOLE, sLine)
	end
end

-- Tolerance de distance (unites source) AU CAS OU on veuille elargir la regle.
-- 0 = desactivee : seule la fixation au prop compte. A n'augmenter qu'en connaissance de
-- cause : la boite d'un prop de porte double englobe souvent les montants d'a cote, donc
-- un keypad "a 0 unite" n'est pas forcement sur la porte.
function bKeypads.FadingDoors:GetCrackControlDistance()
	local config = bKeypads.Config and bKeypads.Config.FadingDoors
	local dist = config and config.CrackControlDistance

	return isnumber(dist) and dist or 8
end

function bKeypads.FadingDoors:GetCrackOwner(fading_door)
	local keypad = bKeypads.FadingDoors.CrackedOpen[fading_door]
	if not keypad then return nil end

	if not IsValid(keypad) or not IsValid(fading_door) then
		bKeypads.FadingDoors.CrackedOpen[fading_door] = nil
		return nil
	end

	-- La porte n'est plus ouverte (refermee par un admin, un outil, un reset...) : le crack
	-- ne maintient donc plus rien. On l'oublie, sinon le blocage resterait pour toujours et
	-- les keypads eloignes n'ouvriraient plus jamais cette porte.
	if not bKeypads.FadingDoors:IsFaded(fading_door) then
		bKeypads.FadingDoors.CrackedOpen[fading_door] = nil
		return nil
	end

	return keypad
end

function bKeypads.FadingDoors:SetCrackOwner(fading_door, keypad)
	if not IsValid(fading_door) or not IsValid(keypad) then return end

	bKeypads.FadingDoors.CrackedOpen[fading_door] = keypad
end

-- Oublie le crack de cette porte et retourne le keypad qui la maintenait ouverte
function bKeypads.FadingDoors:ClearCrackOwner(fading_door)
	local keypad = bKeypads.FadingDoors.CrackedOpen[fading_door]
	bKeypads.FadingDoors.CrackedOpen[fading_door] = nil

	return IsValid(keypad) and keypad or nil
end

-- Distance entre un keypad et la boite du prop de la porte
function bKeypads.FadingDoors:GetKeypadDistance(keypad, fading_door)
	local localPos = fading_door:WorldToLocal(keypad:WorldSpaceCenter())
	local mins, maxs = fading_door:OBBMins(), fading_door:OBBMaxs()
	local nearest = Vector(
		math.Clamp(localPos.x, mins.x, maxs.x),
		math.Clamp(localPos.y, mins.y, maxs.y),
		math.Clamp(localPos.z, mins.z, maxs.z)
	)

	return localPos:Distance(nearest)
end

-- Distance du keypad le plus proche du prop, parmi ceux qui commandent cette porte
function bKeypads.FadingDoors:GetClosestKeypadDistance(fading_door)
	local keypads = bKeypads.FadingDoors.Links[fading_door]
	if not keypads then return nil end

	local closest

	for keypad in pairs(keypads) do
		if not IsValid(keypad) then continue end

		local dist = bKeypads.FadingDoors:GetKeypadDistance(keypad, fading_door)
		if not closest or dist < closest then closest = dist end
	end

	return closest
end

-- Le keypad est-il FIXE sur le prop de la porte ?
-- La distance ne suffit pas a repondre : la boite d'un prop de porte double englobe
-- souvent le montant voisin, donc un keypad pose a cote se retrouve "a 0 unite".
-- On regarde donc la fixation reelle : parente, soude a la pose, ou soude a la main.
function bKeypads.FadingDoors:IsKeypadAttached(keypad, fading_door)
	if not IsValid(keypad) or not IsValid(fading_door) then return false end

	if keypad:GetParent() == fading_door then return true end

	-- Pose directement sur le prop avec l'outil keypad (vaut aussi pour son miroir,
	-- qui herite des memes donnees de creation)
	local CreationData = keypad.GetCreationData and keypad:GetCreationData()
	if CreationData and CreationData.WeldToEnt == fading_door then return true end

	-- Soudure faite autrement (outil weld, duplicateur, sauvegarde...)
	if constraint and constraint.FindConstraintEntity then
		local welded = constraint.FindConstraintEntity(keypad, "Weld")
		if IsValid(welded) and welded == fading_door then return true end
	end

	-- Tolerance de distance, desactivee par defaut (voir GetCrackControlDistance)
	local maxDist = bKeypads.FadingDoors:GetCrackControlDistance()
	if maxDist <= 0 then return false end

	return bKeypads.FadingDoors:GetKeypadDistance(keypad, fading_door) <= maxDist
end

-- Au moins un keypad est-il fixe sur le prop de cette porte ?
function bKeypads.FadingDoors:HasAttachedKeypad(fading_door)
	local keypads = bKeypads.FadingDoors.Links[fading_door]
	if not keypads then return false end

	for keypad in pairs(keypads) do
		if IsValid(keypad) and bKeypads.FadingDoors:IsKeypadAttached(keypad, fading_door) then
			return true
		end
	end

	return false
end

-- Ce keypad a-t-il le droit d'agir sur cette porte ?
-- Porte normale : oui. Porte maintenue ouverte par un crack : uniquement le keypad
-- qui a subi le crack, ou un keypad colle au prop de la porte.
function bKeypads.FadingDoors:CanKeypadControl(keypad, fading_door)
	local crackOwner = bKeypads.FadingDoors:GetCrackOwner(fading_door)
	if not crackOwner then return true end

	-- Seul un keypad fixe sur le prop referme une porte enfoncee
	if bKeypads.FadingDoors:IsKeypadAttached(keypad, fading_door) then return true end

	-- Garde-fou : si AUCUN keypad n'est fixe sur le prop, le keypad cracke garde la main.
	-- Sans ca, une porte pourrait rester ouverte sans personne pour la refermer.
	if crackOwner == keypad then
		return not bKeypads.FadingDoors:HasAttachedKeypad(fading_door)
	end

	return false
end

if SERVER then
	-- Keypad par lequel passe le belier : un keypad pose sur le prop de preference, sinon
	-- le plus proche parmi ceux qui ouvrent cette porte. Il devient le proprietaire du
	-- crack, donc il pourra toujours refermer : une porte enfoncee n'est jamais orpheline.
	function bKeypads.FadingDoors:FindAttachedKeypad(fading_door)
		local keypads = bKeypads.FadingDoors.Links[fading_door]
		if not keypads then return nil end

		local best, bestDist, bestAttached

		for keypad, linkData in pairs(keypads) do
			if not IsValid(keypad) or not IsValid(linkData[true]) then continue end

			local attached = bKeypads.FadingDoors:IsKeypadAttached(keypad, fading_door)
			local dist = bKeypads.FadingDoors:GetKeypadDistance(keypad, fading_door)

			-- Un keypad pose sur le prop bat toujours un keypad qui ne l'est pas
			if not best or (attached and not bestAttached) or (attached == bestAttached and dist < bestDist) then
				best, bestDist, bestAttached = keypad, dist, attached
			end
		end

		return best
	end

	-- Ouvre la porte et la maintient ouverte en continu, exactement comme un crack de keypad.
	-- Utilise par le belier de la police (addon sunset_doorram).
	function bKeypads.FadingDoors:CrackOpen(fading_door, attacker)
		if not bKeypads.FadingDoors:IsFadingDoor(fading_door) then return false end

		-- Deja maintenue ouverte
		if bKeypads.FadingDoors:GetCrackOwner(fading_door) then return true end

		local keypad = bKeypads.FadingDoors:FindAttachedKeypad(fading_door)

		-- Porte deja ouverte : on se contente de la bloquer dans cet etat. Le proprietaire
		-- du crack est le keypad de la porte s'il y en a un, pour qu'il puisse la refermer.
		if bKeypads.FadingDoors:IsFaded(fading_door) then
			bKeypads.FadingDoors:SetCrackOwner(fading_door, IsValid(keypad) and keypad or bKeypads.FadingDoors:GetController(fading_door))
			return true
		end

		-- Un keypad ouvre cette porte : on passe par lui, la porte se comporte alors
		-- comme si ce keypad avait ete cracke (memes regles de reinitialisation)
		if IsValid(keypad) and keypad.CrackOpenLinks then
			return keypad:CrackOpenLinks(attacker)
		end

		-- Aucun keypad colle : on ouvre le prop directement
		if fading_door.fadeToggle then
			fading_door:fadeToggleActive()
		else
			fading_door:fadeActivate()
		end

		bKeypads.FadingDoors:SetCrackOwner(fading_door, bKeypads.FadingDoors:GetController(fading_door))

		return true
	end

	-- Referme une porte maintenue ouverte, qu'elle le soit par un keypad cracke ou non
	function bKeypads.FadingDoors:CloseCrackOpen(fading_door)
		local crackOwner = bKeypads.FadingDoors:GetCrackOwner(fading_door)

		-- C'est le keypad cracke qui detient l'etat de la porte : c'est lui qui la referme.
		-- (S'il est proprietaire sans detenir l'etat -- porte deja ouverte au coup de belier --
		-- on referme la porte directement, plus bas.)
		if IsValid(crackOwner) and crackOwner.IsCrackedOpen and crackOwner:IsCrackedOpen() then
			crackOwner:CloseCrackedOpen()
			return
		end

		bKeypads.FadingDoors:ClearCrackOwner(fading_door)

		if not IsValid(fading_door) or not bKeypads.FadingDoors:IsFadingDoor(fading_door) then return end
		if not bKeypads.FadingDoors:IsFaded(fading_door) then return end

		if fading_door.fadeToggle then
			fading_door:fadeToggleActive()
		else
			fading_door:fadeDeactivate()
		end
	end
end

--## STOOL ##--

bKeypads.FadingDoors.STOOL = {}

function bKeypads.FadingDoors.STOOL.Reset(self)
	self:SetOperation(0)
	self:SetStage(0)
end

function bKeypads.FadingDoors.STOOL.LeftClick(self, tr)
	if (
		not IsValid(self:GetOwner()) or
		not bKeypads.FadingDoors:CanFadingDoor(tr.Entity) or
		not bKeypads.Permissions:Check(self:GetOwner(), "fading_doors/create")
	) then return false end

	if not bKeypads.STOOL:CheckLimit(self:GetOwner(), bKeypads.STOOL.LIMIT_FADING_DOORS) then return true end

	-- Create/Update fading door
	if not tr.Entity.bKeypad then
		if not list.Contains("bKeypads_FDoorMaterials", self:GetClientInfo("mat")) then return false end

		if SERVER then
			bKeypads.FadingDoors:Create(
				self:GetOwner(),
				tr.Entity,
				self:GetClientNumber("toggle") == 1,
				self:GetClientNumber("reversed") == 1,
				self:GetClientInfo("mat"),
				self:GetClientInfo("opensound"),
				self:GetClientInfo("activesound"),
				self:GetClientInfo("closesound"),
				self:GetClientNumber("key")
			)
		elseif IsFirstTimePredicted() then
			if bKeypads.FadingDoors:IsFadingDoor(tr.Entity) then
				notification.AddLegacy(L"FadingDoorUpdated", NOTIFY_GENERIC, 4)
				surface.PlaySound("buttons/button5.wav")
			else
				notification.AddLegacy(L"FadingDoorCreated", NOTIFY_GENERIC, 2)
				surface.PlaySound("buttons/button5.wav")
			end
		end

		return true
	end

	return false
end

local copyDictionary = {
	["Toggle"] = "toggle",
	["Reversed"] = "reversed",
	["FadeMaterial"] = "mat",
	["ActiveSound"] = "activesound",
	["OpenSound"] = "opensound",
	["CloseSound"] = "closesound",
	["KeyboardButton"] = "key",
}
function bKeypads.FadingDoors.STOOL.RightClick(self, tr)
	if (
		not IsValid(self:GetOwner()) or
		not bKeypads.FadingDoors:IsFadingDoor(tr.Entity) or
		not bKeypads.Permissions:Check(self:GetOwner(), "fading_doors/create")
	) then return false end

	if CLIENT and IsFirstTimePredicted() then
		local config = bKeypads.FadingDoors:GetConfig(tr.Entity)
		for option, cvar in pairs(copyDictionary) do
			local ConVar = GetConVar("bkeypads_fading_door_" .. cvar)
			local val = config[option]
			if val ~= nil then
				if isbool(val) then
					ConVar:SetBool(val)
				elseif isnumber(val) then
					if val % 0 == 0 then
						ConVar:SetInt(val)
					else
						ConVar:SetFloat(val)
					end
				else
					ConVar:SetString(val)
				end
			end
		end

		notification.AddLegacy(L"FadingDoorSettingsCopied", NOTIFY_GENERIC, 2)
		surface.PlaySound("buttons/button5.wav")
	end

	return true
end

function bKeypads.FadingDoors.STOOL.Reload(self, tr)
	if not bKeypads.FadingDoors:IsFadingDoor(tr.Entity) then return end

	if SERVER then
		bKeypads.FadingDoors:Remove(tr.Entity)
	elseif IsFirstTimePredicted() then
		notification.AddLegacy(L"FadingDoorRemoved", NOTIFY_ERROR, 2)
		surface.PlaySound("buttons/button6.wav")
	end

	return true
end

if CLIENT then
	local function HelpCategory_OnToggle(self)
		if not self:GetExpanded() then
			cookie.Set("bkeypads_fading_doors_help_viewed", 1)
		end
	end

	function bKeypads.FadingDoors.STOOL.BuildCPanel(CPanel)
		bKeypads:InjectSmoothScroll(CPanel)
		bKeypads:STOOLMatrix(CPanel)

		local KeypadOnlyFadingDoor = bKeypads:AddHelp(CPanel, L"KeypadOnlyFadingDoor")
		KeypadOnlyFadingDoor:DockMargin(0, 0, 0, 0)

		local FadingDoorLinkTip = bKeypads:AddHelp(CPanel, L"FadingDoorLinkTip")
		FadingDoorLinkTip:DockMargin(0, 0, 0, 0)

		CPanel.HelpCategory = vgui.Create("DForm", CPanel)
		CPanel.HelpCategory:SetLabel(L"Help")
		CPanel.HelpCategory:SetExpanded(cookie.GetNumber("bkeypads_fading_doors_help_viewed", 0) == 0)
		CPanel.HelpCategory.OnToggle = HelpCategory_OnToggle

			CPanel.Video = vgui.Create("bKeypads.DockedImage", CPanel.HelpCategory)
			CPanel.Video:SetMaterial(Material("bkeypads/fading_door_animation"))
			CPanel.Video:SetAspectRatio(330 / 512)
			CPanel.HelpCategory:AddItem(CPanel.Video)

			CPanel.HelpCategory:Help(L"FadingDoorHelp"):DockMargin(0, 0, 0, 0)

			CPanel.Tutorial = vgui.Create("DButton", CPanel)
			CPanel.Tutorial:SetText(L"Tutorial")
			CPanel.Tutorial:SetIcon("icon16/emoticon_grin.png")
			CPanel.Tutorial:SetTall(25)
			CPanel.Tutorial.DoClick = function()
				bKeypads.Tutorial:OpenMenu()
			end
			CPanel.HelpCategory:AddItem(CPanel.Tutorial)

		CPanel:AddItem(CPanel.HelpCategory)

		CPanel.ConfigCategory = vgui.Create("ControlPanel", CPanel)
		CPanel.ConfigCategory:SetLabel(L"Configuration")

			local OpenButtonLabel = CPanel.ConfigCategory:Help(L"FadingDoorKey")
			OpenButtonLabel:DockMargin(0, 0, 0, 0)
			OpenButtonLabel:SetContentAlignment(5)
			OpenButtonLabel:SetWrap(false)

			local OpenButton = vgui.Create("DBinder", CPanel)
			OpenButton:SetConVar("bkeypads_fading_door_key")
			OpenButton.bKeypads_Tooltip = L"FadingDoorKeyTip" .. "\n" .. L"FadingDoorLinkTip" .. "\n" .. L"DBinderTip"
			CPanel.ConfigCategory:AddItem(OpenButton)

			local Reversed = CPanel.ConfigCategory:CheckBox(L"Reversed", "bkeypads_fading_door_reversed")
			CPanel.ConfigCategory:CheckBox(L"ToggleActive", "bkeypads_fading_door_toggle")

			if bKeypads.Config.FadingDoors.EnableSounds then
				local SoundPreviewID = 0
				local ActiveSound
				local function PlaySoundOverride(self, ...)
					self:_OnCursorEntered(...)

					if IsValid(ActiveSound) then
						ActiveSound:Stop()
						ActiveSound = nil
					end

					if self.Data ~= "" then
						SoundPreviewID = SoundPreviewID + 1

						local myID = SoundPreviewID

						sound.PlayFile("sound/" .. self:GetValue(), "noplay", function(station, errCode, errStr)
							if myID == SoundPreviewID and IsValid(station) then
								station:Play()
								ActiveSound = station
							end
						end)
					end
				end
				local function StopSoundOverride(self, ...)
					self:_OnCursorExited(self, ...)

					if IsValid(ActiveSound) then
						ActiveSound:Stop()
						ActiveSound = nil
					end
				end
				local function StopSoundSelectedOverride(self, ...)
					if IsValid(ActiveSound) then
						ActiveSound:Stop()
						ActiveSound = nil
					end

					return self:_OnSelect(...)
				end
				local function SoundPreviewOverride(self, ...)
					self:_OpenMenu(...)

					if IsValid(self.Menu) then
						for k, option in ipairs(self.Menu:GetCanvas():GetChildren()) do
							option._OnCursorEntered = option.OnCursorEntered
							option.OnCursorEntered = PlaySoundOverride

							option._OnCursorExited = option.OnCursorExited
							option.OnCursorExited = StopSoundOverride

							option.Data = self:GetOptionData(k)
						end
					end
				end

				local OpenSound = CPanel.ConfigCategory:ComboBox(L"OpenSound", "bkeypads_fading_door_opensound")
				OpenSound:Dock(TOP)
				OpenSound:SetTall(25)
				OpenSound:SetSortItems(false)
				OpenSound:AddChoice(L"None", "", false, "icon16/cross.png")

				local CloseSound = CPanel.ConfigCategory:ComboBox(L"CloseSound", "bkeypads_fading_door_closesound")
				CloseSound:Dock(TOP)
				CloseSound:SetTall(25)
				CloseSound:SetSortItems(false)
				CloseSound:AddChoice(L"None", "", false, "icon16/cross.png")

				for _, snd in ipairs(list.Get("bKeypads_FDoorSounds")) do
					OpenSound:AddChoice(snd)
					CloseSound:AddChoice(snd)
				end

				local ActiveSound = CPanel.ConfigCategory:ComboBox(L"ActiveSound", "bkeypads_fading_door_activesound")
				ActiveSound:Dock(TOP)
				ActiveSound:SetTall(25)
				ActiveSound:SetSortItems(false)
				ActiveSound:AddChoice(L"None", "", false, "icon16/cross.png")
				for _, snd in ipairs(list.Get("bKeypads_FDoorLoopSounds")) do
					ActiveSound:AddChoice(snd)
				end

				OpenSound._OpenMenu = OpenSound.OpenMenu
				CloseSound._OpenMenu = CloseSound.OpenMenu
				ActiveSound._OpenMenu = ActiveSound.OpenMenu
				OpenSound.OpenMenu = SoundPreviewOverride
				CloseSound.OpenMenu = SoundPreviewOverride
				ActiveSound.OpenMenu = SoundPreviewOverride

				OpenSound._OnSelect = OpenSound.OnSelect
				CloseSound._OnSelect = CloseSound.OnSelect
				ActiveSound._OnSelect = ActiveSound.OnSelect
				OpenSound.OnSelect = StopSoundSelectedOverride
				CloseSound.OnSelect = StopSoundSelectedOverride
				ActiveSound.OnSelect = StopSoundSelectedOverride

				ActiveSound._Think = ActiveSound.Think
				ActiveSound.Think = function()
					if ActiveSound._Think then ActiveSound:_Think() end

					local has_permission = bKeypads.Permissions:Cached(LocalPlayer(), "fading_doors/sounds")
					OpenSound:SetDisabled(not has_permission)
					CloseSound:SetDisabled(not has_permission)
					ActiveSound:SetDisabled(not has_permission)

					local canKeyboardPress = bKeypads.Config.FadingDoors.EnableKeyboardPress and bKeypads.Permissions:Cached(LocalPlayer(), "fading_doors/keyboard")
					if canKeyboardPress ~= OpenButtonLabel:IsVisible() then
						OpenButtonLabel:SetVisible(canKeyboardPress)
						OpenButtonLabel:InvalidateParent()
					end
					if canKeyboardPress ~= OpenButton:IsVisible() then
						OpenButton:SetVisible(canKeyboardPress)
						OpenButton:InvalidateParent()
					end
					if canKeyboardPress == KeypadOnlyFadingDoor:IsVisible() then
						KeypadOnlyFadingDoor:SetVisible(not canKeyboardPress)
						KeypadOnlyFadingDoor:InvalidateParent()
					end

					if bKeypads.Config.FadingDoors.Reversible ~= Reversed:IsVisible() then
						Reversed:SetVisible(bKeypads.Config.FadingDoors.Reversible)
						Reversed:InvalidateParent()
					end
				end
			end

			CPanel.ConfigCategory:MatSelect("bkeypads_fading_door_mat", list.Get("bKeypads_FDoorMaterials"), true, 0.33, 0.33)

		CPanel:AddItem(CPanel.ConfigCategory)

		hook.Run("bKeypads.BuildCPanel", CPanel)
	end
end

if SERVER and bKeypads_FadingDoors_Registry then
	for _, controller in pairs(bKeypads_FadingDoors_Registry) do
		if IsValid(controller) then
			controller:Remove()
		end
	end
end
bKeypads_FadingDoors_Registry = {}

do
	bKeypads.FadingDoors.PickedUp = {}
	function bKeypads.FadingDoors:AllowPickup(ply, fadingDoor, pickup)
		if not IsValid(ply) or not IsValid(fadingDoor) then return end
		if pickup then
			if bKeypads.FadingDoors:IsFaded(fadingDoor) and (not bKeypads.FadingDoors.PickedUp[fadingDoor] or not bKeypads.FadingDoors.PickedUp[fadingDoor][ply]) then
				local canPickup = hook.Run("PhysgunPickup", ply, fadingDoor)
				if canPickup then
					fadingDoor:SetCollisionGroup(COLLISION_GROUP_WORLD)

					bKeypads.FadingDoors.PickedUp[fadingDoor] = bKeypads.FadingDoors.PickedUp[fadingDoor] or {}
					bKeypads.FadingDoors.PickedUp[fadingDoor][ply] = true

					if CLIENT then
						net.Start("bKeypads.FadingDoors.Pickup")
							net.WriteEntity(fadingDoor)
						net.SendToServer()
					end
				end
			end
		else
			if bKeypads.FadingDoors.PickedUp[fadingDoor] and bKeypads.FadingDoors.PickedUp[fadingDoor][ply] then
				bKeypads.FadingDoors.PickedUp[fadingDoor][ply] = nil

				if table.IsEmpty(bKeypads.FadingDoors.PickedUp[fadingDoor]) then
					if bKeypads.FadingDoors:IsFaded(fadingDoor) then
						fadingDoor:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
						local phys = fadingDoor:GetPhysicsObject()
						if IsValid(phys) then
							phys:EnableMotion(false)
						end
					end
					bKeypads.FadingDoors.PickedUp[fadingDoor] = nil
				end
			end
		end
	end

	function bKeypads.FadingDoors:TraceActiveFadingDoor(ply)
		local wep = ply:GetActiveWeapon()
		if IsValid(wep) and wep:GetClass() == "weapon_physgun" and CurTime() >= (wep:GetNextPrimaryFire() or 0) then
			local tr = ply:GetEyeTrace()
			local rayEnts = ents.FindAlongRay(ply:EyePos(), ply:EyePos() + ply:EyeAngles():Forward() * 16384)
			for _, ent in ipairs(rayEnts) do
				if ent == ply or (IsValid(ent:GetParent()) and ent:GetParent() == ply) then
					continue
				end
				if bKeypads.FadingDoors:IsFadingDoor(ent) and bKeypads.FadingDoors:IsFaded(ent) and tr.HitPos:DistToSqr(tr.StartPos) >= ent:NearestPoint(tr.StartPos):DistToSqr(tr.StartPos) then
					return ent
				end
				break
			end
		end
	end

	hook.Add("OnPhysgunFreeze", "bKeypads.FadingDoors.CancelFade", function(wep, phys, ent, ply)
		if bKeypads.FadingDoors:IsFadingDoor(ent) and bKeypads.FadingDoors:IsFaded(ent) and bKeypads.FadingDoors.PickedUp[ent] and bKeypads.FadingDoors.PickedUp[ent][ply] and bKeypads.Permissions:Check(ply, "fading_doors/freeze_cancel") then
			ent.fadeActive = ent.fadeReversed
			bKeypads.FadingDoors:DoFade(ent)
		end
	end)

	hook.Add("PhysgunDrop", "bKeypads.FadingDoors.Drop", function(ply, ent)
		if IsValid(ent) and bKeypads.FadingDoors:IsFadingDoor(ent) then
			bKeypads.FadingDoors:AllowPickup(ply, ent, false)
		end
	end)

	if SERVER then
		util.AddNetworkString("bKeypads.FadingDoors.Pickup")
		net.Receive("bKeypads.FadingDoors.Pickup", function(_, ply)
			-- SUNSET 22/12/2026 : une demande par tick et par joueur (le jeu n'en envoie qu'une par porte saisie) : chacune
			-- coute une trace et une recherche sur 16 384 unites
			local tick = engine.TickCount()
			if ply.bKeypads_PickupTick == tick then return end
			ply.bKeypads_PickupTick = tick
			local ent = net.ReadEntity()
			if IsValid(ent) and bKeypads.FadingDoors:IsFadingDoor(ent) and ent == bKeypads.FadingDoors:TraceActiveFadingDoor(ply) then
				bKeypads.FadingDoors:AllowPickup(ply, ent, true)
			end
		end)
	else
		hook.Add("FinishMove", "bKeypads.FadingDoors.AllowPickup", function(mv)
			if mv:KeyDown(IN_ATTACK) then
				local wep = LocalPlayer():GetActiveWeapon()
				if IsValid(wep) and wep:GetClass() == "weapon_physgun" and CurTime() >= (wep:GetNextPrimaryFire() or 0) then
					local fadingDoor = bKeypads.FadingDoors:TraceActiveFadingDoor(LocalPlayer())
					if IsValid(fadingDoor) then
						bKeypads.FadingDoors:AllowPickup(LocalPlayer(), fadingDoor, true)
					end
					return
				end
			end
			if not table.IsEmpty(bKeypads.FadingDoors.PickedUp) then
				bKeypads.FadingDoors.PickedUp = {}
			end
		end)
	end
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_keycard_inventory.lua",[=[
bKeypads.Keycards = bKeypads.Keycards or {}
bKeypads.Keycards.Inventory = {}
bKeypads_Keycards_Inventory_Cards = bKeypads_Keycards_Inventory_Cards or {}
bKeypads.Keycards.Inventory.Cards = bKeypads_Keycards_Inventory_Cards

function bKeypads.Keycards.Inventory:Clear(ply)
	bKeypads.Keycards.Inventory.Cards[ply] = nil
end
hook.Add("player_spawn", "bKeypads.Keycards.Inventory.Spawn", function(data)
	if not data or not data.userid then return end
	local ply = Player(data.userid)
	if not IsValid(ply) then return end
	bKeypads.Keycards.Inventory:Clear(ply)
end)
gameevent.Listen("player_spawn")

function bKeypads.Keycards.Inventory:IsHoldingKeycard(ply, keycardID)
	return bKeypads.Keycards.Inventory.Cards[ply] ~= nil and bKeypads.Keycards.Inventory.Cards[ply][keycardID] ~= nil
end

function bKeypads.Keycards.Inventory:PickupKeycard(ply, keycard, keycardIDFallback)
	assert(IsValid(ply), "NULL player tried to pickup a keycard!")

	local keycardID = isnumber(keycard) or (IsValid(keycard) and keycard:GetID() or keycardIDFallback)
	assert(keycardID ~= 0, "Tried to pick up keycard with no ID!")

	if bKeypads.Keycards.Inventory.Cards[ply] and bKeypads.Keycards.Inventory.Cards[ply][keycardID] then return end
	bKeypads.Keycards.Inventory.Cards[ply] = bKeypads.Keycards.Inventory.Cards[ply] or {}
	bKeypads.Keycards.Inventory.Cards[ply][keycardID] = true

	--print("PICKED UP", ply, keycard, keycardIDFallback)

	if IsValid(keycard) then
		if not keycard:GetInfinite() then
			if keycard:GetQuantity() <= 0 then
				return
			elseif SERVER then
				keycard:SetQuantity(keycard:GetQuantity() - 1)

				hook.Run("bKeypads.Keycard.PickedUp", ply, keycard, keycard:GetQuantity())

				if keycard:GetQuantity() == 0 and not keycard:GetPersist() then
					keycard:Remove()
				end
			end
		elseif SERVER then
			hook.Run("bKeypads.Keycard.PickedUp", ply, keycard)
		end
	end

	local keycardData = bKeypads.Keycards:GetByID(keycardID)
	if SERVER and keycardData and IsValid(keycardData.Keycard) and keycardData.Keycard:GetHideToHolders() then
		--keycardData.Keycard:SetCollisionRule(ply, false)
		keycardData.Keycard:SetPreventTransmit(ply, true)
	end

	if (IsValid(keycard) and keycard:GetPlayerKeycardDataBind() == ply:SteamID()) or (keycardData and keycardData.PlayerBind and keycardData.PlayerBind and #keycardData.PlayerBind > 0 and keycardData.PlayerBind == ply:SteamID()) then
		bKeypads_Keycards_Registry[keycardID] = bKeypads.Keycards:GetKeycardData(ply)

		local bkeycard = ply:GetWeapon("bkeycard")
		if IsValid(bkeycard) and not bkeycard:GetWasPickedUp() then
			bKeypads.Keycards.Inventory.Cards[ply][keycardID] = nil
			if table.IsEmpty(bKeypads.Keycards.Inventory.Cards[ply]) then
				bKeypads.Keycards.Inventory.Cards[ply] = nil
			end
		end
	end

	if SERVER then

		net.Start("bKeypads.Keycards.Inventory.Pickup")
			net.WriteEntity(ply)
			net.WriteEntity(keycard or NULL)
			net.WriteUInt(keycardID, 32)
		net.Broadcast()

		if bKeypads.Keycards.Inventory.Cards[ply] and bKeypads.Keycards.Inventory.Cards[ply][keycardID] then
			local bkeycard = ply:GetWeapon("bkeycard")
			if not IsValid(bkeycard) then
				bkeycard = ply:Give("bkeycard")
				bkeycard:EmitSound("weapons/smg1/switch_burst.wav", 55, 100, 1, CHAN_WEAPON)
				if IsValid(bkeycard) then
					bkeycard:SetWasPickedUp(true)
				end
			end

			if IsValid(bkeycard) then
				bkeycard:SetSelectedKeycard(keycardID)
			end
		end

	elseif IsValid(bKeypads_Keycard_Inventory) then

		bKeypads_Keycard_Inventory.keycardsContainer:Populate()

	end
end

function bKeypads.Keycards.Inventory:RemoveKeycard(ply, keycardID)
	--print("REMOVED KEYCARD", ply, keycardID)

	if keycardID ~= 0 then
		if not bKeypads.Keycards.Inventory.Cards[ply] or not bKeypads.Keycards.Inventory.Cards[ply][keycardID] then return false end

		bKeypads.Keycards.Inventory.Cards[ply][keycardID] = nil
		if table.IsEmpty(bKeypads.Keycards.Inventory.Cards[ply]) then
			bKeypads.Keycards.Inventory.Cards[ply] = nil
		end
	end

	if SERVER then

		local rootKeycard = bKeypads.Keycards:GetByID(keycardID)
		if rootKeycard and IsValid(rootKeycard.Keycard) and rootKeycard.Keycard:GetHideToHolders() then
			--rootKeycard.Keycard:SetCollisionRule(ply, true)
			rootKeycard.Keycard:SetPreventTransmit(ply, false)
		end

		if keycardID ~= 0 then
			net.Start("bKeypads.Keycards.Inventory.Remove")
				net.WriteEntity(ply)
				net.WriteUInt(keycardID, 32)
			net.Broadcast()
		end

		local bkeycard = ply:GetWeapon("bkeycard")
		if IsValid(bkeycard) and bkeycard:GetSelectedKeycard() == keycardID then
			if bkeycard:GetWasPickedUp() then
				local heldKeycards = bKeypads.Keycards.Inventory:GetHeldKeycards(ply)
				local switchTo = heldKeycards ~= nil and next(heldKeycards) or nil
				if switchTo then
					bkeycard:SetSelectedKeycard(switchTo)
				else
					ply:StripWeapon("bkeycard")
					if ply:Alive() then ply:SwitchToDefaultWeapon() end
				end
			elseif keycardID ~= 0 then
				bkeycard:SetSelectedKeycard(0)
			else
				ply:StripWeapon("bkeycard")
				if ply:Alive() then ply:SwitchToDefaultWeapon() end
			end
		end

	elseif ply == LocalPlayer() and IsValid(bKeypads_Keycard_Inventory) then

		bKeypads_Keycard_Inventory.keycardsContainer:Populate()

	end

	return true
end

function bKeypads.Keycards.Inventory:DropKeycard(ply, keycardID, force)
	if force ~= true then
		local canDrop
		if keycardID == 0 then
			canDrop = bKeypads.Config.Keycards.CanDropSpawnedWithKeycard and bKeypads.Permissions:Check(ply, "keycards/drop_spawned")
		else
			canDrop = bKeypads.Config.Keycards.CanDropKeycard and bKeypads.Permissions:Check(ply, "keycards/drop")
		end
		if not canDrop then return end
	else
		assert(SERVER, "Can't force drop keycard on the client!")
	end

	local keycard = ply:GetWeapon("bkeycard")
	if not IsValid(keycard) or (force ~= true and keycard:GetBeingScanned()) then return end

	if not bKeypads.Keycards.Inventory:RemoveKeycard(ply, keycardID) then return end

	if SERVER then

		local _, keycard = bKeypads.Keycards:SpawnKeycard(keycardID, ply)
		hook.Run("bKeypads.Keycard.Dropped", ply, keycard)

	elseif ply == LocalPlayer() then

		net.Start("bKeypads.Keycards.Inventory.Drop")
			net.WriteUInt(keycardID, 32)
		net.SendToServer()

	end
end

function bKeypads.Keycards.Inventory:GetHeldKeycards(ply)
	return bKeypads.Keycards.Inventory.Cards[ply]
end

function bKeypads.Keycards.Inventory:SwitchKeycard(ply, keycardID)
	local bkeycard = ply:GetWeapon("bkeycard")
	if not IsValid(bkeycard) or bkeycard:GetBeingScanned() then return end

	if keycardID == 0 then
		if bkeycard:GetWasPickedUp() then return end
	else
		if not bKeypads.Keycards.Inventory:IsHoldingKeycard(ply, keycardID) then return end
	end

	if SERVER then
		bkeycard:SetSelectedKeycard(keycardID)
		hook.Run("bKeypads.Keycard.Selected", ply, keycardID, bkeycard)
	elseif ply == LocalPlayer() then
		net.Start("bKeypads.Keycards.Inventory.Switch")
			net.WriteUInt(keycardID, 32)
		net.SendToServer()
	end
end

if SERVER then
	hook.Add("canDropWeapon", "bKeypads.DarkRP.canDropWeapon", function(ply, wep)
		if wep:GetClass() == "bkeycard" then
			return false
		end
	end)
end

if SERVER then
	util.AddNetworkString("bKeypads.Keycards.Inventory.Pickup")
	util.AddNetworkString("bKeypads.Keycards.Inventory.Drop")
	util.AddNetworkString("bKeypads.Keycards.Inventory.Remove")
	util.AddNetworkString("bKeypads.Keycards.Inventory.Switch")

	net.Receive("bKeypads.Keycards.Inventory.Drop", function(_, ply)
		bKeypads.Keycards.Inventory:DropKeycard(ply, net.ReadUInt(32))
	end)

	net.Receive("bKeypads.Keycards.Inventory.Switch", function(_, ply)
		bKeypads.Keycards.Inventory:SwitchKeycard(ply, net.ReadUInt(32))
	end)
else
	net.Receive("bKeypads.Keycards.Inventory.Pickup", function()
		bKeypads.Keycards.Inventory:PickupKeycard(net.ReadEntity(), net.ReadEntity(), net.ReadUInt(32))
	end)

	net.Receive("bKeypads.Keycards.Inventory.Remove", function()
		bKeypads.Keycards.Inventory:RemoveKeycard(net.ReadEntity(), net.ReadUInt(32))
	end)
end

if CLIENT then
	if IsValid(bKeypads_Keycard_Inventory) then
		bKeypads_Keycard_Inventory:Remove()
	end

	local KeycardModelPanels

	local KEYCARD_ACTIVE = -1
	local KEYCARD_PLAYER = 0

	local width
	local marginBottom

	local tileSpacing
	local tileRowCount
	local tileSize

	local activeTileWidth
	local activeTileHeight
	local activeTileSpacing

	local function InventoryScreenScale()
		width = (800 / 1920) * ScrW()
		marginBottom = (50 / 1920) * ScrW()

		tileSpacing = (10 / 1920) * ScrW()
		tileRowCount = math.ceil((7 / 1920) * ScrW())
		tileSize = (width - ((tileRowCount - 1) * tileSpacing)) / tileRowCount

		activeTileWidth = (300 / 1920) * ScrW()
		activeTileHeight = (200 / 1920) * ScrW()
		activeTileSpacing = marginBottom / 2
	end
	InventoryScreenScale()
	hook.Add("OnScreenSizeChanged", "bKeypads.Keycard.Inventory.ScreenScale", InventoryScreenScale)

	local InventoryThinkCache, InventoryThinkCacheFrame
	local function InventoryThink()
		if not InventoryThinkCache or InventoryThinkCacheFrame ~= FrameNumber() then
			local keycardWeapon = LocalPlayer():GetActiveWeapon()
			InventoryThinkCache = LocalPlayer():Alive() and IsValid(keycardWeapon) and keycardWeapon:GetClass() == "bkeycard"
		end
		return InventoryThinkCache
	end

	local examineKeycardDMenu
	local function GetExaminationKeycard()
		if not InventoryThink() then return end
		if IsValid(examineKeycardDMenu) then
			return examineKeycardDMenu.m_examineKeycard, examineKeycardDMenu.m_examineKeycardID
		else
			local hovered = vgui.GetHoveredPanel()
			if IsValid(hovered) and hovered.m_bIsbKeycardPanel and hovered.m_iKeycardID and hovered.m_iKeycardID ~= KEYCARD_ACTIVE then
				return hovered.Entity, hovered.m_iKeycardID
			end
		end
		return LocalPlayer():GetActiveWeapon(), LocalPlayer():GetActiveWeapon():GetSelectedKeycard()
	end

	local function keycardPanel_Paint(self, w, h)
		if not InventoryThink() then return end

		surface.SetDrawColor(0, 0, 0, 200)
		surface.DrawRect(0, 0, w, h)

		if LocalPlayer():GetActiveWeapon():GetSelectedKeycard() == self.m_iKeycardID then
			surface.SetDrawColor(bKeypads.COLOR.GMODBLUE)
			surface.DrawOutlinedRect(0, 0, w, h, 3)
		elseif select(2, GetExaminationKeycard()) == self.m_iKeycardID then
			surface.SetDrawColor(bKeypads.COLOR.GMODBLUE)
			surface.DrawOutlinedRect(0, 0, w, h, 3)
		else
			surface.SetDrawColor(150, 150, 150, 255)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		DModelPanel.Paint(self, w, h)
	end

	local function keycardPanel_OnMousePressed(self, m)
		if (m == MOUSE_LEFT or m == MOUSE_RIGHT) then self._m = m end
	end
	local function keycardPanel_OnMouseReleased(self, m)
		if self._m == m and InventoryThink() then
			local bkeycard = LocalPlayer():GetActiveWeapon()

			surface.PlaySound("weapons/ar2/ar2_empty.wav")

			local DMenu = DermaMenu(nil, self)

			examineKeycardDMenu = DMenu
			DMenu.m_examineKeycard = self.Entity
			DMenu.m_examineKeycardID = self.m_iKeycardID

			DMenu:AddOption(self.Entity:GetKeycardName()):SetIcon("icon16/tag_blue.png")
			DMenu:AddSpacer()

			local KeycardLevels, SubMenu = DMenu:AddSubMenu(bKeypads.L"KeycardLevels")
			SubMenu:SetIcon("icon16/vcard.png")

			for _, level in ipairs(self.Entity:GetLevels()) do
				bKeypads.DermaMenuOption_Color(KeycardLevels:AddOption("[" .. level .. "] " .. bKeypads.Keycards.Levels[level].Name), bKeypads.Keycards.Levels[level].Color)
			end

			if bkeycard:GetSelectedKeycard() ~= self.m_iKeycardID then
				DMenu:AddOption(bKeypads.L"KeycardSwitch", function()

					bKeypads.Keycards.Inventory:SwitchKeycard(LocalPlayer(), self.m_iKeycardID)

				end):SetIcon("icon16/arrow_switch.png")
			end

			local canDrop
			if self.m_iKeycardID == 0 then
				canDrop = bKeypads.Config.Keycards.CanDropSpawnedWithKeycard and bKeypads.Permissions:Check(LocalPlayer(), "keycards/drop_spawned")
			else
				canDrop = bKeypads.Config.Keycards.CanDropKeycard and bKeypads.Permissions:Check(LocalPlayer(), "keycards/drop")
			end
			if canDrop then
				DMenu:AddOption(bKeypads.L"KeycardDrop", function()

					surface.PlaySound("weapons/iceaxe/iceaxe_swing1.wav")

					bKeypads.Keycards.Inventory:DropKeycard(LocalPlayer(), self.m_iKeycardID)

				end):SetIcon("icon16/delete.png")
			end

			DMenu:Open()
		end
		self._m = nil
	end

	local function keycardPanel_GetKeycardColor(self)
		return (self.m_KeycardMetadata or {}).Color or bKeypads.COLOR.RED
	end
	local function keycardPanel_GetKeycardName(self)
		return self.m_KeycardMetadata.Name or bKeypads.L("KeycardLevel"):format(self.m_iPrimaryLevel)
	end
	local function keycardPanel_GetLevels(self)
		return self.m_KeycardData.Levels
	end
	local function keycardPanel_GetPlayerModel(self)
		return self.m_KeycardData.PlayerModel
	end
	local function keycardPanel_GetSteamID(self)
		return self.m_KeycardData.SteamID
	end
	local function keycardPanel_GetTeam(self)
		return self.m_KeycardData.Team
	end
	local function keycardPanel_GetHash(self)
		return self.m_Hash
	end

	local function activeTile_OnMouseReleased(self, m)
		if self._m == m then
			local KeycardModelPanel = KeycardModelPanels[LocalPlayer():GetActiveWeapon():GetSelectedKeycard()]
			if IsValid(KeycardModelPanel) then
				KeycardModelPanel:OnMousePressed(m)
				KeycardModelPanel:OnMouseReleased(m)
			end
		end
		self._m = nil
	end

	local function KeycardModelPanel_PreDrawModel(self)
		if not InventoryThink() then return end

		if self.m_iKeycardID == KEYCARD_ACTIVE then
			local examineKeycard, examineKeycardID = GetExaminationKeycard()

			if self.m_iTextureKeycardID ~= examineKeycardID then
				self.m_iTextureKeycardID = examineKeycardID
				self.Entity.KeycardColor = examineKeycard:GetKeycardColor()
			end

			bKeypads.Keycards.Textures:Draw(bKeypads.Keycards.Textures.TOP, self.Entity, examineKeycard)
		else
			bKeypads.Keycards.Textures:Draw(bKeypads.Keycards.Textures.TOP, self.Entity)
		end
	end
	local function KeycardModelPanel_SetKeycardID(self, keycardID)
		self.m_iKeycardID = keycardID

		if keycardID ~= KEYCARD_ACTIVE then
			local keycard = keycardID == KEYCARD_PLAYER and bKeypads.Keycards:GetKeycardData(LocalPlayer()) or bKeypads.Keycards:GetByID(keycardID)

			self.Entity.m_iPrimaryLevel   = keycard.PrimaryLevel
			self.Entity.m_KeycardMetadata = bKeypads.Keycards.Levels[keycard.PrimaryLevel]
			self.Entity.m_KeycardData     = keycard
			self.Entity.m_Hash            = util.CRC((keycard.SteamID or "") .. (keycard.PlayerModel or "") .. table.concat(keycard.Levels, ",") .. (keycard.Team or ""))

			self.Entity.GetKeycardColor   = keycardPanel_GetKeycardColor
			self.Entity.GetKeycardName    = keycardPanel_GetKeycardName
			self.Entity.GetLevels         = keycardPanel_GetLevels
			self.Entity.GetPlayerModel    = keycardPanel_GetPlayerModel
			self.Entity.GetSteamID        = keycardPanel_GetSteamID
			self.Entity.GetTeam           = keycardPanel_GetTeam
			self.Entity.GetHash           = keycardPanel_GetHash
		end
	end
	local function KeycardModelPanel_LayoutSpin(self)
		local mn, mx = self.Entity:GetRenderBounds()
		local size = 0
		size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
		size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
		size = math.max(size, math.abs(mn.z) + math.abs(mx.z))

		local CamPos = Vector(size, size, size)
		local LookAt = (mn + mx) * 0.5

		self:SetFOV(45)
		self:SetCamPos(CamPos)
		self:SetLookAt(LookAt)
	end
	local function KeycardModelPanel_LayoutExamine(self)
		self.LayoutEntity = bKeypads.noop
		self:SetFOV(30)
		self:SetCamPos(Vector(0,0,10))
		self:SetLookAng(Angle(90, 270, 0))
	end
	local function KeycardModelPanel(parent, keycardID)
		local keycardPanel = vgui.Create("DModelPanel", parent)

		keycardPanel.m_bIsbKeycardPanel = true

		keycardPanel.SetKeycardID = KeycardModelPanel_SetKeycardID
		keycardPanel.LayoutSpin = KeycardModelPanel_LayoutSpin
		keycardPanel.LayoutExamine = KeycardModelPanel_LayoutExamine

		keycardPanel.PreDrawModel = KeycardModelPanel_PreDrawModel
		keycardPanel.OnMousePressed = keycardPanel_OnMousePressed
		keycardPanel.OnMouseReleased = keycardPanel_OnMouseReleased

		keycardPanel:SetMouseInputEnabled(true)
		keycardPanel:SetCursor("hand")

		keycardPanel:SetModel(bKeypads.MODEL.KEYCARD)
		keycardPanel.Entity.bKeycard = true

		if keycardID then
			keycardPanel:SetKeycardID(keycardID)
		end

		return keycardPanel
	end

	local function bKeypads_Keycard_Inventory_PerformLayout(self, w, h)
		if self._w == w and self._h == h and self._c == #self:GetChildren() then return end
		self._w, self._h, self._c = w, h, #self:GetChildren()

		self:SizeToChildren(false, true)
		self:CenterHorizontal()
		self:AlignBottom(marginBottom)
	end

	local function bKeypads_Keycard_Inventory_Think(self, w, h)
		if not InventoryThink() then
			self:Remove()
		end
	end

	local function keycardsContainer_PerformLayout(self, w, h)
		for i, keycard in ipairs(self:GetChildren()) do
			keycard:SetPos(((i - 1) % (tileRowCount - 1)) * (tileSize + tileSpacing), math.floor(i / tileRowCount) * (tileSize + tileSpacing))
		end

		self:SizeToChildren(true, true)
		self:AlignTop(activeTileHeight + activeTileSpacing)
		self:CenterHorizontal()
		self:InvalidateParent()
	end

	local function focusMouse(self)
		if FrameNumber() - self.m_iFrameStart >= 2 then
			input.SetCursorPos(self:LocalToScreen(self:GetWide() / 2, self:GetTall() / 2))
			self.Think = nil
		end
	end

	function bKeypads.Keycards.Inventory:Show()
		if not InventoryThink() then return end

		if IsValid(bKeypads_Keycard_Inventory) then
			bKeypads_Keycard_Inventory:Remove()
		end

		KeycardModelPanels = {}

		local selectedKeycardPanel

		bKeypads_Keycard_Inventory = vgui.Create("EditablePanel")
		bKeypads_Keycard_Inventory.Paint = nil
		bKeypads_Keycard_Inventory:SetWide(width)
		bKeypads_Keycard_Inventory:MakePopup()
		bKeypads_Keycard_Inventory:SetKeyboardInputEnabled(false)
		bKeypads_Keycard_Inventory:SetMouseInputEnabled(true)
		bKeypads_Keycard_Inventory.PerformLayout = bKeypads_Keycard_Inventory_PerformLayout
		bKeypads_Keycard_Inventory.Think = bKeypads_Keycard_Inventory_Think

		local activeTileContainer = vgui.Create("DPanel", bKeypads_Keycard_Inventory)
		activeTileContainer.Paint = nil
		activeTileContainer:SetSize(activeTileWidth, activeTileHeight + activeTileSpacing)
		activeTileContainer:CenterHorizontal()

			local activeTile = KeycardModelPanel(activeTileContainer, KEYCARD_ACTIVE)
			activeTile:LayoutExamine()
			activeTile:SetSize(activeTileWidth, activeTileHeight)
			activeTile.OnMouseReleased = activeTile_OnMouseReleased

		local keycardsContainer = vgui.Create("DPanel", bKeypads_Keycard_Inventory)
		bKeypads_Keycard_Inventory.keycardsContainer = keycardsContainer
		keycardsContainer.Paint = nil
		keycardsContainer.PerformLayout = keycardsContainer_PerformLayout
		keycardsContainer.Populate = function()
			keycardsContainer:Clear()
			keycardsContainer.m_iTileCount = 0

			if not LocalPlayer():GetActiveWeapon():GetWasPickedUp() then
				local keycardPanel = KeycardModelPanel(keycardsContainer, KEYCARD_PLAYER)
				keycardPanel:LayoutSpin()
				keycardPanel:SetSize(tileSize, tileSize)
				keycardPanel.Paint = keycardPanel_Paint

				KeycardModelPanels[KEYCARD_PLAYER] = keycardPanel

				keycardsContainer.m_iTileCount = keycardsContainer.m_iTileCount + 1

				if not selectedKeycardPanel and LocalPlayer():GetActiveWeapon():GetSelectedKeycard() == 0 then
					selectedKeycardPanel = keycardPanel
				end
			end

			local heldKeycards = bKeypads.Keycards.Inventory:GetHeldKeycards(LocalPlayer())
			if heldKeycards then
				local sortKeycards = {}
				for keycardID in pairs(heldKeycards) do
					local keycardData = bKeypads.Keycards:GetByID(keycardID)
					local power = (keycardData.PrimaryLevel ^ 2) + #keycardData.Levels
					sortKeycards[keycardID] = power
				end
				for keycardID in SortedPairsByValue(sortKeycards, true) do
					local keycardPanel = KeycardModelPanel(keycardsContainer, keycardID)
					keycardPanel:LayoutSpin()
					keycardPanel:SetSize(tileSize, tileSize)
					keycardPanel.Paint = keycardPanel_Paint

					KeycardModelPanels[keycardID] = keycardPanel

					keycardsContainer.m_iTileCount = keycardsContainer.m_iTileCount + 1

					if not selectedKeycardPanel and LocalPlayer():GetActiveWeapon():GetSelectedKeycard() == keycardID then
						selectedKeycardPanel = keycardPanel
					end
				end
			end

			local rows = keycardsContainer.m_iTileCount / (tileRowCount - 1)
			keycardsContainer:SetTall((math.ceil(rows) * tileSize) + ((math.ceil(rows) - 1) * tileSpacing))
			bKeypads_Keycard_Inventory:SetTall(activeTileHeight + activeTileSpacing + keycardsContainer:GetTall())
			bKeypads_Keycard_Inventory:AlignBottom(marginBottom)
		end

		keycardsContainer:Populate()

		if IsValid(selectedKeycardPanel) then
			selectedKeycardPanel.Think = focusMouse
			selectedKeycardPanel.m_iFrameStart = FrameNumber()
		end
		selectedKeycardPanel = true

		surface.PlaySound("npc/combine_soldier/gear5.wav")
	end
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_keycards.lua",[=[
bKeypads.Keycards = bKeypads.Keycards or {}

local function SanitizeConfigData()
	bKeypads.Keycards.Levels = bKeypads.Config.Keycards.Levels
	bKeypads.Keycards.Levels[1] = bKeypads.Keycards.Levels[1] or {
		Name  = "Level 1",
		Color = Color(255,0,0)
	}

	bKeypads.Keycards.SpawnWithoutKeycard = {}
	for _, v in pairs(bKeypads.Config.Keycards.SpawnWithoutKeycard) do
		bKeypads.Keycards.SpawnWithoutKeycard[v] = true
	end
end
hook.Add("bKeypads.ConfigUpdated", "bKeypads.UpdateKeycardLevels", SanitizeConfigData)
SanitizeConfigData()

hook.Add("PlayerLoadout", "bKeypads.SpawnWithKeycard", function(ply)
	if not bKeypads.Config.Keycards.SpawnWithKeycard or bKeypads.Keycards.SpawnWithoutKeycard[ply:Team()] then return end
	ply:Give("bkeycard")
end)

if SERVER then
	hook.Add("PlayerDeath", "bKeypads.DropKeycardOnDeath", function(ply)
		if not bKeypads.Config.Keycards.DropKeycardOnDeath then return end

		local bkeycard = ply:GetWeapon("bkeycard")
		if IsValid(bkeycard) and not bkeycard:GetWasPickedUp() then
			bKeypads.Keycards.Inventory:DropKeycard(ply, 0, true)
		end

		if bKeypads.Keycards.Inventory.Cards[ply] then
			for id in pairs(bKeypads.Keycards.Inventory.Cards[ply]) do
				bKeypads.Keycards.Inventory:DropKeycard(ply, id, true)
			end
		end
	end)
end

local LevelRegistry
do
	local function UpdateLevelRegistry()
		if not bKeypads.Keycards then return end

		LevelRegistry = {
			Teams = {},
			Usergroups = {},
			customChecks = {}
		}

		for level, metadata in pairs(bKeypads.Keycards.Levels) do
			if metadata.Teams then
				for i, team_index in pairs(metadata.Teams) do
					if tonumber(team_index) then
						LevelRegistry.Teams[team_index] = LevelRegistry.Teams[team_index] or {}
						table.insert(LevelRegistry.Teams[team_index], level)
					end
				end
			end
			if metadata.Usergroups then
				for _, usergroup in ipairs(metadata.Usergroups) do
					LevelRegistry.Usergroups[usergroup] = LevelRegistry.Usergroups[usergroup] or {}
					table.insert(LevelRegistry.Usergroups[usergroup], level)
				end
			end
			if metadata.customCheck then
				LevelRegistry.customChecks[metadata.customCheck] = LevelRegistry.customChecks[metadata.customCheck] or {}
				table.insert(LevelRegistry.customChecks[metadata.customCheck], level)
			end
		end

		if DarkRP and RPExtraTeams then
			for _, job in ipairs(RPExtraTeams) do
				local level = tonumber(job.KeycardLevel)
				if level then
					local team_index = job.index
					LevelRegistry.Teams[team_index] = LevelRegistry.Teams[team_index] or {}
					table.insert(LevelRegistry.Teams[team_index], level)
				end
			end
		end

		-- Sorts the ordered table
		for k, v in pairs(LevelRegistry) do
			for _k, _v in pairs(v) do
				table.sort(_v)
			end
		end
	end
	hook.Add("bKeypads.ConfigUpdated", "bKeypads.UpdateLevelRegistry", UpdateLevelRegistry)
	UpdateLevelRegistry()

	concommand.Add("bkeypads_debug_keycards", function()
		local teamLevels = {}

		MsgC("\n")
		bKeypads:print("============= TEAMS ===============")
		for team_index, levels in pairs(LevelRegistry.Teams) do
			local keycards = ""

			for _, level in ipairs(levels) do
				teamLevels[level] = teamLevels[level] or {}
				teamLevels[level][team_index] = true
				keycards = keycards .. ((bKeypads.Keycards.Levels[level] or {Name="ERROR " .. level}).Name or "Level " .. level) .. ", "
			end

			bKeypads:print("[" .. team.GetName(team_index) .. "] = (Found: " .. #levels .. ") " .. keycards:sub(1, -3), bKeypads.PRINT_TYPE_SPECIAL)
		end

		MsgC("\n")
		bKeypads:print("============ KEYCARDS =============")
		for level, teams in pairs(teamLevels) do
			local teamsStr = ""
			local teamsCount = 0

			for team_index in pairs(teams) do
				teamsStr = teamsStr .. team.GetName(team_index) .. ", "
				teamsCount = teamsCount + 1
			end

			bKeypads:print("[" .. ((bKeypads.Keycards.Levels[level] or {Name="ERROR " .. level}).Name or "Level " .. level) .. "] = (Found: " .. teamsCount .. ") " .. teamsStr:sub(1, -3), bKeypads.PRINT_TYPE_SPECIAL)
		end
		MsgC("\n")
	end)
end

local function insert_levels(keycardData, insert)
	if #insert == 1 then
		if not keycardData.LevelsDict[insert[1]] then
			table.insert(keycardData.Levels, insert[1])
			keycardData.LevelsDict[insert[1]] = true
		end
		return insert[1]
	else
		local max_level = 1
		for _, level in ipairs(insert) do
			if not keycardData.LevelsDict[level] then
				table.insert(keycardData.Levels, level)
				keycardData.LevelsDict[level] = true
			end
			max_level = math.max(max_level, level)
		end
		return max_level
	end
end

function bKeypads.Keycards:GetKeycardData(ply)
	local keycardData = {
		Levels = {},
		LevelsDict = {},
		PrimaryLevel = 1,
		SteamID = ply:SteamID(),
		PlayerModel = ply:GetModel(),
		Team = ply:Team(),
		PlayerBind = ply:SteamID()
	}

	for func, levels in pairs(LevelRegistry.customChecks) do
		if func(ply) == true then
			keycardData.PrimaryLevel = math.max(keycardData.PrimaryLevel, insert_levels(keycardData, levels))
		end
	end

	if OpenPermissions and OpenPermissions.GetUserGroups then
		if not table.IsEmpty(LevelRegistry.Usergroups) then
			local usergroups = OpenPermissions:GetUserGroups(ply)
			for usergroup in pairs(usergroups) do
				local usergroupLevels = LevelRegistry.Usergroups[usergroup]
				if usergroupLevels then
					keycardData.PrimaryLevel = math.max(keycardData.PrimaryLevel, insert_levels(keycardData, usergroupLevels))
				end
			end
		end
	else
		local usergroupLevels = LevelRegistry.Usergroups[ply:GetUserGroup()]
		if usergroupLevels then
			keycardData.PrimaryLevel = math.max(keycardData.PrimaryLevel, insert_levels(keycardData, usergroupLevels))
		end
	end

	local teamLevels = LevelRegistry.Teams[ply:Team()]
	if teamLevels then
		keycardData.PrimaryLevel = math.max(keycardData.PrimaryLevel, insert_levels(keycardData, teamLevels))
	end

	local extraLevels = hook.Run("bKeypads.GetLevels", ply, {})
	if extraLevels then
		for level in pairs(extraLevels) do
			if not keycardData.LevelsDict[level] then
				table.insert(keycardData.Levels, level)
				keycardData.LevelsDict[level] = true
			end
			keycardData.PrimaryLevel = math.max(keycardData.PrimaryLevel, level)
		end
	end

	table.sort(keycardData.Levels)

	return keycardData
end

bKeypads_Keycards_ID = bKeypads_Keycards_ID or 0
bKeypads_Keycards_Registry = bKeypads_Keycards_Registry or {}
function bKeypads.Keycards:GetByID(ID)
	return bKeypads_Keycards_Registry[ID]
end
if SERVER then
	function bKeypads.Keycards:AssignID(droppedKeycard)
		if droppedKeycard:GetIsChildKeycard() then return end

		local id
		if droppedKeycard:GetID() ~= 0 then
			id = droppedKeycard:GetID()
		else
			bKeypads_Keycards_ID = bKeypads_Keycards_ID + 1
			id = bKeypads_Keycards_ID
		end

		droppedKeycard:SetID(id)
		--print("Assigned ID", id, droppedKeycard)
	end
	for _, droppedKeycard in ipairs(ents.GetAll()) do
		if droppedKeycard:GetClass() ~= "bkeycard_pickup" then continue end
		bKeypads.Keycards:AssignID(droppedKeycard)
	end
end

if SERVER then
	function bKeypads.Keycards:SpawnKeycard(keycard, ply)
		if ply:Alive() then ply:DoAnimationEvent(ACT_GMOD_GESTURE_ITEM_DROP) end

		local ent = ents.Create("bkeycard_pickup")
		ent.m_DroppedBy = ply:SteamID()
		ent:SetQuantity(1)
		ent:SetTouchToPickup(false)
		ent:SetPhysicsEnabled(true)

		if keycard == 0 then
			assert(IsValid(ply), "Tried to drop the personal keycard of an invalid player!")

			local keycardData = bKeypads.Keycards:GetKeycardData(ply)
			ent:SetSteamID(ply:SteamID())
			ent:SetPlayerModel(ply:GetModel())
			ent:SetTeam(ply:Team())
			ent:SetLevelsStr(table.concat(keycardData.Levels, ","))
			ent:SetPlayerKeycardDataBind(ply:SteamID())
		else
			local keycardData = bKeypads.Keycards:GetByID(keycard)
			ent:SetIsChildKeycard(true)
			ent:SetID(keycard)
			ent:SetLevelsStr(table.concat(keycardData.Levels, ","))
			ent:SetSteamID(keycardData.SteamID or "")
			ent:SetPlayerModel(keycardData.PlayerModel or "models/player/kleiner.mdl")
			ent:SetTeam(keycardData.Team or 0)
		end

		-- shamelessly stolen from DarkRP
		-- https://github.com/FPtje/DarkRP/blob/cefc171d3236f979bd8d0b721ee4d8f9d6b6eda5/gamemode/modules/base/sv_util.lua#L125-L139
		local tr = util.TraceLine({
			start = ply:GetShootPos(),
			endpos = ply:GetShootPos() + ply:GetAimVector() * 50,
			filter = {ply, ent}
		})

		local ang = ply:EyeAngles()
		ang.pitch = 0
		ang.yaw = ang.yaw + 180
		ang.roll = 0
		ent:SetAngles(ang)

		local vFlushPoint = tr.HitPos - (tr.HitNormal * 512)
		vFlushPoint = ent:NearestPoint(vFlushPoint)
		vFlushPoint = ent:GetPos() - vFlushPoint
		vFlushPoint = tr.HitPos + vFlushPoint
		ent:SetPos(vFlushPoint)

		ent:Spawn()

		--print("Spawned", ent, keycard)

		return ent:GetID(), ent
	end
end

if SERVER then
	util.AddNetworkString("bKeypads.Keycards.Persistence.Save")

	function bKeypads.Keycards:DeletePersistent(ent)
		if bKeypads.Keycards.ShuttingDown or bKeypads.Keycards.BlockPersistenceSave then return end
		if IsValid(ent) and bKeypads.Keycards.Persistent and ent.bKeypads_PersistID and bKeypads.Keycards.Persistent.Keycards[ent.bKeypads_PersistID] then
			bKeypads.Keycards.Persistent.Keycards[ent.bKeypads_PersistID] = nil
			file.Write("bkeypads/persistence/" .. game.GetMap() .. "/dropped_keycards.json", util.TableToJSON(bKeypads.Keycards.Persistent))
		end
	end

	function bKeypads.Keycards:SavePersistent(ent, block_write_file)
		if bKeypads.Keycards.ShuttingDown or bKeypads.Keycards.BlockPersistenceSave then return end

		if not bKeypads.Keycards.Persistent then
			bKeypads:print("Refusing to write to the dropped keycards persistence file because it is corrupted!", bKeypads.PRINT_TYPE_BAD, "PERSISTENCE")

			bKeypads:print("If you want to use persistence again, you'll have to delete the persistence file.", bKeypads.PRINT_TYPE_BAD, "PERSISTENCE")
			bKeypads:print("The persistence file can be found in:", bKeypads.PRINT_TYPE_BAD, "PERSISTENCE")
			bKeypads:print("garrysmod/data/bkeypads/persistence/" .. game.GetMap() .. "/dropped_keycards.json", bKeypads.PRINT_TYPE_SPECIAL, "PERSISTENCE")

			return
		end

		if not ent:GetInfinite() and ent:GetQuantity() == 0 then return end

		if not ent.bKeypads_PersistID then
			bKeypads.Keycards.Persistent.ID = bKeypads.Keycards.Persistent.ID + 1
			ent.bKeypads_PersistID = bKeypads.Keycards.Persistent.ID
		end

		ent:SetPersist(true)

		local prevSaveData = bKeypads.Keycards.Persistent.Keycards[ent.bKeypads_PersistID]
		local saveData = {
			Infinite = ent:GetInfinite() or nil,
			Quantity = not ent:GetInfinite() and (prevSaveData ~= nil and prevSaveData.Quantity or ent:GetQuantity()) or nil,
			PlayerModel = ent:GetPlayerModel(),
			HideToHolders = ent:GetHideToHolders() or nil,
			Levels = ent:GetLevelsStr(),
			TouchToPickup = ent:GetTouchToPickup() or nil,
			Pos = not ent:GetPhysicsEnabled() and (prevSaveData ~= nil and prevSaveData.Pos) or ent:GetPos(),
			Angles = not ent:GetPhysicsEnabled() and (prevSaveData ~= nil and prevSaveData.Angles) or ent:GetAngles()
		}

		if prevSaveData then
			saveData.PhysicsEnabled = prevSaveData.Physics
		else
			saveData.PhysicsEnabled = ent:GetPhysicsEnabled()
		end

		bKeypads.Keycards.Persistent.Keycards[ent.bKeypads_PersistID] = saveData

		if not block_write_file and not table.IsEmpty(bKeypads.Keycards.Persistent.Keycards) then
			file.CreateDir("bkeypads/persistence/" .. game.GetMap())
			file.Write("bkeypads/persistence/" .. game.GetMap() .. "/dropped_keycards.json", util.TableToJSON(bKeypads.Keycards.Persistent))
		end
	end

	function bKeypads.Keycards:SaveAllPersistent()
		if bKeypads.Keycards.ShuttingDown or bKeypads.Keycards.BlockPersistenceSave then return end

		for _, v in ipairs(ents.GetAll()) do
			if v:GetClass() == "bkeycard_pickup" and v.bKeypads_PersistID then
				bKeypads.Keycards:SavePersistent(v, true)
			end
		end

		if bKeypads.Keycards.Persistent.Keycards and not table.IsEmpty(bKeypads.Keycards.Persistent.Keycards) then
			file.CreateDir("bkeypads/persistence/" .. game.GetMap())
			file.Write("bkeypads/persistence/" .. game.GetMap() .. "/dropped_keycards.json", util.TableToJSON(bKeypads.Keycards.Persistent))
		end
	end

	function bKeypads.Keycards:SpawnPersistent(saveData)
		bKeypads.Keycards.Persistent = saveData

		local spawned = 0
		for i, keycard in pairs(saveData.Keycards) do
			spawned = spawned + 1

			local ent = ents.Create("bkeycard_pickup")
			ent.bKeypads_PersistID = i
			ent:SetPersist(true)
			ent:SetInfinite(keycard.Infinite or false)
			if not keycard.Infinite then
				ent:SetQuantity(keycard.Quantity)
			end
			ent:SetLevelsStr(keycard.Levels)
			ent:SetPlayerModel(keycard.PlayerModel or "models/player/kleiner.mdl")
			ent:SetTouchToPickup(keycard.TouchToPickup or false)
			ent:SetPhysicsEnabled(keycard.PhysicsEnabled or false)
			ent:SetHideToHolders(keycard.HideToHolders or false)
			ent:SetPos(keycard.Pos)
			ent:SetAngles(keycard.Angles)
			ent:Spawn()
		end

		bKeypads:print("Spawned " .. spawned .. " persistent dropped keycard(s)", bKeypads.PRINT_TYPE_SPECIAL, "PERSISTENCE")
	end

	function bKeypads.Keycards:LoadPersistent()
		bKeypads.Keycards.BlockPersistenceSave = true

		bKeypads.Keycards.Persistent = { ID = 0, Keycards = {} }

		for _, v in ipairs(ents.GetAll()) do
			if v:GetClass() ~= "bkeycard_pickup" then continue end
			v.bKeypads_PersistID = nil
			v:SetPersist(false)
			v:Remove()
		end

		if not file.Exists("bkeypads/persistence/" .. game.GetMap() .. "/dropped_keycards.json", "DATA") then
			bKeypads.Keycards.BlockPersistenceSave = nil
			return
		end

		local droppedKeycards = file.Read("bkeypads/persistence/" .. game.GetMap() .. "/dropped_keycards.json", "DATA")
		if droppedKeycards then
			droppedKeycards = util.JSONToTable(droppedKeycards)
			if droppedKeycards then
				local succ = xpcall(bKeypads.Keycards.SpawnPersistent, function(err)
					ErrorNoHalt("\n" .. err .. "\n")
					debug.Trace()
				end, bKeypads.Keycards, droppedKeycards)

				if succ then
					bKeypads.Keycards.BlockPersistenceSave = nil
					return
				end
			end
		end

		bKeypads:print("The dropped keycards persistence file is corrupted!", bKeypads.PRINT_TYPE_BAD, "PERSISTENCE")
		bKeypads:print("Please open a support ticket and include the persistence file and the error(s) below with the ticket.\n", bKeypads.PRINT_TYPE_BAD, "PERSISTENCE")

		bKeypads:print("If you want to use persistence again, you'll have to delete the persistence file.", bKeypads.PRINT_TYPE_BAD, "PERSISTENCE")
		bKeypads:print("The persistence file can be found in:", bKeypads.PRINT_TYPE_BAD, "PERSISTENCE")
		bKeypads:print("garrysmod/data/bkeypads/persistence/" .. game.GetMap() .. "/dropped_keycards.json", bKeypads.PRINT_TYPE_SPECIAL, "PERSISTENCE")

		MsgC("\n")

		bKeypads.Keycards.Persistent = nil
		bKeypads.Keycards.BlockPersistenceSave = nil
	end

	bKeypads:InitPostEntity(function()
		timer.Simple(1, function()
			bKeypads.Keycards:LoadPersistent()
		end)
	end)

	hook.Add("PreCleanupMap", "bKeypads.Keycards.Persistence.PreCleanupMap", function()
		bKeypads.Keycards:SaveAllPersistent()
		bKeypads.Keycards.BlockPersistenceSave = true
	end)
	hook.Add("PostCleanupMap", "bKeypads.Keycards.Persistence.PostCleanupMap", function()
		bKeypads.Keycards.BlockPersistenceSave = nil
		bKeypads.Keycards:LoadPersistent()
	end)
	hook.Add("ShutDown", "bKeypads.Keycards.Persistence.Save", function()
		bKeypads.Keycards:SaveAllPersistent()
		bKeypads.Keycards.ShuttingDown = true
	end)

	hook.Add("PhysgunDrop", "bKeypads.Keycards.Persistence.Save", function(ply, ent)
		if not bKeypads.Permissions:Check(ply, "persistence/manage_persistent_keypads") then return end
		if ent:GetClass() == "bkeycard_pickup" and ent.bKeypads_PersistID then
			bKeypads.Keycards:SavePersistent(ent)

			net.Start("bKeypads.Keycards.Persistence.Save")
			net.Send(ply)
		end
	end)
else
	net.Receive("bKeypads.Keycards.Persistence.Save", function()
		notification.AddLegacy(bKeypads.L"PersistentKeycardSave", NOTIFY_GENERIC, 3)
		surface.PlaySound("ambient/water/drip" .. math.random(1, 4) .. ".wav")
	end)
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_keypad_data.lua",[=[
bKeypads.KeypadData = {}

function bKeypads.KeypadData:AccessMatrix()
	return {
		bKeypads.ACCESS_GROUP.VERSION,

		[bKeypads.ACCESS_GROUP.PAYMENT] = false,

		[bKeypads.ACCESS_TYPE.WHITELIST] = {
			[bKeypads.ACCESS_GROUP.STEAM_FRIENDS] = false,
			[bKeypads.ACCESS_GROUP.PLAYER] = {},
			[bKeypads.ACCESS_GROUP.USERGROUP] = {},
			[bKeypads.ACCESS_GROUP.TEAM] = {},

			[bKeypads.ACCESS_GROUP.KEYCARD_LEVEL] = {},
			[bKeypads.ACCESS_GROUP.SUPERIOR_KEYCARDS] = false,

			[bKeypads.ACCESS_GROUP.DARKRP_JOB] = {},
			[bKeypads.ACCESS_GROUP.DARKRP_JOB_CATEGORY] = {},

			[bKeypads.ACCESS_GROUP.DARKRP_DOOR_GROUP] = {},
			[bKeypads.ACCESS_GROUP.DARKRP_DEMOTE_GROUP] = {},
			[bKeypads.ACCESS_GROUP.DARKRP_AGENDA_GROUP] = {},

			[bKeypads.ACCESS_GROUP.CUSTOM_LUA_FUNCTION] = {},
			[bKeypads.ACCESS_GROUP.CUSTOM_TEAM_GROUP] = {},
			[bKeypads.ACCESS_GROUP.CUSTOM_ADDON_FUNCTION] = {},

			[bKeypads.ACCESS_GROUP.HELIX_FLAG] = {},

			[bKeypads.ACCESS_GROUP.MRS_RANK] = {},
			[bKeypads.ACCESS_GROUP.MRS_SUPERIOR_RANKS] = false,
		},

		[bKeypads.ACCESS_TYPE.BLACKLIST] = {
			[bKeypads.ACCESS_GROUP.STEAM_FRIENDS] = false,
			[bKeypads.ACCESS_GROUP.PLAYER] = {},
			[bKeypads.ACCESS_GROUP.USERGROUP] = {},
			[bKeypads.ACCESS_GROUP.TEAM] = {},

			[bKeypads.ACCESS_GROUP.KEYCARD_LEVEL] = {},
			[bKeypads.ACCESS_GROUP.SUPERIOR_KEYCARDS] = false,

			[bKeypads.ACCESS_GROUP.DARKRP_JOB] = {},
			[bKeypads.ACCESS_GROUP.DARKRP_JOB_CATEGORY] = {},

			[bKeypads.ACCESS_GROUP.DARKRP_DOOR_GROUP] = {},
			[bKeypads.ACCESS_GROUP.DARKRP_DEMOTE_GROUP] = {},
			[bKeypads.ACCESS_GROUP.DARKRP_AGENDA_GROUP] = {},

			[bKeypads.ACCESS_GROUP.CUSTOM_LUA_FUNCTION] = {},
			[bKeypads.ACCESS_GROUP.CUSTOM_TEAM_GROUP] = {},
			[bKeypads.ACCESS_GROUP.CUSTOM_ADDON_FUNCTION] = {},

			[bKeypads.ACCESS_GROUP.HELIX_FLAG] = {},

			[bKeypads.ACCESS_GROUP.MRS_RANK] = {},
			[bKeypads.ACCESS_GROUP.MRS_SUPERIOR_RANKS] = false,
		},
	}
end

-- TODO programmatic access matrices

local defaultEntries = {
	bKeypads.ACCESS_GROUP.PLAYER,
	bKeypads.ACCESS_GROUP.USERGROUP,
	bKeypads.ACCESS_GROUP.TEAM,

	bKeypads.ACCESS_GROUP.KEYCARD_LEVEL,

	bKeypads.ACCESS_GROUP.DARKRP_JOB,
	bKeypads.ACCESS_GROUP.DARKRP_JOB_CATEGORY,

	bKeypads.ACCESS_GROUP.DARKRP_DOOR_GROUP,
	bKeypads.ACCESS_GROUP.DARKRP_DEMOTE_GROUP,
	bKeypads.ACCESS_GROUP.DARKRP_AGENDA_GROUP,

	bKeypads.ACCESS_GROUP.CUSTOM_LUA_FUNCTION,
	bKeypads.ACCESS_GROUP.CUSTOM_TEAM_GROUP,
	bKeypads.ACCESS_GROUP.CUSTOM_ADDON_FUNCTION,

	bKeypads.ACCESS_GROUP.HELIX_FLAG,
	bKeypads.ACCESS_GROUP.MRS_RANK,
}
function bKeypads.KeypadData:MergeAccessMatrix(accessMatrix)
	for _, key in ipairs(defaultEntries) do
		for _, access_type in ipairs(bKeypads.ACCESS_TYPES) do
			accessMatrix[access_type][key] = accessMatrix[access_type][key] or {}
		end
	end
end

function bKeypads.KeypadData:CreationData()
	return {
		GrantedKey = 0,
		GrantedDelay = 0,
		GrantedRepeats = 0,
		GrantedRepeatDelay = bKeypads.Config.Scanning.AccessGranted.MinimumRepeatDelay,

		DeniedKey = 0,
		DeniedDelay = 0,
		DeniedRepeats = 0,
		DeniedRepeatDelay = bKeypads.Config.Scanning.AccessDenied.MinimumRepeatDelay,

		--PIN = "",
		--ImageURL = "",
	}
end

--## FILE SERIALIZATION / DESERIALIZATION ##

bKeypads.KeypadData.File = {}
bKeypads.KeypadData.File.Instances = {}

do
	local function pack(...) return {...} end

	local f_debug_funcs = {"Close", "Flush", "Read", "ReadBool", "ReadByte", "ReadDouble", "ReadFloat", "ReadLine", "ReadLong", "ReadShort", "ReadULong", "ReadUShort", "Seek", "Size", "Skip", "Tell", "Write", "WriteBool", "WriteByte", "WriteDouble", "WriteFloat", "WriteLong", "WriteShort", "WriteULong", "WriteUShort"}
	local f_debug_func_overrides = {}
	for i, func in ipairs(f_debug_funcs) do
		f_debug_func_overrides[func] = function(self, ...)
			local argsStr = "\t"
			for k, v in ipairs({...}) do argsStr = argsStr .. "\t" .. tostring(v) end

			local returnArgs = pack(self.f[func](self.f, ...))

			local returnStr = "\t"
			for k, v in ipairs(returnArgs) do returnStr = returnStr .. "\t" .. tostring(v) end

			print(self.f:Tell(), func .. argsStr:sub(2) .. returnStr:sub(2))

			return unpack(returnArgs)
		end
	end

	function bKeypads.KeypadData.File:Open(name, write, path, debug)
		bKeypads.KeypadData.File:Close(name, path)

		local f = file.Open(name, write and "wb" or "rb", path)
		if debug then
			print(write and "====== FILE WRITE ======" or "====== FILE READ ======")
			local fakeFile = {f = f}
			for func, debug_func in pairs(f_debug_func_overrides) do
				fakeFile[func] = debug_func
			end
			return fakeFile
		else
			bKeypads.KeypadData.File.Instances[name .. path] = f
			return f
		end
	end

	function bKeypads.KeypadData.File:Close(name, path)
		local file_id = name .. path
		if bKeypads.KeypadData.File.Instances[file_id] ~= nil then
			bKeypads.KeypadData.File.Instances[file_id]:Close()
			bKeypads.KeypadData.File.Instances[file_id] = nil
		end
	end
end

function bKeypads.KeypadData.File:Serialize(f, accessMatrix)
	f:WriteByte(accessMatrix[1]) -- File version

	f:WriteBool(accessMatrix[bKeypads.ACCESS_GROUP.PAYMENT] ~= false)
	if accessMatrix[bKeypads.ACCESS_GROUP.PAYMENT] then
		f:WriteULong(accessMatrix[bKeypads.ACCESS_GROUP.PAYMENT])
	end

	for _, list in ipairs({accessMatrix[bKeypads.ACCESS_TYPE.WHITELIST], accessMatrix[bKeypads.ACCESS_TYPE.BLACKLIST]}) do
		local access_type_count_pointer = f:Tell()
		f:Skip(1)

		local access_type_count = 0
		for access_type, data in pairs(list) do
			if istable(data) then
				if not table.IsEmpty(data) then
					f:WriteByte(access_type)

					local access_count_pointer = f:Tell()
					f:Skip(2)

					local access_count = 0
					for access, access_data in pairs(data) do
						if access_type == bKeypads.ACCESS_GROUP.PLAYER then
							f:WriteByte(#access)
							f:Write(string.sub(access, 1, 255)) -- steamid64
							if access_data == true then
								f:WriteBool(true)
							else
								f:WriteBool(false)
								f:WriteByte(#access_data)
								f:Write(string.sub(access_data, 1, 255)) -- nick
							end
						elseif (
							access_type == bKeypads.ACCESS_GROUP.KEYCARD_LEVEL
						) then
							f:WriteUShort(access)
						else
							f:WriteByte(#access)
							f:Write(string.sub(access, 1, 255))
						end

						access_count = access_count + 1
					end

					local bounce_back_pointer = f:Tell()
					f:Seek(access_count_pointer)
					f:WriteUShort(access_count)
					f:Seek(bounce_back_pointer)

					access_type_count = access_type_count + 1
				end
			elseif isbool(data) and data == true then
				f:WriteByte(access_type)
				access_type_count = access_type_count + 1
			end
		end

		local bounce_back_pointer = f:Tell()
		f:Seek(access_type_count_pointer)
		f:WriteByte(access_type_count)
		f:Seek(bounce_back_pointer)
	end

	f:Close()
end

function bKeypads.KeypadData.File:Deserialize(f)
	local accessMatrix = bKeypads.KeypadData:AccessMatrix()

	accessMatrix[1] = f:ReadByte()

	accessMatrix[bKeypads.ACCESS_GROUP.PAYMENT] = f:ReadBool() and f:ReadULong() or false

	for _, list in ipairs({accessMatrix[bKeypads.ACCESS_TYPE.WHITELIST], accessMatrix[bKeypads.ACCESS_TYPE.BLACKLIST]}) do
		local access_type_count = f:ReadByte()
		for i=1,access_type_count do
			local access_type = f:ReadByte()
			if bKeypads.ACCESS_GROUP_BOOL[access_type] then
				list[access_type] = true
			else
				local access_count = f:ReadUShort()
				for i=1,access_count do
					if access_type == bKeypads.ACCESS_GROUP.PLAYER then
						local steamid64 = f:Read(f:ReadByte())
						local nick = f:ReadBool() or f:Read(f:ReadByte())
						list[access_type][steamid64] = nick
					elseif (
						access_type == bKeypads.ACCESS_GROUP.KEYCARD_LEVEL
					) then
						list[access_type][f:ReadUShort()] = true
					else
						list[access_type][f:Read(f:ReadByte())] = true
					end
				end
			end
		end
	end

	f:Close()

	bKeypads.KeypadData:MergeAccessMatrix(accessMatrix)

	return accessMatrix
end

--## NET SERIALIZATION / DESERIALIZATION ##--

bKeypads.KeypadData.Net = {}

function bKeypads.KeypadData.Net:Serialize(accessMatrix)
	net.WriteBool(accessMatrix[bKeypads.ACCESS_GROUP.PAYMENT] ~= false)
	if accessMatrix[bKeypads.ACCESS_GROUP.PAYMENT] then
		net.WriteUInt(accessMatrix[bKeypads.ACCESS_GROUP.PAYMENT], 32)
	end

	for _, list in ipairs({accessMatrix[bKeypads.ACCESS_TYPE.WHITELIST], accessMatrix[bKeypads.ACCESS_TYPE.BLACKLIST]}) do
		for access_type, data in pairs(list) do
			if istable(data) then
				if not table.IsEmpty(data) then
					net.WriteBool(true)
					net.WriteUInt(access_type, bKeypads.ACCESS_GROUP.BITS)

					for access, access_data in pairs(data) do
						net.WriteBool(true)
						if access_type == bKeypads.ACCESS_GROUP.PLAYER then
							net.WriteString(access)
							if access_data == true then
								net.WriteBool(true)
							else
								net.WriteBool(false)
								net.WriteString(access_data)
							end
						elseif (
							access_type == bKeypads.ACCESS_GROUP.KEYCARD_LEVEL
						) then
							net.WriteUInt(access, 16)
						else
							net.WriteString(access)
						end
					end

					net.WriteBool(false)
				end
			elseif isbool(data) and data == true then
				net.WriteBool(true)
				net.WriteUInt(access_type, bKeypads.ACCESS_GROUP.BITS)
			end
		end
		net.WriteBool(false)
	end
end

function bKeypads.KeypadData.Net:Deserialize()
	local accessMatrix = bKeypads.KeypadData:AccessMatrix()

	accessMatrix[bKeypads.ACCESS_GROUP.PAYMENT] = net.ReadBool() and net.ReadUInt(32) or false

	local entry_count = 0
	for _, list in ipairs({accessMatrix[bKeypads.ACCESS_TYPE.WHITELIST], accessMatrix[bKeypads.ACCESS_TYPE.BLACKLIST]}) do
		local i = 0
		while (net.ReadBool() and i <= bKeypads.ACCESS_GROUP.LAST and entry_count < 4096) do
			i = i + 1
			local access_type = net.ReadUInt(bKeypads.ACCESS_GROUP.BITS)
			if bKeypads.ACCESS_GROUP_BOOL[access_type] then
				list[access_type] = true
				entry_count = entry_count + 1
			elseif list[access_type] ~= nil then
				if access_type == bKeypads.ACCESS_GROUP.PLAYER then
					while (net.ReadBool() and entry_count < 4096) do
						entry_count = entry_count + 1
						list[access_type][net.ReadString()] = net.ReadBool() or net.ReadString()
					end
				elseif access_type == bKeypads.ACCESS_GROUP.KEYCARD_LEVEL then
					while (net.ReadBool() and entry_count < 4096) do
						entry_count = entry_count + 1
						list[access_type][net.ReadUInt(16)] = true
					end
				else
					while (net.ReadBool() and entry_count < 4096) do
						entry_count = entry_count + 1
						list[access_type][net.ReadString()] = true
					end
				end
			end
		end

		if entry_count >= 4096 then break end
	end

	return accessMatrix
end

--## DarkRP Memeology ##--

bKeypads:GMInitialize(function() if DarkRP then
	local function OptimizedDarkRPDataStructures()
		bKeypads.DarkRP = {}

		bKeypads.DarkRP.JobCategories = {
			Members = {},
			Teams = {}
		}

		bKeypads.DarkRP.DoorGroups = {
			Members = {},
			Teams = {}
		}

		bKeypads.DarkRP.Agendas = {
			Members = {},
			Teams = {}
		}

		bKeypads.DarkRP.DemoteGroups = {}

		if DarkRPAgendas then
			for _, agenda in pairs(DarkRPAgendas) do
				bKeypads.DarkRP.Agendas.Members[agenda.Title] = agenda

				bKeypads.DarkRP.Agendas.Teams[agenda.Title] = {}

				for _, team_index in ipairs(agenda.Listeners) do
					bKeypads.DarkRP.Agendas.Teams[agenda.Title][team_index] = true
				end

				if not agenda.Manager then continue end
				if istable(agenda.Manager) then
					for _, team_index in ipairs(agenda.Manager) do
						bKeypads.DarkRP.Agendas.Teams[agenda.Title][team_index] = true
					end
				else
					bKeypads.DarkRP.Agendas.Teams[agenda.Title][agenda.Manager] = true
				end
			end
		end

		if RPExtraTeamDoors then
			for name, doorGroup in pairs(RPExtraTeamDoors) do
				bKeypads.DarkRP.DoorGroups.Members[name] = doorGroup

				bKeypads.DarkRP.DoorGroups.Teams[name] = {}
				for _, team_index in ipairs(doorGroup) do
					bKeypads.DarkRP.DoorGroups.Teams[name][team_index] = true
				end
			end
		end

		if DarkRP.getDemoteGroups then
			for _, demoteGroup in pairs(DarkRP.getDemoteGroups()) do
				if not demoteGroup.name then continue end
				bKeypads.DarkRP.DemoteGroups[demoteGroup.name] = bKeypads.DarkRP.DemoteGroups[demoteGroup.name] or {}
				bKeypads.DarkRP.DemoteGroups[demoteGroup.name][demoteGroup.value] = true
			end
		end

		if DarkRP.getCategories then
			local categories = DarkRP.getCategories()
			if categories then
				categories = DarkRP.getCategories().jobs
				if categories then
					for _, category in ipairs(categories) do
						bKeypads.DarkRP.JobCategories.Members[category.name] = category

						bKeypads.DarkRP.JobCategories.Teams[category.name] = {}
						for _, job in ipairs(category.members) do
							bKeypads.DarkRP.JobCategories.Teams[category.name][job.team] = true
						end
					end
				end
			end
		end
	end
	OptimizedDarkRPDataStructures()
	hook.Add("bKeypads.ConfigUpdated", "bKeypads.DarkRP.ConfigUpdated", OptimizedDarkRPDataStructures)
end end)

if SERVER then
	util.AddNetworkString("bKeypads.SteamFriends")

	local SteamFriends = {}
	net.Receive("bKeypads.SteamFriends", function(_, ply)
		local ply2 = net.ReadEntity()
		if IsValid(ply2) and ply2:IsPlayer() and ply2 ~= ply then
			SteamFriends[ply] = SteamFriends[ply] or {}
			SteamFriends[ply][ply2] = net.ReadBool() or nil
		end
	end)

	function bKeypads:IsSteamFriends(ply1, ply2)
		return SteamFriends[ply1] and SteamFriends[ply2] and SteamFriends[ply1][ply2] and SteamFriends[ply2][ply1]
	end
else
	local SteamFriends = {}
	-- SUNSET PERF 21/12/2026 : GetFriendStatus interroge Steam : 114 joueurs d'un coup = 8 ms dans une seule image,
	-- toutes les 10 s. Meme tour complet en 10 s, par petits groupes toutes les 0,5 s.
	local tTour, iTour = {}, 0
	timer.Create("bKeypads.SteamFriends", 0.5, 0, function()
		if iTour >= #tTour then tTour, iTour = player.GetHumans(), 0 end
		for i = 1, math.ceil(#tTour / 20) do
			iTour = iTour + 1
			local ply = tTour[iTour]
			if not IsValid(ply) or ply == LocalPlayer() then continue end
			local status = ply:GetFriendStatus() == "friend"
			if (status == true and not SteamFriends[ply]) or (status == false and SteamFriends[ply] == true) then
				SteamFriends[ply] = status
				net.Start("bKeypads.SteamFriends")
					net.WriteEntity(ply)
					net.WriteBool(status)
				net.SendToServer()
			end
		end
	end)
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_keypad_images.lua",[=[
bKeypads.KeypadImages = {}

function bKeypads.KeypadImages:VerifyURL(_url, ignore_force_imgur)
	if not bKeypads.Config.Appearance.CustomImages.Enable or (CLIENT and not bKeypads.Settings:Get("custom_images")) then return false end

	local url = _url:lower()
	if url:find("%.%.%/") then return false end

	local domain = url:match("^https?:%/%/(.-)$")
	if not domain then return false end
	domain = (domain:gsub("%/(.-)$", ""))

	local verified = false
	if CLIENT and ignore_force_imgur ~= true and bKeypads.Settings:Get("force_imgur") == true and domain ~= "i.imgur.com" then
		return verified, domain
	end
	for _, whitelisted in ipairs(bKeypads.Config.Appearance.CustomImages.URLWhitelist) do
		if domain:StartWith(whitelisted) then
			verified = true
			break
		end
	end

	return verified, domain
end

if CLIENT then
	local L = bKeypads.L

	function bKeypads.KeypadImages:GetURLHash(url)
		return bKeypads.md5.sumhexa((url:gsub("^[hH][tT][tT][pP][sS]?:%/%/", "")))
	end

	for _, f in ipairs((file.Find("bkeypads/keypad_img/*", "DATA"))) do
		file.Delete("bkeypads/keypad_img/" .. f)
	end

	do
		local getImageDimensions do
			local max_image_search = 1024 -- we'll search this many bytes for the image dimensions

			local function getPNGDimensions(f)
				f:Skip(4)

				while not f:EndOfFile() and f:Tell() <= max_image_search do
					local chunkLength = f:ReadULong()
					local chunkType = f:Read(4)

					if chunkType == "IHDR" then
						local width = bit.bswap(f:ReadULong())
						local height = bit.bswap(f:ReadULong())
						return width, height
					end

					f:Skip(chunkLength) -- skip chunk data
					f:Skip(4) -- skip CRC
				end
			end

			local function getJPEGDimensions(f)
				local byte1, byte2

				while not f:EndOfFile() and f:Tell() <= max_image_search do
					byte1 = f:ReadByte()

					if byte1 == 0xFF then
						byte2 = f:ReadByte()

						if byte2 >= 0xC0 and byte2 <= 0xCF and byte2 ~= 0xC4 and byte2 ~= 0xC8 then
							f:Skip(3)

							local height = bit.bswap(bit.lshift(f:ReadUShort(), 16))
							local width = bit.bswap(bit.lshift(f:ReadUShort(), 16))
							return width, height
						end
					end
				end
			end

			function getImageDimensions(path)
				local f = file.Open(path, "rb", "DATA")
				if not f then return end

				local succ, width, height

				local sig = f:Read(4)
				if sig == "\xff\xd8\xff\xe0" then
					succ, width, height = pcall(getJPEGDimensions, f)
				elseif sig == "\x89\x50\x4e\x47" then
					succ, width, height = pcall(getPNGDimensions, f)
				end

				f:Close()

				if not succ then return end
				return width, height
			end
		end

		local failures = {}
		local cached = {}
		function bKeypads.KeypadImages:GetImage(url, callback, force, save)
			local function failed(reason)
				failures[url] = failures[url] or os.time() + 900
				callback(false, reason, failures[url])
			end

			if not force and failures[url] and failures[url] > os.time() then failed("Waiting " .. failures[url] - os.time() .. " seconds before trying again") return end
			failures[url] = nil

			local hash = bKeypads.KeypadImages:GetURLHash(url)

			local dir = save and "bkeypads/keypad_img/saved/" or "bkeypads/keypad_img/"

			local filename = (file.Exists(dir .. hash .. ".png", "DATA") and (dir .. hash .. ".png")) or (file.Exists(dir .. hash .. ".jpg", "DATA") and (dir .. hash .. ".jpg"))

			if filename then
				if not cached[filename] then
					local mat = Material("data/" .. filename, "mips")
					if mat:IsError() then failed("Gmod failed to initialize a Material for this image") return end
					cached[filename] = mat
				end

				callback(true, cached[filename])
			else
				http.Fetch(
					url,

					function(body, size, headers, httpCode)
						if size == 0 then failed("Empty response") return end
						if size > 2097152 then failed("File must be smaller than 2 MB") return end
						if httpCode < 200 or httpCode > 299 then failed("Error (HTTP " .. httpCode .. ")") return end

						local ContentType = headers["Content-Type"] or headers["content-type"]
						if not ContentType then
							for header, value in pairs(headers) do
								if header:lower() == "content-type" then
									ContentType = value
									break
								end
							end
						end

						if not ContentType then failed("Could not determine file type of image (PNG/JPG)") return end
						ContentType = ContentType:lower()

						local extension
						if ContentType == "image/jpeg" then
							extension = "jpg"
						elseif ContentType == "image/png" then
							extension = "png"
						else
							failed("Image must be a JPG or PNG") return
						end

						local filename = dir .. hash .. "." .. extension
						file.Write(filename, body)

						-- Before we convert this to a material, we need to check
						-- its dimensions, otherwise this could crash the client
						-- if the image is too large.
						local width, height = getImageDimensions(filename)
						if not width or not height then
							failed("Could not determine image dimensions") return
						elseif width > 1024 or height > 1024 then
							failed("Image dimensions must be smaller than or equal to 1024x1024") return
						end

						local mat = Material("data/" .. filename, "smooth mips")
						if mat:IsError() then failed("Gmod failed to initialize a Material for this image") return end

						cached[filename] = mat

						callback(true, cached[filename], nil, extension)
					end,

					function(err)
						failed("Gmod HTTP API Error: " .. err)
					end
				)
			end
		end
	end

	local authMode, backgroundColor

	local function picPreviewPaint(self, w, h)
		local backgroundColorInt = backgroundColor:GetInt()
		if self._backgroundColorInt ~= backgroundColorInt then
			self._backgroundColorInt = backgroundColorInt
			self._backgroundColor = bKeypads:IntToColor(backgroundColorInt)
			self._shouldDarkenForeground = bKeypads:DarkenForeground(self._backgroundColor)
		end

		surface.SetDrawColor(self._backgroundColor)
		surface.DrawRect(0,0,w,h)

		if self.CustomImage and not self.CustomImage:IsError() then
			surface.SetMaterial(self.CustomImage)
			surface.SetDrawColor(255,255,255)
			surface.DrawTexturedRect(5,5,128,128)
		elseif self.Image then
			if self._Image ~= authMode:GetInt() then
				self._Image = authMode:GetInt()
				self.Image = Material(authMode:GetInt() == bKeypads.AUTH_MODE.FACEID and "bkeypads/face_id" or "bkeypads/keycard")
			end
			surface.SetMaterial(self.Image)
			surface.SetDrawColor(self._shouldDarkenForeground and bKeypads.COLOR.SLATE or bKeypads.COLOR.WHITE)
			surface.DrawTexturedRect(5,5,128,128)
		end

		surface.SetDrawColor(0,0,0)
		surface.DrawOutlinedRect(0,0,w,h)
	end

	local function picURLPaintOver(self, w, h)
		if self:IsHovered() then
			surface.SetTextColor(255,255,255)
			surface.SetFont("bKeypads.PicURLFont")

			local txtW, txtH = surface.GetTextSize(self:GetText())

			if txtW + 10 > self:GetWide() then
				DisableClipping(true)

					local txtHCenter = (h - txtH) / 2

					surface.SetDrawColor(0,0,0)
					surface.DrawRect(0, 0, txtW + 10, h)

					surface.SetTextPos(txtHCenter, txtHCenter)
					surface.DrawText(self:GetText())

				DisableClipping(false)
			end
		end
	end

	local function picNameAllowInput(self, char)
		return not char:match("[A-Za-z0-9-_]")
	end

	function bKeypads.KeypadImages:Open(callback)
		authMode, backgroundColor = GetConVar("bkeypads_auth_mode"), GetConVar("bkeypads_background_color")

		if IsValid(self.UI) then
			self.UI:Close()
		end

		local savedPicManifest = {}
		local picHashTable = {}
		if file.Exists("bkeypads/keypad_img/saved/manifest.json", "DATA") then
			local manifest = file.Read("bkeypads/keypad_img/saved/manifest.json", "DATA")
			if manifest then
				manifest = util.JSONToTable(manifest)
				if manifest then
					savedPicManifest = manifest
				end
			end
		end

		self.UI = vgui.Create("DFrame")
		self.UI:SetTitle(L"SetLogoImage")
		self.UI:SetIcon("icon16/picture.png")
		self.UI:SetSize(650, 341)
		self.UI:DockPadding(10, 10 + 24, 10, 10)
		self.UI:Center()
		self.UI:MakePopup()
		self.UI:SetDrawOnTop(true)
		self.UI:MoveToFront()
		self.UI:DoModal()
		self.UI.OnClose = function()
			if callback then callback(false) end
		end

		local whitelistedDomainsContainer = vgui.Create("DPanel", self.UI)
		whitelistedDomainsContainer:Dock(LEFT)
		whitelistedDomainsContainer:DockMargin(0, 0, 10, 0)
		whitelistedDomainsContainer:SetWide(150)
		whitelistedDomainsContainer.Paint = nil

			local whitelistedDomainsTip = vgui.Create("DLabel", whitelistedDomainsContainer)
			whitelistedDomainsTip:Dock(TOP)
			whitelistedDomainsTip:SetWrap(true)
			whitelistedDomainsTip:SetAutoStretchVertical(true)
			whitelistedDomainsTip:SetText(L"WhitelistedDomainsTip")
			whitelistedDomainsTip:SetContentAlignment(7)
			whitelistedDomainsTip:DockMargin(0, 0, 0, 10)

			local whitelistedDomains = vgui.Create("DListView", whitelistedDomainsContainer)
			whitelistedDomains:Dock(FILL)
			whitelistedDomains:AddColumn(L"WhitelistedDomains")
			for _, whitelisted in ipairs(bKeypads.Config.Appearance.CustomImages.URLWhitelist) do
				whitelistedDomains:AddLine(whitelisted)
			end

		local listContainer = vgui.Create("DPanel", self.UI)
		listContainer.Paint = nil
		listContainer:Dock(LEFT)
		listContainer:DockMargin(0, 0, 10, 0)
		listContainer:SetWide(250)

			local picList = vgui.Create("DListView", listContainer)
			picList:Dock(FILL)
			picList:DockMargin(0, 0, 0, 10)
			picList:AddColumn(L"Name")
			picList:AddColumn(L"Added")
			picList:AddColumn(L"Size")
			picList:SetMultiSelect(false)
			function picList:Populate(selectFile)
				self:Clear()

				local selectRow
				for name, manifest in pairs(savedPicManifest) do
					if not manifest.hash or not manifest.extension or not manifest.URL then continue end

					local filename = "bkeypads/keypad_img/saved/" .. manifest.hash .. "." .. manifest.extension

					local row = self:AddLine(name, os.date("%x %X", file.Time(filename, "DATA")), string.NiceSize(file.Size(filename, "DATA")))
					row.Hash = manifest.hash
					row.PicName = name
					row.URL = manifest.URL
					row.FileName = filename

					picHashTable[manifest.hash] = name

					if selectFile == name then
						selectRow = row
					end
				end
				if selectRow then self:SelectItem(selectRow) end

				self:SortByColumn(1, true)
			end
			picList:Populate()

			local newBtn = vgui.Create("DButton", listContainer)
			newBtn:Dock(BOTTOM)
			newBtn:SetTall(25)
			newBtn:SetText(L"NewImage")
			newBtn:SetIcon("icon16/add.png")
			newBtn.DoClick = function()
				Derma_StringRequest(L"NewImageTitle", L"NewImageSubtitle", "", function(url)
					if url and #url > 0 then
						local verified, domain = bKeypads.KeypadImages:VerifyURL(url, true)
						if verified then
							local hash = bKeypads.KeypadImages:GetURLHash(url)
							if picHashTable[hash] then
								Derma_Message(string.format(L"ImageAlreadyExists", picHashTable[hash]), L"NewImageTitle", L"Dismiss")
							else
								local loading = Derma_Message(L"CheckingURL", L"NewImageTitle", L"Cancel")
								bKeypads.KeypadImages:GetImage(url, function(success, mat, retry, extension)

									if not IsValid(loading) then return end

									loading:Close()

									if not success then Derma_Message(L"InvalidImage" .. mat, L"NewImageTitle", L"Dismiss") return end

									savedPicManifest[hash] = {
										hash = hash,
										URL = url,
										extension = extension
									}

									file.Write("bkeypads/keypad_img/saved/manifest.json", util.TableToJSON(savedPicManifest))

									picList:Populate(hash)

								end, true, true)
							end
						elseif domain then
							Derma_Message(L"DomainNotWhitelisted", L"NewImageTitle", L"Dismiss")
						else
							Derma_Message(L"InvalidURL", L"NewImageTitle", L"Dismiss")
						end
					end
				end)
			end

		local rightPanel = vgui.Create("DPanel", self.UI)
		rightPanel:Dock(FILL)
		rightPanel.Paint = nil

			local picPreviewPanel = vgui.Create("DPanel", rightPanel)
			picPreviewPanel:Dock(FILL)
			picPreviewPanel:DockPadding(10, 10, 10, 10)

				local picPreview = vgui.Create("DPanel", picPreviewPanel)
				picPreview:SetSize(128 + 10, 128 + 10)
				picPreview.Image = true
				picPreview.Paint = picPreviewPaint

				local picName = vgui.Create("DTextEntry", picPreviewPanel)
				picName:DockMargin(0, 128 + 10 + 10, 0, 0)
				picName:Dock(TOP)
				picName:SetTall(25)
				picName:SetDisabled(true)
				picName:SetPlaceholderText(L"ImageName")
				picName:SetUpdateOnType(true)
				picName.AllowInput = picNameAllowInput

				local picURL = vgui.Create("DTextEntry", picPreviewPanel)
				picURL:DockMargin(0, 10, 0, 0)
				picURL:Dock(TOP)
				picURL:SetTall(25)
				picURL:SetDisabled(true)
				picURL:SetPlaceholderText("URL...")
				picURL:SetUpdateOnType(true)
				picURL.PaintOver = picURLPaintOver
				picURL.AllowInput = function() return true end
				picURL.OnValueChange = function()
					if picURL.URL and picURL:GetText() ~= picURL.URL then
						picURL:SetText(picURL.URL)
					end
				end

				local btnContainer = vgui.Create("DPanel", picPreviewPanel)
				btnContainer:DockMargin(0, 10, 0, 10)
				btnContainer:Dock(TOP)
				btnContainer:SetTall(25)

					local save = vgui.Create("DButton", btnContainer)
					save:Dock(LEFT)
					save:SetText(L"Save")
					save:SetIcon("icon16/disk.png")
					save:SetDisabled(true)
					save.DoClick = function()
						save:SetDisabled(true)

						local oldName = picPreview.CustomImageName
						picPreview.CustomImageName = picName:GetText()

						savedPicManifest[picPreview.CustomImageName] = savedPicManifest[oldName]
						savedPicManifest[oldName] = nil

						picList:Populate(picPreview.CustomImageName)

						file.Write("bkeypads/keypad_img/saved/manifest.json", util.TableToJSON(savedPicManifest))
					end

					local delete = vgui.Create("DButton", btnContainer)
					delete:Dock(RIGHT)
					delete:SetText(L"Delete")
					delete:SetIcon("icon16/cancel.png")
					delete:SetDisabled(true)

				function btnContainer:PerformLayout(w,h)
					save:SetWide((w / 2) - 5)
					delete:SetWide((w / 2) - 5)
				end

				local done = vgui.Create("DButton", picPreviewPanel)
				done:Dock(TOP)
				done:SetTall(25)
				done:SetText(L"SetLogoImage")
				done:SetIcon("icon16/picture.png")
				done:SetDisabled(true)
				done.DoClick = function()
					callback(true, savedPicManifest[picPreview.CustomImageName].URL, picPreview.CustomImage)
					callback = nil
					self.UI:Close()
				end

				delete.DoClick = function()
					Derma_Query(L"AreYouSureDeleteImage", L"DeleteImage", L"Delete", function()

						local manifest = savedPicManifest[picPreview.CustomImageName]
						file.Delete("bkeypads/keypad_img/saved/" .. manifest.hash .. "." .. manifest.extension)

						savedPicManifest[picPreview.CustomImageName] = nil
						if table.IsEmpty(savedPicManifest) then
							file.Delete("bkeypads/keypad_img/saved/manifest.json")
						else
							file.Write("bkeypads/keypad_img/saved/manifest.json", util.TableToJSON(savedPicManifest))
						end

						picList:Populate()

						picPreview.CustomImage = nil
						picPreview.CustomImageName = nil
						picName:SetText("")
						picURL:SetText("")
						delete:SetDisabled(true)
						save:SetDisabled(true)
						done:SetDisabled(true)

					end, L"Cancel")
				end

			function rightPanel:PerformLayout()
				picPreview:CenterHorizontal()
				picPreview:AlignTop(10)
			end

		local function checkFields()
			local success = picName:GetText() ~= picPreview.CustomImageName and #string.Trim(picName:GetText()) > 0 and bKeypads.KeypadImages:VerifyURL(picURL:GetText(), true)
			save:SetDisabled(not success)
			done:SetDisabled(picPreview.CustomImage == nil or success)
		end

		picName.OnValueChange = checkFields
		picName.OnEnter = checkFields
		picName.OnFocusChanged = checkFields

		picList.OnRowSelected = function(self, index, pnl)
			picPreview.CustomImage = Material("data/" .. pnl.FileName, "smooth mip")
			picPreview.CustomImageName = pnl.PicName

			picName:SetText(pnl.PicName)
			picURL.URL = pnl.URL
			picURL:SetText(pnl.URL)

			picURL:SetDisabled(false)
			picName:SetDisabled(false)
			delete:SetDisabled(false)
			done:SetDisabled(false)

			checkFields()
		end
	end
end

do
	bKeypads.KeypadImages.Bans = {}
	bKeypads.KeypadImages.Bans.List = {}

	function bKeypads.KeypadImages.Bans:Check(ply)
		if SERVER then
			return bKeypads.KeypadImages.Bans.List[ply:SteamID()] == true
		else
			return bKeypads.KeypadImages.Bans.List[ply] == true
		end
	end

	if CLIENT then
		net.Receive("bKeypads.KeypadImages.Bans", function()
			if net.ReadBool() then
				-- Downloading all bans
				for i = 1, net.ReadUInt(8) do
					bKeypads.KeypadImages.Bans.List[net.ReadEntity()] = true
				end
			else
				-- Receiving single ban
				local banned = net.ReadBool()
				local ply = net.ReadEntity()
				bKeypads.KeypadImages.Bans.List[ply] = banned or nil
			end
		end)

		bKeypads:InitPostEntity(function()
			net.Start("bKeypads.KeypadImages.Bans")
			net.SendToServer()
		end)
	else
		util.AddNetworkString("bKeypads.KeypadImages.Bans")

		file.CreateDir("bkeypads/keypad_img")
		if file.Exists("bkeypads/keypad_img/bans.json", "DATA") then
			local banList = file.Read("bkeypads/keypad_img/bans.json", "DATA")
			if banList then
				banList = util.JSONToTable(banList)
				if banList then
					bKeypads.KeypadImages.Bans.List = banList
				end
			end
		else
			file.Write("bkeypads/keypad_img/bans.json", "{}")
		end

		function bKeypads.KeypadImages:Save()
			file.Write("bkeypads/keypad_img/bans.json", util.TableToJSON(bKeypads.KeypadImages.Bans.List))
		end

		bKeypads.KeypadImages.Bans.Players = {}

		do
			local downloaded = {}
			net.Receive("bKeypads.KeypadImages.Bans", function(_, ply)
				if downloaded[ply] then return end
				downloaded[ply] = true

				net.Start("bKeypads.KeypadImages.Bans")
					net.WriteBool(true)
					net.WriteUInt(#bKeypads.KeypadImages.Bans.Players, 8)
					for _, banPly in ipairs(bKeypads.KeypadImages.Bans.Players) do net.WriteEntity(banPly) end
				net.Send(ply)
			end)
		end

		hook.Add("PlayerDisconnected", "bKeypads.KeypadImages.Bans", function(ply)
			local sid = ply:SteamID()
			if sid and bKeypads.KeypadImages.Bans.List[sid] then
				table.RemoveByValue(bKeypads.KeypadImages.Bans.Players, ply)
			else
				for i = #bKeypads.KeypadImages.Bans.Players, 1, -1 do
					if not IsValid(bKeypads.KeypadImages.Bans.Players[i]) then
						table.remove(bKeypads.KeypadImages.Bans.Players, i)
					end
				end
			end
		end)

		hook.Add("PlayerInitialSpawn", "bKeypads.KeypadImages.Bans", function(ply)
			local sid = ply:SteamID()
			if bKeypads.KeypadImages.Bans.List[sid] then
				table.insert(bKeypads.KeypadImages.Bans.Players, ply)

				net.Start("bKeypads.KeypadImages.Bans")
					net.WriteBool(false)
					net.WriteEntity(ply)
					net.WriteBool(true)
				net.Broadcast()
			end
		end)

		function bKeypads.KeypadImages:Ban(ply, admin)
			if ply == admin then return end

			local sid = ply:SteamID()
			if not bKeypads.KeypadImages.Bans.List[sid] then
				bKeypads.KeypadImages.Bans.List[sid] = true
				table.insert(bKeypads.KeypadImages.Bans.Players, ply)

				net.Start("bKeypads.KeypadImages.Bans")
					net.WriteBool(false)
					net.WriteEntity(ply)
					net.WriteBool(true)
				net.SendOmit(admin)

				bKeypads.KeypadImages:Save()

				hook.Run("bKeypads.KeypadImages.Ban", ply, admin)
			end
		end

		function bKeypads.KeypadImages:Unban(ply, admin)
			if ply == admin then return end

			local sid = ply:SteamID()
			if bKeypads.KeypadImages.Bans.List[sid] then
				bKeypads.KeypadImages.Bans.List[sid] = nil
				table.RemoveByValue(bKeypads.KeypadImages.Bans.Players, ply)

				net.Start("bKeypads.KeypadImages.Bans")
					net.WriteBool(false)
					net.WriteEntity(ply)
					net.WriteBool(false)
				net.SendOmit(admin)

				bKeypads.KeypadImages:Save()

				hook.Run("bKeypads.KeypadImages.Unban", ply, admin)
			end
		end
	end

	do
		local keypadImages = bKeypads.ContextMenu:AddMember("#bKeypads_KeypadImages", "icon16/picture.png", function(self, ent, ply)
			return ent.bKeypad or (ent:IsPlayer() and ent ~= ply)
		end)

		keypadImages:AddMember(
			"#bKeypads_Remove",
			"icon16/delete.png",

			function(self, ent, ply)
				return ent.bKeypad and ((SERVER and ent:GetImageURL() ~= "") or (CLIENT and ent.CustomImage)) and bKeypads.Permissions:Check(ply, "administration/custom_img/remove") and (not IsValid(ent:GetKeypadOwner()) or (ent:GetKeypadOwner() ~= LocalPlayer() and not bKeypads.Permissions:Check(ent:GetKeypadOwner(), "administration/custom_img/remove")))
			end,

			function(self, ent, ply)
				if CLIENT then
					self:Network() self:Network()
				else
					ent:SetImageURL("")
					if IsValid(ent:GetKeypadOwner()) then
						hook.Run("bKeypads.KeypadImages.Removed", ent:GetKeypadOwner(), ply, ent)
					end
				end
			end,

			true
		)

		keypadImages:AddMember(
			"#bKeypads_BanFromFeature",
			"icon16/user_delete.png",

			function(self, ent, ply)
				if not bKeypads.Permissions:Check(ply, "administration/custom_img/ban") then return false end
				if ent:IsPlayer() and ent ~= LocalPlayer() and not bKeypads.Permissions:Check(ent, "administration/custom_img/ban") then
					return not bKeypads.KeypadImages.Bans:Check(ent)
				elseif ent.bKeypad and ((SERVER and ent:GetImageURL() ~= "") or (CLIENT and ent.CustomImage)) and IsValid(ent:GetKeypadOwner()) and ent:GetKeypadOwner() ~= LocalPlayer() and not bKeypads.Permissions:Check(ent:GetKeypadOwner(), "administration/custom_img/ban") then
					return not bKeypads.KeypadImages.Bans:Check(ent:GetKeypadOwner())
				end
			end,

			function(self, ent, ply)
				if CLIENT then
					local banPly = ent:GetKeypadOwner()

					self:Network()
						net.WriteEntity(banPly)
					self:Network()

					bKeypads.KeypadImages.Bans.List[banPly] = true

					notification.AddLegacy(bKeypads.L"BannedFromFeatureAdmin", NOTIFY_ERROR, 3)
				else
					local banPly = net.ReadEntity()
					if IsValid(banPly) and banPly:IsPlayer() then
						bKeypads.KeypadImages:Ban(banPly, ply)

						for _, keypad in ipairs(bKeypads.Keypads) do
							if keypad:GetKeypadOwner() == banPly then
								keypad:SetImageURL("")
							end
						end
					end
				end
			end,

			true
		)

		keypadImages:AddMember(
			"#bKeypads_UnbanFromFeature",
			"icon16/user_add.png",

			function(self, ent, ply)
				if not bKeypads.Permissions:Check(ply, "administration/custom_img/ban") then return false end
				if ent:IsPlayer() and ent ~= LocalPlayer() and not bKeypads.Permissions:Check(ent, "administration/custom_img/ban") then
					return bKeypads.KeypadImages.Bans:Check(ent)
				elseif ent.bKeypad and IsValid(ent:GetKeypadOwner()) and ent:GetKeypadOwner() ~= LocalPlayer() and not bKeypads.Permissions:Check(ent:GetKeypadOwner(), "administration/custom_img/ban") then
					return bKeypads.KeypadImages.Bans:Check(ent:GetKeypadOwner())
				end
			end,

			function(self, ent, ply)
				if CLIENT then
					local banPly = ent:GetKeypadOwner()

					self:Network()
						net.WriteEntity(banPly)
					self:Network()

					bKeypads.KeypadImages.Bans.List[banPly] = nil

					notification.AddLegacy(bKeypads.L"UnbannedFromFeatureAdmin", NOTIFY_GENERIC, 3)
				else
					local banPly = net.ReadEntity()
					if IsValid(banPly) and banPly:IsPlayer() then
						bKeypads.KeypadImages:Unban(banPly, ply)
					end
				end
			end,

			true
		)
	end
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_keypad_linking.lua",[=[
bKeypads.KeypadLinking = {}
bKeypads.KeypadLinking.Links = {}

if SERVER then
	for _, keypad in ipairs(ents.GetAll()) do
		if keypad.bKeypad then
			keypad:SetParentKeypad(NULL)
		end
	end

	local function undoLink(undoTbl, selectedKeypad, targetKeypad)
		if IsValid(targetKeypad) and targetKeypad:GetParentKeypad() == selectedKeypad then
			targetKeypad:SetParentKeypad(NULL)
			return true
		end
		return false
	end
	function bKeypads.KeypadLinking:Link(selectedKeypad, targetKeypad, ply)
		targetKeypad:SetParentKeypad(selectedKeypad)

		-- Le keypad lie actionne desormais les portes de son reseau : il devient utile
		-- (donc crackable) au meme titre que les autres. Un tick plus tard : la liste des
		-- enfants du parent est mise a jour par la notification du NetworkVar.
		timer.Simple(0, function()
			if IsValid(targetKeypad) and targetKeypad.RefreshCanKeypadCrackNetwork then
				targetKeypad:RefreshCanKeypadCrackNetwork()
			end
		end)

		local persisting = false
		if bKeypads.Persistence:IsPersisting(targetKeypad) then
			persisting = true
			bKeypads.Persistence:CommitKeypad(targetKeypad)
		end
		if bKeypads.Persistence:IsPersisting(selectedKeypad) then
			persisting = true
			bKeypads.Persistence:CommitKeypad(selectedKeypad)
		end

		if IsValid(ply) then
			if not persisting then
				undo.Create("bKeypads_Keypad_Link")
					undo.AddFunction(undoLink, selectedKeypad, targetKeypad)
					undo.SetPlayer(ply)
				undo.Finish()
			end
			hook.Run("bKeypads.Link.Keypad", ply, selectedKeypad, targetKeypad)
		end
	end

	function bKeypads.KeypadLinking:Unlink(selectedKeypad, targetKeypad, ply)
		local canLink, source, target = bKeypads.KeypadLinking:TranslatePair(selectedKeypad, targetKeypad)
		if canLink then
			if IsValid(ply) then
				hook.Run("bKeypads.Unlink.Keypad", ply, source, target)
			end
			target:SetParentKeypad(NULL)

			-- Plus de parent : le keypad ne compte plus que ses propres liens
			if target.RefreshCanKeypadCrackNetwork then
				target:RefreshCanKeypadCrackNetwork()
				source:RefreshCanKeypadCrackNetwork()
			end

			if bKeypads.Persistence:IsPersisting(target) then
				bKeypads.Persistence:CommitKeypad(target)
			end
			if bKeypads.Persistence:IsPersisting(source) then
				bKeypads.Persistence:CommitKeypad(source)
			end
		end
	end
end

function bKeypads.KeypadLinking:TranslatePair(selectedKeypad, targetKeypad)
	if selectedKeypad == targetKeypad then return false end

	local selectedKeypadProxy = selectedKeypad:LinkProxy()
	local targetKeypadProxy = targetKeypad:LinkProxy()

	if selectedKeypadProxy == targetKeypadProxy then
		if selectedKeypad:IsParentKeypad() then
			return true, selectedKeypad, targetKeypad
		elseif targetKeypad:IsParentKeypad() then
			return true, targetKeypad, selectedKeypad
		else
			return true, selectedKeypadProxy, selectedKeypad
		end
	elseif selectedKeypadProxy:IsParentKeypad() and targetKeypadProxy:IsParentKeypad() then
		return false
	elseif targetKeypadProxy:IsParentKeypad() then
		return true, targetKeypadProxy, selectedKeypadProxy
	else
		return true, selectedKeypadProxy, targetKeypadProxy
	end
end

if SERVER then
	hook.Add("EntityRemoved", "bKeypads.Linking.EntityRemoved", function(keypad)
		if not keypad.bKeypad then return end
		if IsValid(keypad) and IsValid(bKeypads.KeypadLinking.Links[keypad]) then
			bKeypads.KeypadLinking:Unlink(bKeypads.KeypadLinking.Links[keypad], keypad)
		end
		bKeypads.KeypadLinking.Links[keypad] = nil
	end)
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_lang.lua",[=[
if SERVER then
	for _, f in ipairs((file.Find("bkeypads/lang/*.lua", "LUA"))) do
		AddCSLuaFile("bkeypads/lang/" .. f)
	end
else
	local raw = CreateClientConVar("bkeypads_lang_raw", "0", false, false, "Disables language string translations, only showing raw phrases.", 0, 1):GetBool()
	local dump_strings = CreateClientConVar("bkeypads_lang_debug", "0", false, false, "Prints language strings to console as they are interpolated.", 0, 1):GetBool()
	local dump_traces = CreateClientConVar("bkeypads_lang_traces", "0", false, false, "Prints stack traces to console when language strings are interpolated.", 0, 1):GetBool()

	local function InjectGmodLangPhrases()
		for key, _val in pairs(bKeypads.LANG.English.Phrases) do
			local val = bKeypads.LANG.Phrases[key] or _val
			if key:StartWith("tool.") then
				language.Add(key, raw and key or val)
			elseif key:StartWith("Undo_") or key:StartWith("Undone_") then
				language.Add(key, raw and key or val)
			else
				language.Add("bKeypads_" .. key, raw and key or val)
			end
		end
	end

	cvars.AddChangeCallback("bkeypads_lang_raw", function(_, __, val)
		raw = tobool(val)
		InjectGmodLangPhrases()
	end)
	cvars.AddChangeCallback("bkeypads_lang_debug", function(_, __, val)
		dump_strings = tobool(val)
	end)
	cvars.AddChangeCallback("bkeypads_lang_traces", function(_, __, val)
		dump_traces = tobool(val)
	end)

	bKeypads.LANG = {}
	bKeypads.LANG.English = include("bkeypads/lang/english.lua")
	bKeypads.LANG.Metadata = bKeypads.LANG.English

	local warned_untranslated = {}
	local function warn_untranslated(phrase, return_val)
		if not warned_untranslated[phrase] then
			warned_untranslated[phrase] = true
			bKeypads:print("[" .. bKeypads.LANG.Metadata.Name .. "] WARNING: Untranslated string \"" .. phrase .. "\"!", bKeypads.PRINT_TYPE_BAD, "LANG")
			--debug.Trace()
		end
		return return_val
	end

	function bKeypads.L(phrase)
		if raw then
			return phrase
		else
			local interpolated = bKeypads.LANG.Phrases[phrase] or warn_untranslated(phrase, bKeypads.LANG.English.Phrases[phrase] or phrase)
			if dump_strings or dump_traces then
				bKeypads:print(phrase, bKeypads.PRINT_TYPE_NEUTRAL, "LANG")
				if dump_strings then
					bKeypads:print((interpolated:gsub("\n", "\\n")) .. (dump_traces and "" or "\n"), bKeypads.PRINT_TYPE_NEUTRAL, "LANG")
				end
				if dump_traces then
					debug.Trace()
				end
			end
			return interpolated
		end
	end

	function bKeypads._L(phrase)
		if raw then
			return phrase
		else
			if not bKeypads.LANG.Phrases[phrase] and not bKeypads.LANG.English.Phrases[phrase] and not warned_untranslated[phrase] then
				warned_untranslated[phrase] = true
				bKeypads:print("[" .. bKeypads.LANG.Metadata.Name .. "] WARNING: Untranslated string \"" .. phrase .. "\"!", bKeypads.PRINT_TYPE_BAD, "LANG")
				debug.Trace()
			elseif dump_strings or dump_traces then
				bKeypads.L(phrase)
			end
			return "#bKeypads_" .. phrase
		end
	end

	local gmod_lang_mapping = include("bkeypads/lang/_gmod_langs.lua")
	local function SelectLanguage(gmod_language)
		bKeypads.LANG.Metadata = nil
		bKeypads.LANG.Phrases = nil

		local active_language = gmod_lang_mapping[GetConVar("gmod_language"):GetString()] or gmod_lang_mapping["en"]
		if active_language ~= "english" and file.Exists("bkeypads/lang/" .. active_language .. ".lua", "LUA") then
			local success, metadata = pcall(include, "bkeypads/lang/" .. active_language .. ".lua")
			if success then
				bKeypads.LANG.Metadata = metadata or bKeypads.LANG.English
				bKeypads.LANG.Phrases = (metadata or {}).Phrases or bKeypads.LANG.English.Phrases
			else
				ErrorNoHalt("Error in Billy's Keypads language file: bkeypads/lang/" .. active_language .. ".lua\n")
				ErrorNoHalt(metadata .. "\n")
				debug.Trace()
			end
		end

		if not bKeypads.LANG.Metadata or not bKeypads.LANG.Phrases then
			bKeypads.LANG.Metadata = bKeypads.LANG.English
			bKeypads.LANG.Phrases = bKeypads.LANG.English.Phrases
		end

		InjectGmodLangPhrases()

		hook.Run("bKeypads.LanguageChanged")
	end

	cvars.AddChangeCallback("gmod_language", function(_,__,lang)
		SelectLanguage(lang)
	end, "bKeypads_gmod_language")

	SelectLanguage(GetConVar("gmod_language"):GetString() or "en")

	--## Language Functions ##--

	function bKeypads:FormatTimeDelta(time, unix)
		local delta = time - unix
		if delta < 60 then
			return bKeypads.L(delta == 1 and "s_second" or "s_seconds"):format(delta)
		elseif delta < 3600 then
			local min = math.Round(delta / 60)
			return bKeypads.L(min == 1 and "s_minute" or "s_minutes"):format(min)
		elseif delta < 86400 then
			local hour = math.Round(delta / 60 / 60)
			return bKeypads.L(hour == 1 and "s_hour" or "s_hours"):format(hour)
		else
			return os.date("%x %X", unix)
		end
	end
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_map_linking.lua",[=[
-- NOTE : meme piege que dans sh_fading_doors.lua -- ce fichier supprimait ici tous les
-- liens keypad <-> objet de la carte. Sans effet au chargement de la carte, mais un
-- rechargement a chaud (upload sur un serveur allume) effacait tous ces liens.
-- Ils sont desormais remis dans le registre, en bas de ce fichier.

bKeypads.MapLinking = {}

bKeypads.MapLinking.Links = {}
bKeypads.MapLinking.LinkEnts = {}

bKeypads.MapLinking.F_PSEUDOLINK = 2^0
bKeypads.MapLinking.F_DISABLE_ENT = 2^1
bKeypads.MapLinking.F_REDIRECT_USE = 2^2

bKeypads.MapLinking.F_BUTTON_HIDE = 2^0
bKeypads.MapLinking.F_BUTTON_TOGGLE = 2^1
bKeypads.MapLinking.F_BUTTON_DOUBLE_TOGGLE = 2^2
bKeypads.MapLinking.F_BUTTON_HOLD = 2^3

bKeypads.MapLinking.F_DOOR_NOLOCKPICK = 2^0
bKeypads.MapLinking.F_DOOR_TOGGLE = 2^1
bKeypads.MapLinking.F_DOOR_LOCK = 2^2

function bKeypads.MapLinking:GetRootDoor(ent)
	local prnt = ent:GetParent()
	if IsValid(prnt) and bKeypads.MapLinking:IsDoor(prnt) then
		return bKeypads.MapLinking:GetRootDoor(prnt)
	else
		return ent
	end
end

do
	local DoorDarkRPMode = DarkRP and FindMetaTable("Entity").isDoor ~= nil or false
	local doorEntities = {
		["func_door"] = true,
		["func_door_rotating"] = true,
		["prop_door_rotating"] = true,
		["func_movelinear"] = true,
		["prop_dynamic"] = true
	}
	function bKeypads.MapLinking:IsDoor(door)
		if not bKeypads.Config.MapLinking.Doors then return false end
		if door:GetNWBool("bKeypads.IsDoor") then return true end
		if DoorDarkRPMode then
			return door:isDoor() or doorEntities[door:GetClass()] or false
		else
			return doorEntities[door:GetClass()] or false
		end
	end

	hook.Add("canLockpick", "bKeypads.MapLinking.canLockpick", function(ply, ent)
		if IsValid(ent) and bKeypads.MapLinking:IsDoor(ent) then
			local links = bKeypads.MapLinking:GetLinks(ent)
			if links then
				for keypad, linkData in pairs(links) do
					if not IsValid(keypad) then continue end

					local link = select(2, next(linkData))
					if not IsValid(link) then continue end

					if link:HasGeneralFlag(bKeypads.MapLinking.F_DISABLE_ENT) or link:HasDoorFlag(bKeypads.MapLinking.F_DOOR_NOLOCKPICK) then
						return false
					end
				end
			end
		end
	end)

	function bKeypads.MapLinking:IsSandboxButton(btn)
		return btn:GetClass() == "gmod_button"
	end

	local btnEntities = {
		["func_button"] = true,
		["func_rot_button"] = true
	}
	function bKeypads.MapLinking:IsMapButton(btn)
		if not bKeypads.Config.MapLinking.Buttons then return false end
		if btn:GetNWBool("bKeypads.IsButton") then return true end
		return btnEntities[btn:GetClass()]
	end

	function bKeypads.MapLinking:IsButton(btn)
		return bKeypads.MapLinking:IsMapButton(btn) or bKeypads.MapLinking:IsSandboxButton(btn)
	end

	function bKeypads.MapLinking:IsLinkEntity(ent)
		return bKeypads.MapLinking:IsDoor(ent) or bKeypads.MapLinking:IsButton(ent)
	end
end

function bKeypads.MapLinking:GetLinks(keypad_or_ent)
	return bKeypads.MapLinking.Links[keypad_or_ent] or bKeypads.MapLinking.Links[keypad_or_ent] or nil
end

function bKeypads.MapLinking:IsLinked(keypad, ent)
	return IsValid(keypad) and IsValid(ent) and bKeypads.MapLinking.Links[ent] and bKeypads.MapLinking.Links[ent][keypad] and next(bKeypads.MapLinking.Links[ent][keypad]) ~= nil
end

function bKeypads.MapLinking:RegisterLink(link, keypad, ent, accessType)
	bKeypads.MapLinking.Links[keypad] = bKeypads.MapLinking.Links[keypad] or {}
	bKeypads.MapLinking.Links[keypad][ent] = bKeypads.MapLinking.Links[keypad][ent] or {}
	bKeypads.MapLinking.Links[keypad][ent][accessType] = link

	bKeypads.MapLinking.Links[ent] = bKeypads.MapLinking.Links[ent] or {}
	bKeypads.MapLinking.Links[ent][keypad] = bKeypads.MapLinking.Links[ent][keypad] or {}
	bKeypads.MapLinking.Links[ent][keypad][accessType] = link
end

function bKeypads.MapLinking:DeregisterLink(keypad, ent, accessType)
	if bKeypads.MapLinking.Links[ent] and bKeypads.MapLinking.Links[ent][keypad] and bKeypads.MapLinking.Links[ent][keypad][accessType] then
		bKeypads.MapLinking.Links[ent][keypad] = nil
		if table.IsEmpty(bKeypads.MapLinking.Links[ent]) then
			bKeypads.MapLinking.Links[ent] = nil
		end
	end
	if bKeypads.MapLinking.Links[keypad] and bKeypads.MapLinking.Links[keypad][ent] and bKeypads.MapLinking.Links[keypad][ent][accessType] then
		bKeypads.MapLinking.Links[keypad][ent] = nil
		if table.IsEmpty(bKeypads.MapLinking.Links[keypad]) then
			bKeypads.MapLinking.Links[keypad] = nil
		end
	end
end

-- TODO add halos on persistence tool

function bKeypads.MapLinking:BuildLinksTable()
	bKeypads.MapLinking.RebuildLinkTable = nil

	bKeypads.MapLinking.Links = {}

	for link in pairs(bKeypads.MapLinking.LinkEnts) do
		if not IsValid(link) then
			bKeypads.MapLinking.LinkEnts[link] = nil
			continue
		end

		local keypad, ent, accessType = link:GetKeypad(), link:GetLinkedEnt(), link:GetAccessType()
		if IsValid(ent) and IsValid(keypad) then
			bKeypads.MapLinking:RegisterLink(link, keypad, ent, accessType)
		end

		if IsValid(ent) and link:HasButtonFlag(bKeypads.MapLinking.F_BUTTON_HIDE) then
			bKeypads.MapLinking:Hide(ent)
		end
	end

	if CLIENT then bKeypads.ESP:Refresh() end
end

-- Rechargement a chaud de ce fichier : on reconstruit le registre a partir des liens
-- encore en place, au lieu de les detruire (voir la note en haut du fichier).
if SERVER then
	for _, ent in ipairs(ents.GetAll()) do
		if ent:GetClass() == "bkeypads_map_link" then
			bKeypads.MapLinking.LinkEnts[ent] = true
		end
	end

	bKeypads.MapLinking:BuildLinksTable()
end

do
	local function FindUseEntity(ply, defaultEnt)
		local linker = ply:GetTool()
		if not linker or linker.Mode ~= "bkeypads_linker" then linker = nil end

		local links = bKeypads.MapLinking:GetLinks(defaultEnt)
		if links then
			local redirectKeypad
			local closest_dist = math.huge
			for ent, linkData in pairs(links) do
				local link = select(2, next(linkData))
				if not IsValid(link) then continue end

				if link:HasGeneralFlag(bKeypads.MapLinking.F_REDIRECT_USE) and IsValid(link:GetKeypad()) then
					local dist = link:GetKeypad():WorldSpaceCenter():DistToSqr(defaultEnt:WorldSpaceCenter())
					if dist < closest_dist then
						closest_dist = dist
						redirectKeypad = link:GetKeypad()
					end
				end
			end

			if linker then
				linker.m_eFindUseEntity = defaultEnt
				linker.m_iFindUseEntityTick = engine.TickCount()
			end
			return redirectKeypad
		end

		if linker then
			linker.m_eFindUseEntity = nil
			linker.m_iFindUseEntityTick = engine.TickCount()
		end
	end

	function bKeypads.MapLinking.RedirectUse(ply, defaultEnt)
		if IsValid(defaultEnt) and not defaultEnt.bKeypad then
			local root = bKeypads.MapLinking:GetRootDoor(defaultEnt)
			if IsValid(root) and root ~= defaultEnt then
				return FindUseEntity(ply, root) or FindUseEntity(ply, defaultEnt)
			else
				return FindUseEntity(ply, defaultEnt)
			end
		end
	end

	hook.Add("FindUseEntity", "bKeypads.FindUseEntity", bKeypads.MapLinking.RedirectUse)
end

if CLIENT then
	function bKeypads.MapLinking:Hide(ent)
		if not IsValid(ent) then return end
		if not bKeypads.MapLinking:IsMapButton(ent) then return end
		if ent.bKeypads_MapLinking_SetNoDraw == nil then
			ent.bKeypads_MapLinking_SetNoDraw = not ent:GetNoDraw() or nil
		end
		ent:SetNoDraw(true)
	end

	function bKeypads.MapLinking:Show(ent)
		if not IsValid(ent) then return end
		if not bKeypads.MapLinking:IsMapButton(ent) then return end
		if ent.bKeypads_MapLinking_SetNoDraw then
			ent.bKeypads_MapLinking_SetNoDraw = nil
			ent:SetNoDraw(false)
		end
	end
end

local readyFuncs = {}
function bKeypads.MapLinking:Ready(callback)
	if bKeypads_MapLinking_Ready == true then
		bKeypads:InitPostEntity(callback)
	else
		table.insert(readyFuncs, callback)
	end
end
hook.Add("bKeypads.MapLinking.Ready", "bKeypads.MapLinking.Ready.Internal", function()
	bKeypads:InitPostEntity(function()
		if bKeypads_MapLinking_Ready then return end
		bKeypads_MapLinking_Ready = true
		for _, f in ipairs(readyFuncs) do f() end
		readyFuncs = nil
	end)
end)]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_notifications.lua",[=[
bKeypads.Notifications = {}

bKeypads.Notifications.ACCESS_GRANTED      = 0
bKeypads.Notifications.ACCESS_DENIED       = 1
bKeypads.Notifications.PAYMENT_TAKEN       = 2
bKeypads.Notifications.PAYMENT_RECEIVED    = 3
bKeypads.Notifications.PAYMENT_CANT_AFFORD = 4

bKeypads.Notifications.MoneyTypes = {
	[bKeypads.Notifications.PAYMENT_TAKEN] = true,
	[bKeypads.Notifications.PAYMENT_RECEIVED] = true,
	[bKeypads.Notifications.PAYMENT_CANT_AFFORD] = true,
}
bKeypads.Notifications.AccessTypes = {
	[bKeypads.Notifications.ACCESS_GRANTED] = true,
	[bKeypads.Notifications.ACCESS_DENIED] = true
}
bKeypads.Notifications.PlayerTypes = {
	[bKeypads.Notifications.ACCESS_GRANTED] = true,
	[bKeypads.Notifications.ACCESS_DENIED] = true,
	[bKeypads.Notifications.PAYMENT_RECEIVED] = true,
}
bKeypads.Notifications.KeypadTypes = {
	[bKeypads.Notifications.ACCESS_GRANTED] = true,
	[bKeypads.Notifications.ACCESS_DENIED] = true,
	[bKeypads.Notifications.PAYMENT_RECEIVED] = true,
	[bKeypads.Notifications.PAYMENT_CANT_AFFORD] = true,
}

if CLIENT then
	function bKeypads.Notifications:GetText(type, keypad, ply)
		if (
			not IsValid(keypad) or
			(bKeypads.Notifications.PlayerTypes[type] and not IsValid(ply))
		) then return end

		local moneyText, plyText, keypadText

		if bKeypads.Notifications.PlayerTypes[type] then plyText = "<color=" .. bKeypads.markup.Color(team.GetColor(ply:Team())) .. ">" .. bKeypads.markup.Escape(ply:Nick()) .. "</color>" end
		if bKeypads.Notifications.MoneyTypes[type] then moneyText = "<color=0,200,0>" .. bKeypads.markup.Escape(bKeypads.Economy:formatMoney(keypad:GetPaymentAmount())) .. "</color>" end
		if bKeypads.Notifications.KeypadTypes[type] and keypad:GetKeypadName() ~= "" then keypadText = ("<color=" .. bKeypads.markup.Color(bKeypads:IntToColor(keypad:GetBackgroundColor())) .. ">" .. bKeypads.markup.Escape(keypad:GetKeypadName()) .. "</color>") end

		local keypadTextLangAppend = keypadText and "_Named" or ""

		if type == bKeypads.Notifications.PAYMENT_TAKEN then
			return bKeypads.L("Notification_PaymentTaken" .. keypadTextLangAppend):format(moneyText, keypadText)
		elseif type == bKeypads.Notifications.ACCESS_GRANTED then
			return bKeypads.L("Notification_Access" .. keypadTextLangAppend):format("<color=0,200,0>" .. bKeypads.L("Notification_GRANTED") .. "</color>", plyText, keypadText)
		elseif type == bKeypads.Notifications.ACCESS_DENIED then
			return bKeypads.L("Notification_Access" .. keypadTextLangAppend):format("<color=200,0,0>" .. bKeypads.L("Notification_DENIED") .. "</color>", plyText, keypadText)
		elseif type == bKeypads.Notifications.PAYMENT_RECEIVED then
			return bKeypads.L("Notification_PaymentReceived" .. keypadTextLangAppend):format(moneyText, plyText, keypadText)
		elseif type == bKeypads.Notifications.PAYMENT_CANT_AFFORD then
			return bKeypads.L("Notification_PaymentCantAfford" .. keypadTextLangAppend):format(moneyText, keypadText)
		else return	end
	end

	bKeypads_Notifications_Stack = bKeypads_Notifications_Stack or {}
	for _, notif in ipairs(bKeypads_Notifications_Stack) do notif:Remove() end
	bKeypads_Notifications_Stack = {}
	bKeypads.Notifications.Stack = bKeypads_Notifications_Stack

	function bKeypads.Notifications:Show(type, keypad, ply)
		local text = bKeypads.Notifications:GetText(type, keypad, ply)
		if not text then return end

		if bKeypads.Config.Notifications.UseChat then

			local args = {bKeypads.COLOR.PINK, "[bKeypads] "}
			for _, block in ipairs(markup.Parse(text).blocks) do
				table.insert(args, Color(block.colour.r, block.colour.g, block.colour.b))
				table.insert(args, block.text)
			end

			chat.AddText(unpack(args))

		else

			local notif = vgui.Create("bKeypads.Notification")
			notif:SetExpire(bKeypads.Settings:Get("notification_time"))
			notif:SetIcon(type, keypad)
			notif:SetText(text)
			table.insert(bKeypads.Notifications.Stack, notif)

			bKeypads.Notifications:Shuffle()

		end
	end

	net.Receive("bKeypads.Notification", function()
		bKeypads.Notifications:Show(net.ReadUInt(3), net.ReadEntity(), net.ReadEntity())
	end)

	--## Notification Panel ##--

	function bKeypads.Notifications:CreateFont()
		surface.CreateFont("bKeypads.NotificationText", {
			font = "Circular Std Medium",
			size = bKeypads.Settings:Get("notification_text_size")
		})

		for _, notif in ipairs(bKeypads.Notifications.Stack) do
			notif:SetText(notif.m_Text)
		end

		bKeypads.Notifications:Shuffle()
	end

	bKeypads_Notifications_ID = bKeypads_Notifications_ID or 0

	local PANEL = {}

	local BGColor = Color(41, 47, 79)
	local BGColorDark = Color(32, 38, 70)
	local IconContainerBG = Color(37, 42, 71, 255)
	local SoftGreen, SoftRed = Color(0, 200, 0), Color(255, 0, 0)

	local padding = 15
	local progressHeight = 3

	local animInDuration = .5
	local animOutDuration = .25

	do
		local function ShuffleAnim(anim, pnl, f)
			pnl:SetPos(anim.TargetX, anim.StartY + (anim.TargetY - anim.StartY) * bKeypads.ease.OutBack(f))
		end
		function bKeypads.Notifications:Shuffle()
			local y = 0
			local stackSize = #bKeypads.Notifications.Stack
			for i = stackSize, 1, -1 do
				local notif = bKeypads.Notifications.Stack[i]
				if not IsValid(notif) then ErrorNoHalt("Tried to remove a NULL notification\n") continue end

				if ((stackSize - (i - 1)) > bKeypads.Settings:Get("notification_max")) then
					notif:Expire()
				end

				y = y + notif:GetTall() + 20

				notif:Stop()

				local anim = notif:NewAnimation(animInDuration, 0, 1)
				anim.Think = ShuffleAnim
				anim.TargetX, anim.StartY = notif:GetPos()
				anim.TargetY = ScrH() - y
			end
		end
	end

	local matPIN     = Material("bkeypads/notification_pin.png", "smooth")
	local matKeycard = Material("bkeypads/keycard.png", "smooth")
	local matSmile   = Material("bkeypads/face_id.png", "smooth")
	local matSad     = Material("bkeypads/face_id_sad.png", "smooth")
	local matDollar  = Material("bkeypads/dollar.png", "smooth")

	function PANEL:Init()
		self:SetMouseInputEnabled(false)
		self:SetKeyboardInputEnabled(false)
		self:SetDrawOnTop(true)
		self:MoveToFront()

		self:SetSize(ScrW() * .25, 45)
		self:SetPos(self:CenterHorizontal(), ScrH())
	end

	function PANEL:CenterHorizontal()
		local x = ScrW() * .375
		self:AlignLeft(x)
		return x
	end

	function PANEL:SetText(text)
		self.m_Text = text
		self.m_Markup = markup.Parse("<font=bKeypads.NotificationText>" .. text .. "</font>", self:GetWide() - self:GetIconPadding() - self:GetIconPadding() - self:GetIconSize() - padding - padding - padding)
		self:SetTall(self.m_Markup:GetHeight() + padding + padding + progressHeight)
	end


	function PANEL:SetIcon(type, keypad)
		self.m_Type = type

		if bKeypads.Notifications.MoneyTypes[type] then

			self.m_Material = matDollar
			self.m_Color = type == bKeypads.Notifications.PAYMENT_CANT_AFFORD and SoftRed or SoftGreen

			if bKeypads.Settings:Get("notification_sounds") then
				if type == bKeypads.Notifications.PAYMENT_CANT_AFFORD then
					surface.PlaySound("buttons/button2.wav")
				elseif type == bKeypads.Notifications.PAYMENT_TAKEN then
					surface.PlaySound("garrysmod/content_downloaded.wav")
				else
					surface.PlaySound("garrysmod/save_load4.wav")
					timer.Simple(bKeypads.Settings:Get("notification_time"), function()
						surface.PlaySound("bkeypads/cash.wav")
					end)
				end
			end

			return

		elseif bKeypads.Notifications.AccessTypes[type] and IsValid(keypad) then

			local authMode = keypad:LinkProxy():GetAuthMode()
			self.m_Material = (
				authMode == bKeypads.AUTH_MODE.PIN and matPIN or
				authMode == bKeypads.AUTH_MODE.KEYCARD and matKeycard or
				authMode == bKeypads.AUTH_MODE.FACEID and (
					type == bKeypads.Notifications.ACCESS_GRANTED and matSmile or matSad
				)
			)
			self.m_Color = type == bKeypads.Notifications.ACCESS_GRANTED and SoftGreen or SoftRed

			if bKeypads.Settings:Get("notification_sounds") then
				surface.PlaySound(type == bKeypads.Notifications.ACCESS_GRANTED and "buttons/button9.wav" or "buttons/button11.wav")
			end

			return

		end

		self.m_Color = color_white
		self.m_Material = matSmile
	end

	function PANEL:GetIconSize()
		return math.min(self:GetTall() - self:GetIconPadding() - self:GetIconPadding(), 48)
	end

	function PANEL:GetIconPadding()
		return self.m_Markup and self.m_Markup:GetHeight() > bKeypads.Settings:Get("notification_text_size") and 15 or 10
	end

	function PANEL:SetExpire(seconds)
		self.m_LifeStart = CurTime()
		self.m_LifeEnd   = animInDuration + self.m_LifeStart + seconds + animOutDuration

		bKeypads_Notifications_ID = bKeypads_Notifications_ID + 1

		self.TimerID = "bKeypads.Notification:" .. bKeypads_Notifications_ID
		timer.Create("bKeypads.Notification:" .. bKeypads_Notifications_ID, seconds + animOutDuration + animInDuration, 1, function()
			if IsValid(self) then
				table.RemoveByValue(bKeypads.Notifications.Stack, self)
				self:Remove()

				bKeypads.Notifications:Shuffle()
			end
		end)
	end

	function PANEL:Expire()
		self.m_LifeEnd = math.min(self.m_LifeEnd, CurTime() + animOutDuration)
		timer.Adjust(self.TimerID, math.max((self.m_LifeEnd - CurTime()) + animOutDuration, animOutDuration))
	end

	function PANEL:Paint(w, h)
		local lifeFrac = math.Clamp(math.TimeFraction(self.m_LifeStart, self.m_LifeEnd, CurTime()), 0, 1)
		local fadeFrac = 1 - math.Clamp(math.TimeFraction(self.m_LifeEnd - animOutDuration, self.m_LifeEnd, CurTime()), 0, 1)

		local alpha = surface.GetAlphaMultiplier()
		surface.SetAlphaMultiplier(alpha * fadeFrac)

		local iconSize, iconPadding = self:GetIconSize(), self:GetIconPadding()
		local iconContainerW = iconPadding + iconSize + iconPadding

		surface.SetDrawColor(IconContainerBG)
		surface.DrawRect(0, 0, iconContainerW, h)

		surface.SetMaterial(self.m_Material)
		surface.SetDrawColor(self.m_Color)
		surface.DrawTexturedRect(iconPadding, (h - iconSize) / 2, iconSize, iconSize)

		surface.SetDrawColor(BGColor)
		surface.DrawRect(iconContainerW, 0, w, h - progressHeight)

		if self.m_Markup then
			self.m_Markup:Draw(iconContainerW + padding, (h - progressHeight) / 2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 255, self.m_Markup:GetHeight() > bKeypads.Settings:Get("notification_text_size") and TEXT_ALIGN_LEFT or TEXT_ALIGN_CENTER)
		end

		surface.SetDrawColor(BGColorDark)
		surface.DrawRect(iconContainerW, h - progressHeight, w - iconPadding - iconSize - iconPadding, progressHeight)

		surface.SetAlphaMultiplier(alpha * fadeFrac * (BGColor.a / 255))
		surface.SetDrawColor(self.m_Color)
		surface.DrawRect(iconContainerW, h - progressHeight, (w - iconPadding - iconSize - iconPadding) * lifeFrac, progressHeight)

		surface.SetAlphaMultiplier(alpha)
	end

	vgui.Register("bKeypads.Notification", PANEL, "DPanel")

	bKeypads.Notifications:CreateFont()
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/sh_permissions.lua",[=[
bKeypads.Permissions = {}

bKeypads.Permissions.Registry = {
	{
		Label = "Create Keypads",
		Value = "create_keypads",
		Icon = "icon16/wand.png",
		Default = true
	},

	{
		Label = "Create Mirrored Keypads",
		Value = "mirror_keypads",
		Icon = "icon16/page_white_copy.png",
		Default = true
	},

	{
		Label = "Administration",
		Value = "administration",
		Icon = "icon16/shield.png",

		{
			{
				Label = "Keypad Logos/Images",
				Value = "custom_img",
				Icon = "icon16/picture.png",

				{
					{
						Label = "Ban/Unban Players from Feature",
						Value = "ban",
						Icon = "icon16/group_key.png",
						Tip = "Allow this group to ban/unban players from uploading custom keypad images to their keypads?"
					},

					{
						Label = "Remove Keypad Images",
						Value = "remove",
						Icon = "icon16/delete.png",
						Tip = "Allow this group to remove keypad images from keypads?"
					},
				}
			}
		}
	},

	{
		Label = "Notifications",
		Value = "notifications",
		Icon = "icon16/error.png",

		{
			{
				Label   = "Access Granted",
				Value   = "access_granted",
				Icon    = "icon16/flag_green.png",
				Tip     = "Allow this group to receive \"Access Granted\" notifications?",
				Default = true
			},

			{
				Label   = "Access Denied",
				Value   = "access_denied",
				Icon    = "icon16/flag_red.png",
				Tip     = "Allow this group to receive \"Access Denied\" notifications?",
				Default = true
			},
		}
	},

	{
		Label = "Tools",
		Value = "tools",
		Icon = "icon16/wrench.png",

		{
			{
				Label = "Use Admin Tool",
				Value = "admin_tool",
				Icon = "icon16/wand.png",
				Tip = "Allow the use of the admin tool (access logs, door link checker, fading door link checker, keypad link checker, etc.)?"
			},

			{
				Label = "Use Keypad Breaker Tool",
				Value = "keypad_breaker",
				Icon = "icon16/bomb.png",
				Tip = "Allow the use of the keypad breaker tool?"
			},
		}
	},

	{
		Label = "Keypad Settings",
		Value = "keypads",
		Icon = "icon16/calculator.png",

		{
			{
				Label = "Bypass \"Keypads Only On Fading Doors\"",
				Value = "bypass_keypad_only_fading_doors",
				Icon = "icon16/map.png",
				Tip = "Allow this group to bypass the \"Keypads Only On Fading Doors\" setting?",
			},

			{
				Label = "Use Custom Lua Functions",
				Value = "custom_lua_functions",
				Icon = "icon16/script_code.png",
				Tip = "Allow this group to whitelist/blacklist access via custom Lua functions (that you defined in bkeypads_custom_access.lua) on their keypads?",
				Default = true
			},

			{
				Label = "Create Uncrackable Keypads",
				Value = "uncrackable_keypads",
				Icon = "icon16/shield.png",
				Tip = "Allow this group to create keypads that can't be cracked by a keypad cracker?"
			},

			{
				Label = "Keypad Payments",
				Value = "payments",
				Icon = "icon16/money.png",
				Tip = "Allow this group to create keypads which charge money for use?",
				Default = true
			},

			{
				Label = "Wiremod",
				Value = "wiremod",
				Icon = "icon16/wrench_orange.png",
				Tip = "Allow this group to create keypads which have Wiremod outputs?",
				Default = true
			},

			{
				Label = "Keyboard Button Simulation",
				Value = "keyboard_button_simulation",
				Icon = "icon16/keyboard.png",
				Tip = "Allow this group to create keypads which simulate pressing keys on their keyboard?"
			},

			{
				Label = "Create Unfrozen Keypads",
				Value = "unfrozen_keypads",
				Icon = "icon16/weather_snow.png",
				Tip = "Allow this group to unfreeze their keypads?",
				Default = true
			},

			{
				Label = "Create Unwelded Keypads",
				Value = "unwelded_keypads",
				Icon = "icon16/link_break.png",
				Tip = "Allow this group to unweld their keypads? If not, any keypads they create will be welded.",
				Default = true,
			},

			{
				Label = "Create Collidable Keypads",
				Value = "collidable_keypads",
				Icon = "icon16/collision_on.png",
				Tip = "Allow this group to create collidable keypads? If not, any keypads they create will be no-collided.",
				Default = true,
			},

			{
				Label = "Keypad Appearance",
				Value = "appearance",
				Icon = "icon16/palette.png",

				{
					{
						Label = "Use custom image/logo",
						Value = "custom_img",
						Icon = "icon16/picture.png",
						Tip = "Allow this group to use a custom image on their keypads?",
						Default = true
					},

					{
						Label = "Change background color",
						Value = "bg_color",
						Icon = "icon16/color_wheel.png",
						Tip = "Allow this group to change the background color of their keypads?",
						Default = true
					},

					{
						Label = "RAINBOW BACKGROUND COLOR",
						Value = "rainbows",
						Icon = "icon16/rainbow.png",
						Tip = "RAINBOWS HELL YEAH"
					},
				}
			},
		}
	},

	{
		Label = "Persistence",
		Value = "persistence",
		Icon = "icon16/world.png",

		{
			{
				Label = "Manage persistent keycards",
				Value = "manage_persistent_keycards",
				Tip = "Create, modify and destroy persistent keycards",
				Icon = "icon16/vcard.png",
			},

			{
				Label = "Manage persistent keypads",
				Value = "manage_persistent_keypads",
				Tip = "Create, modify and destroy persistent keypads",
				Icon = "icon16/star.png",
			},

			{
				Label = "Switch keypad persistence profile",
				Value = "switch_profile",
				Tip = "Switch between other keypad layouts & configurations (profiles) for the map on the fly",
				Icon = "icon16/disk.png",
			},

			{
				Label = "Manage persistent keypad profiles",
				Value = "manage_profiles",
				Tip = "Create or delete keypad persistence profiles",
				Icon = "icon16/wand.png",
			},
		}
	},

	{
		Label = "Linking",
		Value = "linking",
		Icon = "icon16/link.png",

		{
			{
				Label = "Link keypads",
				Value = "link_keypads",
				Icon = "icon16/calculator.png",
				Tip = "Allow this group to link their keypads together?",
				Default = true
			},

			{
				Label = "Link to doors",
				Value = "doors",
				Icon = "icon16/door_in.png",
				Tip = "Allow this group to link their keypads to map doors?"
			},

			{
				Label = "[DarkRP] Link to owned doors",
				Value = "darkrp_doors",
				Icon = "icon16/door_in.png",
				Tip = "Allow this group to link their keypads to OWNED map doors?",
				Default = true
			},

			{
				Label = "[DarkRP] Prevent Lockpick links",
				Value = "darkrp_prevent_lockpick",
				Icon = "icon16/lock_break.png",
				Tip = "Allow this group to prevent lockpicking on linked map doors?",
			},

			{
				Label = "Link to buttons",
				Value = "buttons",
				Icon = "icon16/control_eject.png",
				Tip = "Allow this group to link their keypads to map buttons?",
			},

			{
				Label = "Link to Gmod Sandbox buttons",
				Value = "gmod_button",
				Icon = "icon16/control_eject_blue.png",
				Tip = "Allow this group to link their keypads to Sandbox's buttons (spawned with the Button tool)?",
				Default = true
			},

			{
				Label = "Pseudolinking",
				Value = "pseudolink",
				Icon = "icon16/script_code.png",
				Tip = "Allow this group to create pseudolinks?"
			},

			{
				Label = "Disable Map Objects",
				Value = "disable_map_objects",
				Icon = "icon16/cross.png",
				Tip = "Allow this group to disable map objects? (Disabling buttons, keeping doors locked, etc.)"
			},

			{
				Label = "Redirect +use",
				Value = "redirect_use",
				Icon = "icon16/arrow_undo.png",
				Tip = "Allow this group to redirect +use on map links?"
			},

			{
				Label = "Hide Map Object",
				Value = "hide_map_object",
				Icon = "icon16/lightbulb_off.png",
				Tip = "Allow this group to hide map objects to prevent them from rendering?",
			},

			{
				Label = "Bypass Maximum Linking Distance",
				Value = "max_distance",
				Icon = "icon16/chart_curve.png",
				Tip = "Allow this group to bypass the maximum linking distance set in the config?",
			},
		}
	},

	{
		Label = "Access Methods",
		Icon = "icon16/shield_go.png",
		Value = "access_methods",

		{
			{
				Label = "PIN",
				Value = "pin",
				Icon = "icon16/calculator.png",
				Tip = "Allow this group to create keypads which require a PIN code for access?",
				Default = true
			},

			{
				Label = "Face Scanning (FaceID)",
				Value = "faceid",
				Icon = "icon16/camera.png",
				Tip = "Allow this group to create keypads which require a facial scan for access?",
				Default = true
			},

			{
				Label = "Keycard",
				Value = "keycard",
				Icon = "icon16/vcard.png",
				Tip = "Allow this group to create keypads which require a keycard for access?",
				Default = true
			},
		}
	},

	{
		Label = "Fading Doors",
		Value = "fading_doors",
		Icon = "icon16/door_open.png",

		{
			{
				Label = "Create Fading Doors",
				Value = "create",
				Icon = "icon16/door.png",
				Tip = "Allow this group to create fading doors?",
				Default = true
			},

			{
				Label = "Fading Door Sounds",
				Value = "sounds",
				Icon = "icon16/sound.png",
				Tip = "Allow this group to create fading doors which emit sounds?",
				Default = true
			},

			{
				Label = "Freeze to Cancel Fade",
				Value = "freeze_cancel",
				Icon = "icon16/door_out.png",
				Tip = "Allow this group to cancel a fading door's fade when picked up & frozen using their physgun?",
				Default = true
			},

			{
				Label = "Open with Keyboard",
				Value = "keyboard",
				Icon = "icon16/keyboard.png",
				Tip = "Allow this group to open their fading doors via keyboard buttons? (This can be disabled completely in the config)",
				Default = true
			},
		}
	},

	{
		Label = "Keycards",
		Value = "keycards",
		Icon = "icon16/vcard.png",

		{
			{
				Label = "Drop Keycards",
				Value = "drop",
				Icon = "icon16/arrow_down.png",
				Tip = "Allow this group to drop keycards they've picked up?",
				Default = true
			},

			{
				Label = "Drop Loadout Keycard",
				Value = "drop_spawned",
				Icon = "icon16/box.png",
				Tip = "Allow this group to drop the keycard their team/job spawns with?",
				Default = true
			},
		}
	},

	{
		Label = "Destruction",
		Value = "destruction",
		Icon = "icon16/bomb.png",

		{
			{
				Label = "Create Indestructible Keypads",
				Value = "indestructible",
				Icon = "icon16/shield.png",
				Tip = "When keypad destruction is ENABLED, can this group create indestructible keypads?"
			},

			{
				Label = "Create Destructible Keypads",
				Value = "destructible",
				Icon = "icon16/bomb.png",
				Tip = "When keypad destruction is DISABLED, can this group create destructible keypads?"
			},

			{
				Label = "Override Destruction Config",
				Value = "override_config",
				Icon = "icon16/cog_edit.png",
				Tip = "Can this group override the health and shield of keypads they spawn?"
			},
		}
	}
}

--## Build Tree ##--

bKeypads.Permissions.Tree = {}
do
	local function step(id, registry)
		for _, permission in ipairs(registry) do
			local id = (id and (id .. "/") or "") .. permission.Value
			bKeypads.Permissions.Tree[id] = permission
			if permission[1] then
				step(id, permission[1])
			end
		end
	end
	step(nil, bKeypads.Permissions.Registry, bKeypads.Permissions.Tree)
end

--## Interface ##--

do
	local permissionsCache = {}

	function bKeypads.Permissions:Cached(ply, permission_id)
		assert(bKeypads.Permissions.Tree[permission_id] ~= nil, "Permission \"" .. permission_id .. "\" does not exist!")
		if OpenPermissions and OpenPermissions.HasPermission then
			if not permissionsCache[ply] or not permissionsCache[ply][permission_id] or SysTime() >= permissionsCache[ply][permission_id].Expires then
				return bKeypads.Permissions:Check(ply, permission_id)
			end
			return permissionsCache[ply][permission_id].Result
		else
			return bKeypads.Permissions:Check(ply, permission_id)
		end
	end

	function bKeypads.Permissions:Check(ply, permission_id)
		assert(bKeypads.Permissions.Tree[permission_id] ~= nil, "Permission \"" .. permission_id .. "\" does not exist!")
		if OpenPermissions and OpenPermissions.HasPermission then
			if not permissionsCache[ply] then permissionsCache[ply] = {} end

			local cache = {
				Expires = SysTime() + 1,
				Result  = OpenPermissions:HasPermission(ply, "bkeypads/" .. permission_id)
			}
			permissionsCache[ply][permission_id] = cache

			return cache.Result
		else
			return ply:IsSuperAdmin() or bKeypads.Permissions.Tree[permission_id].Default == true
		end
	end
end

--## OpenPermissions Support ##--

if SERVER then
	local function bKeypads_Init()
		bKeypads.OpenPermissions = OpenPermissions:RegisterAddon("bkeypads", {
			Name  = "Billy's Keypads",
			Color = Color(0,150,255),
			Icon  = "icon16/calculator.png",
			Logo = {
				Path = "bkeypads/logo_wide_white.png",
				Width = 335,
				Height = 128
			}
		})

		local function step(tree, registry)
			for _, permission in ipairs(registry) do
				local branch = tree:AddToTree({
					Value = permission.Value,
					Label = permission.Label,
					Icon = permission.Icon,
					Tip = permission.Tip,
					Default = (permission.Default == true and OpenPermissions.CHECKBOX.TICKED) or (permission.Default == false and OpenPermissions.CHECKBOX.CROSSED) or nil,
				})
				if permission[1] then
					step(branch, permission[1])
				end
			end
		end
		step(bKeypads.OpenPermissions, bKeypads.Permissions.Registry)
	end

	local function OpenPermissions_Init()
		hook.Remove("OpenPermissions:Ready", "bKeypads.OpenPermissions")
		if bKeypads_Ready == true then
			bKeypads_Init()
		else
			hook.Add("bKeypads.Ready", "bKeypads.OpenPermissions", bKeypads_Init)
		end
	end
	if OpenPermissions_Ready == true then
		OpenPermissions_Init()
	else
		hook.Add("OpenPermissions:Ready", "bKeypads.OpenPermissions", OpenPermissions_Init)
	end
end

--## CanTool ##--

local checkFunc = SERVER and bKeypads.Permissions.Check or bKeypads.Permissions.Cached

function bKeypads.CanTool(ply, tr, tool)
	if IsValid(tr.Entity) and tr.Entity.bKeypad then
		if tool == "bkeypads_breaker" then
			return checkFunc(bKeypads.Permissions, ply, "tools/keypad_breaker")
		elseif tool == "bkeypads_admin_tool" then
			return checkFunc(bKeypads.Permissions, ply, "tools/admin_tool")
		elseif tool == "bkeypads_persistence" then
			return checkFunc(bKeypads.Permissions, ply, "persistence/manage_persistent_keypads") or checkFunc(bKeypads.Permissions, ply, "persistence/manage_persistent_keycards")
		end
	elseif tool == "bkeypads_linker" then
		local toolObj = ply:GetTool(tool)
		if not toolObj then return end
		if toolObj.MapLinking and IsValid(toolObj.TargetEnt) then
			if bKeypads.MapLinking:IsDoor(toolObj.TargetEnt) then
				if checkFunc(bKeypads.Permissions, ply, "linking/doors") or (DarkRP and toolObj.TargetEnt.isKeysOwnedBy and checkFunc(bKeypads.Permissions, ply, "linking/darkrp_doors") and toolObj.TargetEnt:isKeysOwnedBy(ply)) then
					return true
				end
			elseif bKeypads.MapLinking:IsMapButton(toolObj.TargetEnt) then
				return checkFunc(bKeypads.Permissions, ply, "linking/buttons")
			end
		end
	end
end

bKeypads_gamemode_Call = bKeypads_gamemode_Call or gamemode.Call
gamemode.Call = function(event, ...)
	if event == "CanTool" then
		local r = bKeypads.CanTool(...)
		if r ~= nil then return r end
	end
	return bKeypads_gamemode_Call(event, ...)
end]=])


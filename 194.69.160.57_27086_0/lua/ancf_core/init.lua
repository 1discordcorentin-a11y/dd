-- oink.industries
-- lua source: lua/ancf_core/init.lua
-- Meoowe made the original ("Noclip Field") years ago.
-- It broke after the GMod 13 Update and the author isn't reachable.
-- So I (Grocel) fixed all bugs and added some more features.
-- It also takes care of the new GMod 13 features.
-- The code has be completely overhauled from the original.

local ents = ents
local IsValid = IsValid
local CreateConVar = CreateConVar
local game = game
local math = math
local isentity = isentity
local util = util
local hook = hook
local pairs = pairs
local isfunction = isfunction
local net = net
local ipairs = ipairs
local CurTime = CurTime

local PropCore = PropCore

local ANCF = ANCF or {}


local AntiNoclipFields = {}
function ANCF.Update()
	AntiNoclipFields = ents.FindByClass("sent_anti_noclip_control")
end

ANCF.SettingsNames = {
	{-- Noclip
		name 		= "noclip", -- Name of the setting
		funcname 	= "Noclip", -- Name of get and set functions in the entity
		lang 		= {"Block noclip", "Nocliping will be blocked."}, -- language data
		ConVar 		= "1", -- Default var of the ConVar
		needadmin	= false, -- Adminonly?
	},
}

function ANCF.IsValidEntity(ent)

	if not IsValid(ent) then return false end
	if ent:IsWorld() then return false end
	if SERVER then
		if ent:IsConstraint() then return false end
	end
	if ent:GetSolid() == SOLID_NONE then return false end
	if ent:GetMoveType() == MOVETYPE_NONE then return false end

	return true
end

local cv_adminonly 			= CreateConVar("sv_anti_noclip_field_adminonly", 0, {FCVAR_REPLICATED, FCVAR_GAMEDLL, FCVAR_SERVER_CAN_EXECUTE, FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Enable/Disable Anti-Noclip Field for non-admins.\nDefault: 0")
local cv_maxsize 			= CreateConVar("sv_anti_noclip_field_maxsize", 1024, {FCVAR_REPLICATED, FCVAR_GAMEDLL, FCVAR_SERVER_CAN_EXECUTE, FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Change the max size of the fields, it will also clamp already placed ones.\nDefault: 512, Range: 128-16384")
local cv_freeforall 		= CreateConVar("sv_anti_noclip_field_freeforall", 0, {FCVAR_REPLICATED, FCVAR_GAMEDLL, FCVAR_SERVER_CAN_EXECUTE, FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Enable/Disable admin only features of the Anti-Noclip Field for everyone.\nDefault: 0")
local cv_blocksuperadmin 	= CreateConVar("sv_anti_noclip_field_blocksuperadmin", 0, {FCVAR_REPLICATED, FCVAR_GAMEDLL, FCVAR_SERVER_CAN_EXECUTE, FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Enable/Disable blocking for superadmins.\nDefault: 0")
local cv_rechecktime 		= CreateConVar("sv_anti_noclip_field_rechecktime", 0.25, {FCVAR_REPLICATED, FCVAR_GAMEDLL, FCVAR_SERVER_CAN_EXECUTE, FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Set the time between field ticks in seconds. Higher values will reduce lag, lower values will make the fields more precise.\nDefault: 0.25, Range: 0.01-5")

function ANCF.IsAdminOnly()
	if game.SinglePlayer() then return false end

	return cv_adminonly:GetBool()
end

function ANCF.GetMaxFieldSize()
	return math.Clamp(1024, 128, 16384)
end

function ANCF.IsFreeForAll()
	if game.SinglePlayer() then return true end

	return cv_freeforall:GetBool()
end

function ANCF.IsBlockingSuperAdmin()
	if game.SinglePlayer() then return true end

	return cv_blocksuperadmin:GetBool()
end

function ANCF.GetRecheckTime()
	return math.Clamp(cv_rechecktime:GetFloat(), 0.01, 5)
end

local function RemoveInValid(i)

	if not i then
		return false
	end

	if IsValid(AntiNoclipFields[i]) then
		if not AntiNoclipFields[i].GetDisabledBool then
			return false
		end
		if AntiNoclipFields[i]:GetDisabledBool() then
			return false
		end

		return true
	end

	AntiNoclipFields[i] = nil
	return false
end

local function IsInRange(ancf, pos)

	return ancf:IsVecInField(pos)
end

local function IsInField(ancf, ent)

	return ent:ANCF_GetInField() and IsInRange(ancf, ent:GetPos())
end

local function GetOwner(ent)
	if not IsValid(ent) then return nil end

	return ent:ANCF_GetOwner()
end

local function IsBlockedInside(ancf, insidePlyOrEnt, funcname, allowforall)
	if not allowforall and not ancf:IsValidAdminOwner() then return false end
	if not IsValid(insidePlyOrEnt) then return false end

	if insidePlyOrEnt:IsPlayer() then
		if not ancf:IsPlyValidRange(insidePlyOrEnt) then return false end
	else
		local owner = GetOwner(insidePlyOrEnt)

		if IsValid(owner) then
			if not ancf:IsPlyValid(owner) then return false end
		end

		if not IsInField(ancf, insidePlyOrEnt) then return false end
	end

	local func = ancf["GetDisable" .. funcname .. "Bool"]
	if not func then return false end

	return func(ancf)
end

if SERVER then
	util.AddNetworkString( "__ANCF_InField" )
end

local EntityMeta = FindMetaTable("Entity")

function EntityMeta:ANCF_SetInField(bool)
	if not ANCF.IsValidEntity(self) then return end

	if bool then
		self.__ancf_infield = true
	else
		self.__ancf_infield = nil
	end
end

function EntityMeta:ANCF_GetInField()
	if not ANCF.IsValidEntity(self) then return false end

	return self.__ancf_infield or false
end

function EntityMeta:ANCF_GetOwner()
	if not ANCF.IsValidEntity(self) then return nil end
	if self:IsPlayer() then return self end

	local realply = nil

	if isfunction(self.CPPIGetOwner) then
		-- Some authors can't follow standards ...
		local ply, id = self:CPPIGetOwner()

		if not ply or isentity(ply) then
			realply = ply
		else
			if not id or isentity(id) then
				realply = id
			end
		end
	end

	if not IsValid(realply) then
		realply = self.__ancf_owner
	end

	if not IsValid(realply) then
		realply = self:GetOwner()
	end

	if IsValid(realply) then
		return realply
	end

	return nil
end

function EntityMeta:ANCF_SetOwner(ent)
	if not ANCF.IsValidEntity(self) then return end
	if self:IsPlayer() then return end
	if not IsValid(ent) then return end

	self.__ancf_owner = ent
end

if CLIENT then
	net.Receive("__ANCF_InField", function(length)
		local self = net.ReadEntity()
		local ent = net.ReadEntity()

		if not IsValid(self) then return end
		if not IsValid(ent) then return end
		local Entered = (net.ReadBit() == 1)

		if Entered then
			if self.OnFieldEnter then
				self:OnFieldEnter(ent)
			end
		else
			if self.OnFieldLeave then
				self:OnFieldLeave(ent)
			end
		end
	end)
end

-- Set Owner of spawned objects
local function AntiNoclipField_EntityOwner(ply, ...)
	if not IsValid(ply) then
		return
	end

	local ent =  {...}

	for k, v in ipairs(ent) do
		if isentity(v) and IsValid(v) then
			ent = v
			break
		end
	end

	if not IsValid(ent) then
		return
	end

	ent:ANCF_SetOwner(ply)
end

local function OnField(ancf, ent)
	if not IsValid(ent) then
		ancf.InsideEntities[ent or NULL] = nil

		return
	end

	if not IsInField(ancf, ent) and ancf.InsideEntities[ent] then
		ancf.InsideEntities[ent] = nil

		if ancf.OnFieldLeave then
			ancf:OnFieldLeave(ent)
		end

		return
	end
end

local oldtime = CurTime()
local function AntiNoclipField_OnField()
	if (CurTime() - oldtime) < ANCF.GetRecheckTime() then return end

	for i, ancf in pairs(AntiNoclipFields) do
		if not RemoveInValid(i) then continue end
		if not ancf.InsideEntities then continue end

		for ent, _ in pairs(ancf.InsideEntities) do
			OnField(ancf, ent)
		end
	end

	oldtime = CurTime()
end

hook.Add("Think", "AntiNoclipField_OnField", AntiNoclipField_OnField)

-- Player Noclip Hook
-- Disable Noclip use in range
local function AntiNoclipField_PNC(ply, on)
	if not IsValid(ply) then return end
	if not on then return end

	for i, ancf in pairs(AntiNoclipFields) do
		if not RemoveInValid(i) then continue end

		if IsBlockedInside(ancf, ply, "Noclip", true) then
			return false
		end
	end
end

hook.Add("PlayerNoClip", "AntiNoclipField_PNC", AntiNoclipField_PNC)

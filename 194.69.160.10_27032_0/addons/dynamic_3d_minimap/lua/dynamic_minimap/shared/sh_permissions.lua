-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/shared/sh_permissions.lua
local DM = DynamicMinimap

DM.Permissions = DM.Permissions or {}
local Permissions = DM.Permissions

Permissions.EDITOR_PRIVILEGE = "Dynamic 3D Minimap - Edit Map"
Permissions.ACCESS_EVERYONE  = 0
Permissions.ACCESS_CAMI      = 1
Permissions.ACCESS_SUPERADMIN = 2

local camiRegistered = false

function Permissions.RegisterCAMIPrivilege()
	if camiRegistered then return true end
	if not CAMI or not isfunction( CAMI.RegisterPrivilege ) then return false end

	if isfunction( CAMI.GetPrivilege ) and CAMI.GetPrivilege( Permissions.EDITOR_PRIVILEGE ) then
		camiRegistered = true
		return true
	end

	local ok, err = pcall( CAMI.RegisterPrivilege, {
		Name = Permissions.EDITOR_PRIVILEGE,
		MinAccess = "admin",
		Description = "Allows opening, editing, saving and reloading Dynamic 3D Minimap map data.",
	} )

	if not ok then
		if SERVER then DM.Warn( "could not register the CAMI editor privilege: ", tostring( err ) ) end
		return false
	end

	camiRegistered = true
	return true
end

local function registerCAMI()
	if Permissions.RegisterCAMIPrivilege() then
		timer.Remove( "dm_cami_privilege_retry" )
	end
end

hook.Add( "Initialize", "dm_register_cami_privilege", registerCAMI )
hook.Add( "InitPostEntity", "dm_register_cami_privilege_late", registerCAMI )
hook.Add( "OnReloaded", "dm_register_cami_privilege_reload", registerCAMI )
timer.Simple( 0, registerCAMI )
timer.Create( "dm_cami_privilege_retry", 1, 60, registerCAMI )

local function accessMode()
	return math.Clamp( tonumber( DM.Config.Get( "dm_sv_editor_access" ) ) or Permissions.ACCESS_CAMI,
		Permissions.ACCESS_EVERYONE, Permissions.ACCESS_SUPERADMIN )
end

function Permissions.CanEditMap( ply, callback )
	if not isfunction( callback ) then return end

	if not IsValid( ply ) then
		callback( SERVER == true, "console" )
		return
	end

	local mode = accessMode()
	if mode == Permissions.ACCESS_EVERYONE then
		callback( true, "allowed for everyone" )
		return
	end

	if mode == Permissions.ACCESS_SUPERADMIN then
		callback( ply:IsSuperAdmin(), "superadmin access required" )
		return
	end

	if not CAMI or not isfunction( CAMI.PlayerHasAccess ) then
		callback( ply:IsAdmin(), "CAMI unavailable; built-in admin fallback" )
		return
	end
	if not Permissions.RegisterCAMIPrivilege() then
		callback( false, "CAMI privilege registration failed" )
		return
	end

	local finished = false
	local function done( allowed, reason )
		if finished then return end
		finished = true
		local result = callback
		callback = nil
		result( allowed == true, reason )
	end

	timer.Simple( 10, function() done( false, "CAMI access check timed out" ) end )
	local ok, err = pcall( CAMI.PlayerHasAccess, ply, Permissions.EDITOR_PRIVILEGE, done )
	if ok or finished then return end

	if SERVER then DM.Warn( "CAMI editor access check failed: ", tostring( err ) ) end
	done( false, "CAMI access check failed" )
end

function DM.Util.CanEdit( ply )
	if not IsValid( ply ) then return SERVER == true end

	local mode = accessMode()
	if mode == Permissions.ACCESS_EVERYONE then return true end
	if mode == Permissions.ACCESS_SUPERADMIN then return ply:IsSuperAdmin() end
	return ply:IsAdmin()
end


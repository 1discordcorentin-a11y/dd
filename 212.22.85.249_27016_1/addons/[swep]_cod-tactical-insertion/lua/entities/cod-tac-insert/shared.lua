-- oink.industries
-- lua source: addons/[swep]_cod-tactical-insertion/lua/entities/cod-tac-insert/shared.lua
ENT.Type 			= "anim"
ENT.Base 			= "base_gmodentity"
ENT.PrintName		= "Tac Insertion"
ENT.Author			= "Hoff"

ENT.Spawnable			= false
ENT.AdminSpawnable		= false

hook.Add("Initialize","CreateTacInsertConvars",function()
	if !ConVarExists( "Tac_RespawnLimit" ) then
		CreateConVar("Tac_RespawnLimit", 0, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "How many times before the Tac breaks itself? 0 = infinite")
	end
	if !ConVarExists( "Tac_Infinite" ) then
		CreateConVar("Tac_Infinite", 0, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Should ammo be consumed on dropping it? 1 = infinite")
	end
	if !ConVarExists( "Tac_AllowUndo" ) then
		CreateConVar("Tac_AllowUndo", 1, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Add the Tactical Insertion to the Z undo queue?")
	end
	if !ConVarExists( "Tac_HasHealth" ) then
		CreateConVar("Tac_HasHealth", 1, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Should the tactical insertion have health? (Take damage and break)")
	end
	if CLIENT then
		local function funcCallback(CVar, PreviousValue, NewValue)
			net.Start("TacInsert_Convars_Change", true)
			net.WriteString(CVar)
			net.WriteFloat(tonumber(NewValue))
			net.SendToServer()
		end
		cvars.AddChangeCallback("Tac_RespawnLimit", funcCallback)
		cvars.AddChangeCallback("Tac_Infinite", funcCallback)
		cvars.AddChangeCallback("Tac_AllowUndo", funcCallback)
		cvars.AddChangeCallback("Tac_HasHealth", funcCallback)
	end
end)

if SERVER then
	util.AddNetworkString("TacInsert_Convars_Change")

	net.Receive("TacInsert_Convars_Change", function(len, ply)
		if !ply:IsAdmin() then
			return
		end
		local cvar_name = net.ReadString()
		local cvar_val = net.ReadFloat()
		RunConsoleCommand(cvar_name, cvar_val)
	end)

elseif CLIENT then
	hook.Add("PopulateToolMenu", "AddTacInsertSettingsPanel", function()
		spawnmenu.AddToolMenuOption("Utilities", "Hoff's Addons", "TacInsertSettingsPanel", "Tac Insertion Setup", "", "", function(cpanel)

			if !game.SinglePlayer() and !LocalPlayer():IsAdmin() then
				return
			end

			cpanel:CheckBox("Infinite Tac Insertion Ammo", "Tac_Infinite")
			cpanel:NumSlider("Respawn Usage Limit", "Tac_RespawnLimit", 0, 100, 0)
			cpanel:CheckBox("Allow Tac Insertion Undo", "Tac_AllowUndo")
			cpanel:CheckBox("Tactical Insertion has health", "Tac_HasHealth")

		end)
	end)
end

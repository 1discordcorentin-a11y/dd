-- oink.industries
-- lua source: lua/autorun/vc_init_hdl.lua
// Copyright © 2012-2018 VCMod (freemmaann). All Rights Reserved. if you have any complaints or ideas contact me: steam - steamcommunity.com/id/freemmaann/ or email - freemmaann@gmail.com.

// Force players to download this file
AddCSLuaFile()

// Which VCMod addon is this?
vcmod_hdl = true

-- Start the loading process
include("vcmod/init.lua")

// Handling Editor is SinglePlayer only
if !game.SinglePlayer() then VCPrint("Handling editor does not work on Multiplayer, stopping.") return end

// Create some the Context menu
if CLIENT then
	hook.Add("PopulateToolMenu", "VC_Menu_Hdl", function()
		spawnmenu.AddToolMenuOption("VCMod", "Tools", "VC_Menu_Hdl", "Handling editor", "", "", function(Pnl)
			if VC.Menu_Items_P.Handling then VC.Menu_Items_P.Handling[2](Pnl, 600) end
		end)
	end)
end

// Check if Auto Updater addons are present, if so, let it load it
if VC.isAutoUpdate then VCPrint("Handling editor detected VCMod Auto Updater, halting.") return end



// Proceeding to load copy locally

// A fancy include function
function VC.Include(script, text, func) if file.Exists("lua/"..script, "GAME") then include(script) end end

// Load shared code
VC.Include("vcmod/shared/init_shared.lua")

// Load Handling code
VC.Include("vcmod/shared/init_hdl.lua")

// Finished all the loading processes
VCPrint("Handling editor has finished loading.")

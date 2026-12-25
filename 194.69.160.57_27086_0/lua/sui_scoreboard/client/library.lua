-- oink.industries
-- lua source: lua/sui_scoreboard/client/library.lua
--[[

SUI Scoreboard v2.6 by Dathus [BR] is licensed under a Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License.
----------------------------------------------------------------------------------------------------------------------------
Copyright (c) 2014 - 2025 Dathus [BR] <http://www.juliocesar.me> <http://steamcommunity.com/profiles/76561197983103320>

This work is licensed under the Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License.
To view a copy of this license, visit <http://creativecommons.org/licenses/by-nc-sa/4.0/deed.en_US> .
----------------------------------------------------------------------------------------------------------------------------
This Addon is based on the original SUI Scoreboard v2 developed by suicidal.banana.
Copyright only on the code that I wrote, my implementation and fixes and etc, The Initial version (v2) code still is from suicidal.banana.
----------------------------------------------------------------------------------------------------------------------------

$Id$
Version 2.7 - 2023-06-06 8:00 PM(UTC -03:00)

]]--

-- Create Scoreboard VGUI
Scoreboard.CreateVGUI = function()
  if Scoreboard.vgui then      
      Scoreboard.vgui:Remove()
      Scoreboard.vgui = nil  
  end

  Scoreboard.vgui = vgui.Create("suiscoreboard")
  return true
end

-- Show Scoreboard
Scoreboard.Show = function()
  if not Scoreboard.vgui then
    Scoreboard.CreateVGUI()
  end

  GAMEMODE.ShowScoreboard = true
  gui.EnableScreenClicker(true)

  Scoreboard.vgui:SetVisible(true)
  Scoreboard.vgui:UpdateScoreboard(true)

  return true
end

-- Hide Scoreboard
Scoreboard.Hide = function()
  GAMEMODE.ShowScoreboard = false
  gui.EnableScreenClicker(false)

  if Scoreboard.vgui ~= nil then
    Scoreboard.vgui:SetVisible(false)
  end

  return true
end

--- Format time
Scoreboard.formatTime = function(time)
	local ttime = time or 0
	local hours = math.floor(ttime / 3600)
	return string.format("%i", hours)
end

-- Get Local Player Color
Scoreboard.netGetPlayerColor = function(ply)
	Scoreboard.playerColor = net.ReadTable()
end


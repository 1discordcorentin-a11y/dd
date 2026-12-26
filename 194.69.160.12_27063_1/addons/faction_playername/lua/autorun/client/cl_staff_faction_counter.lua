-- oink.industries
-- lua source: addons/faction_playername/lua/autorun/client/cl_staff_faction_counter.lua
-- cl_staff_faction_counter.lua
-- Compteur US/ALL désactivé volontairement.

if SERVER then return end

hook.Remove("HUDPaint", "DrawFactionCounterForAll")
hook.Remove("HUDPaint", "WW2_DrawFactionCounter")
hook.Remove("HUDPaint", "StaffFactionCounter")

_G.WW2_HUD_Settings = _G.WW2_HUD_Settings or {}
_G.WW2_HUD_Settings.showBalanceCounter = false

concommand.Add("toggleBalanceCounter", function()
    chat.AddText(Color(255, 80, 80), "[WW2] Le compteur de factions est désactivé sur ce serveur.")
end)


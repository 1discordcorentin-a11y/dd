-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/gameplay/sh_zoom.lua
-- No +zoom for players (user rule 2026-12-15): the engine zoom (default key Z) is turned off.
if SERVER then
    JailBreak.AddHook("PlayerSpawn", function(self, ply) ply:SetCanZoom(false) end, "NoZoom")
else
    -- Also swallow the bind client side, so it does nothing even if the server flag is reset
    JailBreak.AddHook("PlayerBindPress", function(self, ply, bind, pressed)
        if string.find(bind, "+zoom", 1, true) then return true end
    end, "NoZoom")
end


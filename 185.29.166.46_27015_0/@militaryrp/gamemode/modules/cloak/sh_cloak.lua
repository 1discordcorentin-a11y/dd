-- oink.industries
-- lua source: @militaryrp/gamemode/modules/cloak/sh_cloak.lua
ParadoxMRP.Cloak = ParadoxMRP.Cloak or {}

local Cloak = ParadoxMRP.Cloak

Cloak.NET_STATE = "ParadoxMRP:CloakState"
Cloak.NET_HIDDEN = "ParadoxMRP:CloakHidden"
Cloak.HiddenActionBits = 2
Cloak.HiddenAction = {
SNAPSHOT = 1,
ADD = 2,
REMOVE = 3,
}

function Cloak.IsHidden(ply)
if SERVER then
return Cloak.IsActive(ply)
end

if not IsValid(ply) then return false end
if ply == LocalPlayer() and Cloak.IsLocalActive() then return true end
if Cloak.IsHiddenUserID and Cloak.IsHiddenUserID(ply:UserID()) then return true end

local med = ParadoxMRP.Medical

if med and med.IsArrest and med.IsArrest(ply) then return false end

if ply:InVehicle() then return false end

return ply:InChar() and ply:GetNoDraw()
end

hook.Add("PlayerFootstep", "ParadoxMRP:CloakFootstep", function(ply)
if Cloak.IsHidden(ply) then return true end
end)


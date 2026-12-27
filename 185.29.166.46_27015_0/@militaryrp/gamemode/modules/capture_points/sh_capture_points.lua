-- oink.industries
-- lua source: @militaryrp/gamemode/modules/capture_points/sh_capture_points.lua
ParadoxMRP.CapturePoints = ParadoxMRP.CapturePoints or {}

local CTF = ParadoxMRP.CapturePoints

CTF.Config = {
tickInterval = 0.5,
defaultRadius = 260,
defaultCaptureTime = 20,
defaultUncaptureTime = 30,
participationSeconds = 5,
captureMoneyReward = 250,
captureXPReward = 0,
interestInterval = 300,
interestMoney = 5000,
minServerPlayers = 0,
minZonePlayers = 1,
maxZonesPerFaction = 0,
speedPerExtraPlayer = 0.15,
maxSpeedMultiplier = 2.0,
flagModel = "models/marnal/avant_postes/toju/mg_ctf/flag.mdl",
flagFallbackModel = "models/props_c17/signpole001.mdl",
flagMaterials = {
neutral = "marnal/avant_postes/ap/neutral",
france = "marnal/avant_postes/ctf/flags/fr",
russie = "marnal/avant_postes/ctf/flags/ru",
fr = "marnal/avant_postes/ctf/flags/fr",
ru = "marnal/avant_postes/ctf/flags/ru",
de = "marnal/equipements/ctf/flags/de",
kp = "marnal/equipements/ctf/flags/kp",
},
}

CTF.ToolAction = {
SAVE = 1,
DELETE = 2,
TELEPORT = 3,
}

CTF.ToolActionBits = 3
CTF.ToolRadiusMin = 120
CTF.ToolRadiusMax = 2500
CTF.ToolRadiusStep = 25

CTF.Zones = CTF.Zones or {}

local ctfColors = {
france = Color(85, 173, 255),
russie = Color(196, 223, 153),
contested = Color(222, 197, 139),
neutral = Color(179, 181, 182),
transition = Color(231, 197, 114),
}

CTF.SemanticColors = ctfColors

function CTF.CanManageZones(ply)
if not IsValid(ply) or not ply:IsPlayer() then return false end

return istable(ParadoxMRP.Access)
and isfunction(ParadoxMRP.Access.HasPrivilege)
and ParadoxMRP.Access.HasPrivilege(ply, "paradoxmrp.ctf_manage") == true
end

function CTF.GetZone(zoneID)
if not isstring(zoneID) then return nil end

return CTF.Zones[zoneID]
end

function CTF.GetFactionColor(factionID)
if isstring(factionID) and ctfColors[factionID] then
return ctfColors[factionID]
end

local faction = ParadoxMRP.GetFaction(factionID)
if faction and faction.coalition == "west" then return ctfColors.france end
if faction and faction.coalition == "east" then return ctfColors.russie end
if faction and faction.color then return faction.color end

return ctfColors.neutral
end

function CTF.IsPosInZone(zone, pos)
if zone.shape == "box" and zone.minPos and zone.maxPos then
return pos.x >= zone.minPos.x and pos.x <= zone.maxPos.x
and pos.y >= zone.minPos.y and pos.y <= zone.maxPos.y
and pos.z >= zone.minPos.z and pos.z <= zone.maxPos.z
end

return pos:DistToSqr(zone.pos) <= zone.radiusSqr
end



if SERVER then
util.AddNetworkString("ParadoxMRP:PDAHip")
util.AddNetworkString("MRP.Reach")
net.Receive("MRP.Reach",function(bits,ply)
if bits~=1 or not IsValid(ply) then return end
local on=net.ReadBool()
if on and (not ply:Alive() or not ply:HasWeapon("aradio") or ply:GetNW2Bool("MRP.MapOpen")) then return end
if on and (ply.nextReach or 0)>CurTime() then return end
if on then ply.nextReach=CurTime()+.2 end
ply:SetNW2Bool("MRP.Reach",on)
ply.reachUntil=on and CurTime()+3 or nil
end)
util.AddNetworkString("MRP.MapState")
net.Receive("MRP.MapState",function(bits,ply)
if bits~=1 or not IsValid(ply) then return end
local open=net.ReadBool()
if open and (not ply:Alive() or not ply:GetChar() or (ply.nextMapPose or 0)>CurTime()) then return end
if open then ply.nextMapPose=CurTime()+.15 end
ply:SetNW2Bool("MRP.MapOpen",open)
end)
hook.Add("PlayerSpawn","MRP.MapState",function(ply) ply:SetNW2Bool("MRP.MapOpen",false) end)
timer.Create("MRP.Strap",.75,0,function()
for _,ply in player.Iterator() do
if ply.reachUntil and (ply.reachUntil<CurTime() or not ply:Alive() or ply:GetNW2Bool("ParadoxMRP:RadioTx")) then
ply:SetNW2Bool("MRP.Reach",false)
ply.reachUntil=nil
end
local has=ply:Alive() and ply:HasWeapon("aradio")
if ply:GetNW2Bool("MRP.Strap")~=has then ply:SetNW2Bool("MRP.Strap",has) end
end
end)
net.Receive("ParadoxMRP:PDAHip",function(_,ply)
if not IsValid(ply) or not ply:Alive() or (ply.mrpPDAAfter or 0)>CurTime() then return end
ply.mrpPDAAfter = CurTime()+.3
local w = ply:GetActiveWeapon()
if IsValid(w) and w.GetIronSightsRaw and w.SetIronSightsRaw and w:GetIronSightsRaw() then
w:SetIronSightsRaw(false)
if w.SetLastIronSightsPressed then w:SetLastIronSightsPressed(-1) end
end
end)
end


-- oink.industries
-- lua source: @militaryrp/gamemode/modules/logs/cl_logs.lua

local Logs = ParadoxMRP.Logs

local DISPATCH_COOLDOWN = 0.3
local lastDispatch = 0

local function runParagon(cmdId, steamid)
if not isstring(steamid) or steamid == "" then return end

local now = RealTime()

if now < lastDispatch then return end

lastDispatch = now + DISPATCH_COOLDOWN

net.Start("Paragon.Run")
net.WriteString(cmdId)
net.WriteString(steamid)
net.WriteUInt(0, 32)
net.WriteString("")
net.WriteUInt(0, 4)
net.SendToServer()
end

local function findOnlineTarget(viewer, steamid)
if not IsValid(viewer) or not isstring(steamid) or steamid == "" then return nil end

if viewer:SteamID64() == steamid then return nil end

local target = player.GetBySteamID64(steamid)

if not IsValid(target) or target == viewer then return nil end

return target
end

local function hasParagonAccess(viewer, cmdId)
if not IsValid(viewer) or viewer ~= LocalPlayer() then return false end

if viewer:IsSuperAdmin() then return true end

if CAMI and isfunction(CAMI.PlayerHasAccess) then
return CAMI.PlayerHasAccess(viewer, "paragon:" .. cmdId) == true
end

return false
end

local function hasWarningsAccess(viewer)
if not IsValid(viewer) or viewer ~= LocalPlayer() then return false end

local access = ParadoxMRP.Access

if access and isfunction(access.HasPrivilege) then
return access.HasPrivilege(viewer, "paradoxmrp.warnings_manage") == true
end

if CAMI and isfunction(CAMI.PlayerHasAccess) then
return CAMI.PlayerHasAccess(viewer, "paradoxmrp.warnings_manage") == true
end

return false
end

local function openCasierFor(steamid)
if isstring(steamid) and steamid ~= "" then
SetClipboardText(steamid)
end

if Paragon and isfunction(Paragon.OpenMenu) then
local frame = Paragon.OpenMenu()

if IsValid(frame) then
frame:MoveToFront()

if istable(frame.State) and isfunction(frame.State.route) then
frame.State.route("warnings")
end
end
end

local lp = LocalPlayer()

if IsValid(lp) and isfunction(lp.ParadoxNotify) then
lp:ParadoxNotify("SteamID64 copié — casier ouvert dans PARAGON.", 0, 4)
end
end

function Logs.Open()
if Paradox.Logs and isfunction(Paradox.Logs.Open) then
Paradox.Logs.Open()
end
end

concommand.Add("paradoxmrp_logs", function()
Logs.Open()
end)

if Paradox.Logs and isfunction(Paradox.Logs.RegisterPlayerAction) then
Paradox.Logs.RegisterPlayerAction({
id = "goto",
label = "Goto",
icon = "pin",
tooltip = "Se téléporter vers ce joueur",
visible = function(viewer, steamid)
return findOnlineTarget(viewer, steamid) ~= nil and hasParagonAccess(viewer, "goto")
end,
onClick = function(steamid)
runParagon("goto", steamid)
end,
})

Paradox.Logs.RegisterPlayerAction({
id = "bring",
label = "Bring",
icon = "forward",
tooltip = "Amener ce joueur",
visible = function(viewer, steamid)
return findOnlineTarget(viewer, steamid) ~= nil and hasParagonAccess(viewer, "bring")
end,
onClick = function(steamid)
runParagon("bring", steamid)
end,
})

Paradox.Logs.RegisterPlayerAction({
id = "spectate",
label = "Spectate",
icon = "eye",
tooltip = "Observer ce joueur (mode !staff requis)",
visible = function(viewer, steamid)
return findOnlineTarget(viewer, steamid) ~= nil and hasParagonAccess(viewer, "spectate")
end,
onClick = function(steamid)
runParagon("spectate", steamid)
end,
})

Paradox.Logs.RegisterPlayerAction({
id = "casier",
label = "Casier",
icon = "warning",
tooltip = "Copier le SteamID64 et ouvrir le casier dans PARAGON",
visible = function(viewer, steamid)
return Paragon ~= nil and isfunction(Paragon.IsValidSteamID64)
and Paragon.IsValidSteamID64(steamid) == true
and hasWarningsAccess(viewer)
end,
onClick = function(steamid)
openCasierFor(steamid)
end,
})
end


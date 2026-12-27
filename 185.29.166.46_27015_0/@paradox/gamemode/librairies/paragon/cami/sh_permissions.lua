-- oink.industries
-- lua source: @paradox/gamemode/librairies/paragon/cami/sh_permissions.lua
function Paragon.CAMIPermission(id)
if not isstring(id) or id:sub(1, 5) ~= "cami:" then return end
local name = id:sub(6)
if #name == 0 or #name > 240 or name:find("%c") or name:sub(1, 8) == "paragon:" then return end
return CAMI.GetPrivilege(name)
end

local function permission(name)
if name:sub(1, 8) == "paragon:" then return name:sub(9) end
local id = "cami:" .. name
local privilege = Paragon.CAMIPermission(id)
if privilege then return id, privilege end
end

local function ignoresTarget(id, extra)
return id == "unban" or (extra and extra.IgnoreImmunity)
end

local function finish(privilege, allowed, actor, target, callback, reason)
if allowed and privilege and privilege.HasAccess then
if not IsValid(actor) then
return callback(false, Paradox.L("msg_online_player_required"))
end
allowed, reason = privilege:HasAccess(actor, target)
end
local defaultReason = allowed and "PARAGON" or Paradox.L("msg_permission_denied")
callback(allowed == true, reason or defaultReason)
end

local function isConsole(actor)
return actor == nil or actor == NULL or (game and game.GetWorld and actor == game.GetWorld())
end

if CLIENT then
local staff = Paradox.Permissions:Get("paragon_staff")
local syncedRoles

local function syncClientUsergroups()
if syncedRoles == staff.roles then return end
syncedRoles = staff.roles
for _, role in ipairs(syncedRoles) do
local name = role.roleName
if name ~= "user" and name ~= "admin" and name ~= "superadmin" then
local parent = role.child and role.child.roleName or "user"
local existing = CAMI.GetUsergroup(name)
if not existing or existing.Inherits ~= parent then
CAMI.RegisterUsergroup({Name = name, Inherits = parent}, "PARAGON")
end
end
end
end

local function canTarget(role, name)
local target = staff:getRoleByName(name)
return target ~= nil and (role == target or staff:isHigherRank(role, target))
end

local function allows(role, id, privilege)
local rank = role.roleName
if id == "manage" then return rank == "superadmin" end
if privilege and rank == "superadmin" then return true end
if staff:havePermission(rank, id) then
return staff.permissions[id][rank].enabled ~= false
end
return privilege ~= nil and canTarget(role, privilege.MinAccess)
end

hook.Add("CAMI.PlayerHasAccess", "Paragon.Permissions", function(actor, name, callback, target, extra)
if not IsValid(actor) or actor ~= LocalPlayer() then return end
local id, privilege = permission(name)
if not id then return end
syncClientUsergroups()
local role = staff:getRoleByName(staff:getRank(actor) or "user")
local allowed = role ~= nil and allows(role, id, privilege)
if allowed and IsValid(target) and not ignoresTarget(id, extra) then
allowed = target:IsPlayer() and canTarget(role, staff:getRank(target) or "user")
end
finish(privilege, allowed, actor, target, callback)
return true
end, PRE_HOOK_RETURN)
return
end

local function known(id, privilege)
return privilege or id == "manage" or (Paragon.Commands and Paragon.Commands[id])
end

function Paragon.Can(ply, id)
if not isstring(id) then return false end
if isConsole(ply) then
local privilege = id:sub(1, 5) == "cami:" and Paragon.CAMIPermission(id) or nil
return known(id, privilege) ~= nil and known(id, privilege) ~= false
end
if not IsValid(ply) then return false end
if id:sub(1, 5) == "cami:" then
return Paragon.CAMIPermission(id) ~= nil and CAMI.PlayerHasAccess(ply, id:sub(6)) == true
end
return CAMI.PlayerHasAccess(ply, "paragon:" .. id) == true
end

function Paragon.CheckTargetAccess(ply, id, target, done)
if isConsole(ply) then return done(true, "Server console") end
if not IsValid(ply) then return done(false, Paradox.L("msg_permission_denied")) end
local name = "paragon:" .. id
local targetPly = player.GetBySteamID64(target)
if IsValid(targetPly) then return CAMI.PlayerHasAccess(ply, name, done, targetPly) end
CAMI.SteamIDHasAccess(ply:SteamID(), name, done, util.SteamIDFrom64(target))
end

hook.Add("CAMI.PlayerHasAccess", "Paragon.Permissions", function(actor, name, callback, target, extra)
local id, privilege = permission(name)
if not id then return end
if not known(id, privilege) then
callback(false, Paradox.L("msg_unknown_permission"))
return true
end
if isConsole(actor) then
callback(true, "Server console")
return true
end
local function allowedForPlayer()
local rank = Paragon.PlayerRank(actor)
return rank ~= nil and Paragon.Allows(rank, id)
end
local function decide(allowed, reason)
finish(privilege, allowed and allowedForPlayer(), actor, target, callback, reason)
end
if IsValid(target) and not ignoresTarget(id, extra) and allowedForPlayer() then
if target:IsPlayer() and target:IsFullyAuthenticated() then
Paragon.CanTarget(actor, target:SteamID64(), decide)
else
decide(false, Paradox.L("msg_target_rank_unavailable"))
end
else
decide(true)
end
return true
end, PRE_HOOK_RETURN)

hook.Add("CAMI.SteamIDHasAccess", "Paragon.Permissions", function(actor, name, callback, target, extra)
local id, privilege = permission(name)
if not id then return end
if not known(id, privilege) then
callback(false, Paradox.L("msg_unknown_permission"))
return true
end
if actor == nil then
callback(true, "Server console")
return true
end
local checkTarget = target and (not ignoresTarget(id, extra) or (privilege and privilege.HasAccess))
local function checkActor(targetRank, targetPly)
Paragon.ReadRankBySteamID(actor, function(rank, ply)
local allowed = rank ~= nil and Paragon.Allows(rank, id)
if checkTarget and allowed then
if not targetRank then
return callback(false, Paradox.L("msg_target_rank_unavailable"))
end
if privilege and privilege.HasAccess and not IsValid(targetPly) then
return callback(false, Paradox.L("msg_online_target_required"))
end
if not ignoresTarget(id, extra) then allowed = Paragon.RankCanTarget(rank, targetRank) end
end
finish(privilege, allowed, ply, targetPly, callback)
end)
end
if checkTarget then
Paragon.ReadRankBySteamID(target, checkActor)
else
checkActor()
end
return true
end, PRE_HOOK_RETURN)


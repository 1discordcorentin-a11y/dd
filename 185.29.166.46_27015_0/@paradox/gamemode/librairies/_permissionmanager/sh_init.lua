-- oink.industries
-- lua source: @paradox/gamemode/librairies/_permissionmanager/sh_init.lua
Paradox:RegisterNetworkedVar("PermissionRanks", function(value)
value = value or {}

net.WriteUInt(table.Count(value), 8)

for k, v in pairs(value) do
net.WriteString(k)
net.WriteUInt(v, 24)
end
end, function()
local a = {}

local c = net.ReadUInt(8)

for i=1, c do
local str = net.ReadString()
local n = net.ReadUInt(24)
a[str] = n
end

return a
end, true)

local PC_META = Paradox._internalState.PermissionChain or {}
Paradox._internalState.PermissionChain = PC_META

function PC_META:new(isUserID)
local t = {
id = 1,
name = "Hi!",
roles = {},
permissions = {},
playerWaiting = {},
plys = {},
isUserID = isUserID
}

setmetatable(t, self)
self.__index = self

return t
end





Paradox.Permissions = Paradox.Permissions or {
list = {},
}

function Paradox.Permissions:Get(name, config)
if self.list[name] then
return self.list[name]
else
local a = PC_META:new()
self.list[name] = a

a.name = name
if SERVER then
a.default = config
if Paradox.SQL:IsReady() then a:fetch(name, config) end
end

return self.list[name]
end
end





function PC_META:getLeadRole()
for k, v in pairs(self.roles) do
if not v.parent then
return v
end
end
end

function PC_META:getRoleParent(r)
return r.parent
end

function PC_META:getRoleChild(r)
return r.child
end

function PC_META:getRoleByName(name)
for k, v in pairs(self.roles) do
if v.roleName == name then
return v
end
end
end

function PC_META:getRank(ply)
local rank = ply:Paradox_GetVar("PermissionRanks", {})
local plyRank = rank[self.name]

if not plyRank then return nil end

for k, v in ipairs(self.roles) do
if v.roleID == plyRank then
return v.roleName
end
end
end

function PC_META:inGuild(ply)
return self:getRank(ply) ~= nil
end


function PC_META:havePermission(ply, permission)
local rank

if IsValid(ply) and ply:IsPlayer() then
rank = self:getRank(ply)
else
rank = ply
end

if not rank then return false end

local permission = self.permissions[permission]
return tobool(permission and permission[rank])
end

function PC_META:IsALeader(ply)
local rank = self:getRank(ply)
local lead = self:getLeadRole()

if not rank or not lead then return false end

return lead.roleName == rank
end


function PC_META:isHigherRank(p1, p2)
if isentity(p1) and p1:IsPlayer() then
p1 = self:getRoleByName(self:getRank(p1))
end

if isentity(p2) and p2:IsPlayer() then
p2 = self:getRoleByName(self:getRank(p2))
elseif isstring(p2) then
p2 = self:getRoleByName(p2)
end

if not istable(p1) or not istable(p2) then return false end
local parentPtr = p2.parent

while parentPtr do
if parentPtr == p1 then
return true
end

parentPtr = parentPtr.parent
end

return false
end






if CLIENT then
function PC_META:saveRoleInherit(r, newRankObject, newRankIsParent)
if newRankIsParent then
r.parent = newRankObject
else
r.child = newRankObject
end
end
end


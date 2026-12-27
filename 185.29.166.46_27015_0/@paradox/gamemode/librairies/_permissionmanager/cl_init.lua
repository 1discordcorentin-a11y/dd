-- oink.industries
-- lua source: @paradox/gamemode/librairies/_permissionmanager/cl_init.lua
net.Receive("Paradox:PermissionManager", function()
local act = net.ReadUInt(5)


if act == 0 then
local id = net.ReadUInt(20)
local name = net.ReadString()
local isUserID = net.ReadBool()

local a = Paradox.Permissions:Get(name)
a.id = id
a.name = name
a.isUserID = isUserID
a.roles = {}
a.permissions = {}

local old
for i=1, net.ReadUInt(8) do
local t = {
roleID = net.ReadUInt(32),
roleName = net.ReadString(),
}

if old then
old.child = t
t.parent = old
end

old = t
a.roles[i] = t
end

for i=1, net.ReadUInt(16) do
local permName = net.ReadString()
a.permissions[permName] = a.permissions[permName] or {}

for j=1, net.ReadUInt(8) do
local roleName = net.ReadString()

a.permissions[permName][roleName] = net.ReadTable()
end
end
elseif act == 1 then
local chainName = net.ReadString()

local chain = Paradox.Permissions:Get(chainName)
local newChildIndex = net.ReadUInt(8)

local roleID = net.ReadUInt(24)

local parentName = net.ReadString()
local name = net.ReadString()

local parent = chain:getRoleByName(parentName)

local child = parent.child

table.insert(chain.roles, newChildIndex, {
roleName = name,
roleID = roleID,
permissionChain = chain.id
})

local role = chain.roles[newChildIndex]
parent.child = role
role.parent = parent

if child then
child.parent = role
role.child = child
end
elseif act == 2 then
local chain = Paradox.Permissions:Get(net.ReadString())
local permissionName = net.ReadString()
local rank = net.ReadString()
local moreInfos = net.ReadBool()

chain.permissions[permissionName][rank] = (moreInfos and net.ReadTable() or true)
elseif act == 3 then
local chain = Paradox.Permissions:Get(net.ReadString())
local permissionName = net.ReadString()
local rank = net.ReadString()

chain.permissions[permissionName] = chain.permissions[permissionName] or {}
chain.permissions[permissionName][rank] = net.ReadTable()
elseif act == 4 then
local chain = Paradox.Permissions:Get(net.ReadString())
chain.permissions[net.ReadString()][net.ReadString()] = nil
elseif act == 5 then
local self = Paradox.Permissions:Get(net.ReadString())

local roleName = net.ReadString()
local newParentName = net.ReadString()

local role = self:getRoleByName(roleName)
local newParent = self:getRoleByName(newParentName)

local oldParent = role.parent
local oldChild = role.child

if oldChild then
oldChild.parent = oldParent
end

if oldParent then
oldParent.child = oldChild
end

if newParent then
local oldChildNewParent = newParent.child
if oldChildNewParent then oldChildNewParent.parent = role end
role.parent = newParent

newParent.child = role
role.child = oldChildNewParent
else

local lead = self:getLeadRole()

role.child = lead
lead.parent = role
role.parent = nil
end

local oldIndex = table.RemoveByValue(self.roles, role)
local newIndex

for k, v in ipairs(self.roles) do
if v == newParent then
newIndex = table.insert(self.roles, k+1, role)
return
end
end

if not newIndex then
newIndex = table.insert(self.roles, 1, role)
end
elseif act == 6 then
local chainName = net.ReadString()
local self = Paradox.Permissions:Get(chainName)
local rankName = net.ReadString()

local role = self:getRoleByName(rankName)
local oldParent = role.parent
local oldChild = role.child

self:saveRoleInherit(oldParent, oldChild, false)

if oldChild then
self:saveRoleInherit(oldChild, oldParent, true)
end

table.RemoveByValue(self.roles, role)
end
end)


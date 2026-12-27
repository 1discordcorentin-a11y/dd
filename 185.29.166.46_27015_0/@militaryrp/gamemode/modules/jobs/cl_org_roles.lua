-- oink.industries
-- lua source: @militaryrp/gamemode/modules/jobs/cl_org_roles.lua
local OrgRoles = ParadoxMRP.OrgRoles
local Action = OrgRoles.Action
local Response = OrgRoles.Response

local MAX_PAYLOAD_BYTES = 60000
local SEND_COOLDOWN = 0.25

local nextSendAt = 0

OrgRoles._local = OrgRoles._local or nil
OrgRoles._dashboard = OrgRoles._dashboard or nil

local function canSendNow()
local now = CurTime()

if now < nextSendAt then
return false
end

nextSendAt = now + SEND_COOLDOWN

return true
end

function OrgRoles.GetLocalSummary()
return OrgRoles._local
end

function OrgRoles.CanOpenManagement()
local summary = OrgRoles._local

return istable(summary) and summary.canOpenManagement == true
end

function OrgRoles.RequestDashboard()
if not canSendNow() then
return false
end

net.Start(OrgRoles.NET_MANAGE)
net.WriteUInt(Action.REQUEST_DASHBOARD, 4)
net.SendToServer()

return true
end

function OrgRoles.SendGrant(roleType, scopeID, targetCharID)
local code = OrgRoles.RoleToCode[roleType]

if not code or not isstring(scopeID) or scopeID == "" or not isnumber(targetCharID) or targetCharID <= 0 then
return false
end

if not canSendNow() then
return false
end

net.Start(OrgRoles.NET_MANAGE)
net.WriteUInt(Action.GRANT_ROLE, 4)
net.WriteUInt(code, 8)
net.WriteString(scopeID)
net.WriteUInt(math.floor(targetCharID), 32)
net.SendToServer()

return true
end

function OrgRoles.SendRevoke(roleType, scopeID, targetCharID)
local code = OrgRoles.RoleToCode[roleType]

if not code or not isstring(scopeID) or scopeID == "" or not isnumber(targetCharID) or targetCharID <= 0 then
return false
end

if not canSendNow() then
return false
end

net.Start(OrgRoles.NET_MANAGE)
net.WriteUInt(Action.REVOKE_ROLE, 4)
net.WriteUInt(code, 8)
net.WriteString(scopeID)
net.WriteUInt(math.floor(targetCharID), 32)
net.SendToServer()

return true
end

function OrgRoles.SendAllocate(regimentID, amount, reason)
if not isstring(regimentID) or regimentID == "" or not isnumber(amount) or amount <= 0 then
return false
end

local clean = isstring(reason) and string.Trim(reason) or ""

if clean == "" or #clean > 240 then
return false
end

if not canSendNow() then
return false
end

net.Start(OrgRoles.NET_MANAGE)
net.WriteUInt(Action.ALLOCATE_FUNDS, 4)
net.WriteString(regimentID)
net.WriteUInt(math.floor(amount), 32)
net.WriteString(clean)
net.SendToServer()

return true
end

function OrgRoles.SendSearch(query)
if not canSendNow() then
return false
end

local text = isstring(query) and string.sub(string.Trim(query), 1, 64) or ""

net.Start(OrgRoles.NET_MANAGE)
net.WriteUInt(Action.SEARCH_CANDIDATES, 4)
net.WriteString(text)
net.SendToServer()

return true
end

net.Receive(OrgRoles.NET_SYNC, function()
local len = net.ReadUInt(16)

if len <= 0 or len > MAX_PAYLOAD_BYTES then
return
end

local raw = util.Decompress(net.ReadData(len))
local decoded = isstring(raw) and util.JSONToTable(raw) or nil

if not istable(decoded) then
return
end

OrgRoles._local = decoded
OrgRoles._dashboard = nil
hook.Run("ParadoxMRP:OrgRolesUpdated", decoded)
end)

net.Receive(OrgRoles.NET_MANAGE, function()
local respCode = net.ReadUInt(4)
local len = net.ReadUInt(16)

if len <= 0 or len > MAX_PAYLOAD_BYTES then
return
end

local raw = util.Decompress(net.ReadData(len))
local decoded = isstring(raw) and util.JSONToTable(raw) or nil

if not istable(decoded) then
return
end

if respCode == Response.DASHBOARD then
OrgRoles._dashboard = decoded

if istable(decoded.summary) then
OrgRoles._local = decoded.summary
hook.Run("ParadoxMRP:OrgRolesUpdated", decoded.summary)
end
end

hook.Run("ParadoxMRP:OrgManagementData", {
kind = respCode,
data = decoded,
})
end)


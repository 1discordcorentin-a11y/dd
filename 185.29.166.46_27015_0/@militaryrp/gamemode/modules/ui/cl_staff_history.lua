-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ui/cl_staff_history.lua


local UI = ParadoxMRP.UI



local function empty(parent, title, hint)
local box = Paragon.Controls.EmptyState(parent, title, hint)
box:Dock(TOP)
box:SetTall(Paradox.UI.Scale(152))
end

function UI.StaffHistory(prefix, permission, rowsKey)
local current, serial = nil, 0
local nextList, nextDetail = 0, 0
local channel = "ParadoxMRP:" .. prefix
local function visible()
return ParadoxMRP.Access.HasPrivilege(LocalPlayer(), permission)
end
local function number()
serial = serial % 4294967295 + 1
return serial
end

local function open(parent, state)
local view = {roster = {}, target = ""}
current = view
function view.players()
local ordered, bySID = {}, {}
local function add(sid, name, ply)
if not Paragon.IsValidSteamID64(sid) or bySID[sid] then return end
local entry = {
sid = sid, name = name and name ~= "" and name or sid, ply = ply,
online = IsValid(ply), rank = IsValid(ply) and ply:GetUserGroup() or "Hors-ligne",
}
bySID[sid] = entry
ordered[#ordered + 1] = entry
end
for _, ply in ipairs(player.GetHumans()) do add(ply:SteamID64(), ply:Nick(), ply) end
for _, row in ipairs(view.roster) do add(row.steamid64 or row.targetSID, row.targetName) end
add(view.target, view.name)
table.sort(ordered, function(a, b)
if a.online ~= b.online then return a.online end
return string.lower(a.name) < string.lower(b.name)
end)
return ordered, bySID
end
function view.live()
return current == view and IsValid(parent) and visible()
end
local function close()
if current == view then current = nil end
view.roster, view.detail, view.checkActions = {}, nil, nil
view.listSerial, view.detailSerial = nil, nil
end
parent.OnRemove = close



local function dispatch()
local now = CurTime()
if view.listQueued and now >= nextList then
view.listQueued, nextList = false, now + 1.1
net.Start(channel .. "Query")
net.WriteString("")
net.WriteUInt(view.listSerial, 32)
net.SendToServer()
end
if view.detailQueued and now >= nextDetail then
view.detailQueued, nextDetail = false, now + 0.55
net.Start(channel .. "Detail")
net.WriteString(view.target)
net.WriteUInt(view.detailSerial, 32)
net.SendToServer()
end
end
function view.select(sid, force)
if not view.live() or not Paragon.IsValidSteamID64(sid) or (view.target == sid and not force) then return end
view.target, view.detail, view.detailSerial = sid, nil, number()
view.detailQueued, view.deadline = true, CurTime() + 15
dispatch()
end
function view.refresh()
if not view.live() then return end
view.listSerial, view.listQueued = number(), true
view.select(view.target, true)
dispatch()
view.render()
end
state.pageRefresh = view.refresh
local nextCheck = 0
parent.Think = function()
if current ~= view or CurTime() < nextCheck then return end
nextCheck = CurTime() + 0.2
if not view.live() then
close()
parent:Clear()
return
end
dispatch()
if view.detailSerial and CurTime() >= view.deadline then
view.detailSerial, view.detail = nil, {failed = true}
view.render()
elseif view.checkActions then
view.checkActions()
end
end
return view
end

net.Receive(channel .. "Sync", function(bits)
local view = current
if not view or not view.live() then return end
local data = UI.ReadRecords(bits)
if not istable(data) then return end
if data.changedID then
for _, item in ipairs(view.detail and view.detail.warnings or {}) do
if item.id == data.changedID then data.changed = view.target break end
end
end
if data.changed and data.changed == view.target then
view.select(view.target, true)
elseif data.serial and data.target == "" and data.serial == view.listSerial then
view.listSerial = nil
view.roster = istable(data[rowsKey]) and data[rowsKey] or {}
view.partial = data.partial or data.failed
if view.detail then return view.render(true) end
elseif data.serial and data.target == view.target and data.serial == view.detailSerial then
view.detailSerial = nil
local rows = data[rowsKey]
if not istable(rows) or #rows > 60 then
data = {failed = true}
else
for _, row in ipairs(rows) do
if not istable(row) or (row.steamid64 or row.targetSID) ~= view.target then
data = {failed = true}
break
end
end
end
view.detail = data
else
return
end
view.render()
end)
local function reject(message)
if Paragon.Notify then Paragon.Notify(false, message) end
end
return {visible = visible, open = open, reject = reject, empty = empty}
end


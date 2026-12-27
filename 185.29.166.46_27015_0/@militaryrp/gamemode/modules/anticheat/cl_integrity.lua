-- oink.industries
-- lua source: @militaryrp/gamemode/modules/anticheat/cl_integrity.lua

local getInfo = debug.getinfo
local auditHooks = hook.Audit
local traceHooks = hook.Trace
local createPanel = vgui.Create
local net = net
local util = util

local NET_NAME = "ParadoxMRP:Integrity"
local HOOK_ID = "ParadoxMRP:Integrity"
local MAX_ENTRIES = 1500
local MAX_REPORT_BYTES = 40000
local MAX_LABEL = 240
local RING_SIZE = 16
local TRACE_FRAMES = 8
local SCAN_DELAY = 1
local MAX_SCANNED = 400
local MIN_TERMS = 2
local TRACED_EVENTS = {"CreateMove", "InputMouseApply"}
local TERMS = {
"%f[%a]aim%s?bot%f[%A]",
"%f[%a]silent%s?aim%f[%A]",
"%f[%a]esp%f[%A]",
"%f[%a]wall%s?hack%f[%A]",
"%f[%a]chams%f[%A]",
"%f[%a]trigger%s?bot%f[%A]",
"%f[%a]bunny%s?hop%f[%A]",
"%f[%a]bhop%f[%A]",
"%f[%a]no%s?recoil%f[%A]",
"%f[%a]no%s?spread%f[%A]",
}

local NATIVES = {
["render.Capture"] = render.Capture,
["debug.getinfo"] = debug.getinfo,
["debug.getupvalue"] = debug.getupvalue,
["net.Start"] = net.Start,
}
local LIBRARY = {
{"hook", "Add"},
{"hook", "Remove"},
{"hook", "Call"},
{"hook", "Run"},
{"hook", "GetTable"},
{"hook", "Audit"},
{"hook", "Trace"},
{"debug", "getinfo"},
{"debug", "getupvalue"},
{"render", "Capture"},
{"vgui", "Create"},
}

local sources = setmetatable({}, {__mode = "k"})
local trusted = {}
local sent = {}
local fresh = {}
local freshCount = 0
local originals = {}
local ring = {}
local ringPos = 0
local before = {pitch = 0, yaw = 0, forward = 0, side = 0, buttons = 0}

for index = 1, RING_SIZE do
ring[index] = {number = 0, pitch = 0, yaw = 0}
end


local function chunkOf(source)
local path = string.gsub(source, "^@+", "")

return string.match(path, "gamemodes/(.+)$") or string.match(path, "^lua/(.+)$")
or string.match(path, "/lua/(.+)$") or path
end

local function sourceOf(func)
local known = sources[func]

if known then return known end

known = chunkOf(getInfo(func, "S").source)
sources[func] = known

return known
end

local function push(kind, text)
local entry = kind .. "|" .. string.sub(text, 1, MAX_LABEL)

if sent[entry] or freshCount >= MAX_ENTRIES then return end

sent[entry] = true
freshCount = freshCount + 1
fresh[freshCount] = entry
end

local function visitHook(event, name, func, problem)
local source = sourceOf(func)
push("hook", event .. "|" .. source)

if problem then
push("fault", problem .. "|" .. event .. "|" .. tostring(name) .. "|" .. source)
end
end

local function checkFunctions()
for name, func in pairs(NATIVES) do
if getInfo(func, "S").what ~= "C" then
push("fault", "native|" .. name .. "|" .. sourceOf(func))
end
end

for index, path in ipairs(LIBRARY) do
local current = _G[path[1]][path[2]]

if current ~= originals[index] then
local source = isfunction(current) and sourceOf(current) or "absente"
push("fault", "detour|" .. path[1] .. "." .. path[2] .. "|" .. source)
end
end
end


local function observeMove(done, func, first, second)
if FrameNumber() % TRACE_FRAMES ~= 0 then return end


local cmd = first.GetViewAngles and first or second
local angles = cmd:GetViewAngles()
local pitch, yaw = angles.p, angles.y
local forward, side, buttons = cmd:GetForwardMove(), cmd:GetSideMove(), cmd:GetButtons()

if done then
if pitch ~= before.pitch or yaw ~= before.yaw then push("move", "viewangles|" .. sourceOf(func)) end

if buttons ~= before.buttons then push("move", "buttons|" .. sourceOf(func)) end

if forward ~= before.forward or side ~= before.side then push("move", "mouvement|" .. sourceOf(func)) end
end

before.pitch, before.yaw = pitch, yaw
before.forward, before.side, before.buttons = forward, side, buttons
end


hook.Add("CreateMove", HOOK_ID, function(_, cmd)
local number = cmd:CommandNumber()

if number == 0 then return end

local angles = cmd:GetViewAngles()
ringPos = ringPos % RING_SIZE + 1
local slot = ring[ringPos]
slot.number, slot.pitch, slot.yaw = number, angles.p, angles.y
end, POST_HOOK)

local function isTrusted(source)
if trusted[source] == nil then
trusted[source] = file.Exists(source, "LUA") or file.Exists("gamemodes/" .. source, "GAME")
end

return trusted[source]
end

local function collectText(root)
local queue, texts = {root}, {}
local index = 1

while queue[index] and index <= MAX_SCANNED do
local panel = queue[index]
texts[index] = string.lower(panel:GetText() or "")

for _, child in ipairs(panel:GetChildren()) do
queue[#queue + 1] = child
end

index = index + 1
end

return table.concat(texts, "\n")
end

local function scanMenu(panel, source)
if not IsValid(panel) then return end

local root = panel
local world = vgui.GetWorldPanel()

while IsValid(root:GetParent()) and root:GetParent() ~= world do
root = root:GetParent()
end

if root.mrpScanned == RealTime() then return end

root.mrpScanned = RealTime()

local text = collectText(root)
local found = {}

for _, term in ipairs(TERMS) do
found[#found + 1] = string.match(text, term)
end

if #found >= MIN_TERMS then
push("menu", table.concat(found, ", ") .. "|" .. source)
end
end

function vgui.Create(...)
local panel = createPanel(...)
local info = getInfo(2, "S")
local source = info and chunkOf(info.source) or "inconnue"

if not isTrusted(source) then
push("panel", source)
timer.Simple(SCAN_DELAY, function()
scanMenu(panel, source)
end)
end

return panel
end

for index, path in ipairs(LIBRARY) do
originals[index] = _G[path[1]][path[2]]
end

for _, entry in ipairs(FLASH_ENTRY_HOOKS or {}) do
push("entry", entry[1] .. "|" .. chunkOf(entry[2]))
end

local function writeReport()
local data = freshCount > 0 and util.Compress(table.concat(fresh, "\n")) or ""
fresh, freshCount = {}, 0
local fits = #data > 0 and #data <= MAX_REPORT_BYTES
net.WriteBool(fits)

if not fits then return end

net.WriteUInt(#data, 16)
net.WriteData(data, #data)
end

net.Receive(NET_NAME, function()
local nonce = net.ReadUInt(32)
auditHooks(visitHook)
checkFunctions()

for _, event in ipairs(TRACED_EVENTS) do
traceHooks(event, observeMove)
end

net.Start(NET_NAME)
net.WriteUInt(nonce, 32)

for _, slot in ipairs(ring) do
net.WriteUInt(slot.number, 32)
net.WriteFloat(slot.pitch)
net.WriteFloat(slot.yaw)
end

writeReport()
net.SendToServer()
end)


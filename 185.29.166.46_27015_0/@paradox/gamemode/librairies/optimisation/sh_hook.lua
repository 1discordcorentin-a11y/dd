-- oink.industries
-- lua source: @paradox/gamemode/librairies/optimisation/sh_hook.lua
local gmod = gmod
local math = math
local table = table
local file = file
local timer = timer
local pairs = pairs
local setmetatable = setmetatable
local isstring = isstring
local isnumber = isnumber
local isbool = isbool
local isfunction = isfunction
local type = type
local ErrorNoHaltWithStack = ErrorNoHaltWithStack
local ErrorNoHalt = ErrorNoHalt
local print = print
local GProtectedCall = ProtectedCall
local tostring = tostring
local error = error
local rawget = rawget

local _GLOBAL = _G

local EMPTY_FUNC = function() end

do

HOOK_MONITOR_HIGH = -2
HOOK_HIGH = -1
HOOK_NORMAL = 0
HOOK_LOW = 1
HOOK_MONITOR_LOW = 2

PRE_HOOK = { -4 }
PRE_HOOK_RETURN = { -3 }
NORMAL_HOOK = { 0 }
POST_HOOK_RETURN = { 3 }
POST_HOOK = { 4 }
end

local PRE_HOOK = PRE_HOOK
local PRE_HOOK_RETURN = PRE_HOOK_RETURN
local NORMAL_HOOK = NORMAL_HOOK
local POST_HOOK_RETURN = POST_HOOK_RETURN
local POST_HOOK = POST_HOOK

local NORMAL_PRIORITIES_ORDER = {
[PRE_HOOK] = 1,
[HOOK_MONITOR_HIGH] = 2,
[PRE_HOOK_RETURN] = 3,
[HOOK_HIGH] = 4,
[NORMAL_HOOK] = 5,
[HOOK_NORMAL] = 5,
[HOOK_LOW] = 6,
[HOOK_MONITOR_LOW] = 7,

}

local EVENTS_LISTS = {

[POST_HOOK_RETURN] = 2,
[POST_HOOK] = 3,
}
for k, v in pairs(NORMAL_PRIORITIES_ORDER) do
EVENTS_LISTS[k] = 1
end

local MAIN_PRIORITIES = {
[PRE_HOOK] = true,
[PRE_HOOK_RETURN] = true,
[NORMAL_HOOK] = true,
[POST_HOOK_RETURN] = true,
[POST_HOOK] = true
}

local PRIORITIES_NAMES = {
[PRE_HOOK] = "PRE_HOOK",
[HOOK_MONITOR_HIGH] = "HOOK_MONITOR_HIGH",
[PRE_HOOK_RETURN] = "PRE_HOOK_RETURN",
[HOOK_HIGH] = "HOOK_HIGH",
[NORMAL_HOOK] = "NORMAL_HOOK",
[HOOK_NORMAL] = "HOOK_NORMAL",
[HOOK_LOW] = "HOOK_LOW",
[HOOK_MONITOR_LOW] = "HOOK_MONITOR_LOW",
[POST_HOOK_RETURN] = "POST_HOOK_RETURN",
[POST_HOOK] = "POST_HOOK",
}

module("hook")

Author = "Srlion"
Version = "3.0.0"

local events = {}

local mirror = {}

local node_meta = {

__index = function(node, key)
if key ~= 0 then
error("attempt to index a node with a key that is not 0: " .. tostring(key))
end

local event = node.event
local hook_table = event[node.name]
if not hook_table then return EMPTY_FUNC end

if hook_table.priority ~= node.priority then
return EMPTY_FUNC
end

return hook_table.func
end
}
local function CopyPriorityList(self, priority)
local old_list = self[EVENTS_LISTS[priority]]
local new_list = {}; do
local j = 0
for i = 1, old_list[ 0  ] do
local node = old_list[i]
if not rawget(node, "removed") then
j = j + 1
local new_node = {
[ 0  ] = node[ 0  ],
event = node.event,
name = node.name,
priority = node.priority,
idx = j,
}
new_list[j] = new_node

local hook_table = node.event[node.name]
hook_table.node = new_node
end


node[ 0  ] = nil
setmetatable(node, node_meta)
end
new_list[ 0  ] = j
end
local list_index = EVENTS_LISTS[priority]
self[list_index] = new_list
end

local function new_event(name)
if not events[name] then
local function GetPriorityList(self, priority)
return self[EVENTS_LISTS[priority]]
end


local lists = {
[1] = { [0] = 0 },
[2] = { [0] = 0 },
[3] = { [0] = 0 },

CopyPriorityList = CopyPriorityList,
GetPriorityList = GetPriorityList,
}


events[name] = { [0] = lists }
end
return events[name]
end

function GetTable()
local new_table = {}
for event_name, event in pairs(events) do
local hooks = {}
for i = 1, 3 do
local list = event[0][i]
for j = 1, list[ 0  ] do
local node = list[j]
local info = event[node.name]
hooks[node.name] = info and info.real_func or node[ 0  ]
end
end
new_table[event_name] = hooks
end
return new_table
end

function Remove(event_name, name)
if not isstring(event_name) then
ErrorNoHaltWithStack("bad argument #1 to 'Remove' (string expected, got " .. type(event_name) .. ")")
return
end

local notValid = isnumber(name) or isbool(name) or isfunction(name) or not name.IsValid
if not isstring(name) and notValid then
ErrorNoHaltWithStack("bad argument #2 to 'Remove' (string expected, got " .. type(name) .. ")")
return
end

local event = events[event_name]
if not event then return end

local hook_table = event[name]
if not hook_table then return end

hook_table.node.removed = true



event[ 0  ]:CopyPriorityList(hook_table.priority)

event[name] = nil
mirror[event_name][name] = nil
end

function Add(event_name, name, func, priority)
if not isstring(event_name) then
ErrorNoHaltWithStack("bad argument #1 to 'Add' (string expected, got " .. type(event_name) .. ")")
return
end
if not isfunction(func) then
ErrorNoHaltWithStack("bad argument #3 to 'Add' (function expected, got " .. type(func) .. ")")
return
end

local notValid = name == nil or isnumber(name) or isbool(name) or isfunction(name) or not name.IsValid
if not isstring(name) and notValid then
ErrorNoHaltWithStack("bad argument #2 to 'Add' (string expected, got " .. type(name) .. ")")
return
end

local real_func = func
if not isstring(name) then
func = function(...)
local isvalid = name.IsValid
if isvalid and isvalid(name) then
return real_func(name, ...)
end
Remove(event_name, name)
end
end

if isnumber(priority) then
priority = math.floor(priority)
if priority < -2 then priority = -2 end
if priority > 2 then priority = 2 end
if priority == -2 or priority == 2 then
local old_func = func
func = function(...)
old_func(...)
end
end
elseif MAIN_PRIORITIES[priority] then
if priority == PRE_HOOK then
local old_func = func
func = function(...)
old_func(...)
end
end
priority = priority
else
if priority ~= nil then
ErrorNoHaltWithStack("bad argument #4 to 'Add' (priority expected, got " .. type(priority) .. ")")
end

priority = NORMAL_HOOK
end

local event = new_event(event_name)
mirror[event_name] = mirror[event_name] or {}


do
local hook_info = event[name]
if hook_info then

if hook_info.priority == priority then
hook_info.func = func
hook_info.real_func = real_func
hook_info.node[ 0  ] = func
mirror[event_name][name] = real_func
return
end

Remove(event_name, name)
else

event[0]:CopyPriorityList(priority)
end
end

local hook_list = event[0]:GetPriorityList(priority)

local hk_n = hook_list[ 0  ] + 1
local node = {
[ 0  ] = func,
event = event,
name = name,
priority = priority,
idx = hk_n,
}
hook_list[hk_n] = node
hook_list[ 0  ] = hk_n

event[name] = {
name = name,
priority = priority,
func = func,
real_func = real_func,
node = node,
}
mirror[event_name][name] = real_func

if NORMAL_PRIORITIES_ORDER[priority] then
table.sort(hook_list, function(a, b)
local a_order = NORMAL_PRIORITIES_ORDER[a.priority]
local b_order = NORMAL_PRIORITIES_ORDER[b.priority]
if a_order == b_order then
return a.idx < b.idx
end
return a_order < b_order
end)
end
end

local function audit_node(event_name, event, node, public, visit)
local name = node.name
local info = event[name]
local known = mirror[event_name] and mirror[event_name][name]
local func = info and info.real_func or node[ 0  ]
local problem

if not known or not info then
problem = "foreign"
elseif known ~= func or (node[ 0  ] ~= info.func and node[ 0  ] ~= info.traced) then
problem = "replaced"
elseif not public[event_name] or public[event_name][name] ~= func then
problem = "hidden"
end

visit(event_name, name, func, problem)
end




function Audit(visit)
local public = _GLOBAL.hook.GetTable()

for event_name, event in pairs(events) do
for i = 1, 3 do
local list = event[0][i]
for j = 1, list[ 0  ] do
audit_node(event_name, event, list[j], public, visit)
end
end
end

for event_name, hooks in pairs(mirror) do
for name, func in pairs(hooks) do
if not events[event_name] or not events[event_name][name] then
visit(event_name, name, func, "erased")
end
end
end
end



function Trace(event_name, observer)
local event = events[event_name]
if not event then return end

for i = 1, 3 do
local list = event[0][i]
for j = 1, list[ 0  ] do
local node = list[j]
local info = event[node.name]
if info and node[ 0  ] == info.func then
local func, real_func = info.func, info.real_func
info.traced = function(...)
observer(false, real_func, ...)
local a, b, c, d, e, f = func(...)
observer(true, real_func, ...)
return a, b, c, d, e, f
end
node[ 0  ] = info.traced
end
end
end
end

local gamemode_cache
function Run(name, ...)
if not gamemode_cache then
gamemode_cache = gmod and gmod.GetGamemode() or nil
end
return Call(name, gamemode_cache, ...)
end

function ProtectedRun(name, ...)
if not gamemode_cache then
gamemode_cache = gmod and gmod.GetGamemode() or nil
end
return ProtectedCall(name, gamemode_cache, ...)
end

function Call(event_name, gm, ...)
local event = events[event_name]
if not event then
if not gm then return end
local gm_func = gm[event_name]
if not gm_func then return end
return gm_func(gm, ...)
end

local lists = event[ 0  ]

local hook_name, a, b, c, d, e, f

do
local normal_hooks = lists[1]
for i = 1, normal_hooks[ 0  ] do
local node = normal_hooks[i]
local n_a, n_b, n_c, n_d, n_e, n_f = node[ 0  ](...)
if n_a ~= nil then
hook_name = node.name
a = n_a; b = n_b; c = n_c; d = n_d; e = n_e; f = n_f
break
end
end
end

if not hook_name and gm then
local gm_func = gm[event_name]
if gm_func then
hook_name = gm
a, b, c, d, e, f = gm_func(gm, ...)
end
end

do
local post_return_hooks = lists[2]
local n = post_return_hooks[ 0  ]
if n ~= 0 or lists[3][ 0  ] ~= 0 then
local returned_values = { hook_name, a, b, c, d, e, f }

for i = 1, n do
local node = post_return_hooks[i]
local n_a, n_b, n_c, n_d, n_e, n_f = node[ 0  ](returned_values, ...)
if n_a ~= nil then
a = n_a; b = n_b; c = n_c; d = n_d; e = n_e; f = n_f
returned_values = { node.name, a, b, c, d, e, f }
break
end
end

local post_hooks = lists[3]
for i = 1, post_hooks[ 0  ] do
local node = post_hooks[i]
node[ 0  ](returned_values, ...)
end
end
end

return a, b, c, d, e, f
end

function ProtectedCall(event_name, gm, ...)
local event = events[event_name]
if not event then
if not gm then return end
local gm_func = gm[event_name]
if not gm_func then return end
GProtectedCall(gm_func, gm, ...)
return
end

local lists = event[ 0  ]

do
local normal_hooks = lists[1]
for i = 1, normal_hooks[ 0  ] do
local node = normal_hooks[i]
GProtectedCall(node[ 0  ], ...)
end
end

if gm then
local gm_func = gm[event_name]
if gm_func then
GProtectedCall(gm_func, gm, ...)
end
end

local returned_values = { nil, nil, nil, nil, nil, nil, nil }

do
local post_return_hooks = lists[2]
for i = 1, post_return_hooks[ 0  ] do
local node = post_return_hooks[i]
GProtectedCall(node[ 0  ], returned_values, ...)
end
end

do
local post_hooks = lists[3]
for i = 1, post_hooks[ 0  ] do
local node = post_hooks[i]
GProtectedCall(node[ 0  ], returned_values, ...)
end
end
end

function Debug(event_name)
local event = events[event_name]
if not event then
print("No event with that name")
return
end

local lists = event[0]
print("------START------")
print("event:", event_name)
for i = 1, 3 do
local list = lists[i]
for j = 1, list[ 0  ] do
local node = list[j]
print("----------")
print("   name:", node.name)
print("   func:", node[0])
print("   real_func:", event[node.name].real_func)
print("   priority:", PRIORITIES_NAMES[node.priority])
print("   idx:", node.idx)
end
end
print("-------END-------")
end

do

if file.Exists("ulib/shared/hook.lua", "LUA") then
local old_include = _GLOBAL.include
function _GLOBAL.include(f, ...)
if f == "ulib/shared/hook.lua" then
timer.Simple(0, function()
print("Srlion Hook Library: Stopped ULX/ULib from loading it's hook library!")
end)
_GLOBAL.include = old_include
return
end
return old_include(f, ...)
end



function GetULibTable()
local new_events = {}

for event_name, event in pairs(events) do
local hooks = { [-2] = {}, [-1] = {}, [0] = {}, [1] = {}, [2] = {} }
for i = 1, 3 do
local list = event[0][i]
for j = 1, list[ 0  ] do
local node = list[j]
local priority = node.priority
priority = isnumber(priority) and priority or priority[1]
priority = math.Clamp(priority, -2, 2)
local hook_table = event[node.name]
hooks[priority][node.name] = hook_table.real_func
end
end
new_events[event_name] = hooks
end

return new_events
end
end


if file.Exists("dlib/modules/hook.lua", "LUA") then
timer.Simple(0, function()
ErrorNoHalt("Srlion Hook Library: DLib is installed, you should remove the bloated addon!\n")
ErrorNoHalt(
"Srlion Hook Library: DLIB is also slower than default hook library, check github.com/srlion/Hook-Library for more info! THIS MEANS IT MAKES YOUR SERVER SLOWER!\n")
end)
end
end


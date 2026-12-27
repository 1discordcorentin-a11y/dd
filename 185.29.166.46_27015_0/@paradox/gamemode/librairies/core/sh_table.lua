-- oink.industries
-- lua source: @paradox/gamemode/librairies/core/sh_table.lua

local function Any(iterate, t, cond)
for key, value in iterate(t) do
if cond(value, key) then
return true
end
end

return false
end

local function Map(iterate, t, f)
for key, value in iterate(t) do
t[key] = f(value, key)
end
end

local function Reduce(iterate, initVar, t, f)
local result = initVar

for key, value in iterate(t) do
result = f(result, value, key)
end

return result
end

local function All(iterate, t, cond)
for key, value in iterate(t) do
if not cond(value, key) then
return false
end
end
return true
end

local function Map2(iterate, t1, t2, f)
local result = {}

for key, v1 in iterate(t1) do
result[key] = f(v1, t2[key], key)
end

return result
end

local function CountFunc(iterate, t, cond)
return Reduce(iterate, 0, t, function(count, value, key)
return count + (cond(value, key) and 1 or 0)
end)
end

local function FilterNew(iterate, t, cond)
local result = {}

for key, value in iterate(t) do
if cond(value, key) then
result[iterate == ipairs and #result + 1 or key] = value
end
end

return result
end

local function Filter(iterate, t, removeCond)
for key, value in iterate(t) do
if removeCond(value, key) then
t[key] = nil
end
end
end

local function Partition(iterate, t, cond)
local accepted, rejected = {}, {}

for key, value in iterate(t) do
if cond(value, key) then
accepted[iterate == ipairs and #accepted + 1 or key] = value
else
rejected[iterate == ipairs and #rejected + 1 or key] = value
end
end

return accepted, rejected
end

local function GroupBy(iterate, t, f)
local result = {}

for key, value in iterate(t) do
local groupKey = f(value, key)
assert(groupKey ~= nil, "GroupBy callback must return a non-nil key")
local group = result[groupKey]

if group == nil then
group = {}
result[groupKey] = group
end

group[#group + 1] = value
end

return result
end



list = list or {}

function table.Any(t, cond) return Any(pairs, t, cond) end
function list.Any(t, cond) return Any(ipairs, t, cond) end

function table.Map(t, f) return Map(pairs, t, f) end
function list.Map(t, f) return Map(ipairs, t, f) end

function table.Reduce(initVar, t, f) return Reduce(pairs, initVar, t, f) end
function list.Reduce(initVar, t, f) return Reduce(ipairs, initVar, t, f) end

function table.All(t, cond) return All(pairs, t, cond) end
function list.All(t, cond) return All(ipairs, t, cond) end

function table.Map2(t1, t2, f) return Map2(pairs, t1, t2, f) end
function list.Map2(t1, t2, f) return Map2(ipairs, t1, t2, f) end

function table.CountFunc(t, cond) return CountFunc(pairs, t, cond) end
function list.CountFunc(t, cond) return CountFunc(ipairs, t, cond) end

function table.FilterNew(t, cond) return FilterNew(pairs, t, cond) end
function list.FilterNew(t, cond) return FilterNew(ipairs, t, cond) end

function table.Filter(t, removeCond) return Filter(pairs, t, removeCond) end
function list.Filter(t, removeCond) return Filter(ipairs, t, removeCond) end

function table.Partition(t, cond) return Partition(pairs, t, cond) end
function list.Partition(t, cond) return Partition(ipairs, t, cond) end

function table.GroupBy(t, f) return GroupBy(pairs, t, f) end
function list.GroupBy(t, f) return GroupBy(ipairs, t, f) end

function list.FilterShift(t, f)
local index = 1

while index <= #t do
if f(t[index], index) then
table.remove(t, index)
else
index = index + 1
end
end
end


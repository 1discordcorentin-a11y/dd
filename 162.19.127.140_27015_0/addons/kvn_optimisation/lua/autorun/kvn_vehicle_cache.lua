-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/kvn_vehicle_cache.lua




if SERVER then AddCSLuaFile() end

if KAVEN_VEHICLE_CACHE and KAVEN_VEHICLE_CACHE.Uninstall then
    KAVEN_VEHICLE_CACHE.Uninstall()
end
KAVEN_VEHICLE_CACHE = {}
local state = KAVEN_VEHICLE_CACHE
local records, members, pending = {}, {}, {}
local exact, wildcard, dirty = {}, {}, true
local alive, flushScheduled = true, false
local originalFind = ents.FindByClass

local targets = {
    RealisticFixBoneYAMAHAYZ250 = "yamaha_yz_250.lua",
    RealisticFixBonesanchez = "sanchez.lua",
    TDMAirbrake_MerSLR = "tdmcars_merslr.lua",
    cullinanpowerreserve = "ctv_rolls_royce_cullinan.lua",
    TDMBoost_CAYENNE09 = "tdmcars_porcayenne09.lua",
}

local function track(ent)
    if not IsValid(ent) then return end
    local class = ent:GetClass()
    if type(class) == "string" and class:sub(1, 17) == "prop_vehicle_jeep" then
        if members[ent] ~= class then members[ent], dirty = class, true end
    end
end

local function flushPending()
    flushScheduled = false
    if not alive then return end
    for ent in pairs(pending) do track(ent) end
    pending = {}
end

local function created(ent)
    if not alive then return end


    track(ent)
    pending[ent] = true
    if not flushScheduled then
        flushScheduled = true
        timer.Simple(engine.TickInterval(), flushPending)
    end
end

local function cachedFind(pattern)
    if pattern ~= "prop_vehicle_jeep" and pattern ~= "prop_vehicle_jeep*" then
        return originalFind(pattern)
    end

    for ent in pairs(pending) do track(ent) end
    for ent, oldClass in pairs(members) do
        local class = IsValid(ent) and ent:GetClass() or nil
        if type(class) ~= "string" or class:sub(1, 17) ~= "prop_vehicle_jeep" then
            members[ent], dirty = nil, true
        elseif oldClass ~= class then
            members[ent], dirty = class, true
        end
    end
    if dirty then
        exact, wildcard = {}, {}
        for ent, class in pairs(members) do
            wildcard[#wildcard + 1] = ent
            if class == "prop_vehicle_jeep" then exact[#exact + 1] = ent end
        end
        dirty = false
    end
    return pattern == "prop_vehicle_jeep" and exact or wildcard
end

local function install()
    if not alive then return end
    local callbacks = hook.GetTable().Think or {}
    for name, filename in pairs(targets) do
        local fn = callbacks[name]
        local previous = records[name]
        if isfunction(fn) and (not previous or previous.fn ~= fn) then
            local info = debug.getinfo(fn, "S")
            local source = info and info.source or ""


            if source:sub(-#filename) == filename then
                if previous and getfenv(previous.fn) == previous.proxy then
                    setfenv(previous.fn, previous.original)
                end
                local original = getfenv(fn)
                local entLibrary = original.ents or ents
                local proxy = setmetatable({
                    ents = setmetatable({ FindByClass = cachedFind }, { __index = entLibrary }),
                }, { __index = original, __newindex = original })
                setfenv(fn, proxy)
                records[name] = { fn = fn, original = original, proxy = proxy }
            end
        end
    end
    state.records = records
end

function state.Uninstall()
    alive = false
    for _, item in pairs(records) do
        if getfenv(item.fn) == item.proxy then setfenv(item.fn, item.original) end
    end
    hook.Remove("OnEntityCreated", "KavenVehicleCache")
    hook.Remove("NetworkEntityCreated", "KavenVehicleCache")
    hook.Remove("EntityRemoved", "KavenVehicleCache")
    hook.Remove("InitPostEntity", "KavenVehicleCache")
    hook.Remove("OnReloaded", "KavenVehicleCache")
end

state.Install = install
hook.Add("OnEntityCreated", "KavenVehicleCache", created)
if CLIENT then hook.Add("NetworkEntityCreated", "KavenVehicleCache", created) end
hook.Add("EntityRemoved", "KavenVehicleCache", function(ent, fullUpdate)


    if fullUpdate then return end
    if members[ent] then members[ent], dirty = nil, true end
    pending[ent] = nil
end)
hook.Add("InitPostEntity", "KavenVehicleCache", function()
    for _, ent in ipairs(originalFind("prop_vehicle_jeep*")) do track(ent) end
    install()
end)
hook.Add("OnReloaded", "KavenVehicleCache", function()
    timer.Simple(engine.TickInterval(), install)
end)


for _, ent in ipairs(originalFind("prop_vehicle_jeep*")) do track(ent) end
timer.Simple(engine.TickInterval(), install)


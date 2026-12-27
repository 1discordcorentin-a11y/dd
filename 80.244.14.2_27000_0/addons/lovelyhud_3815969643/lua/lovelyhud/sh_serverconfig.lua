-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/sh_serverconfig.lua
--[[
    lovelyHud – Server settings in-game

    Superadmins change what sh_config.lua sets right in the editor (Server tab), no file needed.
    The server keeps their changes in data/lovelyhud/config.json, on top of sh_config.lua, and
    sends them to every player. Both sides check and apply them the same way (this file).
]]

-- sh_config.lua as it is, before anything was changed in-game
LovelyHud.ConfigDefaults = table.Copy(LovelyHud.Config)

------------------------------------------------------------------------
-- What can be changed, and what a value may be
------------------------------------------------------------------------

local function Bool(v)
    if v == true or v == false then return v end
end

local function Number(min, max)
    return function(v)
        v = tonumber(v)
        if v then return math.Clamp(math.Round(v, 2), min, max) end
    end
end

-- "everyone" or "admins" for each gamemode
local function Editing(v)
    if not istable(v) then return end
    local out = {}
    for mode, default in pairs(LovelyHud.ConfigDefaults.Editing) do
        out[mode] = (v[mode] == "everyone" or v[mode] == "admins") and v[mode] or default
    end
    return out
end

-- One word, like "!hud" or "/hud"
local function Command(v)
    if not isstring(v) then return end
    v = string.gsub(v, "[%s%c]", "")
    if #v >= 1 and #v <= 32 then return v end
end

-- Usergroups that count as admins. Superadmins always do.
local function Groups(v)
    if not istable(v) then return end
    local out, count = { superadmin = true }, 0
    for name, on in pairs(v) do
        if on == true and isstring(name) and name ~= "" and #name <= 64 and not string.find(name, "%c") and count < 64 then
            out[name] = true
            count = count + 1
        end
    end
    return out
end

LovelyHud.ConfigOptions = {
    Enabled = Bool,
    Scale = Number(0.7, 1.5),
    Hud = Bool,
    ShowDarkRP = Bool,
    LowHealth = Number(0, 0.5),
    LowAmmo = Number(0, 0.5),
    WeaponSelector = Bool,
    Scoreboard = Bool,
    AdminMenu = Bool,
    F4Menu = Bool,
    Doors = Bool,
    Chat = Bool,
    Voice = Bool,
    Killfeed = Bool,
    Banners = Bool,
    Locations = Bool,
    Editing = Editing,
    ChatCommand = Command,
    AdminGroups = Groups,
}

local function Same(a, b)
    if not istable(a) or not istable(b) then return a == b end
    for k, v in pairs(a) do
        if b[k] ~= v then return false end
    end
    for k, v in pairs(b) do
        if a[k] ~= v then return false end
    end
    return true
end

-- A clean value for one option, or nil when it isn't one
function LovelyHud.CleanOption(key, value)
    local check = LovelyHud.ConfigOptions[key]
    if check then return check(value) end
end

-- Only what differs from sh_config.lua, cleaned (what gets saved and sent)
function LovelyHud.SanitizeConfig(data)
    local out = {}
    if not istable(data) then return out end
    for key in pairs(LovelyHud.ConfigOptions) do
        local value = LovelyHud.CleanOption(key, data[key])
        if value ~= nil and not Same(value, LovelyHud.ConfigDefaults[key]) then out[key] = value end
    end
    return out
end

-- The options as they are now (a copy)
function LovelyHud.CurrentConfig()
    local out = {}
    for key in pairs(LovelyHud.ConfigOptions) do
        local value = LovelyHud.Config[key]
        out[key] = istable(value) and table.Copy(value) or value
    end
    return out
end

-- sh_config.lua plus what was changed in-game. Everything reads LovelyHud.Config when it needs
-- it, so this takes effect right away; "LovelyHud_ConfigChanged" is for the few things that
-- have to do more (the scoreboard, the open editor).
function LovelyHud.ApplyConfig(overrides)
    for key in pairs(LovelyHud.ConfigOptions) do
        local value = overrides[key]
        if value == nil then value = LovelyHud.ConfigDefaults[key] end
        LovelyHud.Config[key] = istable(value) and table.Copy(value) or value
    end
    hook.Run("LovelyHud_ConfigChanged")
end

if SERVER then return end

------------------------------------------------------------------------
-- Client: the server sends them when you join and whenever they change
------------------------------------------------------------------------

net.Receive("lovelyhud_config", function()
    LovelyHud.ApplyConfig(LovelyHud.SanitizeConfig(util.JSONToTable(net.ReadString()) or {}))
end)

-- Superadmins only (the server checks again). changes: { option = value, … };
-- reset: back to sh_config.lua first.
function LovelyHud.SendServerConfig(changes, reset)
    net.Start("lovelyhud_setconfig")
    net.WriteString(util.TableToJSON({ changes = changes or {}, reset = reset == true }))
    net.SendToServer()
end


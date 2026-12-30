-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/surface/fonts.lua
--[[
Purpose:
    Handy font creation and usage. Taken from my unreleased interface/layout library (CUI).

Additions:
    - `surface.QuickFont(family, scale)`
    - `surface.FontFactory(family, opts)`
]]

if SERVER then
    -- HACK: do NOT `return AddCSLuaFile`. I have no idea why it stopping from loading on client.
    AddCSLuaFile()

    return
end

local tostring = tostring
local util_MD5 = util.MD5
local math_floor = math.floor

local fontCache = {}

-- declared below
local getDefaultOpts, calcOptsCrc

--- [Module: "surface/fonts"]
---@param family string
---@param scale number
---@return string
function surface.QuickFont(family, scale)
    scale = math_floor(scale)

    local fontID = "CLibInline_" .. family .. "_" .. scale

    if not fontCache[fontID] then
        surface.CreateFont(fontID, getDefaultOpts(family, scale))

        fontCache[fontID] = true
    end

    return fontID
end

--- [Module: "surface/fonts"]
---@param family string
---@param opts FontData?
---@return CLib.FontFactoryFn
function surface.FontFactory(family, opts)
    local fontBaseID = "CLibFactory_" .. calcOptsCrc(opts) .. "_" .. family

    local finalOpts = getDefaultOpts(family)

    if opts then
        finalOpts = table.Merge(finalOpts, opts, true)
    end

    return function(scale)
        scale = math_floor(scale)

        local fontID = fontBaseID .. scale

        if not fontCache[fontID] then
            finalOpts.size = scale

            surface.CreateFont(fontID, finalOpts)

            fontCache[fontID] = true
        end

        return fontID
    end
end

------------------------------
--- Private implementation ---
------------------------------

---@param family string
---@param scale number?
---@return FontData
function getDefaultOpts(family, scale)
    ---@type FontData
    ---@diagnostic disable-next-line: missing-fields
    local opts = {
        font = family,
        size = scale,
        weight = 500,
        antialias = true,
        extended = true,
    }

    return opts
end

local OPTS_FIELDS = {
    "font",
    "extended",
    "size",
    "weight",
    "blursize",
    "scanlines",
    "antialias",
    "underline",
    "italic",
    "strikeout",
    "symbol",
    "rotary",
    "shadow",
    "additive",
    "outline",
}

---@param opts FontData?
function calcOptsCrc(opts)
    if not opts then
        return "0"
    end

    local crc = ""

    for i = 1, #OPTS_FIELDS do
        local field = OPTS_FIELDS[i]
        local v = opts[field]

        crc = util_MD5(crc .. field .. tostring(v))
    end

    return crc
end

hook.Add("OnScreenSizeChanged", "CLib_ClearFontCache", function()
    fontCache = {}
end)


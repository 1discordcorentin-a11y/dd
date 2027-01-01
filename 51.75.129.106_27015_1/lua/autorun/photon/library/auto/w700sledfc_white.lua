-- oink.industries
-- lua source: lua/autorun/photon/library/auto/w700sledfc_white.lua
AddCSLuaFile()
 
local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"
 
local name = "W700SLEDFC White"
 
local COMPONENT = {}
 
COMPONENT.Model = "models/devonjones/whelen700/whelen700serieschrome.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = { { 1, 1 } }
COMPONENT.NotLegacy = true
COMPONENT.ColorInput = 1
COMPONENT.UsePhases = true
COMPONENT.DefaultColors = {
    [1] = "WHITE",
}
 
COMPONENT.Meta = {
    auto_whelen700superled = {
        AngleOffset = 0,
        W = 7.6,
        H = 6.5,
        WMult = 2,
        Sprite = "sprites/emv/whelen700superled",
        Scale = 1.5,
        NoLegacy = true,
        DirAxis = "Up",
        DirOffset = -90
    },
}

COMPONENT.Positions = {

    [1] = { Vector( 0, 0, 0.195 ), Angle( 0, 0, -90 ), "auto_whelen700superled" },

}

COMPONENT.Sections = {
    ["auto_whelen_700superled"] = {
        [1] = { { 1, "_1" } }
    },
}

COMPONENT.Patterns = {
    ["auto_whelen_700superled"] = {
        ["code1"] = { 1, 0, 1, 1, 1, 0, 0, 0, },
        ["code1A"] = { 1, 1, 1, 0, 0, 0, 0, 0, },
        ["code1B"] = { 0, 0, 0, 0, 1, 1, 1, 0 },
        ["code2"] = { 1, 0, 1, 1, 0, },
        ["code2A"] = { 1, 0, 1, 1, 1, 0, 0, 0, 0, 0 },
        ["code2B"] = { 0, 0, 0, 0, 0, 1, 0, 1, 1, 1, },
        ["code3"] = { 1, 0 },
        ["code3A"] = { 1, 0, 1, 0, 0, 0 },
        ["code3B"] = { 0, 0, 0, 1, 0, 1 },
        ["alert"] = { 1, 0 },
        ["alertA"] = { 0, 1 },
        ["alertB"] = { 1, 0 },
        ["all"] = { 1 },
    }
}

COMPONENT.Modes = {
    Primary = {
        M1 = { ["auto_whelen_700superled"] = "code1", },
        M2 = { ["auto_whelen_700superled"] = "code2", },
        M3 = { ["auto_whelen_700superled"] = "code3", },
        ALERT = { ["auto_whelen_700superled"] = "alert", }
    },
    Auxiliary = {},
    Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )

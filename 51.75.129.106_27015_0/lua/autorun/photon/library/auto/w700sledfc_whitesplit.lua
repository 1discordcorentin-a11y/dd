-- oink.industries
-- lua source: lua/autorun/photon/library/auto/w700sledfc_whitesplit.lua
AddCSLuaFile()
 
local A = "AMBER"
local R = "RED"
local DR = "D_RED"
local B = "BLUE"
local W = "WHITE"
local CW = "C_WHITE"
local SW = "S_WHITE"
local G = "GREEN"
 
local name = "W700SLEDFC White Split"
 
local COMPONENT = {}
 
COMPONENT.Model = "models/devonjones/whelen700/whelen700serieschrome.mdl"
COMPONENT.Skin = 0
COMPONENT.Bodygroups = { { 1, 1 } }
COMPONENT.NotLegacy = true
COMPONENT.ColorInput = 2
COMPONENT.UsePhases = true
COMPONENT.DefaultColors = {
    [1] = "WHITE",
    [2] = "RED",
}
 
COMPONENT.Meta = {
    auto_whelen700splitleft = {
        AngleOffset = 0,
        W = 7.6,
        H = 6.5,
        WMult = 1.5,
        Sprite = "sprites/emv/whelen700splitleft",
        Scale = 1,
        NoLegacy = true,
        DirAxis = "Up",
        DirOffset = -90
    },
    auto_whelen700splitright = {
        AngleOffset = 0,
        W = 7.6,
        H = 6.5,
        WMult = 2,
        Sprite = "sprites/emv/whelen700splitright",
        Scale = 1,
        NoLegacy = true,
        DirAxis = "Up",
        DirOffset = -90
    }
}

COMPONENT.Positions = {

    [1] = { Vector( 0, 0, 0.195 ), Angle( 0, 0, -90 ), "auto_whelen700splitleft" },
    [2] = { Vector( 0, 0, 0.195 ), Angle( 0, 0, -90 ), "auto_whelen700splitright" },

}

COMPONENT.Sections = {
    ["auto_whelen_700split"] = {
        [1] = { { 1, "_1", }, },
        [2] = { { 2, "_2", }, }
    },
}

COMPONENT.Patterns = {
    ["auto_whelen_700split"] = {
        ["code1"] = { 1, 1, 1, 2, 2, 2, },
        ["code1A"] = { 1, 1, 1, 2, 2, 2, },
        ["code1B"] = { 2, 2, 2, 1, 1, 1, },
        ["code2"] = { 1, 0, 1, 1, 0, 0, 0, 2, 0, 2, 2, 0, 0, 0, },
        ["code2A"] = { 1, 0, 1, 1, 0, 0, 0, 2, 0, 2, 2, 0, 0, 0, },
        ["code2B"] = { 2, 0, 2, 2, 0, 0, 0, 1, 0, 1, 1, 0, 0, 0, },
        ["code3"] = { 1, 0, 1, 0, 2, 0, 2, 0, },
        ["code3A"] = { 1, 0, 1, 0, 2, 0, 2, 0, },
        ["code3B"] = { 2, 0, 2, 0, 1, 0, 1, 0, },
        ["alert"] = { 1, 2, },
        ["alertA"] = { 1, 2, },
        ["alertB"] = { 2, 1, },
        ["all"] = { { 1, 2, }, },
    }
}

COMPONENT.Modes = {
    Primary = {
        M1 = { ["auto_whelen_700split"] = "code1", },
        M2 = { ["auto_whelen_700split"] = "code2", },
        M3 = { ["auto_whelen_700split"] = "code3", },
        ALERT = { ["auto_whelen_700split"] = "alert", }
    },
    Auxiliary = {},
    Illumination = {}
}

EMVU:AddAutoComponent( COMPONENT, name )

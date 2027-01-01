-- oink.industries
-- lua source: addons/bspp_bea/lua/photon-v2/library/components/bspp_bea_feux.lua
if ( Photon2.ReloadComponentFile() ) then return end
local COMPONENT = Photon2.LibraryComponent()

COMPONENT.Author = "BSPP"
COMPONENT.Credits = { Model = "Serveur L4P1N3X - 3D" }
COMPONENT.Title = "BEA Scania - feux bleus"
COMPONENT.Category = "Vehicle"
COMPONENT.IsVirtual = true

COMPONENT.Templates = {
    ["Mesh"] = {
        Lampe = {
            Model = "models/bspp_bea/lampes.mdl"
        }
    },
    ["2D"] = {
        Dome = {
            Width = 9,
            Height = 3.2,
            Scale = 2.6
        },
        Module = {
            Width = 6,
            Height = 2,
            Scale = 1.5
        }
    },
    ["Projected"] = {
        Lueur = {
            HorizontalFOV = 120,
            VerticalFOV = 70,
            Brightness = 2.5,
            FarZ = 520,
            NearZ = 6,
            Texture = "photon/flashlight/led_linear.png"
        },
        Travail = {
            HorizontalFOV = 125,
            VerticalFOV = 95,
            Brightness = 3,
            FarZ = 480,
            NearZ = 4
        }
    }
}

COMPONENT.StateMap = "[A] 7 8 9 27 28 29 [W] 10 11 12 13 30 31 32 33 38 39"
COMPONENT.States = { [1] = "B" }

local ORIGINE, QUART = Vector( 0, 0, 0 ), Angle( 0, 90, 0 )
local AVANT, ARRIERE, GAUCHE, DROITE = -90, 90, 0, 180
local E = {}

for i = 1, 14 do
    E[i] = { "Lampe", ORIGINE, QUART, "models/bspp_bea/bea_g" .. i }
end

E[15] = { "Lampe", ORIGINE, QUART, "models/bspp_bea/bea_dome_g" }
E[16] = { "Lampe", ORIGINE, QUART, "models/bspp_bea/bea_dome_d" }

local function Feu( gabarit, x, y, z, lacet )
    E[#E + 1] = { gabarit, Vector( x, y, z ), Angle( 0, lacet, 0 ) }
end

Feu( "Dome", 188.3, 31.5, 53.1, AVANT )
Feu( "Dome", 178.6, 31.5, 53.1, ARRIERE )
Feu( "Dome", 183.5, 39, 53.1, GAUCHE )
Feu( "Dome", 188.3, -29.5, 53.1, AVANT )
Feu( "Dome", 178.6, -29.5, 53.1, ARRIERE )
Feu( "Dome", 183.5, -37.4, 53.1, DROITE )

Feu( "Module", 200.2, 25.1, -16, AVANT )
Feu( "Module", 200.4, -25.5, -15.7, AVANT )
Feu( "Module", -205, 42.8, 1.4, ARRIERE )
Feu( "Module", -205, -42.8, 1.4, ARRIERE )
Feu( "Module", -204.8, 11.4, 5.1, ARRIERE )
Feu( "Module", -204.8, 0, 5.1, ARRIERE )
Feu( "Module", -204.8, -11.4, 5.1, ARRIERE )
Feu( "Module", -51.9, 49.2, -7.9, GAUCHE )
Feu( "Module", -51.9, -49.2, -7.9, DROITE )
Feu( "Module", -105.4, 49.2, -7.9, GAUCHE )
Feu( "Module", -105.4, -49.2, -7.9, DROITE )
Feu( "Module", 51.6, 0, 39, ARRIERE )

E[35] = { "Lueur", Vector( 206, 28, 8 ), Angle( 0, AVANT + 25, 0 ) }
E[36] = { "Lueur", Vector( 206, -28, 8 ), Angle( 0, AVANT - 25, 0 ) }
E[37] = { "Lueur", Vector( -210, 28, 8 ), Angle( 0, ARRIERE, 0 ) }
E[38] = { "Travail", Vector( -78.6, 52, -6 ), Angle( 30, GAUCHE, 0 ) }
E[39] = { "Travail", Vector( -78.6, -52, -6 ), Angle( 30, DROITE, 0 ) }

COMPONENT.Elements = E

COMPONENT.ElementGroups = {
    ["AvantG"] = { 1, 15, 17, 18, 19, 3, 23 },
    ["AvantD"] = { 2, 16, 20, 21, 22, 4, 24 },
    ["FlancG"] = { 10, 30, 12, 32, 38 },
    ["FlancD"] = { 11, 31, 13, 33, 39 },
    ["ArriereG"] = { 5, 25, 7, 27 },
    ["ArriereD"] = { 6, 26, 9, 29, 8, 28 }
}

local ECLAT = { 1, 1, 0, 1, 1, 0, 0, 2, 2, 0, 2, 2, 0, 0 }
local LENT = { 1, 1, 1, 0, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0, 0 }

COMPONENT.Segments = {
    Avant = {
        Frames = { [1] = "AvantG", [2] = "AvantD" },
        Sequences = { ECLAT = ECLAT, LENT = LENT }
    },
    Arriere = {
        Frames = { [1] = "ArriereD", [2] = "ArriereG" },
        Sequences = { ECLAT = ECLAT, LENT = LENT }
    },
    Lueurs = {
        Frames = { [1] = "35 37", [2] = "36" },
        Sequences = { ECLAT = ECLAT }
    },
    EclairageG = {
        Frames = { [1] = "FlancG" },
        Sequences = { FIXE = { 1 } }
    },
    EclairageD = {
        Frames = { [1] = "FlancD" },
        Sequences = { FIXE = { 1 } }
    }
}

COMPONENT.Inputs = {
    ["Emergency.Warning"] = {
        ["MODE1"] = { Arriere = "LENT" },
        ["MODE2"] = { Avant = "LENT", Arriere = "LENT" },
        ["MODE3"] = { Avant = "ECLAT", Arriere = "ECLAT", Lueurs = "ECLAT" }
    },
    ["Emergency.SceneLeft"] = {
        ["ON"] = { EclairageG = "FIXE" }
    },
    ["Emergency.SceneRight"] = {
        ["ON"] = { EclairageD = "FIXE" }
    }
}


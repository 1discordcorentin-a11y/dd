-- oink.industries
-- lua source: addons/feu_vert_complet/lua/feu_vert/sh_aide.lua
FeuVert = FeuVert or {}

if SERVER then

    function FeuVert.Aide( arme, lignes )
        local t = {}
        for _, l in ipairs( lignes ) do t[#t + 1] = l[1] .. "|" .. l[2] end
        local texte = table.concat( t, "\n" )
        if arme:GetNW2String( "FeuVertAide", "" ) ~= texte then arme:SetNW2String( "FeuVertAide", texte ) end
    end
    return
end

surface.CreateFont( "FeuVertAide", { font = "Roboto", size = 19, weight = 500, extended = true } )
surface.CreateFont( "FeuVertAideTouche", { font = "Roboto", size = 15, weight = 800, extended = true } )

local FOND = Color( 15, 15, 15, 215 )
local TEXTE = Color( 235, 235, 235 )
local TOUCHE_FOND = Color( 235, 235, 235 )
local TOUCHE_TEXTE = Color( 20, 20, 20 )

function FeuVert.DessinerAide( arme )
    local texte = arme:GetNW2String( "FeuVertAide", "" )
    if texte == "" then return end
    local lignes = string.Explode( "\n", texte )
    local x, y, haut = 28, 28, 26
    surface.SetFont( "FeuVertAide" )
    local larg = 0
    local elems = {}
    for i, l in ipairs( lignes ) do
        local touche, action = l:match( "^(.-)|(.*)$" )
        touche, action = touche or "", action or l
        surface.SetFont( "FeuVertAideTouche" )
        local tw = surface.GetTextSize( touche ) + 10
        surface.SetFont( "FeuVertAide" )
        local aw = surface.GetTextSize( action )
        elems[i] = { touche = touche, action = action, tw = math.max( tw, 20 ) }
        larg = math.max( larg, elems[i].tw + 10 + aw )
    end
    draw.RoundedBox( 4, x - 8, y - 6, larg + 16, #elems * haut + 8, FOND )
    for i, e in ipairs( elems ) do
        local ly = y + ( i - 1 ) * haut
        draw.RoundedBox( 3, x, ly + 2, e.tw, 19, TOUCHE_FOND )
        draw.SimpleText( e.touche, "FeuVertAideTouche", x + e.tw / 2, ly + 11, TOUCHE_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        draw.SimpleText( e.action, "FeuVertAide", x + e.tw + 10, ly + 11, TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end
end


-- oink.industries
-- lua source: addons/lp_depannage/lua/entities/lp_depannage_pont.lua
--[[-------------------------------------------------------------------------
    lp_depannage_pont : pont élévateur de l'atelier (posé par lp_depannage_poser pont)
    Aucun modèle à compiler : le jeu dessine le marquage au sol (zone de Config.Atelier.Demi), deux colonnes et les
    bras qui montent avec le véhicule (NW2 « LPHaut », écrite par sv_atelier.lua). L'entité n'est pas solide.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pont élévateur"
ENT.Author = "Liberty Paris"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:DrawShadow(false)
    if SERVER then
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:SetCollisionGroup(COLLISION_GROUP_WORLD)
    else
        local A = LPDep.Config.Atelier
        local L, W = A.Demi[1] + 20, A.Demi[2] + 30
        self:SetRenderBounds(Vector(-L, -W, -5), Vector(L, W, 160))
    end
end

if SERVER then return end

local JAUNE, NOIR, GRIS, SOMBRE = Color(198, 163, 94), Color(11, 20, 40), Color(120, 124, 130), Color(70, 74, 80)

function ENT:Draw()
    local A = LPDep.Config.Atelier
    local dx, dy = A.Demi[1], A.Demi[2]
    local pos, ang = self:GetPos(), self:GetAngles()
    local haut = self:GetNW2Float("LPHaut", 0)
    if EyePos():DistToSqr(pos) > 2500 ^ 2 then return end
    -- marquage au sol (3D2D, échelle 1 unité = 1 pixel)
    local a2 = Angle(ang.p, ang.y, ang.r)
    cam.Start3D2D(pos + ang:Up() * 0.6, a2, 1)
        surface.SetDrawColor(NOIR.r, NOIR.g, NOIR.b, 150)
        surface.DrawRect(-dx, -dy, dx * 2, dy * 2)
        -- bordure jaune et noire (hachures)
        local pas = 16
        for x = -dx, dx - pas, pas do
            local c = (math.floor((x + dx) / pas) % 2 == 0) and JAUNE or NOIR
            surface.SetDrawColor(c.r, c.g, c.b, 230)
            surface.DrawRect(x, -dy, pas, 5)
            surface.DrawRect(x, dy - 5, pas, 5)
        end
        for y = -dy, dy - pas, pas do
            local c = (math.floor((y + dy) / pas) % 2 == 0) and JAUNE or NOIR
            surface.SetDrawColor(c.r, c.g, c.b, 230)
            surface.DrawRect(-dx, y, 5, pas)
            surface.DrawRect(dx - 5, y, 5, pas)
        end
        draw.SimpleText("PONT ÉLÉVATEUR", "DermaLarge", 0, -6, Color(JAUNE.r, JAUNE.g, JAUNE.b, 200), 1, 1)
        draw.SimpleText("Véhicule vide au centre · caisse à outils", "DermaDefaultBold", 0, 18, Color(243, 239, 227, 240), 1, 1)
    cam.End3D2D()
    -- colonnes et bras (boîtes unies)
    render.SetColorMaterial()
    for _, cote in ipairs({ -1, 1 }) do
        local base = LocalToWorld(Vector(0, cote * (dy + 16), 0), angle_zero, pos, ang)
        render.DrawBox(base, ang, Vector(-7, -7, 0), Vector(7, 7, 150), GRIS)
        render.DrawBox(base, ang, Vector(-9, -9, 0), Vector(9, 9, 6), SOMBRE)
        -- bras : deux par colonne, vers l'intérieur, à la hauteur du pont
        for _, av in ipairs({ -1, 1 }) do
            local bras = LocalToWorld(Vector(av * 30, cote * (dy + 16), 10 + haut), angle_zero, pos, ang)
            local mn = cote > 0 and Vector(-4, -(dy - 10), 0) or Vector(-4, 0, 0)
            local mx = cote > 0 and Vector(4, 0, 4) or Vector(4, dy - 10, 4)
            render.DrawBox(bras, ang, mn, mx, JAUNE)
        end
    end
end


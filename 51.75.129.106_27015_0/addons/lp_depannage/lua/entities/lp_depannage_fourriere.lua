-- oink.industries
-- lua source: addons/lp_depannage/lua/entities/lp_depannage_fourriere.lua
--[[-------------------------------------------------------------------------
    lp_depannage_fourriere : zone de dépôt de la fourrière (posée par lp_depannage_poser fourriere), lot 4
    Aucun modèle : le jeu dessine un marquage rouge et blanc au sol (zone de Config.Fourriere.Demi) et l'inscription
    « FOURRIÈRE ». Un véhicule marqué par la police, déchargé ici depuis la dépanneuse, part en fourrière (sv_fourriere.lua).
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Fourrière"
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
        local F = LPDep.Config.Fourriere
        self:SetRenderBounds(Vector(-F.Demi[1], -F.Demi[2], -5), Vector(F.Demi[1], F.Demi[2], 20))
    end
end

if SERVER then return end

local ROUGE, BLANC, NOIR = Color(205, 45, 45), Color(240, 240, 240), Color(11, 20, 40)

function ENT:Draw()
    local F = LPDep.Config.Fourriere
    local dx, dy = F.Demi[1], F.Demi[2]
    local pos, ang = self:GetPos(), self:GetAngles()
    if EyePos():DistToSqr(pos) > 3000 ^ 2 then return end
    cam.Start3D2D(pos + ang:Up() * 0.6, ang, 1)
        surface.SetDrawColor(NOIR.r, NOIR.g, NOIR.b, 110)
        surface.DrawRect(-dx, -dy, dx * 2, dy * 2)
        local pas = 20
        for x = -dx, dx - pas, pas do
            local c = (math.floor((x + dx) / pas) % 2 == 0) and ROUGE or BLANC
            surface.SetDrawColor(c.r, c.g, c.b, 220)
            surface.DrawRect(x, -dy, pas, 6)
            surface.DrawRect(x, dy - 6, pas, 6)
        end
        for y = -dy, dy - pas, pas do
            local c = (math.floor((y + dy) / pas) % 2 == 0) and ROUGE or BLANC
            surface.SetDrawColor(c.r, c.g, c.b, 220)
            surface.DrawRect(-dx, y, 6, pas)
            surface.DrawRect(dx - 6, y, 6, pas)
        end
        draw.SimpleText("FOURRIÈRE", "DermaLarge", 0, -8, Color(ROUGE.r, ROUGE.g, ROUGE.b, 220), 1, 1)
        draw.SimpleText("Dépôt des véhicules marqués par la police", "DermaDefaultBold", 0, 18, Color(230, 230, 230, 170), 1, 1)
    cam.End3D2D()
end


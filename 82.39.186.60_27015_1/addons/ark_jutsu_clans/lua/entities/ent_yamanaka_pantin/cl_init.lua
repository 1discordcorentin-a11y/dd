-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ent_yamanaka_pantin/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Geole de Paille — pantin pose (rendu).
--
-- Le pantin dit son etat SANS un seul message reseau : tout se deduit des
-- trois NetworkVar de shared.lua.
--   DORMANT  le sceau « malediction » pulse au-dessus de lui.
--   HABITE   le sceau s'eteint, une lueur violette monte de lui.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

local MAT_GLOW = Material("sprites/light_glow02_add")

-- Cull distance : au-dela, on ne dessine que le modele. Un sceau lisible a
-- 40 metres ne sert a personne et coute un cam.Start3D2D par pantin et par
-- frame (OPTIMISATION.md §5).
local PORTEE     = 1400
local PORTEE_SQR = PORTEE * PORTEE

-- Couleurs scratch mutees en place : zero allocation dans le chemin de rendu.
local sc_seau  = Color(255, 255, 255, 255)
local sc_lueur = Color(168, 106, 226, 255)

local _pos = Vector()
local _ang = Angle()

local FONT = "ArkPantin_Seau"
surface.CreateFont(FONT, {
    font      = "Chinese Rocks Rg",
    extended  = true,
    size      = 64,
    weight    = 700,
    antialias = true,
})

function ENT:Draw()
    self:DrawModel()

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local mien = self:GetPos()
    if lp:GetPos():DistToSqr(mien) > PORTEE_SQR then return end

    local habite = self:GetHabite()
    local t      = CurTime()

    if habite then
        -- Habite : une colonne de lumiere monte du pantin. Il n'y a plus de
        -- sceau — la malediction s'est refermee sur son occupant.
        render.SetMaterial(MAT_GLOW)

        for i = 0, 5 do
            local f = i / 5
            local puls = 0.55 + math.sin(t * 3.2 - i * 0.6) * 0.35
            _pos:SetUnpacked(mien.x, mien.y, mien.z + 10 + f * 62)

            sc_lueur.a = math.floor(math.Clamp((1 - f) * 130 * puls, 0, 255))
            local w = (40 - f * 24) * puls
            render.DrawSprite(_pos, w, w, sc_lueur)
        end
        return
    end

    -- Dormant : le kanji de malediction, face a l'observateur, qui respire.
    local ea = EyeAngles()
    _ang:Set(ea)
    _ang:RotateAroundAxis(_ang:Forward(), 90)
    _ang:RotateAroundAxis(_ang:Right(), 90)

    _pos:SetUnpacked(mien.x, mien.y, mien.z + 74)

    local puls = 0.6 + math.abs(math.sin(t * 1.8)) * 0.4
    sc_seau.r, sc_seau.g, sc_seau.b = 226, 74, 90
    sc_seau.a = math.floor(150 + puls * 105)

    cam.Start3D2D(_pos, _ang, 0.12)
        draw.SimpleText("呪", FONT, 0, 0, sc_seau, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()

    -- Halo rouge sourd derriere le sceau.
    render.SetMaterial(MAT_GLOW)
    sc_seau.a = math.floor(40 + puls * 45)
    render.DrawSprite(_pos, 34, 34, sc_seau)
end

-- Bornes de rendu genereuses : sans elles, une entite dont le dessin deborde
-- du modele est cullee des qu'on ne regarde plus son centre.
function ENT:Initialize()
    self:SetRenderBounds(Vector(-40, -40, -10), Vector(40, 40, 100))
end


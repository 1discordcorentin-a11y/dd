-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_tablette/cl_init.lua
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

include("shared.lua")

-- La tablette se dessine toujours : c'est un objet posé sur un pupitre, pas un
-- point d'ancrage invisible. Ce qu'on ajoute par-dessus, c'est un signe quand
-- quelque chose attend une réponse — sinon l'élève ne saurait pas qu'il y a
-- lieu de la prendre.

local PORTEE   = 260
local PORTEE_2 = PORTEE * PORTEE

local COL_ATTENTE = Color(96, 214, 130, 240)
local COL_EXAMEN  = Color(226, 84, 84, 240)
local COL_OMBRE   = Color(0, 0, 0, 200)
local COL_FOND    = Color(14, 16, 20, 175)

surface.CreateFont("ARK_Tablette_Bulle", {
    font = "Poppins SemiBold", size = 20, weight = 600,
    antialias = true, extended = true,
})

-- Réécrits sur place, jamais recréés : `Draw` tourne par tablette et par image
-- (OPTIMISATION.md §2).
local POS = Vector(0, 0, 0)
local ANG = Angle(0, 0, 90)

function ENT:Initialize()
end

function ENT:Draw()
    self:DrawModel()

    local mode = self:GetMode()
    if mode == 0 then return end

    local lp = LocalPlayer()
    if not IsValid(lp) or lp:GetPos():DistToSqr(self:GetPos()) > PORTEE_2 then return end

    POS:Set(self:GetPos())
    POS.z = POS.z + 12
    -- LE PANNEAU FAIT FACE A LA CAMERA — VRAIMENT. La version precedente posait
    -- Angle(0, lacet, 90) : c'est le repere d'une plaque vue PAR LA TRANCHE (le
    -- billboard correct est Angle(0, lacet - 90, 90)). On ne la voyait qu'en se
    -- placant de cote, et de face elle n'avait aucune largeur : « il leve la
    -- main et je ne vois rien ». On prend le meme billboard complet que les
    -- etiquettes du monde, lacet et tangage, verifie par calcul.
    ANG:Set(EyeAngles())
    ANG:RotateAroundAxis(ANG:Forward(), 90)
    ANG:RotateAroundAxis(ANG:Right(), 90)

    local examen = mode == 2
    local texte  = examen and "EXAMEN" or "QUESTION"
    local col    = examen and COL_EXAMEN or COL_ATTENTE

    cam.Start3D2D(POS, ANG, 0.08)
        surface.SetFont("ARK_Tablette_Bulle")
        local tw, th = surface.GetTextSize(texte)

        surface.SetDrawColor(COL_FOND)
        surface.DrawRect(-tw * 0.5 - 10, -th * 0.5 - 5, tw + 20, th + 10)
        surface.SetDrawColor(col)
        surface.DrawOutlinedRect(-tw * 0.5 - 10, -th * 0.5 - 5, tw + 20, th + 10, 2)

        draw.SimpleText(texte, "ARK_Tablette_Bulle", 1, 1, COL_OMBRE,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(texte, "ARK_Tablette_Bulle", 0, 0, col,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

local function Inscrire()
    if not ARK_LABEL3D then return end

    ARK_LABEL3D.RegisterEntityClass("ent_ark_academy_tablette", 120, 150, function(ent, tOut)
        tOut.titre = "Tablette"

        local mode = ent:GetMode()
        if mode == 2 then
            tOut.sous = "Examen en cours — la copie s'ouvre seule"
        elseif mode == 1 then
            tOut.sous = "Une question attend — elle s'ouvre seule"
        else
            tOut.sous = "Pour prendre des notes"
        end

        -- LE CARNET EST SUR LE PUPITRE. Un eleve en cours ne va pas fouiller
        -- son sac pour noter : il ouvre son carnet la ou il est assis.
        tOut.touche = "R"
        tOut.verbe  = "Ouvrir mon carnet"

        -- LA COPIE, ELLE, NE SE DEMANDE PAS : elle s'ouvre d'elle-même à
        -- l'assise. `E` ne peut pas servir — assis, `E` fait se lever.
        -- `ark_academie_copie` la referme et la rouvre pour qui veut la lier.
        return true
    end)
end

hook.Add("InitPostEntity", "ArkAcademyTablette_Label3D", Inscrire)
if ARK_LABEL3D then Inscrire() end


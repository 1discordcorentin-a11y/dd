-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_registry/cl_init.lua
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

-- ============================================================================
--  L'affiche d'inscription, dessinée dans le monde
--
--  Tout est peint à la main en 3D2D : pas de matériau à télécharger, pas de
--  DHTML, donc rien qui traverse les murs. Le panneau se lit de loin (l'état de
--  la salle) et de près (l'intitulé, l'instructeur, l'effectif).
--
--  OPTIMISATION.md §2 — ZÉRO allocation par frame. Trois mesures, et elles
--  comptent parce que ce Draw tourne pour chaque affiche visible :
--
--    · couleurs et polices créées UNE fois, ici ;
--    · le repère 3D2D (origine + angle) est CALCULÉ UNE FOIS et mémorisé sur
--      l'entité — une affiche posée ne bouge plus jamais, il n'y a aucune
--      raison de refaire six produits vectoriels par image ;
--    · les textes rognés sont mémorisés par valeur : `surface.GetTextSize` sur
--      un nom de salle qui ne change pas, c'est un scan de chaîne par frame.
-- ============================================================================

local COL_FOND    = Color(14, 17, 22, 238)
local COL_BANDE   = Color(20, 25, 33, 255)
local COL_BORD    = Color(52, 62, 78, 255)
local COL_TEXTE   = Color(232, 238, 246, 255)
local COL_DOUX    = Color(150, 162, 178, 255)
local COL_FAIBLE  = Color(96, 106, 122, 255)
local COL_OUVERT  = Color(90, 210, 150, 255)
local COL_FERME   = Color(120, 130, 148, 255)
local COL_ACCENT  = Color(62, 205, 210, 255)
local COL_CADRE   = Color(62, 205, 210, 200)

local PORTEE_RENDU = 900

-- ── L'ESPACE DE DESSIN ──────────────────────────────────────────────────────
--
--  L'AFFICHE SE DESSINE DANS UNE HAUTEUR CONSTANTE, ET C'EST TOUT LE SUJET.
--
--  La version precedente prenait une echelle fixe (une unite monde = trois
--  pixels) : la surface de dessin valait donc `hauteur / (1/3)`, soit 81 pixels
--  sur le modele reel. Or la mise en page etait ecrite en pixels FIXES et
--  descendait jusqu'a 204. Consequence : l'entete tenait, le pied remontait
--  DANS l'entete, et tout le bloc du cours se peignait SUR LE MUR sous le
--  panneau. C'est ce qu'on voyait — trois calques l'un sur l'autre et du texte
--  qui debordait dans le decor.
--
--  On ancre donc l'echelle sur la HAUTEUR : la mise en page etant une pile
--  verticale, c'est la hauteur qui contraint. L'espace fait toujours 200 de
--  haut, quelle que soit la taille reelle du panneau ; seule la largeur suit
--  ses proportions, et les textes trop longs sont rognes comme avant.
local DESSIN_H = 200

-- Taillees pour CET espace : rasterisees en grand puis reduites, donc nettes.
-- Les tailles precedentes valaient pour une surface qui n'a jamais existe.
surface.CreateFont("ARK_Acad_Reg_Titre",  { font = "Chinese Rocks Rg", size = 34, weight = 500, antialias = true })
surface.CreateFont("ARK_Acad_Reg_Grand",  { font = "Chinese Rocks Rg", size = 24, weight = 500, antialias = true })
surface.CreateFont("ARK_Acad_Reg_Corps",  { font = "Poppins",          size = 17, weight = 500, antialias = true })
surface.CreateFont("ARK_Acad_Reg_Petit",  { font = "Poppins",          size = 13, weight = 600, antialias = true })

local voir = false

net.Receive("ARK_Academy_RegistryDebug", function()
    voir = net.ReadBool()
end)

function ENT:Initialize()
end

--- Coupe un texte trop long au lieu de le laisser déborder du panneau.
---
--- Mémorisé : le nom de la salle et l'intitulé du cours ne changent que quand
--- quelqu'un ouvre ou clôture. Remesurer chaque image, c'est payer un scan de
--- chaîne pour une réponse qui ne bouge pas.
local rognes, rognesN = {}, 0

local function Rogner(txt, police, maxW)
    local cle = police .. "\1" .. math.floor(maxW) .. "\1" .. txt
    local vu = rognes[cle]
    if vu then return vu end

    -- Les intitulés sont saisis par les instructeurs : le cache est borné pour
    -- qu'un professeur qui renomme son cours en boucle ne le fasse pas enfler.
    if rognesN > 256 then rognes, rognesN = {}, 0 end
    rognesN = rognesN + 1

    surface.SetFont(police)
    local coupe = txt

    if surface.GetTextSize(txt) > maxW then
        while #coupe > 1 and surface.GetTextSize(coupe .. "...") > maxW do
            coupe = string.sub(coupe, 1, #coupe - 1)
        end
        coupe = coupe .. "..."
    end

    rognes[cle] = coupe
    return coupe
end

--- Le repère de l'affiche, sur la FACE du panneau, calculé une seule fois.
---
--- DEUX CORRECTIONS TIENNENT DANS CES QUINZE LIGNES.
---
--- 1. LE DEMI-TOUR. Dans un repère 3D2D, l'axe X du dessin est `ang:Forward()`.
---    En appliquant l'idiome habituel aux angles de l'entité, on obtient
---    X = `a:Right()` — or dans la convention Source, `Right()` pointe vers la
---    GAUCHE de qui fait face à l'objet : tout s'affichait EN MIROIR. Retourner
---    le seul axe X est une réflexion, et une réflexion ne s'écrit pas comme une
---    rotation ; on part donc de l'entité tournée d'un demi-tour autour de son
---    axe vertical. Même correction, même raison, que sur le tableau de cours.
---
--- 2. LA FACE, PAS L'ORIGINE. Le modèle a son origine au ras du sol et son
---    épaisseur devant : peinte sur l'origine, l'affiche sortait par le bas et
---    traversait la planche. On la pose au centre de la face avant.
---
--- Les scratchs sont posés SUR L'ENTITÉ : une scratch de fichier serait partagée
--- entre deux affiches visibles en même temps, et la seconde écraserait le
--- repère de la première.
function ENT:Repere()
    local w, h = self:Dimensions()
    local p, a = self:GetPos(), self:GetAngles()

    if self._org and self._w == w and self._h == h
        and self._px == p.x and self._py == p.y and self._pz == p.z
        and self._ap == a.p and self._ay == a.y and self._ar == a.r then
        return self._org, self._ang, w, h
    end

    self._org = self._org or Vector()
    self._ang = self._ang or Angle()
    self._base = self._base or Angle()

    self._base:Set(a)
    self._base:RotateAroundAxis(a:Up(), 180)

    -- le centre de la face avant du panneau
    self._org:Set(p)
    self._org:Add(a:Forward() * (self.FACE_X or 1.6))
    self._org:Add(a:Up() * (self.FACE_Z or 16))

    -- puis son coin HAUT-GAUCHE, vu de face
    self._org:Add(self._base:Right() * (-w * 0.5))
    self._org:Add(self._base:Up() * (h * 0.5))

    self._ang:Set(self._base)
    self._ang:RotateAroundAxis(self._ang:Up(), -90)
    self._ang:RotateAroundAxis(self._ang:Forward(), 90)

    -- la normale de l'entité, pour savoir de quel côté on se trouve
    local f = a:Forward()
    self._fx, self._fy, self._fz = f.x, f.y, f.z

    self._w, self._h = w, h
    self._px, self._py, self._pz = p.x, p.y, p.z
    self._ap, self._ay, self._ar = a.p, a.y, a.r

    return self._org, self._ang, w, h
end

function ENT:Draw()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if lp:GetPos():DistToSqr(self:GetPos()) > PORTEE_RENDU * PORTEE_RENDU then return end

    local origine, ang, w, h = self:Repere()

    -- LE PANNEAU LUI-MÊME. C'est un vrai modèle depuis qu'il ne dépend plus d'un
    -- panneau mappé : il se dessine toujours, l'affiche seulement de face.
    self:DrawModel()

    -- REPÉRAGE : le cadre du panneau, pour le poser et le dimensionner. Il
    -- alloue, mais il n'existe que le temps qu'un administrateur place le
    -- mobilier — c'est le seul chemin de ce fichier qui n'est pas gratuit.
    if voir or (ARK_ACADEMY and ARK_ACADEMY.Visible and ARK_ACADEMY.Visible()) then
        -- LE CADRE MONTRE LA SURFACE PEINTE, PAS L'ORIGINE DE L'ENTITE. Il etait
        -- centre sur l'origine, qui est au ras du sol du panneau : celui qui
        -- posait l'affiche voyait donc un cadre seize unites SOUS l'affiche, et
        -- reglait la taille en visant a cote. Un reperage qui ne repere pas la
        -- bonne chose est pire que pas de reperage.
        local a = self:GetAngles()
        local p = self:GetPos()
            + a:Forward() * (self.FACE_X or 1.6)
            + a:Up() * (self.FACE_Z or 16)
        local droite, haut = a:Right(), a:Up()
        local c1 = p + droite * (-w * 0.5) + haut * (h * 0.5)
        local c2 = p + droite * (w * 0.5)  + haut * (h * 0.5)
        local c3 = p + droite * (w * 0.5)  + haut * (-h * 0.5)
        local c4 = p + droite * (-w * 0.5) + haut * (-h * 0.5)
        render.SetColorMaterial()
        render.DrawLine(c1, c2, COL_CADRE, true)
        render.DrawLine(c2, c3, COL_CADRE, true)
        render.DrawLine(c3, c4, COL_CADRE, true)
        render.DrawLine(c4, c1, COL_CADRE, true)
        render.DrawLine(p, p + a:Forward() * 20, COL_CADRE, true)
    end

    -- ON NE PEINT QUE LA FACE. Un dessin 2D dans un 3D2D n'est jamais éliminé
    -- par le culling : sans ce test, l'affiche transparaîtrait au dos du
    -- panneau, à l'envers.
    local e = EyePos()
    if (e.x - self:GetPos().x) * self._fx
     + (e.y - self:GetPos().y) * self._fy
     + (e.z - self:GetPos().z) * self._fz < 0 then
        return
    end

    local ech = h / DESSIN_H
    local W, H = w / ech, DESSIN_H

    local ouvert = self:EnCours()
    local salle  = self:GetSalle()
    local titre  = self:GetTitre()
    local inst   = self:GetInstructeur()

    -- Les bandes, en proportion de la hauteur de dessin : l'entete et le pied
    -- gardent leur poids quel que soit le panneau.
    local ENTETE = 44
    local PIED   = H - 34

    cam.Start3D2D(origine, ang, ech)
        surface.SetDrawColor(COL_FOND)
        surface.DrawRect(0, 0, W, H)
        surface.SetDrawColor(COL_BORD)
        surface.DrawOutlinedRect(0, 0, W, H, 2)

        -- ── entête : le nom de la salle, et rien d'autre ────────────────────
        --
        -- « ACADEMIE » en surtitre a disparu : sur un panneau de cette taille,
        -- une ligne qui ne dit rien de nouveau, c'est une ligne de moins pour
        -- ce qu'on est venu lire.
        surface.SetDrawColor(COL_BANDE)
        surface.DrawRect(2, 2, W - 4, ENTETE - 2)
        surface.SetDrawColor(ouvert and COL_OUVERT or COL_FERME)
        surface.DrawRect(2, ENTETE, W - 4, 3)

        draw.SimpleText(Rogner(salle ~= "" and salle or "SALLE SANS NOM",
            "ARK_Acad_Reg_Titre", W - 36),
            "ARK_Acad_Reg_Titre", 18, ENTETE * 0.5 + 1,
            COL_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- ── le corps ────────────────────────────────────────────────────────
        if not ouvert then
            local cy = (ENTETE + PIED) * 0.5
            draw.SimpleText("AUCUN COURS", "ARK_Acad_Reg_Grand", W * 0.5, cy - 12,
                COL_FERME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("La salle est libre.", "ARK_Acad_Reg_Corps", W * 0.5, cy + 14,
                COL_FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            local CFG = ARK_ACADEMY and ARK_ACADEMY.Config
            local mat = CFG and CFG.MatieresPar[self:GetMatiere()]

            draw.SimpleText(Rogner(titre ~= "" and titre or "Cours",
                "ARK_Acad_Reg_Grand", W - 36),
                "ARK_Acad_Reg_Grand", 18, ENTETE + 14, COL_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            draw.SimpleText(Rogner(mat and mat.nom or self:GetMatiere(),
                "ARK_Acad_Reg_Corps", W - 36),
                "ARK_Acad_Reg_Corps", 18, ENTETE + 44, COL_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            -- DEUX COLONNES PLUTOT QUE QUATRE LIGNES. L'instructeur et
            -- l'effectif se lisent d'un coup d'oeil, et la pile verticale cesse
            -- de courir vers le pied.
            local colY, colX = PIED - 46, W * 0.62

            surface.SetDrawColor(COL_BORD)
            surface.DrawRect(18, colY - 12, W - 36, 1)

            draw.SimpleText("INSTRUCTEUR", "ARK_Acad_Reg_Petit", 18, colY,
                COL_FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(Rogner(inst ~= "" and inst or "?",
                "ARK_Acad_Reg_Corps", colX - 26),
                "ARK_Acad_Reg_Corps", 18, colY + 16, COL_DOUX, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            draw.SimpleText("INSCRITS", "ARK_Acad_Reg_Petit", colX, colY,
                COL_FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(self:GetEffectif(), "ARK_Acad_Reg_Corps", colX, colY + 16,
                COL_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        -- ── pied : ce qu'on fait ici ────────────────────────────────────────
        surface.SetDrawColor(COL_BANDE)
        surface.DrawRect(2, PIED, W - 4, H - PIED - 2)
        draw.SimpleText(ouvert and "E  ·  S'INSCRIRE" or "E  ·  OUVRIR UN COURS",
            "ARK_Acad_Reg_Corps", W * 0.5, PIED + (H - PIED) * 0.5 - 1,
            ouvert and COL_ACCENT or COL_FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

--- La boîte du modèle SUFFIRAIT, mais l'affiche se peint devant lui : sans
--- marge, elle disparaîtrait avec un angle de vue rasant.
function ENT:GetRenderBounds()
    local w, h = self:Dimensions()
    local r = math.max(w, h, 48)
    return Vector(-r, -r, -r), Vector(r, r, r)
end

-- PAS D'ETIQUETTE FLOTTANTE SUR L'AFFICHE. Elle peint deja tout ce qu'elle a
-- a dire — la salle, le cours, l'effectif, et « E · S'INSCRIRE » dans son
-- pied. L'etiquette d'ARK_LABEL3D venait se superposer au beau milieu du
-- panneau et repetait les memes mots en transparence par-dessus : deux textes
-- l'un sur l'autre, illisibles tous les deux.


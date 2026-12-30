-- oink.industries
-- lua source: addons/ark_duel/lua/autorun/client/cl_ark_duel_habits.lua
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

-- ============================================================================
--  ARK_DUEL — LES HABILLAGES. Un dessin par matière, zéro logique.
--
--  Un habillage reçoit une boîte et un état. Il PEINT. Il ne lit aucune
--  variable de jeu, ne décide de rien, n'appelle rien : c'est ce qui permet
--  d'en écrire un en dix minutes sans risquer de casser le moteur, et c'est
--  pour ça qu'on peut en avoir soixante-dix.
--
--    Peindre(x, y, w, h, e)
--      e.curseur  0 à 1, où il est sur la piste
--      e.zone     0 à 1, le centre de la cible
--      e.demi     la demi-largeur de la cible
--      e.etape    crans gagnés     e.total  crans à faire
--      e.alpha    le fondu de sortie
--      e.flash    +1 vient de réussir, -1 vient de rater, 0 sinon
--      e.eclat    1 puis retombe — l'intensité du flash
--      e.muet     la touche est morte (pénalité) : le dire visuellement
--      e.reste    le temps qui reste, 0 à 1
--      e.reussi   true/false pendant l'animation de fin, nil sinon
--
--  ZÉRO ALLOCATION PAR IMAGE (OPTIMISATION.md §2). Les couleurs sont des
--  variables de fichier réécrites en place, jamais des `Color()` neufs — ce
--  code tourne à chaque image tant qu'on est pris.
-- ============================================================================

if not CLIENT then return end

ARK_DUEL = ARK_DUEL or {}
ARK_DUEL.Habits = ARK_DUEL.Habits or {}

local function S(v) return math.floor(v * (ScrH() / 1080)) end

local c1 = Color(255, 255, 255)
local c2 = Color(255, 255, 255)

local function C(dst, r, g, b, a)
    dst.r, dst.g, dst.b, dst.a = r, g, b, a
    return dst
end

-- ── Le socle commun ─────────────────────────────────────────────────────────
--
--  Tous les habillages s'en servent : c'est ce qui fait qu'on les reconnaît
--  comme la même mécanique malgré des matières qui n'ont rien à voir.

--- Le creux de la piste.
local function Piste(x, y, w, h, a)
    surface.SetDrawColor(C(c1, 10, 12, 16, 210 * a))
    surface.DrawRect(x, y, w, h)
end

--- La cible. Elle bat doucement pour attirer l'œil : c'est là qu'il faut
--- regarder, pas sur le curseur.
local function Cible(x, y, w, h, e, r, g, b)
    local a  = e.alpha
    local zx = x + w * (e.zone - e.demi)
    local zw = w * e.demi * 2

    local bat = 0.75 + math.abs(math.sin(RealTime() * 4)) * 0.25
    surface.SetDrawColor(C(c1, r, g, b, 90 * a * bat))
    surface.DrawRect(zx, y, zw, h)

    -- Les deux montants : ce sont eux qui donnent la limite exacte.
    surface.SetDrawColor(C(c2, r, g, b, 235 * a))
    surface.DrawRect(zx, y, math.max(1, S(2)), h)
    surface.DrawRect(zx + zw - math.max(1, S(2)), y, math.max(1, S(2)), h)
end

--- Le curseur.
local function Curseur(x, y, w, h, e)
    local cx = x + w * e.curseur
    local lw = math.max(2, S(4))

    -- Éteint pendant la pénalité : le joueur VOIT que sa touche est morte
    -- pendant ce tiers de seconde, il ne croit pas à un appui perdu.
    local v = e.muet and 110 or 255
    surface.SetDrawColor(C(c1, v, v, v, 250 * e.alpha))
    surface.DrawRect(cx - lw * 0.5, y - S(4), lw, h + S(8))
end

--- Les crans gagnés, en encoches sous la piste.
local function Crans(x, y, w, h, e, r, g, b)
    local a = e.alpha
    local n = math.max(1, e.total)
    local cw = (w - S(4) * (n - 1)) / n

    for i = 0, n - 1 do
        local gagne = i < e.etape
        surface.SetDrawColor(gagne and C(c1, r, g, b, 245 * a) or C(c1, 60, 66, 76, 200 * a))
        surface.DrawRect(x + i * (cw + S(4)), y + h + S(5), cw, S(4))
    end
end

--- Le voile de verdict : vert bref si juste, rouge si raté.
local function Verdict(x, y, w, h, e)
    if e.eclat <= 0.02 or e.flash == 0 then return end

    local k = e.eclat * e.alpha
    if e.flash > 0 then
        surface.SetDrawColor(C(c2, 150, 240, 170, 150 * k))
    else
        surface.SetDrawColor(C(c2, 240, 110, 100, 170 * k))
    end
    surface.DrawRect(x - S(3), y - S(3), w + S(6), h + S(6))
end

--- Le liseré, qui s'affole quand le temps presse.
local function Lisere(x, y, w, h, e, r, g, b)
    local vif = e.reste < 0.35 and (0.6 + math.abs(math.sin(RealTime() * 8)) * 0.4) or 0.6
    surface.SetDrawColor(C(c2, r, g, b, 220 * e.alpha * vif))
    surface.DrawOutlinedRect(x, y, w, h, math.max(1, S(2)))
end

--- Le squelette d'un habillage : le socle, plus ce que la matière ajoute.
--- `Fond` peint la matière DERRIÈRE la cible, `Devant` par-dessus le curseur.
local function Batir(r, g, b, Fond, Devant)
    return {
        Peindre = function(x, y, w, h, e)
            Piste(x, y, w, h, e.alpha)
            if Fond then Fond(x, y, w, h, e) end
            Cible(x, y, w, h, e, r, g, b)
            Curseur(x, y, w, h, e)
            if Devant then Devant(x, y, w, h, e) end
            Verdict(x, y, w, h, e)
            Crans(x, y, w, h, e, r, g, b)
            Lisere(x, y, w, h, e, r, g, b)
        end,
    }
end

-- ── Générique ───────────────────────────────────────────────────────────────
--
--  Pour les trente-deux étourdissements secs qui n'ont pas de prison visuelle :
--  une piste franche, lisible, sans matière. Mieux vaut ça qu'un habillage
--  d'eau posé sur un coup de foudre.

ARK_DUEL.Habits["generique"] = Batir(232, 168, 72)

-- ── Prison aqueuse ──────────────────────────────────────────────────────────
--
--  UNE BULLE SCELLÉE. La victime est soulevée de cent cinquante unités dans une
--  sphère d'eau opaque, son chakra siphonné. La piste est remplie d'eau, des
--  bulles y montent, et chaque cran gagné ouvre une FISSURE dans la paroi : on
--  voit la bulle céder avant d'en sortir.

local BULLES = {}
for i = 1, 12 do
    BULLES[i] = { x = (i * 67 % 100) / 100, v = 0.5 + (i * 31 % 60) / 100, t = (i * 43 % 100) / 100 }
end

ARK_DUEL.Habits["suiton_prison"] = Batir(96, 176, 224,
    function(x, y, w, h, e)
        local a = e.alpha
        surface.SetDrawColor(C(c1, 26, 74, 116, 210 * a))
        surface.DrawRect(x, y, w, h)

        local t = RealTime()
        for i = 1, #BULLES do
            local b = BULLES[i]
            local cy = ((t * b.v + b.t) % 1)
            local r = S(2) + (i % 3)
            surface.SetDrawColor(C(c2, 190, 226, 248, 130 * (1 - cy) * a))
            surface.DrawRect(x + w * b.x, y + h - h * cy - r, r, r)
        end
    end,
    function(x, y, w, h, e)
        -- Une fissure par cran gagné.
        if e.etape <= 0 then return end
        surface.SetDrawColor(C(c1, 226, 244, 255, 190 * e.alpha))
        for i = 1, e.etape do
            local fx = x + w * (0.16 + i * 0.21)
            surface.DrawRect(fx, y + S(2), math.max(1, S(1)), h - S(4))
            surface.DrawRect(fx - S(5), y + h * 0.5, S(11), math.max(1, S(1)))
        end
    end)

-- ── Dragon de bois ──────────────────────────────────────────────────────────
--
--  DEUX MÂCHOIRES D'ÉCORCE. Elles mordent la piste par les deux bouts et
--  reculent d'un cran à chaque réussite : on ne remplit pas un tube, on force
--  une ouverture — et c'est exactement ce que fait la victime.

ARK_DUEL.Habits["mokuton_dragon"] = Batir(132, 196, 96,
    function(x, y, w, h, e)
        local a = e.alpha
        local ferme = 0.34 * (1 - e.etape / math.max(1, e.total))

        surface.SetDrawColor(C(c1, 92, 66, 38, 245 * a))
        surface.DrawRect(x, y, w * ferme, h)
        surface.DrawRect(x + w * (1 - ferme), y, w * ferme, h)

        -- Les dents, au bord de chaque mâchoire.
        surface.SetDrawColor(C(c2, 138, 104, 62, 245 * a))
        local d = S(7)
        for i = 0, 5 do
            local dx = x + i * d * 1.5
            if dx < x + w * ferme - d then
                surface.DrawRect(dx, y + h - S(5), d, S(5))
                surface.DrawRect(x + w - (dx - x) - d, y, d, S(5))
            end
        end
    end)

-- ── Sceau de fuinjutsu ──────────────────────────────────────────────────────
--
--  UN MUR DE GLYPHES. La piste est faite de marques qui battent ; celles qu'on
--  a franchies s'éteignent. La jauge n'est pas un liquide, c'est un COMPTE.

ARK_DUEL.Habits["fuinjutsu_prison"] = Batir(176, 84, 168,
    function(x, y, w, h, e)
        local a = e.alpha
        local n = 12
        local gw = (w - S(6)) / n
        local eteints = (e.etape / math.max(1, e.total)) * n

        for i = 0, n - 1 do
            local gx = x + S(3) + i * gw
            if i < eteints then
                surface.SetDrawColor(C(c1, 40, 30, 46, 220 * a))
            else
                local bat = 0.6 + math.abs(math.sin(RealTime() * 3 + i)) * 0.4
                surface.SetDrawColor(C(c1, 130 * bat, 50 * bat, 124 * bat, 225 * a))
            end
            surface.DrawRect(gx + S(1), y + S(2), gw - S(2), h - S(4))
        end
    end)

-- ── Encre ───────────────────────────────────────────────────────────────────
--
--  UNE NAPPE NOIRE QUI SE DILUE. L'encre ne se casse pas et ne se vide pas :
--  elle s'éclaircit. Chaque cran gagné fait remonter la silhouette.

ARK_DUEL.Habits["inkuton"] = Batir(150, 150, 168,
    function(x, y, w, h, e)
        local a = e.alpha
        local p = e.etape / math.max(1, e.total)

        surface.SetDrawColor(C(c1, 16 + 54 * p, 14 + 52 * p, 24 + 60 * p, 240 * a))
        surface.DrawRect(x, y, w, h)

        local t = RealTime()
        for i = 1, 8 do
            local tx = x + w * ((i * 0.13 + t * 0.04) % 1)
            surface.SetDrawColor(C(c2, 214, 220, 236, 110 * p * a))
            surface.DrawRect(tx, y + S(2), S(2) + p * S(9), h - S(4))
        end
    end)

-- ── Glace ───────────────────────────────────────────────────────────────────
--
--  DU GIVRE QUI SE FEND. La glace ne fuit pas : elle tient, tient, et cède d'un
--  coup — chaque cran étend l'étoile de fracture depuis le centre.

ARK_DUEL.Habits["hyoton"] = Batir(176, 226, 248,
    function(x, y, w, h, e)
        local a = e.alpha
        surface.SetDrawColor(C(c1, 120, 176, 208, 200 * a))
        surface.DrawRect(x, y, w, h)

        local cx = x + w * 0.5
        local bras = w * 0.5 * (e.etape / math.max(1, e.total))
        if bras <= 0 then return end

        surface.SetDrawColor(C(c2, 244, 252, 255, 235 * a))
        surface.DrawRect(cx - bras, y + h * 0.5 - S(1), bras * 2, math.max(1, S(2)))
        for i = 1, 4 do
            local d = bras * (i / 4)
            local hh = h * 0.5 * (1 - i / 5)
            surface.DrawRect(cx - d, y + h * 0.5 - hh, math.max(1, S(1)), hh * 2)
            surface.DrawRect(cx + d, y + h * 0.5 - hh, math.max(1, S(1)), hh * 2)
        end
    end)


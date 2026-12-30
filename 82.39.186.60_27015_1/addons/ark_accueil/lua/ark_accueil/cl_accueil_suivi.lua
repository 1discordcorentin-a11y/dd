-- oink.industries
-- lua source: addons/ark_accueil/lua/ark_accueil/cl_accueil_suivi.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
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
--  LA DECOUVERTE : une ligne en bas a droite, le losange vers le lieu le plus
--  proche.
--
--  Slayn, 26/12 18:27 : « il y a trop d'infos à l'écran […] Ça doit être
--  beaucoup plus simple ». Une seule ligne, sans fond : le lieu non coche le
--  plus proche (un lieu de son village d'abord) et sa distance, « Hôpital
--  49 m ». Le lieu vu, la ligne passe au suivant. Rien d'autre (ni titre, ni
--  compte, ni facultatif, ni minuteur, ni nom du formateur) ; plus de lieu a
--  atteindre : l'etape sans lieu qui reste, ou l'attente du formateur. Meme
--  coin que le suivi du formateur (A.Coin). Un seul losange dans le monde,
--  sur ce meme lieu.
--
--  Un seul HUDPaint, pose pendant la decouverte et retire apres (il est dans
--  la liste de l'ecran vide F6). Les lignes sont refaites quand l'etat change ;
--  les distances et le lieu le plus proche par un minuteur (0,5 s), le texte
--  d'une distance seulement quand son metre change : rien n'est construit a
--  l'image. `!tuto` cache ou rend le suivi.
-- ============================================================================

if not CLIENT then return end

local A = ARK_ACCUEIL
local C = A.C
local S = A.S
local COL = A.COL
local ETAPES = A.ETAPES

local NOM = "ARK_Accueil_Suivi"
local NOM_DIST = "ARK_Accueil_Distances"
local POUCE_EN_M = 0.0254
local COL_DROITE = 56                -- px a 1080p : la colonne de la distance, a droite

local actif = false
local lignes = {}                    -- ce qui reste : { nom, facultatif, pos, touche, dist, m }
local nb = 0
local proche = nil                   -- la ligne du lieu non coche le plus proche
local sansLieu = nil                 -- plus de lieu : la premiere etape sans lieu qui reste
local txt = { attente = "" }
local _p = Vector()
local losange = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local tige = nil

--- Le lieu le plus proche et les distances (minuteur, jamais a l'image).
local function Distances()
    proche = nil
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local pos = lp:GetPos()
    local bd, bReq
    for i = 1, nb do
        local l = lignes[i]
        if l.pos then
            local d = pos:DistToSqr(l.pos)
            local m = math.floor(math.sqrt(d) * POUCE_EN_M)
            if m ~= l.m then l.m, l.dist = m, m .. " m" end
            local req = not l.facultatif
            if not proche or (req and not bReq) or (req == bReq and d < bd) then
                proche, bd, bReq = l, d, req
            end
        end
    end
end

--- Ce qui reste a faire, refait a chaque etat recu : les lieux de son village
--- d'abord, puis ce qui ne compte pas pour finir seul (hors du village comme
--- la frontiere). Seul le plus proche se montre (Distances).
function A.SuiviChange()
    for i = #lignes, 1, -1 do lignes[i] = nil end
    sansLieu = nil
    for passe = 1, 2 do
        for _, et in ipairs(ETAPES) do
            local b = A.Bit(et)
            local fac = bit.band(C.requis or 0, b) == 0
            if fac == (passe == 2) and bit.band(C.faites or 0, b) == 0 then
                -- un long nom de lieu ne mord pas sur sa distance
                local l = {
                    nom = A.Clip(A.NomEtape(et), "ARK_Accueil_TexteB", S(A.LARGE_COIN) - S(COL_DROITE) - S(8)),
                    pos = C.lieux and C.lieux[et.id], facultatif = fac,
                    touche = et.action == "presenter" and A.ToucheDe("se_presenter", "O") or nil,
                    dist = "", m = -1,
                }
                lignes[#lignes + 1] = l
                if not l.pos and not sansLieu then sansLieu = l end
            end
        end
    end
    nb = #lignes
    -- tout est fait, la fin attend un formateur encore sous ses seuils
    txt.attente = (C.attente or 0) > 0 and (C.progres and "Reste avec ton formateur" or "Attends ton formateur") or ""
    Distances()
end

-- ── Le losange dans le monde ────────────────────────────────────────────────

local function Losange(x, y, r)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 230)
    local b = r + S(2)
    losange[1].x, losange[1].y = x, y - b
    losange[2].x, losange[2].y = x + b, y
    losange[3].x, losange[3].y = x, y + b
    surface.DrawPoly(losange)
    losange[1].x, losange[1].y = x, y + b
    losange[2].x, losange[2].y = x - b, y
    losange[3].x, losange[3].y = x, y - b
    surface.DrawPoly(losange)
    surface.SetDrawColor(COL.OR.r, COL.OR.g, COL.OR.b, 255)
    losange[1].x, losange[1].y = x, y - r
    losange[2].x, losange[2].y = x + r, y
    losange[3].x, losange[3].y = x, y + r
    surface.DrawPoly(losange)
    losange[1].x, losange[1].y = x, y + r
    losange[2].x, losange[2].y = x - r, y
    losange[3].x, losange[3].y = x, y - r
    surface.DrawPoly(losange)
end

local function Repere(sw, sh)
    local l = proche
    if not l then return end
    _p.x, _p.y, _p.z = l.pos.x, l.pos.y, l.pos.z + 70
    local e = _p:ToScreen()
    local marge = S(70)
    if e.visible and e.x > marge and e.x < sw - marge and e.y > marge and e.y < sh - marge then
        local x, y = e.x, e.y
        -- la tige qui descend vers le lieu
        tige = tige or Material("gui/gradient_down")
        surface.SetMaterial(tige)
        surface.SetDrawColor(COL.OR.r, COL.OR.g, COL.OR.b, 220)
        surface.DrawTexturedRect(x - S(1), y + S(9), S(2), S(54))
        Losange(x, y, S(9))
        A.Texte(l.dist, "ARK_Accueil_Chiffre", x, y - S(14), COL.TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 215)
        A.Texte(l.nom, "ARK_Accueil_Lieu", x, y - S(32), COL.TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    else
        -- hors champ : le losange glisse sur un cercle autour du viseur
        local ep, ea = EyePos(), EyeAngles()
        local lacet = math.deg(math.atan2(l.pos.y - ep.y, l.pos.x - ep.x))
        local rel = math.rad(math.AngleDifference(ea.y, lacet))
        local rayon = math.min(sw, sh) * 0.36
        local x, y = sw * 0.5 + math.sin(rel) * rayon, sh * 0.5 - math.cos(rel) * rayon
        Losange(x, y, S(8))
        A.Texte(l.dist, "ARK_Accueil_Chiffre", x, y + S(14), COL.TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 215)
    end
end

-- ── La ligne, en bas a droite ───────────────────────────────────────────────

local function Suivi()
    local x1, yb = A.Coin()
    local pas = S(A.PAS_COIN)
    local y = yb - pas
    local yc = y + pas / 2
    if txt.attente ~= "" then
        -- son village est fait, la fin attend son formateur : c'est ce qu'il a a faire
        -- (le losange montre encore un lieu facultatif, ou ils peuvent aller ensemble)
        A.Texte(txt.attente, "ARK_Accueil_TexteB", x1, yc, COL.OR, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    elseif proche then
        -- Chakra Petch : ligne de base 3 px sous Poppins a meme centre (mesure au banc, 26/12)
        A.Texte(proche.dist, "ARK_Accueil_Chiffre", x1, yc - S(3), COL.OR, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        A.Texte(proche.nom, "ARK_Accueil_TexteB", x1 - S(COL_DROITE), yc, COL.TEXTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    elseif sansLieu then
        local x = x1
        if sansLieu.touche then
            local th = S(19)
            x = x - A.LargeurTouche(sansLieu.touche, th, "ARK_Accueil_Touche")
            A.Touche(sansLieu.touche, x, yc - th / 2, th, "ARK_Accueil_Touche")
            x = x - S(8)
        end
        A.Texte(sansLieu.nom, "ARK_Accueil_TexteB", x, yc, COL.TEXTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    else
        return
    end
    A.PoserPile(y)
end

local function Peindre()
    if C.suiviCache or C.phase ~= A.PHASE.DECOUVERTE then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    Repere(ScrW(), ScrH())
    Suivi()
end

function A.ActiverSuivi()
    A.SuiviChange()
    if actif then return end
    actif = true
    hook.Add("HUDPaint", NOM, Peindre)
    timer.Create(NOM_DIST, 0.5, 0, Distances)
end

function A.ArreterSuivi()
    if not actif then return end
    actif = false
    hook.Remove("HUDPaint", NOM)
    timer.Remove(NOM_DIST)
end


-- oink.industries
-- lua source: addons/ark_mannequins/lua/entities/ark_mannequin_fixe/cl_init.lua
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

-- Mannequin d'entrainement (rendu) : le modele, et le compteur de degats
-- au-dessus. Le coureur herite de tout ce fichier.
--
--   1 245        total des degats de la serie en cours
--   312 / s      ses degats par seconde (calcul partage : ENT:Serie, shared.lua)
-- Plus de 5 s sans coup : les deux retombent a 0, sans message du serveur.
--
-- LE COMPTEUR EST DESSINE A CHAQUE IMAGE : zero allocation dans ce chemin
-- (couleurs, vecteurs, angle et table de trace sont hisses en tete et mutes en
-- place ; les deux textes ne sont refaits que quand leur valeur change),
-- sortie immediate au-dela de la portee, et le test « derriere un mur » n'est
-- refait que quatre fois par seconde par mannequin.

include("shared.lua")

local M = ARK_MANNEQUINS

-- ── LA CHARTE (CLAUDE.md §26) ───────────────────────────────────────────────
-- ARK_UI se charge apres cet addon : on lit ses couleurs AU DESSIN, avec les
-- memes valeurs en repli. Les polices sont locales et de taille FIXE : le
-- compteur vit dans le monde (cam.Start3D2D), sa geometrie ne suit pas l'ecran.
-- Chakra Petch : la famille des chiffres de la charte.
-- Noms verifies libres : grep -rn 'CreateFont("ArkMannequin' addons/
surface.CreateFont("ArkMannequin_Total", {
    font = "Chakra Petch", size = 60, weight = 700, antialias = true, extended = true,
})
surface.CreateFont("ArkMannequin_DPS", {
    font = "Chakra Petch", size = 28, weight = 600, antialias = true, extended = true,
})
-- Poppins : la famille du texte de la charte, pour le titre du panneau.
surface.CreateFont("ArkMannequin_Titre", {
    font = "Poppins", size = 17, weight = 700, antialias = true, extended = true,
})

local REPLI = {
    SURFACE = Color(19, 24, 33),
    BORDER  = Color(44, 55, 74),
    TEXT    = Color(232, 238, 246),
    MUTED   = Color(146, 160, 181),
    GOLD    = Color(232, 168, 72),
}
local function Charte(nom)
    local UI = ARK_UI
    return (UI and UI[nom]) or REPLI[nom]
end

-- Une couleur scratch par usage, jamais partagee entre deux elements.
local cFond, cBord, cFilet, cTotal, cDps = Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0)
local cOmbre, cTitre, cJauge, cJaugeFond = Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0)

-- Melange de deux couleurs de la charte dans une scratch : k = 0 -> `de`, 1 -> `vers`.
local function Melange(sc, de, vers, k, a)
    local c1, c2 = Charte(de), Charte(vers)
    sc.r = math.floor(c1.r + (c2.r - c1.r) * k)
    sc.g = math.floor(c1.g + (c2.g - c1.g) * k)
    sc.b = math.floor(c1.b + (c2.b - c1.b) * k)
    sc.a = a
    return sc
end
local function Teinte(sc, nom, a)
    local c = Charte(nom)
    sc.r, sc.g, sc.b, sc.a = c.r, c.g, c.b, a
    return sc
end

-- « 1245 » -> « 1 245 ». Appele seulement quand la valeur affichee change.
local function Milliers(n)
    local s = tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return (s:gsub("^ ", ""))
end

-- Geometrie du panneau, en pixels 3D2D (echelle 0,1 : 30 x 13 unites).
--
--   ┌──────────────────────────┐  filet d'accent (or pendant une serie)
--   │          DEGATS          │  titre
--   │          1 245           │  total : flash or et petit bond a chaque coup
--   │         312 / s          │  degats par seconde
--   └▬▬▬▬▬▬▬▬▬▬▬▬▬▬────────────┘  jauge : le temps avant la remise a zero
local ECHELLE    = 0.1
local LARGEUR    = 300
local HAUTEUR    = 132
local FILET      = 4
local JAUGE      = 4
local OMBRE      = 5
local FLASH      = 0.3     -- s : flash et bond du total apres un coup
local BOND       = 6       -- px : hauteur du bond
local HAUT_ANCRE = 96      -- au-dessus de la tete (72) et du petit saut

local PORTEE2  = M.COMPTEUR_PORTEE * M.COMPTEUR_PORTEE
local FONDU2   = (M.COMPTEUR_PORTEE * 0.8) ^ 2
local VIS_PERIODE = 0.25

local _ancre = Vector()
local _centre = Vector()
local _ang = Angle()
local FILTRE = {}
local TR_RES = {}
local TR = { mask = MASK_VISIBLE, filter = FILTRE, output = TR_RES }

-- Le modele vient de la collection Workshop. Un client qui ne l'a pas encore
-- ne doit pas voir une ERROR geante : on ne dessine alors que le compteur.
local modeleOK
local function ModeleOK()
    if modeleOK == nil then modeleOK = util.IsValidModel(M.MODELE) end
    return modeleOK
end

function ENT:Initialize()
    -- Le compteur deborde du modele : sans ces bornes, il disparaitrait des
    -- qu'on ne regarde plus le corps.
    self:SetRenderBounds(Vector(-48, -48, 0), Vector(48, 48, HAUT_ANCRE + 20))
end

-- Les passes d'ombre et de profondeur redessinent l'entite : le compteur n'y
-- a rien a faire.
local PASSES_CACHEES = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0x40000000, STUDIO_SSAODEPTHTEXTURE or 0x08000000)

-- C'est un PNJ (`ai`) : le compteur se dessine dans Draw, apres le modele, et
-- pas dans DrawTranslucent, que la base `base_ai` reroute vers Draw (il serait
-- dessine deux fois).
function ENT:Draw(flags)
    if ModeleOK() then self:DrawModel(flags) end
    if bit.band(flags or 0, PASSES_CACHEES) ~= 0 then return end
    self:DessinerCompteur()
end

function ENT:DrawTranslucent() end

--- Le mannequin est-il vu (pas derriere un mur) ? Refait 4 fois par seconde.
function ENT:CompteurVisible(yeux, pos, lp)
    local now = RealTime()
    if now < (self._VisProchain or 0) then return self._Vis end
    -- Dephasage par entite : deux mannequins ne tracent pas dans la meme image.
    self._VisProchain = now + VIS_PERIODE + (self:EntIndex() % 7) * 0.01

    FILTRE[1], FILTRE[2] = lp, self
    TR.start = yeux
    _ancre:SetUnpacked(pos.x, pos.y, pos.z + HAUT_ANCRE)
    TR.endpos = _ancre
    util.TraceLine(TR)
    local vu = not TR_RES.Hit
    if not vu then
        -- La tete cachee mais le corps visible (muret) : le compteur reste.
        _centre:SetUnpacked(pos.x, pos.y, pos.z + 40)
        TR.endpos = _centre
        util.TraceLine(TR)
        vu = not TR_RES.Hit
    end
    FILTRE[1], FILTRE[2] = nil, nil
    self._Vis = vu
    return vu
end

function ENT:DessinerCompteur()
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local pos  = self:GetPos()
    local yeux = EyePos()
    local dx, dy, dz = pos.x - yeux.x, pos.y - yeux.y, pos.z - yeux.z
    local d2 = dx * dx + dy * dy + dz * dz
    if d2 > PORTEE2 then return end
    if not self:CompteurVisible(yeux, pos, lp) then return end

    -- Fondu sur le dernier cinquieme de la portee.
    local a = 255
    if d2 > FONDU2 then
        a = math.floor(255 * math.Clamp((PORTEE2 - d2) / (PORTEE2 - FONDU2), 0, 1))
    end

    -- Les textes ne se refont que si la valeur affichee change. Un total qui
    -- MONTE lance le flash : un coup vient d'etre compte.
    local now = CurTime()
    local total, dps = self:Serie(now)
    local tot = math.floor(total + 0.5)
    if self._TotVal ~= tot then
        if tot > (self._TotVal or 0) then self._FlashFin = RealTime() + FLASH end
        self._TotVal = tot
        self._TotTxt = Milliers(tot)
    end
    local ps = math.floor(dps + 0.5)
    if self._DpsVal ~= ps then
        self._DpsVal = ps
        self._DpsTxt = Milliers(ps) .. " / s"
    end
    local actif = tot > 0

    -- Flash : 1 au coup, 0 apres FLASH secondes.
    local flash = math.Clamp(((self._FlashFin or 0) - RealTime()) / FLASH, 0, 1)
    -- Jauge : la part des 5 s qui reste avant que la serie ne retombe a 0.
    local reste = actif and math.Clamp(1 - (now - self:GetDernierCoup()) / M.SERIE_PAUSE, 0, 1) or 0

    _ancre:SetUnpacked(pos.x, pos.y, pos.z + HAUT_ANCRE)
    _ang:SetUnpacked(0, EyeAngles().y - 90, 90)

    local x, y = -LARGEUR * 0.5, -HAUTEUR
    cam.Start3D2D(_ancre, _ang, ECHELLE)
        -- ombre portee, corps, filet d'accent, liseré
        cOmbre.r, cOmbre.g, cOmbre.b, cOmbre.a = 0, 0, 0, math.floor(a * 0.35)
        surface.SetDrawColor(cOmbre)
        surface.DrawRect(x + OMBRE, y + OMBRE, LARGEUR, HAUTEUR)
        surface.SetDrawColor(Teinte(cFond, "SURFACE", math.floor(a * 0.9)))
        surface.DrawRect(x, y, LARGEUR, HAUTEUR)
        surface.SetDrawColor(Teinte(cFilet, actif and "GOLD" or "BORDER", a))
        surface.DrawRect(x, y, LARGEUR, FILET)
        surface.SetDrawColor(Teinte(cBord, "BORDER", a))
        surface.DrawOutlinedRect(x, y, LARGEUR, HAUTEUR, 2)

        -- jauge du temps restant, au pied du panneau
        local jy = y + HAUTEUR - JAUGE - 2
        surface.SetDrawColor(Teinte(cJaugeFond, "BORDER", math.floor(a * 0.6)))
        surface.DrawRect(x + 2, jy, LARGEUR - 4, JAUGE)
        if reste > 0 then
            surface.SetDrawColor(Teinte(cJauge, "GOLD", math.floor(a * 0.85)))
            surface.DrawRect(x + 2, jy, math.floor((LARGEUR - 4) * reste), JAUGE)
        end

        draw.SimpleText("DÉGÂTS", "ArkMannequin_Titre", 0, y + FILET + 6,
            Teinte(cTitre, actif and "GOLD" or "MUTED", math.floor(a * 0.9)), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(self._TotTxt, "ArkMannequin_Total", 0, y + FILET + 24 - BOND * flash,
            actif and Melange(cTotal, "TEXT", "GOLD", flash, a) or Teinte(cTotal, "MUTED", a),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(self._DpsTxt, "ArkMannequin_DPS", 0, -JAUGE - 10,
            Teinte(cDps, actif and "GOLD" or "MUTED", a), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    cam.End3D2D()
end


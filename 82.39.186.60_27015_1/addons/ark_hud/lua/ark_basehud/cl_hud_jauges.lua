-- oink.industries
-- lua source: addons/ark_hud/lua/ark_basehud/cl_hud_jauges.lua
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
--
-- LES JAUGES DU HUD : ce qu'une barre de PV ou de chakra montre en plus de
-- sa valeur.
--
--   le FANTOME : la part qu'on vient de perdre reste affichee derriere la
--     barre, tient un instant, puis se vide. On lit « combien ce coup m'a
--     pris » au lieu de voir la barre sauter.
--   le CHIFFRE QUI DEFILE : le nombre ne saute pas a sa nouvelle valeur, il y
--     court en 0,3 s (depart vif, arrivee douce).
--
-- Une jauge est une petite table creee UNE fois par barre, au chargement du
-- HUD ; rien n'est alloue par frame, et la chaine du chiffre n'est refaite
-- que quand le nombre affiche change.

if SERVER then return end

ARK_HUD_JAUGES = ARK_HUD_JAUGES or {}
local J = ARK_HUD_JAUGES

local TENUE    = 0.45   -- le fantome attend apres la derniere perte (s)
local VIDANGE  = 5      -- vitesse a laquelle il rejoint la barre ensuite
local DEFILE   = 0.30   -- duree de course du chiffre (s)

local mexp, mfloor = math.exp, math.floor

local Jauge = {}
Jauge.__index = Jauge

function J.Nouvelle()
    return setmetatable({
        fantome = nil,   -- fraction affichee par le fantome (0..1)
        brute   = nil,   -- derniere fraction reelle vue, pour reperer une perte
        perteA  = -100,  -- instant de la derniere perte

        cDepart = 0, cCible = nil, cT0 = 0,
        cAff = nil, cTexte = "",
    }, Jauge)
end

--- Fait avancer le fantome.
--   brute  : fraction REELLE (valeur / max), sert a reperer une perte
--   barre  : fraction affichee par la barre (lissee par le HUD)
-- Retourne la fraction du fantome et sa fraicheur (1 juste apres le coup,
-- 0 au bout d'une seconde) pour moduler son eclat.
function Jauge:Fantome(brute, barre, now, ft)
    if self.brute and brute < self.brute - 1e-4 then self.perteA = now end
    self.brute = brute

    local f = self.fantome
    if not f or barre >= f then
        -- Soin, regeneration, premier passage : le fantome suit, sans retard.
        f = barre
    elseif now - self.perteA > TENUE then
        f = f + (barre - f) * (1 - mexp(-VIDANGE * ft))
        if f - barre < 0.002 then f = barre end
    end
    self.fantome = f

    local fraicheur = 1 - (now - self.perteA)
    if fraicheur < 0 then fraicheur = 0 end
    return f, fraicheur
end

--- Le chiffre a afficher pour `valeur`, en chaine. Change de cible en cours
-- de course sans a-coup : on repart de ce qui est affiche.
function Jauge:Chiffre(valeur, now)
    valeur = mfloor((tonumber(valeur) or 0) + 0.5)
    if self.cCible == nil then
        -- Premier passage : on affiche la valeur, on ne court pas depuis 0.
        self.cCible, self.cDepart, self.cT0 = valeur, valeur, now - DEFILE
    elseif valeur ~= self.cCible then
        self.cDepart = self.cAff or self.cCible
        self.cCible = valeur
        self.cT0 = now
    end

    local t = (now - self.cT0) / DEFILE
    local aff
    if t >= 1 then
        aff = self.cCible
    else
        if t < 0 then t = 0 end
        local u = 1 - t
        aff = mfloor(self.cDepart + (self.cCible - self.cDepart) * (1 - u * u * u) + 0.5)
    end

    if aff ~= self.cAff then
        self.cAff = aff
        self.cTexte = tostring(aff)
    end
    return self.cTexte, aff
end

-- ── LE REFUS ───────────────────────────────────────────────────────────────
--
-- « Pas assez de chakra » ne s'ecrit plus dans le chat : la barre clignote
-- deux fois en rouge. Une intensite par nom de jauge, lue par le HUD.
local REFUS_DUREE = 0.6
local refusA = {}

function J.Refuser(nom)
    refusA[nom] = RealTime()
end

--- Intensite du refus en cours (0 a 1), deux pulsations.
function J.Refus(nom, now)
    local t0 = refusA[nom]
    if not t0 then return 0 end
    local k = (now - t0) / REFUS_DUREE
    if k >= 1 or k < 0 then
        refusA[nom] = nil
        return 0
    end
    local p = math.sin(k * math.pi * 2)
    return (1 - k * 0.6) * p * p
end

--- Le maximum en chaine (« /4500 »), refaite seulement quand il change.
function Jauge:TexteMax(valeur, prefixe)
    valeur = mfloor((tonumber(valeur) or 0) + 0.5)
    if valeur ~= self.mVal then
        self.mVal = valeur
        self.mTexte = (prefixe or "") .. valeur
    end
    return self.mTexte
end


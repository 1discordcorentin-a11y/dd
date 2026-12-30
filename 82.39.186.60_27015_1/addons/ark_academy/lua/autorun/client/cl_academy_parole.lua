-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_parole.lua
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
--  ARK_ACADEMY — LA PAROLE, CÔTÉ ÉCRAN
--
--  Deux choses à montrer, et elles ne s'adressent pas aux mêmes gens :
--
--    · À L'ÉLÈVE : « ton micro ne porte pas, lève la main ». Sans ça il parle
--      dans le vide et croit que son micro est cassé — c'est le premier bug
--      qu'un système de silence produit s'il ne se montre pas.
--    · À LA SALLE : qui a levé la main, et qui a la parole. L'instructeur doit
--      pouvoir animer sans garder les yeux sur son pupitre.
--
--  Tout est lu dans des variables répliquées déjà posées par le serveur : ce
--  fichier n'a aucun message réseau à lui.
-- ============================================================================

if SERVER then return end

local PORTEE   = 900        -- au-delà, on ne dessine plus rien (OPTIMISATION.md)
local PORTEE_2 = PORTEE * PORTEE

-- L'instructeur voit les mains de plus loin : c'est lui qui doit les attraper
-- depuis l'estrade, et une salle fait facilement trente mètres.
local PORTEE_PROF   = 1500
local PORTEE_PROF_2 = PORTEE_PROF * PORTEE_PROF

local COL_MAIN   = Color(238, 178, 62, 240)
local COL_PAROLE = Color(96, 214, 130, 240)
local COL_OMBRE  = Color(0, 0, 0, 200)
local COL_MUET   = Color(226, 84, 84, 235)
local COL_FOND   = Color(14, 16, 20, 170)
local COL_TOUCHE = Color(220, 226, 234, 230)

surface.CreateFont("ARK_Parole_Bulle", {
    font = "Poppins SemiBold", size = 22, weight = 600, antialias = true, extended = true,
})
surface.CreateFont("ARK_Parole_Touche", {
    font = "Poppins", size = 16, weight = 500, antialias = true, extended = true,
})
surface.CreateFont("ARK_Parole_HUD", {
    font = "Poppins", size = 19, weight = 500, antialias = true, extended = true,
})

-- ── Au-dessus des têtes ─────────────────────────────────────────────────────
--
--  Un seul hook, et il ne dessine QUE les joueurs concernés : la boucle sort
--  immédiatement sur le cas courant (personne ne demande la parole).

-- Réécrits sur place, jamais recréés : ce hook tourne PAR JOUEUR RENDU et par
-- image (OPTIMISATION.md §2).
local POS = Vector(0, 0, 0)
local ANG = Angle(0, 0, 90)

-- LA MAIN. Une silhouette blanche sur alpha, teintee a l'affichage : jaune
-- quand elle se leve, verte quand on a la parole. Livree par l'item Workshop 1,
-- comme toutes les images du serveur. « smooth » : elle est agrandie, les
-- bords doivent rester doux.
local MAT_MAIN = Material("slayn/arkaia/arkaia_academie/main_levee.png", "smooth")

-- La taille de la main dans le monde, et son flottement.
local MAIN_TAILLE = 18       -- unites monde, hauteur
local MAIN_FLOTTE = 3        -- amplitude du va-et-vient

hook.Add("PostPlayerDraw", "ARK_Academie_ParoleTete", function(ply)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    if not IsValid(ply) then return end

    -- La sortie du cas courant vient EN PREMIER : sur toute une carte, personne
    -- ne demande la parole, et ces deux lectures sont tout ce qu'on paie.
    local main   = ply:GetNWBool("Ark_Cours_Main", false)
    local parole = ply:GetNWBool("Ark_Cours_Parole", false)
    if not main and not parole then return end

    local lp = LocalPlayer()
    if not IsValid(lp) or ply == lp then return end

    -- L'instructeur voit plus loin, et voit en plus ce que E fera.
    local anime = lp:GetNWBool("Ark_Cours_Anime", false)
    local d2 = lp:GetPos():DistToSqr(ply:GetPos())
    if d2 > (anime and PORTEE_PROF_2 or PORTEE_2) then return end

    local tete = ply:LookupBone("ValveBiped.Bip01_Head1")
    local base = tete and ply:GetBonePosition(tete) or nil
    if base then
        POS:Set(base)
    else
        POS:Set(ply:GetPos())
        POS.z = POS.z + 64
    end

    -- Elle FLOTTE : un va-et-vient lent, decale par joueur pour que deux mains
    -- levees ne battent pas en mesure comme des automates.
    POS.z = POS.z + 16 + math.sin(RealTime() * 2.2 + ply:EntIndex()) * MAIN_FLOTTE

    ANG:Set(EyeAngles())
    ANG:RotateAroundAxis(ANG:Forward(), 90)
    ANG:RotateAroundAxis(ANG:Right(), 90)

    local col = parole and COL_PAROLE or COL_MAIN

    -- L'echelle : une unite monde = 10 pixels du repere, donc la main fait
    -- MAIN_TAILLE unites de haut quelle que soit la distance — c'est le monde
    -- qui la rapetisse de loin, comme un vrai bras.
    local ech = 0.1
    local hp  = MAIN_TAILLE / ech
    local wp  = hp

    cam.Start3D2D(POS, ANG, ech)
        -- l'ombre portee, un cran en bas a droite, puis la main
        surface.SetMaterial(MAT_MAIN)
        surface.SetDrawColor(0, 0, 0, 160)
        surface.DrawTexturedRect(-wp * 0.5 + 6, -hp + 6, wp, hp)
        surface.SetDrawColor(col.r, col.g, col.b, 255)
        surface.DrawTexturedRect(-wp * 0.5, -hp, wp, hp)

        -- Pour l'instructeur seul : ce que E fera, sous la main.
        if anime and main and not parole then
            draw.SimpleText("E  ·  donner la parole", "ARK_Parole_Bulle", 1, 15,
                COL_OMBRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText("E  ·  donner la parole", "ARK_Parole_Bulle", 0, 14,
                COL_TOUCHE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        elseif parole then
            draw.SimpleText("a la parole", "ARK_Parole_Bulle", 1, 15,
                COL_OMBRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText("a la parole", "ARK_Parole_Bulle", 0, 14,
                col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    cam.End3D2D()
end)

-- ── Ce que voit l'élève ─────────────────────────────────────────────────────

local pulse = 0

--- LE COMPTEUR DE MAINS, POUR CELUI QUI ANIME.
---
--- Une pastille en haut a droite, sous la boussole : elle n'existe que s'il y a
--- au moins une main. Un zero permanent a l'ecran, c'est du decor ; un chiffre
--- qui apparait, c'est une information.
local COL_COMPTE_FOND = Color(24, 20, 14, 215)

surface.CreateFont("ARK_Parole_Compteur", {
    font = "Chinese Rocks Rg", size = 34, weight = 700, antialias = true, extended = true,
})
surface.CreateFont("ARK_Parole_CompteurTxt", {
    font = "Poppins", size = 15, weight = 600, antialias = true, extended = true,
})

hook.Add("HUDPaint", "ARK_Academie_MainsLevees", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local n = lp:GetNWInt("Ark_Cours_MainsLevees", 0)
    if n <= 0 then return end

    local function S2(v) return math.floor(v * (ScrH() / 1080)) end

    local w, h = S2(190), S2(54)
    local x, y = ScrW() - w - S2(28), S2(96)

    -- Elle bat doucement : une main levee attend, et l'attente doit se voir
    -- sans clignoter agressivement.
    local bat = 0.82 + math.abs(math.sin(RealTime() * 2.2)) * 0.18

    draw.RoundedBox(S2(8), x, y, w, h, COL_COMPTE_FOND)
    surface.SetDrawColor(COL_MAIN.r, COL_MAIN.g, COL_MAIN.b, 235 * bat)
    surface.DrawRect(x, y, S2(4), h)

    draw.SimpleText(n, "ARK_Parole_Compteur", x + S2(30), y + h * 0.5,
        COL_MAIN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(n > 1 and "mains levees" or "main levee",
        "ARK_Parole_CompteurTxt", x + S2(56), y * 0 + y + h * 0.5 - S2(9),
        Color(226, 220, 208), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("E sur l'eleve pour lui donner la parole",
        "ARK_Parole_CompteurTxt", x + S2(56), y + h * 0.5 + S2(10),
        Color(150, 142, 130), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)

hook.Add("HUDPaint", "ARK_Academie_ParoleHUD", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local muet   = lp:GetNWBool("Ark_Cours_Muet", false)
    local parole = lp:GetNWBool("Ark_Cours_Parole", false)
    if not muet and not parole then return end

    local main = lp:GetNWBool("Ark_Cours_Main", false)

    local texte
    if parole then
        texte = "Vous avez la parole."
    elseif main then
        texte = "Main levee — attendez que l'instructeur vous donne la parole.  R  pour la baisser."
    else
        texte = "En cours : votre micro ne porte pas.  R  pour lever la main."
    end

    local col = parole and COL_PAROLE or (main and COL_MAIN or COL_MUET)

    -- La main levée respire : c'est ce qui distingue « j'attends » de « je suis
    -- coupé », sans une deuxième ligne de texte.
    pulse = main and (pulse + FrameTime() * 3) or 0
    local a = main and (200 + math.sin(pulse) * 55) or 235

    surface.SetFont("ARK_Parole_HUD")
    local tw, th = surface.GetTextSize(texte)

    local x, y = ScrW() * 0.5, ScrH() * 0.86
    surface.SetDrawColor(COL_FOND)
    surface.DrawRect(x - tw * 0.5 - 16, y - th * 0.5 - 8, tw + 32, th + 16)

    surface.SetDrawColor(col.r, col.g, col.b, a)
    surface.DrawRect(x - tw * 0.5 - 16, y + th * 0.5 + 6, tw + 32, 2)

    draw.SimpleText(texte, "ARK_Parole_HUD", x + 1, y + 1, COL_OMBRE,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(texte, "ARK_Parole_HUD", x, y, col,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)


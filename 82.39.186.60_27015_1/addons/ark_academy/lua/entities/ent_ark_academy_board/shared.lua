-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_board/shared.lua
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

ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Tableau (academie)"
ENT.Author    = "Arkaia"
ENT.Category  = "Arkaïa - Académie"
ENT.Spawnable = true
ENT.AdminOnly = true    -- et, en plus, filtre par ARK_ACADEMY.PeutPoser cote serveur

--- Tout l'etat du tableau est REPLIQUE : la diapositive affichee, la taille de
--- la surface, et qui tient le tableau. Aucun message reseau n'est necessaire
--- pour dessiner — un joueur qui arrive en cours de route voit deja le bon
--- contenu.
function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Diapo")       -- URL de l'image affichee ("" = tableau vide)
    self:NetworkVar("String", 1, "Titre")       -- intitule du cours
    self:NetworkVar("Int",    0, "Page")        -- rang de la diapo, pour l'affichage
    self:NetworkVar("Int",    1, "Total")
    self:NetworkVar("Float",  0, "Largeur")
    self:NetworkVar("Float",  1, "Hauteur")
    self:NetworkVar("Entity", 0, "Instructeur") -- qui anime, nil = tableau libre

    --- LES ELEVES PEUVENT-ILS DESSINER ? L'instructeur l'ouvre et le ferme
    --- depuis son pupitre. Replique : c'est le tableau lui-meme qui dit a un
    --- eleve, de pres, si E l'amenera a la planche.
    self:NetworkVar("Bool", 0, "DessinLibre")

    --- LA VERSION DU DESSIN. Un client ne peut pas savoir qu'il a raté un trait
    --- (trop loin au moment de l'envoi, ou plus ancien évincé quand la feuille
    --- est pleine). Ce compteur, incrémenté à chaque changement, lui donne ce
    --- signal : dès qu'il diverge de ce qu'il connaît, il redemande l'état
    --- complet. Une seule mécanique pour l'arrivée en cours de route, l'éviction
    --- et le retour à portée.
    self:NetworkVar("Int", 2, "TraitsVersion")
end

--- Dimensions utiles, bornees. Un tableau a zero de cote ne se voit pas et ne
--- se corrige plus : on garde un minimum.
function ENT:Dimensions()
    local B = ARK_ACADEMY and ARK_ACADEMY.Board
    local mini = B and B.MIN_TAILLE or 16
    -- borne absolue (taille cinéma) : qui peut aller jusque-là se décide au réglage (B.MaxPour)
    local maxi = B and (B.MAX_TAILLE_CINEMA or B.MAX_TAILLE) or 260
    return math.Clamp(self:GetLargeur(), mini, maxi),
           math.Clamp(self:GetHauteur(), mini, maxi)
end


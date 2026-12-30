-- oink.industries
-- lua source: addons/ark_accueil/lua/autorun/sh_ark_accueil.lua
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

-- L'accueil des nouveaux : chargement.
--   sh_accueil.lua          reglages, etapes, codes reseau
--   sv_accueil.lua          etat par personnage, etapes, recompense, `!tuto`
--   sv_accueil_guide.lua    le guide : lien, preuve de l'aide, gains, journal
--   cl_accueil.lua          etat recu, depart des temps du parcours
--   cl_accueil_arrivee.lua  la cinematique d'arrivee
--   cl_accueil_menus.lua    les bulles sur F4, F3, I
--   cl_accueil_suivi.lua    le losange dans le monde et la liste en bas a droite
--   cl_accueil_guide.lua    l'invitation, le suivi du formateur, le merci
--   cl_accueil_formateur.lua le choix du formateur (E sur son eleve)
--   sv_accueil_parcours.lua le parcours modifie par le staff (fichier, envoi)
--   cl_accueil_parcours.lua son editeur (/reperes › Accueil des nouveaux)

local DOSSIER = "ark_accueil/"

if SERVER then
    AddCSLuaFile(DOSSIER .. "sh_accueil.lua")
    AddCSLuaFile(DOSSIER .. "cl_accueil.lua")
    AddCSLuaFile(DOSSIER .. "cl_accueil_arrivee.lua")
    AddCSLuaFile(DOSSIER .. "cl_accueil_menus.lua")
    AddCSLuaFile(DOSSIER .. "cl_accueil_suivi.lua")
    AddCSLuaFile(DOSSIER .. "cl_accueil_guide.lua")
    AddCSLuaFile(DOSSIER .. "cl_accueil_formateur.lua")
    AddCSLuaFile(DOSSIER .. "cl_accueil_parcours.lua")
end

include(DOSSIER .. "sh_accueil.lua")

if SERVER then
    include(DOSSIER .. "sv_accueil.lua")
    include(DOSSIER .. "sv_accueil_guide.lua")
    include(DOSSIER .. "sv_accueil_formations.lua")
    include(DOSSIER .. "sv_accueil_parcours.lua")
else
    include(DOSSIER .. "cl_accueil.lua")
    include(DOSSIER .. "cl_accueil_arrivee.lua")
    include(DOSSIER .. "cl_accueil_menus.lua")
    include(DOSSIER .. "cl_accueil_suivi.lua")
    include(DOSSIER .. "cl_accueil_guide.lua")
    include(DOSSIER .. "cl_accueil_formateur.lua")
    include(DOSSIER .. "cl_accueil_parcours.lua")
end


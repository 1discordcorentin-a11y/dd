-- oink.industries
-- lua source: addons/ark_creator/lua/autorun/ark_creator_init.lua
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

--  Chargement du créateur de personnage.
--
--  Le catalogue est PARTAGÉ : l'écran s'en sert pour connaître ses crans
--  sans un aller-retour réseau, le serveur pour retraduire les index. Il
--  n'y a rien de secret dedans — ce sont les mêmes chemins que la whitelist
--  d'ark_characters, déjà présente côté client.
--
--  Le fichier serveur, lui, n'est pas ici : il vit dans lua/autorun/server/,
--  pour être lu APRÈS le vrai antispam (voir son en-tête).
-- ───────────────────────────────────────────────────────────────

if SERVER then
    AddCSLuaFile("ark_creator/sh_creator_catalog.lua")
    AddCSLuaFile("ark_creator/sh_creator_marques.lua")
    AddCSLuaFile("ark_creator/cl_creator_marques.lua")
    AddCSLuaFile("ark_creator/sh_creator_yeux.lua")
    AddCSLuaFile("ark_creator/cl_creator_yeux.lua")
    AddCSLuaFile("ark_creator/sh_creator_corps_marques.lua")
    AddCSLuaFile("ark_creator/cl_creator_corps_marques.lua")
    AddCSLuaFile("ark_creator/cl_creator_corps_page.lua")
    AddCSLuaFile("ark_creator/cl_creator_pilosite.lua")
    AddCSLuaFile("ark_creator/cl_creator_ui.lua")
    include("ark_creator/sh_creator_catalog.lua")
    include("ark_creator/sh_creator_marques.lua")
    include("ark_creator/sh_creator_yeux.lua")
    include("ark_creator/sh_creator_corps_marques.lua")
else
    include("ark_creator/sh_creator_catalog.lua")
    include("ark_creator/sh_creator_marques.lua")
    include("ark_creator/cl_creator_marques.lua")
    include("ark_creator/sh_creator_yeux.lua")
    include("ark_creator/cl_creator_yeux.lua")
    include("ark_creator/sh_creator_corps_marques.lua")
    include("ark_creator/cl_creator_corps_marques.lua")
    include("ark_creator/cl_creator_corps_page.lua")    -- avant l'ecran, qui la branche
    include("ark_creator/cl_creator_pilosite.lua")     -- avant l'ecran, qui l'appelle
    include("ark_creator/cl_creator_ui.lua")
end


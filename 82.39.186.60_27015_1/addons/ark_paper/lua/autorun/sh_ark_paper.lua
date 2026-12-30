-- oink.industries
-- lua source: addons/ark_paper/lua/autorun/sh_ark_paper.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2028 Arkaïa
-- Hébergé par arkaia-community.com
-- Tous droits réservés. Toute reproduction, distribution ou
-- modification de ce code est strictement interdite sans une
-- autorisation par Slayn écrite préalable.
-- ───────────────────────────────────────────────────────────────
--
--  ARK PAPER — notes lisibles posées par les superadmins (RP / events)
--
--  Un superadmin crée des papiers (models/props_c17/paper01.mdl) qu'il
--  pose dans le monde. N'importe quel joueur peut appuyer sur E pour
--  les lire : fade noir, image de fond + son, puis le texte s'affiche.
--  Les notes sont statiques (ne bougent pas) et persistent au restart.
-- ───────────────────────────────────────────────────────────────

ARK_PAPER = ARK_PAPER or {}

ARK_PAPER.Model    = "models/arkaia/slayn/687/books/book iii/book1/book1.mdl"
ARK_PAPER.Material = "ark_paper/paper.png"   -- materials/ark_paper/paper.png
ARK_PAPER.Sound    = "ark_paper.wav"         -- sound/ark_paper.wav
ARK_PAPER.UseRange = 130                      -- distance d'affichage du "[E] Lire"
ARK_PAPER.MaxLen   = 4000                     -- longueur max d'une note

if SERVER then
    util.AddNetworkString("ArkPaper_Open")    -- serveur -> client : ouvre la lecture
    util.AddNetworkString("ArkPaper_Create")  -- client  -> serveur : crée une note
    util.AddNetworkString("ArkPaper_OpenCreator") -- serveur -> client : ouvre l'UI de création
end


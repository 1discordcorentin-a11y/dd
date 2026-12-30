-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_livre/shared.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- Le Livre de l'Académie, posé sur une table : E l'ouvre (arbitré avec les
-- autres meubles par ARK_ACADEMY.MeubleVise, côté serveur).

ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Livre de l'Academie"
ENT.Author    = "Arkaia"
ENT.Category  = "Arkaïa - Académie"
ENT.Spawnable = true
ENT.AdminOnly = true    -- et, en plus, filtre par ARK_ACADEMY.PeutPoser cote serveur

-- Premier modèle présent sur le serveur (items Workshop) : un livre relié.
ENT.MODELES = {
    "models/arkaia/slayn/687/books/book iii/book1/book1.mdl",
    "models/arkaia/slayn/15/naruto_accessories/book_make.mdl",
    "models/props_lab/binderblue.mdl",
}


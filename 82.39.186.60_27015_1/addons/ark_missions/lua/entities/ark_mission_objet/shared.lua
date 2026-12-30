-- oink.industries
-- lua source: addons/ark_missions/lua/entities/ark_mission_objet/shared.lua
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

-- L'OBJET D'UNE MISSION DE TERRAIN : colis, caisse de cargaison…
--
-- UNE SEULE ENTITE POUR TOUTE SA VIE. Posee dans le monde, puis portee sur le
-- dos, lachee a la mort, reprise, livree. Portee, le serveur l'attache au
-- joueur (elle le suit et part avec lui aux clients) ; chaque client la dessine
-- sur l'os du haut de son dos (cl_init.lua).

ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Objet de mission"
ENT.Author    = "Arkaïa"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Genre")      -- cle de ARK_MISSIONS.OBJETS
    self:NetworkVar("Entity", 0, "Proprio")    -- seul joueur qui peut le prendre
    self:NetworkVar("Bool", 0, "Porte")        -- sur le dos de son proprietaire
end


-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_dome_barriere/shared.lua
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

-- base_anim obligatoire : avec base_entity, DrawModel() n'affiche rien.
ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Dome de Barriere"
ENT.Spawnable = false

-- TRANSLUCIDE, ET RIEN D'AUTRE. Ne pas remettre RENDERGROUP_BOTH.
--
-- Le materiau du modele (spherejutsu2.vmt) declare "$translucent 1" et
-- "$additive 1" : sa place est dans la passe translucide, apres le monde opaque.
-- La version RENDERGROUP_BOTH + garde de frame etait invisible bien que le rendu
-- soit appele (2227 fois, mesure) : Draw peut etre invoque d'abord dans un
-- sous-rendu (passe d'ombres, reflet d'eau, camera), le garde y consommait la
-- frame, et la vue principale ne dessinait plus rien. Une seule passe, aucun
-- garde : plus rien ne peut confisquer le rendu.
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

-- Parametres de croissance repliqués UNE SEULE FOIS a la creation. Le client
-- calcule ensuite l'echelle a chaque frame a partir de son horloge : c'est ce qui
-- rend le grossissement fluide.
-- Avant, le serveur poussait l'echelle pas par pas via SetModelScale : chaque pas
-- devait etre replique, et la replication de l'echelle est throttlee — le client
-- ne recevait qu'une fraction des pas et voyait le dome sauter d'un coup.
function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "StartScale")
    self:NetworkVar("Float", 1, "EndScale")
    self:NetworkVar("Float", 2, "GrowDuration")
    self:NetworkVar("Float", 3, "GrowStartTime")
    self:NetworkVar("Float", 4, "GrowEase")

    -- Opacite 0..1, appliquee cote client par render.SetBlend et NON par
    -- SetColor. Raison : un alpha < 255 sur l'entite fait reclasser celle-ci en
    -- translucide par le moteur, avec les surprises de rendu qui vont avec
    -- (et il faut $vertexalpha dans le .vmt pour qu'il soit seulement pris en
    -- compte). En restant a couleur pleine cote entite, le moteur la traite
    -- toujours de la meme facon et la transparence devient purement visuelle.
    self:NetworkVar("Float", 5, "Opacity")
end


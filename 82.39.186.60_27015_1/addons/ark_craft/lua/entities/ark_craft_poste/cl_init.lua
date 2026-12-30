-- oink.industries
-- lua source: addons/ark_craft/lua/entities/ark_craft_poste/cl_init.lua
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

include("shared.lua")

function ENT:Draw()
    self:DrawModel()
end

-- ── L'ÉTIQUETTE ────────────────────────────────────────────────────────────
--
--  Par `ARK_LABEL3D`, la bibliothèque d'étiquettes du serveur — la même qui
--  annonce les coffres, les lits d'hôpital et les objets au sol. Nom, ligne de
--  contexte, badge de touche : un poste de travail se lit désormais comme tout
--  le reste du monde.
--
--  CE QU'ELLE REMPLACE, ET POURQUOI C'ÉTAIT MOINS BIEN. Un `cam.Start3D2D`
--  maison dans `DrawTranslucent` dessinait un nom et un « E » à distance fixe.
--  Il ignorait tout ce que la bibliothèque sait faire : le fondu de bord de
--  portée, le cull de l'hémisphère arrière, le plafond d'étiquettes à l'écran,
--  et surtout L'ARBITRAGE DU BADGE — entre deux choses utilisables, le « E »
--  doit aller à celle qu'on REGARDE, pas à chacune. Trois postes côte à côte,
--  c'était trois « E » et aucun moyen de savoir lequel répondrait.
--
--  L'inscription se fait par CLASSE CONCRÈTE : la bibliothèque tient elle-même
--  la liste des entités proches, rafraîchie cinq fois par seconde. Ce fichier
--  ne balaie plus rien.

local PRIORITE = 115    -- entre le coffre (100) et le tableau d'académie (120)
local PORTEE   = 220

--- Ce que l'étiquette dit d'un poste. Rend `false` pour ne rien afficher.
local function Remplir(ent, o)
    o.titre = ent.ArkLabel or "Poste de travail"

    local poste = ent.ArkPoste
    if not poste then return true end

    -- LA LIGNE DE CONTEXTE RÉPOND À LA QUESTION QU'ON SE POSE EN ARRIVANT :
    -- est-ce que je peux travailler ici ? Le serveur refuse une fabrication
    -- hors métier — autant le dire avant le clic plutôt qu'après.
    if not ARK_CRAFT or not ARK_CRAFT.MetierConnu or not ARK_CRAFT.MetierConnu() then
        o.sous = nil
    elseif not ARK_CRAFT.Metier() then
        o.sous = "Choisis ta voie"
    elseif ARK_CRAFT.PeutTravailler(poste) then
        o.sous = "Ton métier"
    else
        o.sous = "Ce n'est pas ton métier"
        o.colSous = Color(200, 120, 100)
    end

    o.touche = "E"
    o.verbe  = "Ouvrir"
    return true
end

--- L'inscription, en DOUBLE FILET — le motif de tout le dépôt.
---
--- `InitPostEntity` ne part QU'UNE FOIS, à l'entrée en jeu. Un fichier
--- d'entité, lui, arrive chez le client APRÈS : téléchargé avec le reste,
--- ou rechargé à chaud pendant une session. Le hook seul ne se déclenche
--- alors jamais, et l'étiquette n'existe pas — c'est exactement ce qui est
--- arrivé ici, et le HUD central prenait le relais.
---
--- On tente donc les deux : le hook pour l'entrée en jeu normale, et
--- l'appel immédiat si la bibliothèque est déjà là. `RegisterEntityClass`
--- REMPLACE une couche de même nom, donc le double appel est sans danger.
local function Inscrire()
    if not ARK_LABEL3D then return end

    for _, classe in ipairs({ "ark_craft_atelier", "ark_craft_forge",
                              "ark_craft_alambic" }) do
        ARK_LABEL3D.RegisterEntityClass(classe, PRIORITE, PORTEE, Remplir)
    end
end

hook.Add("InitPostEntity", "ARK_Craft_PosteLabels", Inscrire)
if ARK_LABEL3D then Inscrire() end


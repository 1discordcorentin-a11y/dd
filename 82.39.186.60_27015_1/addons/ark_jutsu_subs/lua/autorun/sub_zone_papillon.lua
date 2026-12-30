-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_zone_papillon.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

--[[ ZONE PAPILLON : JARDIN DE SOIN (sub_zone_papillon, technique personnalisee, ticket #122, 22/12/2026)
  1. SIGNES, puis le jardin s'ouvre sous le lanceur et n'en bouge plus (entite ent_ark_zone_papillon, une par jardin).
  2. MONTEE (`t_annonce` + `t_montee` s) : herbe, cerisiers, ronces, nuee. Aucun effet de jeu. Un controle subi par le
     lanceur pendant ce temps fait faner le jardin.
  3. TENUE (`duration` s), un passage du serveur toutes les `pas` s :
     - allies (escouade partout, village hors terrain d'entrainement) : vitesse ; une fois par seconde, PV et chakra ;
     - adversaires : ralentissement et poison ;
     - BUTINAGE : chaque adversaire empoisonne augmente les soins de `zp_butinage` (`zp_butinage_max` au plus).
     Un joueur ne recoit les soins que d'un jardin a la fois.
  4. Un Katon lance par un adversaire vers le jardin le fait bruler : le temps restant est divise par deux, une fois.
Nombres : SUB_JUTSU_TREE (panel, cles zp_*). Rendu : subjutsu/cl_zone_papillon.lua. ]]
ARK_ZPAPILLON = ARK_ZPAPILLON or {}
local Z = ARK_ZPAPILLON
local JID = "sub_zone_papillon"
Z.JID = JID
Z.CLASSE = "ent_ark_zone_papillon"
Z.NET = "ArkZonePapillon"
Z.MAX_LISTE = 40        -- corps ecrits dans un message (allies soignes + adversaires empoisonnes)
-- choregraphie, lue par le serveur et par le rendu
Z.T_ANNONCE = 0.9       -- les papillons sortent des mains, un rond d'herbe s'ouvre (s)
Z.T_MONTEE = 2.0        -- la vague d'herbe court jusqu'au bord, les cerisiers poussent (s)
Z.T_RETOMBEE = 2.6      -- l'herbe rentre, la nuee repart vers le ciel (s)

local function Num(v, d)
    v = tonumber(v)
    if v == nil or v ~= v then return d end
    return v
end
Z.Num = Num

if CLIENT then
    include("subjutsu/cl_zone_papillon.lua")
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_zone_papillon.lua")
-- la logique de jeu reste au serveur : jamais envoyee aux joueurs
include("ark_sv_blocs/autorun/sub_zone_papillon.lua")(Z, JID, Num)


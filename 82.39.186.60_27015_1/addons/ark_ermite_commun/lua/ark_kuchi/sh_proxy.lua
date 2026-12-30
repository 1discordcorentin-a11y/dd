-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/ark_kuchi/sh_proxy.lua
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

local E = ARK_KUCHI

E.NET_ETAT    = "ArkKuchi_Etat"
E.NET_REPRISE = "ArkKuchi_Reprise"

E.PROXY_FONDU_ENTREE = 0.15
E.PROXY_FONDU_SORTIE = 0.25
E.GREFFES_MAX = 4

if SERVER then
    util.AddNetworkString(E.NET_ETAT)
    util.AddNetworkString(E.NET_REPRISE)
end


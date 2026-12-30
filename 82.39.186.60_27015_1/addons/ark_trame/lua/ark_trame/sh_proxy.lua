-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/sh_proxy.lua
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

local E = ARK_MATATABI

E.NET_ETAT    = "ArkMatatabi_Etat"
E.NET_REPRISE = "ArkMatatabi_Reprise"

E.PROXY_FONDU_ENTREE = 0.15
E.PROXY_FONDU_SORTIE = 0.25

E.PROXY_TENIR_FIN = E.PROXY_TENIR_FIN or {}
E.GREFFES_MAX = 4

if SERVER then
    util.AddNetworkString(E.NET_ETAT)
    util.AddNetworkString(E.NET_REPRISE)
end


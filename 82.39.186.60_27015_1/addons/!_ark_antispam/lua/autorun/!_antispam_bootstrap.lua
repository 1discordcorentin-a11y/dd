-- oink.industries
-- lua source: addons/!_ark_antispam/lua/autorun/!_antispam_bootstrap.lua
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

if CLIENT then return end

ARK_NET_ANTISPAM = ARK_NET_ANTISPAM or {}

-- LA TABLE DES CADENCES EXISTE DES MAINTENANT.
--
-- Des addons declarent la cadence de leurs messages depuis `lua/autorun/`, donc
-- AVANT le vrai module (`ark_core/lua/autorun/server/`, charge apres). Sans table,
-- leur declaration sautait en silence. Le vrai module la complete, il ne la
-- remplace pas.
ARK_NET_ANTISPAM.SENSITIVE_MESSAGES = ARK_NET_ANTISPAM.SENSITIVE_MESSAGES or {}

-- CE QUI S'INSCRIT AVANT LE VRAI FILET EST RETENU POUR ETRE REPRIS.
--
-- Tout ce qui s'enregistre depuis `lua/autorun/` (ark_core compris) passe par ce
-- repli, qui n'est qu'un `net.Receive` nu. On garde le couple (nom, rappel) : le
-- vrai module le reinscrit derriere le filet des qu'il est charge.
ARK_NET_ANTISPAM.A_REPRENDRE = ARK_NET_ANTISPAM.A_REPRENDRE or {}

if not ARK_NET_ANTISPAM.Receive then
    ARK_NET_ANTISPAM.Receive = function(messageName, callback)
        -- Le vrai filet est deja la : un addon qui a garde une reference a ce
        -- repli (local R = ARK_NET_ANTISPAM.Receive) passe quand meme par lui.
        local reel = ARK_NET_ANTISPAM._Reel
        if reel then return reel(messageName, callback) end

        net.Receive(messageName, callback)

        -- On retient aussi ce que `net.Receivers` a VRAIMENT garde : un
        -- `net.Receive` deja surcharge (mesure du lag, `!!!_sh_lag_earlywrap`)
        -- y range sa propre enveloppe, jamais le rappel lui-meme.
        local r = ARK_NET_ANTISPAM.A_REPRENDRE
        r[#r + 1] = {
            nom = messageName, rappel = callback,
            stocke = net.Receivers and net.Receivers[string.lower(messageName)],
        }
    end
end

print("[ARKAIA SECURITY] Antispam bootstrap loaded (fallback active)")


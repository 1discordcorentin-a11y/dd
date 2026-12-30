-- oink.industries
-- lua source: addons/ark_missive/lua/ark_missive/sh_missive_net.lua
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

Missive = Missive or {}

-- Taille de la reponse bornee : 100 missives par vue (les plus recentes), et
-- un corps coupe a 2000 caracteres, la limite d'envoi. A 200 lignes de 4 Ko par
-- vue, une seule reponse pesait plus d'un mega-octet a serialiser et
-- compresser sur le fil principal du serveur.
local MAX_INBOX_ROWS  = 100
local MAX_SUBJECT_LEN = 200
local MAX_MESSAGE_LEN = 2000

-- Clamp des lignes d'inbox (bornes taille) AVANT envoi. Le transport passe
-- desormais par ARK_BIGNET (compress + chunk + drain) : plus de serialisation
-- manuelle ici, sinon double-compression.
function Missive.ClampInbox(rows)
    rows = rows or {}

    if #rows > MAX_INBOX_ROWS then
        local trimmed = {}
        for i = 1, MAX_INBOX_ROWS do trimmed[i] = rows[i] end
        rows = trimmed
    end

    for _, r in ipairs(rows) do
        if r.subject and #r.subject > MAX_SUBJECT_LEN then
            r.subject = string.sub(r.subject, 1, MAX_SUBJECT_LEN)
        end
        if r.message and #r.message > MAX_MESSAGE_LEN then
            r.message = string.sub(r.message, 1, MAX_MESSAGE_LEN)
        end
    end

    return rows
end


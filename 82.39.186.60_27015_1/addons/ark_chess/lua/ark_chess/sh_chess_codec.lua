-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/sh_chess_codec.lua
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

-- Codage partagé du plateau pour le réseau : 64 cases, 4 bits par case (32 octets).
-- Chaîne de plateau : 64 caractères, a1 d'abord, ".PNBRQK" blancs en majuscules, noirs en minuscules.

ArkChess = ArkChess or {}

local CHAR_CODE = {
    ["."] = 0, P = 1, N = 2, B = 3, R = 4, Q = 5, K = 6, p = 9, n = 10, b = 11, r = 12, q = 13, k = 14,
}
local CODE_CHAR = {}
for c, code in pairs(CHAR_CODE) do CODE_CHAR[code] = c end
ArkChess.CHAR_CODE, ArkChess.CODE_CHAR = CHAR_CODE, CODE_CHAR

-- chaîne de 64 caractères -> 32 octets (case 2i dans les 4 bits bas, case 2i+1 dans les 4 bits hauts)
function ArkChess.PackBoard(str)
    local out = {}
    for i = 0, 31 do
        local a = CHAR_CODE[string.sub(str, 2 * i + 1, 2 * i + 1)] or 0
        local b = CHAR_CODE[string.sub(str, 2 * i + 2, 2 * i + 2)] or 0
        out[i + 1] = string.char(a + b * 16)
    end
    return table.concat(out)
end

-- 32 octets -> chaîne de 64 caractères
function ArkChess.UnpackBoard(data)
    local out = {}
    for i = 0, 31 do
        local byte = string.byte(data, i + 1) or 0
        out[2 * i + 1] = CODE_CHAR[byte % 16] or "."
        out[2 * i + 2] = CODE_CHAR[math.floor(byte / 16)] or "."
    end
    return table.concat(out)
end

-- Nom d'affichage d'un joueur : nom du personnage si le serveur le fournit, sinon le pseudo.
function ArkChess.DisplayName(ply)
    if not IsValid(ply) then return "?" end
    local n = ply.GetNWString and ply:GetNWString("CharacterName", "") or ""
    -- Jamais le pseudo Steam (information hors RP, et nom libre : 08/11/2026).
    if n == nil or n == "" then n = "?" end
    return n
end


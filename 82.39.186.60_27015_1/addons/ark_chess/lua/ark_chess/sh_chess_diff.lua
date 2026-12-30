-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/sh_chess_diff.lua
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

-- Comparaison de deux positions (chaînes de 64 caractères : a1 = 1 ... h8 = 64, majuscule = blanc, minuscule = noir,
-- « . » = case vide) pour animer le décor : qui se déplace, qui est pris, qui est promu.
-- Fonctions PURES (aucune API du jeu) : testées hors du jeu sur des milliers de coups.

ArkChess = ArkChess or {}

local D = ArkChess.Diff or {}
ArkChess.Diff = D

D.START = "RNBQKBNRPPPPPPPP" .. string.rep(".", 32) .. "pppppppprnbqkbnr"

local sub, upper, floor = string.sub, string.upper, math.floor

local function isWhite(ch) return ch ~= "." and ch == upper(ch) end
D.IsWhite = isWhite

-- Plan de passage de la position « old » à la position « new ».
--   moves    : { from, to, ch, promo } : la pièce « ch » va de « from » à « to » (promo = nouveau caractère si promotion)
--   captured : { sq, ch }              : pièces disparues (prises) ; sq = case où elles se trouvaient
--   appear   : { sq, ch }              : pièces nouvelles sans origine (positions de départ, retour d'une revanche)
function D.Plan(old, new)
    local removed, added = {}, {}
    for sq = 0, 63 do
        local a, b = sub(old, sq + 1, sq + 1), sub(new, sq + 1, sq + 1)
        if a ~= b then
            if a ~= "." then removed[#removed + 1] = { sq = sq, ch = a } end
            if b ~= "." then added[#added + 1] = { sq = sq, ch = b } end
        end
    end
    -- 1. la même pièce change de case
    for _, a in ipairs(added) do
        for _, r in ipairs(removed) do
            if not r.used and r.ch == a.ch then
                r.used = true
                a.src = r
                break
            end
        end
    end
    -- 2. promotion : une pièce nouvelle (pas un pion) sur la dernière rangée remplace un pion de sa couleur qui a disparu
    --    de l'avant-dernière rangée (en colonne voisine ou identique)
    for _, a in ipairs(added) do
        if not a.src and upper(a.ch) ~= "P" then
            local white = isWhite(a.ch)
            local rank, file = floor(a.sq / 8), a.sq % 8
            if rank == (white and 7 or 0) then
                local pawn = white and "P" or "p"
                for _, r in ipairs(removed) do
                    if not r.used and r.ch == pawn and floor(r.sq / 8) == (white and 6 or 1) and math.abs(r.sq % 8 - file) <= 1 then
                        r.used = true
                        a.src = r
                        a.promo = true
                        break
                    end
                end
            end
        end
    end
    local plan = { moves = {}, captured = {}, appear = {} }
    for _, a in ipairs(added) do
        if a.src then
            plan.moves[#plan.moves + 1] = { from = a.src.sq, to = a.sq, ch = a.src.ch, promo = a.promo and a.ch or nil }
        else
            plan.appear[#plan.appear + 1] = { sq = a.sq, ch = a.ch }
        end
    end
    for _, r in ipairs(removed) do
        if not r.used then plan.captured[#plan.captured + 1] = { sq = r.sq, ch = r.ch } end
    end
    return plan
end

-- Pièces prises, déduites du matériel restant (positions rejointes en cours de partie : on ne connaît pas l'histoire).
-- Renvoie { white = { "P", "P", "N", ... }, black = { "p", ... } } : pièces BLANCHES prises et pièces NOIRES prises.
-- Les pièces promues ne comptent pas comme prises ; si une pièce promue a été prise, la déduction peut ranger un pion
-- à sa place (affichage seulement : la partie ne dépend jamais de ce calcul).
local START_COUNT = { P = 8, N = 2, B = 2, R = 2, Q = 1 }
local ORDER = { "P", "N", "B", "R", "Q" }

function D.CapturedFromMaterial(board)
    local out = { white = {}, black = {} }
    for _, white in ipairs({ true, false }) do
        local cnt = { P = 0, N = 0, B = 0, R = 0, Q = 0, K = 0 }
        for i = 1, #board do
            local ch = sub(board, i, i)
            if ch ~= "." and isWhite(ch) == white then
                local up = upper(ch)
                cnt[up] = (cnt[up] or 0) + 1
            end
        end
        local promoted = 0
        for _, t in ipairs({ "N", "B", "R", "Q" }) do promoted = promoted + math.max(0, cnt[t] - START_COUNT[t]) end
        local list = white and out.white or out.black
        for _, t in ipairs(ORDER) do
            local missing = START_COUNT[t] - cnt[t]
            if t == "P" then missing = missing - promoted end
            for _ = 1, math.max(0, missing) do list[#list + 1] = white and t or string.lower(t) end
        end
        while #list > 15 do list[#list] = nil end
    end
    return out
end

-- Siège du propriétaire d'une pièce, et siège du joueur qui la prendrait (blancs au siège « whiteSeat », 1 ou 2)
function D.OwnerSeat(ch, whiteSeat)
    if isWhite(ch) then return whiteSeat end
    return 3 - whiteSeat
end

function D.CapturerSeat(ch, whiteSeat)
    return 3 - D.OwnerSeat(ch, whiteSeat)
end

return D


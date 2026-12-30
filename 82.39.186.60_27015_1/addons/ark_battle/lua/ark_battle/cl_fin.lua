-- oink.industries
-- lua source: addons/ark_battle/lua/ark_battle/cl_fin.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LA FIN : le village vainqueur, le champion et ses plus belles cartes, les premiers de chaque camp, et ma partie.
-- Tout est mesuré à l'arrivée du message ; le dessin ne fait que poser.

if not CLIENT then return end

local BN = ARK_BATTLE
local C, COL, PH = BN.C, BN.COULEUR, BN.PHASE
local function S(v) return ARK_UI.S(v) end
local F

local function Largeur(t, police) surface.SetFont(police) return surface.GetTextSize(t) end

net.Receive(BN.NET.FIN, function()
    F = { t = RealTime(), gagnant = net.ReadUInt(2), score = { net.ReadUInt(10), net.ReadUInt(10) }, podium = { {}, {} }, cartes = {} }
    for v = 1, 2 do
        for k = 1, net.ReadUInt(2) do F.podium[v][k] = { nom = BN.NomDe(net.ReadUInt(8)), niv = net.ReadUInt(7), elims = net.ReadUInt(10) } end
    end
    F.champion, F.champNiv = BN.NomDe(net.ReadUInt(8)), net.ReadUInt(7)
    for k = 1, net.ReadUInt(2) do F.cartes[k] = { BN.Cartes[net.ReadUInt(7)] } end
    F.niv, F.elims, F.aides, F.morts, F.serie, F.rang = net.ReadUInt(7), net.ReadUInt(10), net.ReadUInt(10), net.ReadUInt(10), net.ReadUInt(7), net.ReadUInt(7)
    if #F.cartes > 0 then F.pl = BN.Planche("fin", F.cartes, S(148)) end
    -- les textes, mesurés une fois
    F.fT, F.fP, F.fC, F.fV = BN.Police("n", 40), BN.Police("t", 14), BN.Police("n", 16), BN.Police("n", 26)
    F.entete = BN.Espace(BN.Majuscules(BN.NOM), BN.Police("g", 12), S(2))
    F.titre = BN.Majuscules(F.gagnant == 0 and "Égalité" or (BN.VILLAGES[F.gagnant] .. " l'emporte"))
    F.points = F.score[1] .. " – " .. F.score[2]
    F.wPoints = Largeur(F.points, F.fT)
    F.lChamp = BN.Espace("CHAMPION", BN.Police("g", 12), S(2))
    F.fNom = BN.Police("n", 24)
    F.lv = "niveau " .. F.champNiv
    F.wLv = Largeur(F.lv, F.fC)
    F.villages = {}
    for v = 1, 2 do
        F.villages[v] = BN.Espace(BN.Majuscules(BN.VILLAGES[v]), BN.Police("g", 15), S(2))
        for _, j in ipairs(F.podium[v]) do j.n = tostring(j.niv) j.wn = Largeur(j.n, F.fC) end
    end
    local fE = BN.Police("g", 11)
    F.stats = {}
    for i, m in ipairs({ { F.rang .. (F.rang == 1 and "er" or "e"), "SUR LA PARTIE" }, { F.niv, "NIVEAU" },
        { F.elims, F.elims > 1 and "ÉLIMINATIONS" or "ÉLIMINATION" }, { F.aides, F.aides > 1 and "AIDES" or "AIDE" },
        { F.serie, "D'AFFILÉE AU MIEUX" } }) do
        F.stats[i] = { tostring(m[1]), BN.Espace(m[2], fE, 0) }
    end
    BN.Son(F.gagnant == C.camp and "victoire" or "fin")
end)

local FOND = Color(9, 12, 18, 222)
local PISTE = Color(232, 238, 246, 40)

function BN.DessinerFin(now, rt)
    if C.phase ~= PH.BILAN or not F then return end
    local e = ARK_UI.EaseOut(math.Clamp((rt - F.t) / 0.35, 0, 1))
    local w, h, b, coin = S(860), S(520), S(34), S(28)
    local x, y = math.floor(ScrW() / 2 - w / 2), math.floor(ScrH() / 2 - h / 2 + (1 - e) * S(18))
    ARK_UI.Blur(x, y, w, h, nil, 0, coin * 2, coin * 2, 0)
    surface.SetDrawColor(FOND.r, FOND.g, FOND.b, FOND.a)
    BN.Pans(x, y, w, h, coin)
    BN.Rect(x, y, w - coin, S(2), COL.or_)
    BN.Ecrire(F.entete, x + b, y + S(24), COL.or_)
    local gagne = F.gagnant ~= 0 and F.gagnant == C.camp
    BN.Texte(F.titre, F.fT, x + b, y + S(40), gagne and COL.or_ or COL.texte)
    BN.Texte(F.points, F.fT, x + w - b - coin - F.wPoints, y + S(40), COL.texte)
    BN.Rect(x + b, y + S(104), w - b * 2, 1, PISTE)

    -- le champion et ses cartes
    local yc = y + S(120)
    BN.Ecrire(F.lChamp, x + b, yc, COL.doux)
    BN.Texte(F.champion, F.fNom, x + b, yc + S(18), COL.or_)
    BN.Texte(F.lv, F.fC, x + b + S(468) - F.wLv, yc + S(24), COL.doux)
    if F.pl then
        for i = 1, #F.cartes do
            local d = math.Clamp((rt - F.t - 0.4 - i * 0.12) / 0.42, 0, 1)
            if d > 0 then
                local r = BN.Rebond and BN.Rebond(d) or d
                BN.DessinerCase(F.pl, i, x + b + (i - 1) * S(160) + S(74), yc + S(62) + (1 - r) * S(40), 1, 255 * math.min(1, d * 3))
            end
        end
    end

    -- les trois premiers de chaque camp
    local xp, lp = x + b + S(510), w - b * 2 - S(510)
    local yy = yc
    for v = 1, 2 do
        BN.Ecrire(F.villages[v], xp, yy, v == F.gagnant and COL.texte or COL.autre)
        yy = yy + S(28)
        for _, j in ipairs(F.podium[v]) do
            BN.Texte(j.nom, F.fP, xp, yy, COL.doux)
            BN.Texte(j.n, F.fC, xp + lp - j.wn, yy, COL.texte)
            yy = yy + S(24)
        end
        yy = yy + S(18)
    end

    -- ma partie : cinq chiffres
    local ym = y + h - S(86)
    BN.Rect(x + b, ym, w - b * 2, 1, PISTE)
    local lc = (w - b * 2) / #F.stats
    for i, m in ipairs(F.stats) do
        local xm = x + b + (i - 1) * lc
        BN.Texte(m[1], F.fV, xm, ym + S(14), i == 1 and COL.or_ or COL.texte)
        BN.Ecrire(m[2], xm, ym + S(50), COL.doux)
    end
end


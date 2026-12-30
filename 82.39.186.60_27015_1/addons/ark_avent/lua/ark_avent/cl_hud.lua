-- oink.industries
-- lua source: addons/ark_avent/lua/ark_avent/cl_hud.lua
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

--  Petit HUD de Noël : le compte à rebours de la case du jour (demande de Slayn,
--  01/12 : « 30 minutes à attendre pour débloquer la case ; les VIP, c'est
--  instantané »). En haut à droite, sous le logo, sur le fond sombre de la
--  notification : un coffre de Noël, « Case du 1 », le temps restant et une barre
--  biseautée qui se remplit. Prête : « PRÊTE », « !calendrier ou le sapin ». AFK :
--  le compte à rebours s'arrête (le serveur ne compte pas). Masqué quand la case
--  du jour est ouverte, quand le calendrier est ouvert et derrière les menus.
--  Les textes changent une fois par seconde au plus ; le Paint ne fait que dessiner.

local A = ARK_AVENT
local S, C = A.S, A.C

local cache = { seconde = -1 }
local poly = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Biseau(x, y, w, h, b)
    poly[1].x, poly[1].y = x + b, y
    poly[2].x, poly[2].y = x + w, y
    poly[3].x, poly[3].y = x + w - b, y + h
    poly[4].x, poly[4].y = x, y + h
    surface.DrawPoly(poly)
end


local function Visible()
    local e = A.Etat
    if not e or e.auj < 1 or e.auj > A.FERMETURE then return false end
    if IsValid(A.Ecran) or gui.IsGameUIVisible() then return false end
    if _G.ARK_CINEMA_ACTIVE then return false end
    if ARK_MENU and ARK_MENU.IsAnyOpen and ARK_MENU:IsAnyOpen() then return false end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return false end
    local j = math.min(e.auj, A.DERNIER)
    if e.auj > A.DERNIER then j = A.BONUS end
    -- porte du jour déjà ouverte : rien à attendre aujourd'hui
    local cal = e.cal[A.CLASSIQUE]
    if cal.ouvertes[j] then return false end
    if j == A.BONUS and cal.nbOuvertes < A.DERNIER then return false end   -- pas de bonus sans les 24 portes
    return true, j
end

local function Preparer(j)
    local e = A.Etat
    local sec = A.Secondes()
    local reste = math.max(0, A.SEUIL_JOUR - sec)
    local cle = math.floor(reste) + (e.afk and 100000 or 0) + (e.vipActif and 200000 or 0) + j * 1000000
    if cle == cache.seconde then return end
    cache.seconde = cle
    cache.pret = e.vipActif or reste <= 0
    cache.part = e.vipActif and 1 or math.Clamp(sec / A.SEUIL_JOUR, 0, 1)
    cache.titre = j == A.BONUS and "Bonus de Noël" or string.format("Case du %d", j)
    if cache.pret then
        cache.ligne = e.vipActif and "PRÊTE · VIP" or "PRÊTE"
        cache.aide = "!calendrier ou le sapin de la place"
    else
        cache.ligne = string.format("%02d:%02d", math.floor(reste / 60), math.floor(reste % 60))
        cache.aide = e.afk and "Compte à rebours en pause (AFK)" or "de jeu avant d'ouvrir ta case"
    end
end

-- Dessin (refait le 01/12 après « on dirait qu'il y a plusieurs textes sur le texte… ultra flou ») : comme la
-- notification, qui est nette : fond sombre, textes SIMPLES (ni ombre décalée ni contour, qui les dédoublaient),
-- positions arrondies au pixel, coffre sans rotation (une rotation rééchantillonne l'image et la floute).
local R = math.Round
hook.Add("HUDPaint", "ARK_Avent_HUD", function()
    local ok, j = Visible()
    if not ok then return end
    Preparer(j)
    local UI = ARK_UI
    if not UI then return end
    local t = A.T()
    local lw = S(330)
    local x, y = R(ScrW() - S(32) - lw), R(S(118))

    -- fond : celui de la notification
    local px, py, pw, ph = x - R(S(14)), y - R(S(12)), lw + R(S(28)), R(S(92))
    UI.Blur(px, py, pw, ph, nil, S(16), S(16), S(16), S(16))
    UI.Draw(S(16), px, py, pw, ph, C(10, 20, 34, 225))

    -- coffre de Noël : net, sans rotation ; quand la case est prête, une lueur dorée qui respire
    local cs = R(S(64))
    local cx, cy = x, y + R(S(2))
    if cache.pret then
        surface.SetMaterial(A.M("lueur"))
        surface.SetDrawColor(255, 210, 120, 110 + 70 * math.sin(t * 2.6))
        surface.DrawTexturedRect(cx - R(S(16)), cy - R(S(16)), cs + R(S(32)), cs + R(S(32)))
    end
    surface.SetMaterial(A.M("coffre_rouge_ferme"))
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(cx, cy, cs, cs)

    -- textes : « Case du 1 » à gauche, temps restant (ou PRÊTE) à droite, aide sous la barre
    local tx = x + R(S(78))
    local bw = lw - R(S(78))
    local rx = tx + bw
    draw.SimpleText(cache.titre, "ArkAvent_Onglet", tx, y + R(S(4)), C(243, 248, 255))
    if cache.pret then
        draw.SimpleText(cache.ligne, "ArkAvent_Onglet", rx, y + R(S(4)), C(246, 200, 92, 225 + 30 * math.sin(t * 3)), TEXT_ALIGN_RIGHT)
    else
        draw.SimpleText(cache.ligne, "ArkAvent_Minuteur", rx, y - R(S(4)), A.Etat.afk and C(184, 203, 224) or C(246, 200, 92), TEXT_ALIGN_RIGHT)
    end

    -- barre biseautée : temps de jeu du jour (pleine pour un VIP)
    local by, bh = y + R(S(38)), R(S(8))
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 40)
    Biseau(tx, by, bw, bh, R(S(4)))
    if cache.part > 0 then
        surface.SetDrawColor(246, 200, 92, 255)
        Biseau(tx, by, math.max(R(S(8)), R(bw * cache.part)), bh, R(S(4)))
    end
    draw.SimpleText(cache.aide, UI.F("Small"), tx, by + R(S(14)), C(200, 216, 236))
end)



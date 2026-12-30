-- oink.industries
-- lua source: addons/ark_avent/lua/ark_avent/cl_portes.lua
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

--  Vue CLASSIQUE : 24 portes en feutre cousu, numéros mélangés comme un vrai
--  calendrier (maquette « Portes de l'Avent » validée par Slayn le 01/12).
--  · fermée : numéro, jour de la semaine, petite icône ; nœud rouge le dimanche,
--    porte dorée pour le gros lot du 24 ;
--  · à ouvrir : emballée d'un ruban doré et d'un nœud, halo qui respire ;
--  · ouverte : le battant reste ouvert (trapèze en perspective), l'alcôve montre
--    le coffre ouvert et ce qu'il contenait ;
--  · en retard : liseré bleu et étiquette « à rattraper ».
--  Le bonus du 25 est la barre du bas, avec sa jauge.

local A = ARK_AVENT
local S, C = A.S, A.C

local ORDRE = { 13, 24, 7, 23, 3, 9, 18, 1, 12, 15, 5, 21, 14, 6, 19, 2, 17, 4, 10, 16, 11, 8, 20, 22 }
local ICONES = { "sapin", "cadeau", "etoile", "flocon", "cloche", "sucre" }
local COULEURS = { "rouge", "vert", "nuit" }

local function Couleur(j)
    if j == A.DERNIER then return "or" end
    return COULEURS[((j * 7) % 3) + 1]
end

local function Teinte(j)
    if A.GROS[j] or j >= A.DERNIER then return "grosrouge" end
    return "blanc"
end
A.TeintePorte = Teinte

--- État d'affichage de chaque case, recalculé chaque seconde (pas à chaque image).
local function Etats(f)
    local e = A.Etat
    local cal = e and e.cal[A.CLASSIQUE]
    f.PortesEtat = f.PortesEtat or {}
    for _, d in ipairs(f.Portes or {}) do
        local j = d.j
        local etat, info
        if cal and cal.ouvertes[j] then
            etat, info = "ouverte", cal.ouvertes[j].info
        else
            local ok, raison = A.OuvrableClient(A.CLASSIQUE, j)
            if ok then etat = "ouvrable"
            elseif raison == "temps" or raison == "temps_rattrapage" then etat, info = "attente", raison
            elseif e and j < e.auj then etat, info = "manquee", raison
            else etat = "future" end
        end
        d.etat, d.info = etat, info
        -- textes préparés ici (une fois par seconde), jamais dans le Paint
        d.jour = d.jour or string.upper(A.JourSemaine(j, true))
        d.num = d.num or tostring(j)
        if etat == "ouverte" and info then
            local cw = math.min(S(112), d.h)
            d.lignes = ARK_UI.Wrap(info.nom, ARK_UI.F("Small"), d.w - S(18) - cw - S(10))
        elseif etat == "ouvrable" or etat == "attente" then
            local lab = (e and j == e.auj) and "AUJOURD'HUI" or (e and j < (e.lancement or 1)) and "LANCEMENT" or "RATTRAPAGE"
            d.labHaut = d.jour .. " · " .. lab
            d.etiquette = etat == "ouvrable" and "OUVRIR" or string.format("ENCORE %d MIN", A.MinutesRestantes(info))
        end
    end
    if f.Bonus then
        local ok, raison = A.OuvrableClient(A.CLASSIQUE, A.BONUS)
        f.Bonus.ouvrable, f.Bonus.raison = ok, raison
        f.Bonus.ouverte = cal and cal.ouvertes[A.BONUS] ~= nil
        f.Bonus.nb = cal and cal.nbOuvertes or 0
        f.Bonus.compte = string.format("%d / 24", f.Bonus.nb)
        f.Bonus.mat = A.M(f.Bonus.ouverte and "coffre_grosrouge_ouvert" or "coffre_grosrouge_ferme")
        f.Bonus.sous = f.Bonus.ouverte and "Ouvert : joyeux Noël !" or (ok and "Prêt : clique pour l'ouvrir") or "Ouvre les 24 cases, rattrapages compris"
    end
    f.ProchainEtat = A.T() + 1
end

local function Layout(f)
    local gap = S(16)
    local dw = math.floor((f.CW - 5 * gap) / 6)
    local dh = S(154)
    local top = S(226)
    f.Portes = {}
    for i, j in ipairs(ORDRE) do
        local col, lig = (i - 1) % 6, math.floor((i - 1) / 6)
        f.Portes[i] = {
            j = j, x = f.X0 + col * (dw + gap), y = top + lig * (dh + gap), w = dw, h = dh,
            couleur = Couleur(j), icone = ICONES[(i % #ICONES) + 1], coin = i % 4,
        }
        local d = f.Portes[i]
        d.matPorte = A.M("porte_" .. d.couleur)
        d.matCoffre = A.M("coffre_" .. Teinte(j) .. "_ouvert")
        d.matIco = A.M("ico_" .. d.icone)
    end
    local yb = top + 4 * dh + 3 * gap + S(18)
    f.Bonus = { x = f.X0, y = yb, w = f.CW, h = S(72) }
    Etats(f)
end

local function Texte(t, font, x, y, col, ax, ay)
    draw.SimpleText(t, font, x, y, col, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

local function Image(nom, x, y, w, h, a)
    surface.SetMaterial(isstring(nom) and A.M(nom) or nom)
    surface.SetDrawColor(255, 255, 255, a or 255)
    surface.DrawTexturedRect(x, y, w, h)
end

-- battant ouvert : trapèze en perspective, charnière à gauche
local poly = { { x = 0, y = 0, u = 1, v = 0 }, { x = 0, y = 0, u = 0, v = 0 }, { x = 0, y = 0, u = 0, v = 1 }, { x = 0, y = 0, u = 1, v = 1 } }
local function Battant(mat, x, y, h, larg, deb)
    poly[1].x, poly[1].y = x - larg, y - deb
    poly[2].x, poly[2].y = x, y
    poly[3].x, poly[3].y = x, y + h
    poly[4].x, poly[4].y = x - larg, y + h + deb
    surface.SetMaterial(mat)
    surface.SetDrawColor(190, 190, 190, 255)
    surface.DrawPoly(poly)
end
A.Battant = Battant

local function Ruban(x, y, w, h)
    local b = S(24)
    surface.SetMaterial(A.M("ruban_or"))
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(x + w / 2 - b / 2, y, b, h)
    surface.DrawTexturedRectRotated(x + (w - S(16)) / 2, y + h / 2, b, w - S(16), 90)
end

local function Porte(f, d, t, survol)
    local UI = ARK_UI
    local x, y, w, h = d.x, d.y, d.w, d.h
    if survol and d.etat ~= "ouverte" then y = y - S(3) end
    local j = d.j

    if d.etat == "ouverte" then
        UI.Draw(S(20), x + S(4), y + S(10), w, h, C(0, 0, 0, 80))
        Image("dedans", x, y, w, h)
        local cw = math.min(S(112), h)
        Image(d.matCoffre, x + w - cw - S(4), y + h - cw + S(2), cw, cw)
        Texte(d.num, "ArkAvent_NumP", x + S(18), y + S(10), C(255, 240, 215, 190))
        local info, lignes = d.info, d.lignes
        if info and lignes then
            local UIf = UI.F("Small")
            local col = A.CouleurType(info.type)
            local n = math.min(3, #lignes)
            for i = 1, n do
                Texte(lignes[i], UIf, x + S(18), y + h - S(14) - (n - i + 1) * S(21), col)
            end
        end
        Battant(d.matPorte, x, y, h, S(64), S(10))
        return
    end

    local respire = 0.6 + 0.4 * math.sin(t * 2.6)
    if d.etat == "ouvrable" or d.etat == "attente" then
        local g = d.etat == "ouvrable" and respire or 0.35
        surface.SetMaterial(A.M("lueur"))
        surface.SetDrawColor(255, 205, 110, 150 * g)
        surface.DrawTexturedRect(x - w * 0.3, y - h * 0.5, w * 1.6, h * 2)
    end
    UI.Draw(S(20), x + S(4), y + S(10), w, h, C(0, 0, 0, 90))
    Image(d.matPorte, x, y, w, h)
    if survol then UI.Draw(S(20), x, y, w, h, C(255, 255, 255, 14)) end

    local muet = C(255, 240, 215, 160, 3)
    if d.etat == "ouvrable" or d.etat == "attente" then
        Ruban(x, y, w, h)
        local nw = math.min(S(210), w * 0.82, h * 1.12)   -- jamais plus haut que la case : il ne mord pas sur les voisines
        Image("noeud_or", x + w / 2 - nw / 2, y + h / 2 - nw / 2, nw, nw)
        Texte(d.num, "ArkAvent_NumM", x + S(20), y + S(8), C(251, 243, 228))
        -- étiquette du haut sur une pastille sombre : lisible par-dessus le nœud doré
        if d.labHaut then
            surface.SetFont(ARK_UI.F("Tiny"))
            local lw, lh = surface.GetTextSize(d.labHaut)
            UI.Draw(S(8), x + w - S(14) - lw - S(16), y + S(12), lw + S(16), lh + S(8), C(20, 14, 10, 210))
            Texte(d.labHaut, ARK_UI.F("Tiny"), x + w - S(22), y + S(16), C(255, 236, 200), TEXT_ALIGN_RIGHT)
        end
        local etiquette = d.etiquette or "OUVRIR"
        surface.SetFont("ArkAvent_Onglet")
        local tw = surface.GetTextSize(etiquette)
        local bw, bh = tw + S(34), S(36)
        local bx, by = x + w / 2 - bw / 2, y + h - bh - S(12)
        if d.etat == "ouvrable" then
            UI.Draw(S(10), bx, by, bw, bh, C(246, 200, 92))
            Texte(etiquette, "ArkAvent_Onglet", x + w / 2, by + bh / 2, C(42, 26, 2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            UI.Draw(S(10), bx, by, bw, bh, C(20, 14, 10, 200))
            Texte(etiquette, "ArkAvent_Onglet", x + w / 2, by + bh / 2, C(255, 236, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end

    Texte(d.jour or "", ARK_UI.F("Tiny"), x + S(22), y + S(18), muet)
    local fond = j == A.DERNIER
    local noeud = fond or A.GROS[j]
    -- le nœud d'abord, le numéro par-dessus (plus bas d'un cran) : il reste lisible
    if fond then
        Image("noeud_or", x + w / 2 - S(62), y - S(52), S(124), S(124))
    elseif A.GROS[j] then
        Image("noeud_rouge", x + w / 2 - S(55), y - S(48), S(110), S(110))
    end
    local ny = y + h / 2 + (noeud and S(14) or 0) - (fond and S(10) or 0)
    Texte(d.num, "ArkAvent_Num", x + w / 2 + S(2), ny + S(2), C(0, 0, 0, 110), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    Texte(d.num, "ArkAvent_Num", x + w / 2, ny, C(251, 243, 228), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    if fond then
        Texte("GROS LOT", "ArkAvent_Onglet", x + w / 2, y + h - S(22), C(255, 243, 214), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    elseif noeud then
        -- dimanche : grosse case, pas d'icône
    else
        local ic, s = S(42), S(20)
        local ix = (d.coin == 0 or d.coin == 3) and (x + w - ic - s) or (x + s)
        local iy = (d.coin <= 1) and (y + h - ic - S(16)) or (y + S(42))
        Image(d.matIco, ix, iy, ic, ic, 105)
    end
    if d.etat == "manquee" then
        UI.Out(S(20), x, y, w, h, C(168, 220, 255, 220), 2)
        local tag = "À RATTRAPER"
        surface.SetFont(ARK_UI.F("Tiny"))
        local tw = surface.GetTextSize(tag)
        UI.Draw(S(5), x + w - tw - S(40), y + h - S(44), tw + S(20), S(26), C(230, 243, 255))
        Texte(tag, ARK_UI.F("Tiny"), x + w - tw / 2 - S(30), y + h - S(31), C(16, 35, 58), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

local function PeindreBonus(f, t)
    local UI = ARK_UI
    local b = f.Bonus
    local nb = b.nb or 0
    UI.Draw(S(14), b.x, b.y, b.w, b.h, C(96, 18, 28, 150))
    UI.Out(S(14), b.x, b.y, b.w, b.h, C(242, 194, 90, b.ouvrable and (150 + 100 * math.sin(t * 3)) or 90), 1)
    Image(b.mat or "coffre_grosrouge_ferme", b.x + S(26), b.y - S(26), S(124), S(124))
    Texte("25 DÉCEMBRE · BONUS DE NOËL", "ArkAvent_Onglet", b.x + S(170), b.y + S(12), C(255, 243, 214))
    Texte(b.sous or "", UI.F("Small"), b.x + S(170), b.y + S(42), C(184, 203, 224))
    local jx, jw = b.x + S(640), b.w - S(640) - S(140)
    UI.Draw(S(6), jx, b.y + b.h / 2 - S(5), jw, S(10), C(255, 255, 255, 30))
    if nb > 0 then UI.Draw(S(6), jx, b.y + b.h / 2 - S(5), jw * math.min(1, nb / A.DERNIER), S(10), C(242, 194, 90)) end
    Texte(b.compte or "", "ArkAvent_Onglet", b.x + b.w - S(30), b.y + b.h / 2, C(255, 243, 214), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function Paint(f, w, h, t)
    if not f.Portes then Layout(f) end
    if A.T() > (f.ProchainEtat or 0) then Etats(f) end
    local mx, my = f:CursorPos()
    local survol
    for _, d in ipairs(f.Portes) do
        if not f.Tirage and A.Dans(d, mx, my) then survol = d end
    end
    -- ordre : les cases fermées, puis les ouvertes (leur battant déborde à gauche, par-dessus la voisine),
    -- puis les cases emballées (à ouvrir) tout au-dessus : le nœud d'un dimanche voisin ne mord pas sur « OUVRIR »
    local function Emballee(d) return d.etat == "ouvrable" or d.etat == "attente" end
    for _, d in ipairs(f.Portes) do if d.etat ~= "ouverte" and not Emballee(d) then Porte(f, d, t, d == survol) end end
    for _, d in ipairs(f.Portes) do if d.etat == "ouverte" then Porte(f, d, t, false) end end
    for _, d in ipairs(f.Portes) do if Emballee(d) then Porte(f, d, t, d == survol) end end
    PeindreBonus(f, t)
end

local function Clic(f, x, y)
    for _, d in ipairs(f.Portes or {}) do
        if A.Dans(d, x, y) then
            if d.etat == "ouvrable" then
                A.LancerTirage(f, A.CLASSIQUE, d.j, d)
            else
                surface.PlaySound(A.SONS.refus)
                local _, raison = A.OuvrableClient(A.CLASSIQUE, d.j)
                if d.etat == "ouverte" then
                    A.Message(f, string.format("Case du %d déjà ouverte : %s", d.j, d.info and d.info.nom or "cadeau reçu"))
                elseif raison == "temps" or raison == "temps_rattrapage" then
                    A.Message(f, string.format("Encore %d min de jeu aujourd'hui pour %s.", A.MinutesRestantes(raison),
                        raison == "temps" and "cette case" or "un rattrapage"))
                elseif d.etat == "future" then
                    A.Message(f, string.format("Patience : cette case s'ouvre le %d décembre.", d.j))
                else
                    A.Message(f, raison or "Pas encore.")
                end
            end
            return
        end
    end
    if f.Bonus and A.Dans(f.Bonus, x, y) then
        if f.Bonus.ouvrable then
            A.LancerTirage(f, A.CLASSIQUE, A.BONUS, f.Bonus)
        else
            surface.PlaySound(A.SONS.refus)
            A.Message(f, f.Bonus.ouverte and "Bonus de Noël déjà ouvert." or (f.Bonus.raison == "temps" and
                string.format("Encore %d min de jeu aujourd'hui.", A.MinutesRestantes("temps")) or f.Bonus.raison or "Pas encore."))
        end
    end
end

A.Vues[A.CLASSIQUE] = { Layout = function(f) Layout(f) end, Paint = Paint, Clic = Clic }

local TYPE_COUL = {
    gemmes = { 246, 196, 83 }, ryos = { 255, 255, 255 }, progression = { 142, 230, 173 }, objet = { 168, 220, 255 },
    effet = { 199, 176, 255 }, compagnon = { 110, 220, 205 }, cle = { 230, 200, 140 }, panier = { 220, 220, 220 }, exclusif = { 246, 196, 83 },
    bon = { 246, 196, 83 },
}
function A.CouleurType(t)
    local c = TYPE_COUL[t] or TYPE_COUL.objet
    return C(c[1], c[2], c[3], 255, 2)
end


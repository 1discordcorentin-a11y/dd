-- oink.industries
-- lua source: addons/ark_avent/lua/ark_avent/cl_tirage.lua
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

--  Ouverture d'une porte : un cadeau parmi trois (quatre avec le repêché, la seconde
--  chance sur un cadeau manqué une case d'avant : tirage seulement, jamais pour le VIP).
--
--    0,00 → 0,45 s  la porte vient au centre et grandit ;
--    0,45 → 0,85 s  elle s'ouvre, la lumière sort ;
--    0,85 → 1,60 s  le coffre de Noël apparaît, tremble deux fois et s'ouvre ;
--    1,60 s →       les cadeaux du jour.
--      · joueur : la lumière passe de l'un à l'autre, ralentit et s'arrête sur le
--        lot que le SERVEUR a tiré (l'écran ne tire rien, il montre) ;
--      · VIP : « Choisis ton cadeau » ; il clique, le serveur vérifie qu'il est
--        VIP (en base) et que le cadeau n'est pas déjà à lui, puis l'inscrit.
--    fin            le cadeau gagné grandit, les deux autres restent visibles.
--
--  Cases 24 et 25 (Slayn, 24/12/2026 : « Tu fais une belle animation, genre il y a tout qui est pour eux »,
--  puis « je voulais faire un petit truc différent, un visuel différent ») : ni porte, ni coffre, ni cartes ;
--  une scène de Noël en 3D (fin du fichier) : le perso du joueur dans la tenue offerte, le compagnon qui
--  arrive, les gemmes qui tombent avec leur compteur, « Joyeux Noël », les cadeaux et un bouton.
--
--  Un refus (rare : l'écran vérifie déjà la règle) ferme l'animation et l'explique.

local A = ARK_AVENT
local S, C = A.S, A.C

local RANG_COUL = {
    commun = { 169, 189, 212 }, rare = { 98, 179, 255 }, epique = { 192, 139, 255 },
    legendaire = { 246, 196, 83 }, unique = { 255, 120, 150 },
}
local RANG_NOM = { commun = "COMMUN", rare = "RARE", epique = "ÉPIQUE", legendaire = "LÉGENDAIRE", unique = "UNIQUE" }
local LIVRE = {
    gemmes = "Crédité sur ton solde", ryos = "Ajouté à tes ryos", progression = "Appliqué à ton personnage",
    objet = "Ajouté à ta collection", effet = "Ajouté à ta collection", compagnon = "Ajouté à ta collection",
    cle = "Clé offerte sur la boutique (60 jours)", panier = "Dans ton inventaire", exclusif = "Ajouté à ta collection",
    bon = "Sur la boutique, onglet Gemmes",
}

local function EaseOut(t) local u = 1 - t return 1 - u * u * u end
local function EaseOutBack(t) local c1, c3 = 1.70158, 2.70158 local u = t - 1 return 1 + c3 * u * u * u + c1 * u * u end
local function Lerp(a, b, t) return a + (b - a) * t end

-- taille des cartes : trois, ou quatre un peu plus serrées (repêché)
local function Dims(n)
    if n >= 4 then return S(290), S(452), S(22) end
    return S(320), S(452), S(34)
end

--- Prépare les cartes (textes coupés une fois, pas à chaque image).
local function PreparerCartes(T)
    local UI = ARK_UI
    T.cartes = {}
    local n = math.Clamp(#T.def.lots, 3, 4)
    local lw = Dims(n) - S(40)
    for i = 1, n do
        local l = T.def.lots[i] or {}
        local rc = RANG_COUL[l.rang] or RANG_COUL.commun
        local note = RANG_NOM[l.rang] or ""
        if l.note and l.note ~= "" and not (string.find(l.note, "gendaire", 1, true) or string.find(l.note, "pique", 1, true)
            or l.note == "unique" or l.note == "rare" or l.note == "commun") then
            note = note .. " · " .. string.upper(l.note)
        end
        T.cartes[i] = {
            lot = l, lignes = UI.Wrap(string.upper(l.nom or ""), "ArkAvent_Carte", lw), note = note, rc = rc,
            mat = (l.icone and l.icone ~= "") and A.M(l.icone) or A.M("ico_cadeau"),
            grand = l.icone and string.sub(l.icone, 1, 4) == "lot_",
            chance = tostring(T.def.poids[i] or 0) .. " %",
            possede = l.possede == true,
            repeche = i == 4 and not T.tout,
            bientot = T.tout and l.note == "arrive bientôt",
        }
    end
    -- offerts à tous ceux qui ouvrent la case, en plus du tirage (case 24, 24/12/2026)
    T.plus = {}
    for i, l in ipairs(T.def.plus or {}) do
        T.plus[i] = { nom = l.nom or "", note = l.note or "", mat = (l.icone and l.icone ~= "") and A.M(l.icone) or A.M("ico_cadeau") }
    end
end

local PLUS_LARGEUR, PLUS_ICONE, PLUS_ECART = 300, 44, 24

--- La rangée « offert à tous » sous les cartes. Rend le bas de la rangée.
local function PeindrePlus(T, cx, y, k)
    local np = #T.plus
    if np == 0 then return y end
    draw.SimpleText("EN PLUS · OFFERT À TOUS", ARK_UI.F("Tiny"), cx, y, C(143, 208, 255, 255 * k), TEXT_ALIGN_CENTER)
    local iw, ic, gap = S(PLUS_LARGEUR), S(PLUS_ICONE), S(PLUS_ECART)
    local x, yl = cx - (np * iw + (np - 1) * gap) / 2, y + S(24)
    for i = 1, np do
        local p = T.plus[i]
        surface.SetMaterial(p.mat)
        surface.SetDrawColor(255, 255, 255, 255 * k)
        surface.DrawTexturedRect(x, yl, ic, ic)
        draw.SimpleText(p.nom, ARK_UI.F("Small"), x + ic + S(10), yl + S(3), C(243, 248, 255, 255 * k))
        draw.SimpleText(p.note, ARK_UI.F("Tiny"), x + ic + S(10), yl + S(25), C(184, 203, 224, 255 * k))
        x = x + iw + gap
    end
    return yl + ic
end

function A.LancerTirage(f, _, j, rect)
    local e = A.Etat
    if not e then return end
    local def = e.cal[A.CLASSIQUE].apercus[j]
    local T = {
        j = j, debut = A.T(), src = { x = rect.x, y = rect.y, w = rect.w, h = rect.h },
        def = def or { poids = { 0, 0, 0 }, lots = { {}, {}, {} } },
        vip = e.vipActif == true and not (def and def.tout), tout = def and def.tout == true, teinte = A.TeintePorte(j),
        couleur = (j == A.DERNIER) and "or" or ({ "rouge", "vert", "nuit" })[((j * 7) % 3) + 1],
        num = tostring(j),
    }
    if j <= A.DERNIER then T.matPorte = A.M("porte_" .. T.couleur) end
    T.matFerme = A.M("coffre_" .. T.teinte .. "_ferme")
    T.matOuvert = A.M("coffre_" .. T.teinte .. "_ouvert")
    local nomJour = string.gsub(A.JourSemaine(math.min(j, 31)), "^%l", string.upper)
    T.titre = (j == A.BONUS and "Bonus de Noël · " or "Case du ") .. nomJour .. " " .. j
    PreparerCartes(T)
    f.Tirage = T
    surface.PlaySound(A.SONS.clic)
    -- le joueur est tiré au sort par le serveur tout de suite ; le VIP envoie son choix plus tard
    if not T.vip then A.EnvoyerOuverture(j, 0) end
end

function A.SurResultat(j, lotIdx, def, choisi)
    local f = A.Ecran
    if not IsValid(f) or not f.Tirage or f.Tirage.j ~= j then
        A.Demander()
        return
    end
    local T = f.Tirage
    T.def = def
    local possedes = {}
    for i = 1, 4 do possedes[i] = T.cartes and T.cartes[i] and T.cartes[i].possede end
    PreparerCartes(T)
    for i = 1, #T.cartes do T.cartes[i].possede = possedes[i] end
    T.tout = def and def.tout == true
    T.resultat = lotIdx
    T.tRes = A.T()
    T.choisi = choisi
    -- trois tours de base + décalage : la lumière s'arrête exactement sur le lot tiré
    local n = #T.cartes
    T.pas = 3 * n + (lotIdx - 1) + (math.random(0, 1) * n)
end

function A.SurRefus(j, msg)
    local f = A.Ecran
    if IsValid(f) then
        local T = f.Tirage
        if T and T.j == j and T.vip and T.attenteChoix then
            -- VIP : choix refusé (déjà possédé…) : il peut en choisir un autre
            T.attenteChoix = nil
            T.choix = nil
        elseif T and T.j == j then
            f.Tirage = nil
        end
        A.Message(f, msg)
    else
        chat.AddText(Color(168, 220, 255), "[Avent] ", Color(255, 255, 255), msg)
    end
    surface.PlaySound(A.SONS.refus)
    if not (IsValid(f) and f.Tirage) then A.Demander() end
end

local function Image(mat, x, y, w, h, r, g, b, a)
    surface.SetMaterial(mat)
    surface.SetDrawColor(r or 255, g or 255, b or 255, a or 255)
    surface.DrawTexturedRect(x, y, w, h)
end

local function Lueur(cx, cy, taille, r, g, b, a)
    surface.SetMaterial(A.M("lueur"))
    surface.SetDrawColor(r, g, b, a)
    surface.DrawTexturedRect(cx - taille / 2, cy - taille / 2, taille, taille)
end

local function Carte(T, i, x, y, w, h, etat, apparition)
    local UI = ARK_UI
    local cd = T.cartes[i]
    if not cd then return end
    local rc = cd.rc
    local k = EaseOut(math.Clamp(apparition, 0, 1))
    y = y + (1 - k) * S(60)
    if etat == "pourtoi" then
        UI.Out(S(18), x - S(3), y - S(3), w + S(6), h + S(6), C(246, 200, 92, 255 * k * (T.eclat or 0)), S(3))
    end
    if etat == "gagne" then
        local s = 1.07
        x, y, w, h = x - w * (s - 1) / 2, y - S(18) - h * (s - 1) / 2, w * s, h * s
        Lueur(x + w / 2, y + h / 2, h * 1.5, rc[1], rc[2], rc[3], 120)
    elseif etat == "passe" or etat == "survol" then
        y = y - S(6)
    end
    UI.Draw(S(18), x, y, w, h, C(17, 73, 43, 245 * k))
    UI.Out(S(10), x + S(9), y + S(9), w - S(18), h - S(18), C(255, 236, 200, 70 * k), 1)
    if etat == "gagne" then
        UI.Out(S(18), x, y, w, h, C(rc[1], rc[2], rc[3], 255 * k), S(4))
    elseif etat == "passe" or etat == "survol" then
        UI.Out(S(18), x, y, w, h, C(255, 246, 220, 255 * k), S(3))
    end
    local vx, vy, vt = x + w / 2, y + S(34) + S(120), S(240)
    Lueur(vx, vy, vt * 1.1, rc[1], rc[2], rc[3], 90 * k)
    if cd.grand then
        Image(cd.mat, vx - vt / 2, vy - vt / 2, vt, vt, 255, 255, 255, 255 * k)
    else
        local it = S(118)
        Image(cd.mat, vx - it / 2, vy - it / 2, it, it, 255, 255, 255, 230 * k)
    end
    local ly = y + S(292)
    for li = 1, math.min(2, #cd.lignes) do
        draw.SimpleText(cd.lignes[li], "ArkAvent_Carte", x + w / 2, ly + (li - 1) * S(28), C(243, 248, 255, 255 * k), TEXT_ALIGN_CENTER)
    end
    draw.SimpleText(cd.note, UI.F("Tiny"), x + w / 2, y + S(360), C(rc[1], rc[2], rc[3], 255 * k), TEXT_ALIGN_CENTER)
    if T.tout then
        local bas, coul
        if cd.possede then bas, coul = "DÉJÀ À TOI", C(184, 203, 224, 220 * k)
        elseif cd.bientot then bas, coul = "ARRIVE BIENTÔT", C(143, 208, 255, 255 * k)
        else bas, coul = LIVRE[cd.lot.type] or "Ajouté à ton compte", C(184, 203, 224, 255 * k) end
        draw.SimpleText(bas, UI.F("Small"), x + w / 2, y + h - S(30), coul, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    elseif T.vip then
        -- l'invitation disparaît dès que le choix est fait (le badge « TON CHOIX » prend le relais)
        if cd.possede then
            draw.SimpleText("DÉJÀ À TOI", UI.F("Tiny"), x + w / 2, y + h - S(30), C(184, 203, 224, 200 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif not T.resultat and not T.attenteChoix then
            draw.SimpleText("CLIQUE POUR CHOISIR", UI.F("Tiny"), x + w / 2, y + h - S(30), C(244, 207, 112, 255 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    else
        draw.SimpleText(cd.chance, "ArkAvent_ChiffreP", x + w / 2 - S(6), y + h - S(30), C(243, 248, 255, 255 * k), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText("de chances", UI.F("Small"), x + w / 2 + S(2), y + h - S(30), C(184, 203, 224, 255 * k), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    if cd.repeche and etat ~= "gagne" then
        -- la 4e carte : un cadeau manqué une case d'avant, qui revient une fois
        local mot = "2E CHANCE"
        surface.SetFont(UI.F("Tiny"))
        local bw = surface.GetTextSize(mot) + S(24)
        UI.Draw(S(8), x + w / 2 - bw / 2, y - S(14), bw, S(28), C(98, 179, 255, 235 * k))
        draw.SimpleText(mot, UI.F("Tiny"), x + w / 2, y, C(8, 22, 40, 255 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    if T.tout then
        if etat == "pourtoi" then
            local mot = "POUR TOI"
            surface.SetFont("ArkAvent_Onglet")
            local bw = surface.GetTextSize(mot) + S(40)
            UI.Draw(S(8), x + w / 2 - bw / 2, y - S(22), bw, S(42), C(246, 200, 92, 255 * k))
            draw.SimpleText(mot, "ArkAvent_Onglet", x + w / 2, y - S(1), C(42, 26, 2, 255 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    elseif etat == "perdu" or (cd.possede and etat ~= "gagne") then
        UI.Draw(S(18), x, y, w, h, C(4, 6, 12, 150))
        draw.SimpleText(cd.possede and "DÉJÀ À TOI" or (T.vip and "" or "PAS CETTE FOIS"), UI.F("Tiny"), x + w / 2, y + S(18),
            C(255, 255, 255, 170), TEXT_ALIGN_CENTER)
    elseif etat == "gagne" then
        local mot = T.choisi and "TON CHOIX" or "GAGNÉ !"
        surface.SetFont("ArkAvent_Onglet")
        local tw = surface.GetTextSize(mot)
        local bw = tw + S(40)
        UI.Draw(S(8), x + w / 2 - bw / 2, y - S(22), bw, S(42), C(246, 200, 92))
        draw.SimpleText(mot, "ArkAvent_Onglet", x + w / 2, y - S(1), C(42, 26, 2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

--- Dos d'une carte (case « tout », avant qu'elle se retourne).
local function Dos(T, x, y, w, h, k)
    local UI = ARK_UI
    UI.Draw(S(18), x, y, w, h, C(17, 73, 43, 245 * k))
    UI.Out(S(10), x + S(9), y + S(9), w - S(18), h - S(18), C(255, 236, 200, 70 * k), 1)
    local it = S(150)
    Image(A.M("ico_cadeau"), x + w / 2 - it / 2, y + h / 2 - it / 2, it, it, 255, 255, 255, 235 * k)
end

--- Carte retournée : `u` de 0 (dos) à 1 (face) ; la carte se plie au milieu, sur son axe vertical.
local MATRICE = Matrix()
local function Retourner(T, i, x, y, w, h, etat, apparition, u)
    if u >= 1 then return Carte(T, i, x, y, w, h, etat, apparition) end
    local sx = math.max(0.02, math.abs(math.cos(u * math.pi)))
    local cxc = x + w / 2
    MATRICE:Identity()
    MATRICE:Translate(Vector(cxc, 0, 0))
    MATRICE:Scale(Vector(sx, 1, 1))
    MATRICE:Translate(Vector(-cxc, 0, 0))
    cam.PushModelMatrix(MATRICE)
    if u < 0.5 then Dos(T, x, y, w, h, EaseOut(math.Clamp(apparition, 0, 1)))
    else Carte(T, i, x, y, w, h, "", apparition) end
    cam.PopModelMatrix()
end

-- géométrie des cartes (aussi pour les clics du VIP)
local function Geometrie(w, h, n)
    local cw, ch, gap = Dims(n)
    return w / 2 - (n * cw + (n - 1) * gap) / 2, h / 2 - ch / 2 + S(40), cw, ch, gap
end

function A.PeindreTirage(f, w, h)
    local T = f.Tirage
    if not T then return end
    -- cases 24 et 25 : la scène de Noël (fin du fichier), sans porte, sans coffre ni cartes
    if T.tout and A.PeindreScene and not T.sceneKO then
        local ok, err = pcall(A.PeindreScene, f, w, h, T)
        if ok then return end
        -- une erreur de dessin : une seule ligne d'erreur, puis les cartes retournées
        T.sceneKO = true
        if A.FinScene then pcall(A.FinScene, T) end
        ErrorNoHalt("[ark_avent] scène de Noël : " .. tostring(err) .. "\n")
    end
    local UI = ARK_UI
    local dt = A.T() - T.debut
    local cx, cy = w / 2, h / 2

    -- voile
    local voile = math.Clamp(dt / 0.4, 0, 1)
    UI.Blur(0, 0, w, h)
    surface.SetDrawColor(4, 8, 16, 215 * voile)
    surface.DrawRect(0, 0, w, h)

    -- 1. la porte vient au centre et s'ouvre
    if dt < 0.95 then
        local u = EaseOut(math.Clamp(dt / 0.45, 0, 1))
        local o = math.Clamp((dt - 0.45) / 0.4, 0, 1)
        if T.matPorte then
            local tw, th = Lerp(T.src.w, S(560), u), Lerp(T.src.h, S(340), u)
            local x, y = Lerp(T.src.x, cx - S(280), u), Lerp(T.src.y, cy - S(170) - S(40), u)
            Lueur(x + tw * 0.55, y + th / 2, th * (1.2 + 1.8 * o), 255, 214, 140, 80 + 175 * o)
            Image(A.M("dedans"), x, y, tw, th)
            if o <= 0 then
                Image(T.matPorte, x, y, tw, th)
                draw.SimpleText(T.num, "ArkAvent_NumG", x + tw / 2, y + th / 2, C(251, 243, 228), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            elseif o < 1 then
                local larg = tw * (1 - EaseOut(o) * 0.82)
                A.Battant(T.matPorte, x + larg, y, th, larg, S(30) * o)
            end
        else
            Lueur(cx, cy - S(40), S(500) * (0.5 + o), 255, 214, 140, 200 * o)
        end
    end

    -- 2. le coffre de Noël
    if dt >= 0.85 and dt < 2.2 then
        local u = math.Clamp((dt - 0.85) / 0.35, 0, 1)
        local taille = S(460) * EaseOutBack(u)
        local fade = 1 - math.Clamp((dt - 1.85) / 0.35, 0, 1)
        local ang = 0
        if dt > 1.15 and dt < 1.45 then ang = math.sin((dt - 1.15) * 42) * 4 end
        local ouvert = dt >= 1.45
        if ouvert and not T.sonOuvert then T.sonOuvert = true surface.PlaySound(A.SONS.deballer) end
        Lueur(cx, cy, taille * 1.8, 255, 214, 140, 140 * fade)
        surface.SetMaterial(ouvert and T.matOuvert or T.matFerme)
        surface.SetDrawColor(255, 255, 255, 255 * fade)
        surface.DrawTexturedRectRotated(cx, cy, taille, taille, ang)
        if ouvert then
            local fl = math.Clamp((dt - 1.45) / 0.35, 0, 1)
            Lueur(cx, cy - S(30), S(900) * (0.4 + fl), 255, 250, 235, 230 * (1 - fl))
        end
    end

    -- 3. les cadeaux (trois, ou quatre avec le repêché)
    if dt < 1.6 then return end
    local n = #T.cartes
    local x0, yc, cw, ch, gap = Geometrie(w, h, n)
    local etats = T.etats or {}
    T.etats = etats
    for i = 1, 4 do etats[i] = "" end
    local titre, sous = "Un de ces " .. n .. " cadeaux…", T.titre
    local fini = false
    if T.tout then
        -- cases 24 et 25 : une carte se retourne toutes les 0,55 s, puis elles s'allument ensemble
        local PAS, TOUR = 0.55, 0.4
        local depuis = (T.resultat and T.tRes) and (A.T() - math.max(T.tRes, T.debut + 1.9)) or -1
        titre, sous = n .. " cadeaux de Noël…", T.titre
        draw.SimpleText(sous, UI.F("Tiny"), cx, yc - S(118), C(242, 194, 90), TEXT_ALIGN_CENTER)
        local tous = depuis >= (n - 1) * PAS + TOUR
        if tous then
            fini = true
            T.eclat = math.Clamp((depuis - (n - 1) * PAS - TOUR) / 0.5, 0, 1)
            if not T.sonGain then T.sonGain = true surface.PlaySound(A.SONS.grosLot) end
            titre = "Joyeux Noël, tout est pour toi"
        end
        draw.SimpleText(titre, "ArkAvent_Titre", cx, yc - S(90), C(243, 248, 255), TEXT_ALIGN_CENTER)
        for i = 1, n do
            local u = depuis < 0 and 0 or math.Clamp((depuis - (i - 1) * PAS) / TOUR, 0, 1)
            if u > 0 and not T["son" .. i] then T["son" .. i] = true surface.PlaySound(A.SONS.deballer) end
            Retourner(T, i, x0 + (i - 1) * (cw + gap), yc, cw, ch, tous and "pourtoi" or "", (dt - 1.6 - (i - 1) * 0.08) / 0.35, u)
        end
        if fini then
            local bw, bh = S(260), S(56)
            T.bouton = T.bouton or {}
            T.bouton.x, T.bouton.y, T.bouton.w, T.bouton.h = cx - bw / 2, yc + ch + S(36), bw, bh
            UI.Draw(S(10), T.bouton.x, T.bouton.y, bw, bh, C(246, 200, 92))
            draw.SimpleText("CONTINUER", "ArkAvent_Onglet", cx, T.bouton.y + bh / 2, C(42, 26, 2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end
    if T.resultat and T.tRes then
        local depuis = A.T() - math.max(T.tRes, T.debut + 1.9)
        local duree = T.vip and 0.01 or 2.4   -- le VIP a choisi : pas de roulette
        local u = depuis < 0 and 0 or math.Clamp(depuis / duree, 0, 1)
        if u < 1 then
            local idx = (math.floor(EaseOut(u) * T.pas) % n) + 1
            if idx ~= T.dernierIdx then T.dernierIdx = idx surface.PlaySound(A.SONS.tic) end
            etats[idx] = "passe"
        else
            fini = true
            for i = 1, n do etats[i] = (i == T.resultat) and "gagne" or "perdu" end
            if not T.sonGain then
                T.sonGain = true
                local l = T.def.lots[T.resultat] or {}
                if l.rang == "legendaire" or l.rang == "unique" then surface.PlaySound(A.SONS.grosLot)
                elseif l.type == "gemmes" then surface.PlaySound(A.SONS.gemmes)
                else surface.PlaySound(A.SONS.gain) end
                T.sous = T.titre .. "  ·  " .. (LIVRE[l.type] or "Ajouté à ton compte")
            end
            titre = T.choisi and "Ton cadeau" or "Tu as gagné"
            sous = T.sous or sous
        end
    elseif T.vip then
        titre, sous = "Choisis ton cadeau", T.titre .. "  ·  avantage VIP"
        if T.attenteChoix then
            etats[T.attenteChoix] = "passe"
        else
            local mx, my = f:CursorPos()
            for i = 1, n do
                local xi = x0 + (i - 1) * (cw + gap)
                if not T.cartes[i].possede and mx >= xi and mx <= xi + cw and my >= yc and my <= yc + ch then etats[i] = "survol" end
            end
        end
    else
        -- en attendant la réponse : la lumière tourne régulièrement
        etats[(math.floor((A.T() - T.debut) * 7) % n) + 1] = "passe"
    end
    draw.SimpleText(sous, UI.F("Tiny"), cx, yc - S(118), C(242, 194, 90), TEXT_ALIGN_CENTER)
    draw.SimpleText(titre, "ArkAvent_Titre", cx, yc - S(90), C(243, 248, 255), TEXT_ALIGN_CENTER)
    for i = 1, n do
        Carte(T, i, x0 + (i - 1) * (cw + gap), yc, cw, ch, etats[i], (dt - 1.6 - (i - 1) * 0.08) / 0.35)
    end
    local bas = PeindrePlus(T, cx, yc + ch + S(22), EaseOut(math.Clamp((dt - 1.9) / 0.35, 0, 1)))
    if fini then
        local bw, bh = S(260), S(56)
        T.bouton = T.bouton or {}
        T.bouton.x, T.bouton.y, T.bouton.w, T.bouton.h = cx - bw / 2, (#T.plus > 0 and bas + S(20) or yc + ch + S(36)), bw, bh
        UI.Draw(S(10), T.bouton.x, T.bouton.y, bw, bh, C(246, 200, 92))
        draw.SimpleText("CONTINUER", "ArkAvent_Onglet", cx, T.bouton.y + bh / 2, C(42, 26, 2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

--- Choix d'un VIP (clic sur une carte, ou depuis un script de banc).
function A.ChoisirCadeau(f, i)
    local T = f.Tirage
    if not T or not T.vip or T.resultat or T.attenteChoix then return end
    if A.T() - T.debut < 1.9 then return end
    if not T.cartes[i] or T.cartes[i].possede then
        surface.PlaySound(A.SONS.refus)
        return
    end
    T.attenteChoix = i
    surface.PlaySound(A.SONS.clic)
    A.EnvoyerOuverture(T.j, i)
end

function A.ClicTirage(f, x, y)
    local T = f.Tirage
    if not T then return end
    if T.bouton and A.Dans(T.bouton, x, y) then
        if A.FinScene then A.FinScene(T) end
        f.Tirage = nil
        surface.PlaySound(A.SONS.clic)
        A.Demander()
        return
    end
    if T.vip and not T.resultat then
        local x0, yc, cw, ch, gap = Geometrie(ScrW(), ScrH(), #T.cartes)
        for i = 1, #T.cartes do
            local xi = x0 + (i - 1) * (cw + gap)
            if x >= xi and x <= xi + cw and y >= yc and y <= yc + ch then A.ChoisirCadeau(f, i) return end
        end
    end
end

-- ── Scène de Noël, cases 24 et 25 ────────────────────────────────
-- Slayn, 24/12/2026 : « J'aurais voulu que tu mettes juste le husky, la tenue de Noël et les gemmes […] je voulais faire
-- un petit truc différent, un visuel différent ». Plus de cartes : une nuit d'hiver en plein écran. Le vrai perso du
-- joueur (double de cl_ark_fakeplayermodel.lua) dans la tenue offerte, le compagnon offert qui arrive en marchant et
-- s'arrête à côté, le sapin de l'Avent derrière avec ses cadeaux au pied, la neige au sol, la forêt au loin. Les gemmes
-- jaunes (le dessin du solde de la boutique) tombent une par une sur les côtés, jamais devant le visage ni le texte ;
-- leur compteur est au-dessus de leur nom. « Joyeux Noël », les noms des cadeaux, un seul bouton.
-- Un modèle absent ou refusé : sa carte du calendrier à sa place. Une erreur de dessin : retour aux cartes retournées.
-- Les modèles naissent au résultat et sont retirés au bouton, ou au plus 1 s après la fermeture de l'écran.

local SCENE_TENUES = {
    lot_tenue_noel = "models/slayn/arkaia/arkaia_man_christmas_suit/arkaia_man_christmas_suit.mdl",
}
local SCENE_ANIMAUX = {
    lot_animal_noel = { mdl = "models/slayn/arkaia/arkaia_avent_husky/arkaia_avent_husky.mdl", echelle = 0.8, marche = "menu_walk", repos = "idle_all_01" },
    lot_renne       = { mdl = "models/slayn/arkaia/arkaia_avent_renne/arkaia_avent_renne.mdl", echelle = 1, marche = "walk", repos = "idle" },
}
local SCENE_SAPIN = "models/slayn/arkaia/arkaia_noel_sapin_guirlandes/arkaia_noel_sapin_guirlandes.mdl"
local OMBRE_CADEAU = { 20, 13 }   -- rayon de l'ombre au sol de chaque modèle de cadeau (échelle 0,8)
local SCENE_CADEAUX = {
    "models/slayn/arkaia/arkaia_noel_cadeau/arkaia_noel_cadeau.mdl",
    "models/slayn/arkaia/arkaia_noel_cadeau_2/arkaia_noel_cadeau_2.mdl",
}

-- caméra plein écran à ~215 u, un peu au-dessus : ~132 u de haut au niveau du perso (pieds vers 76 % de l'écran,
-- tête sous le titre) ; perso et compagnon au centre, le sapin derrière à gauche, la forêt sur l'horizon
local CAM_VISE = Vector(0, -8, 34)
local CAM_POS = Vector(214, -30, 48)
local CAM_ANG = (CAM_VISE - CAM_POS):Angle()
local TAN_VOULU = 0.307      -- demi-hauteur visible / distance
local RATIO_FOV              -- tan(demi-angle vertical réel) / tan(fov / 2) : mesuré une fois sur l'écran du joueur
local ORIGINE, ANGLE_NUL = Vector(0, 0, 0), Angle(0, 0, 0)
local POINT_FOV = Vector(100, 0, 10)
local POS_PERSO, ANG_PERSO = Vector(0, -14, 0), Angle(0, 20, 0)   -- un peu tourné vers le compagnon
local POS_SAPIN, ANG_SAPIN = Vector(-180, -92, 0), Angle(0, 25, 0)
local CADEAUX = {            -- au pied du sapin, côté caméra (échelle 0,8 : origine 6,4 et 4 u au-dessus du sol)
    { 1, Vector(-128, -64, 6.4), Angle(0, 20, 0) },
    { 2, Vector(-114, -100, 4), Angle(0, -35, 0) },
    { 2, Vector(-150, -44, 4), Angle(0, 62, 0) },
    { 1, Vector(-158, -128, 6.4), Angle(0, -12, 0) },
}
local FORET = {              -- sapins dans la nuit, sur l'horizon
    { Vector(-760, -430, -4), Angle(0, 12, 0) }, { Vector(-930, -190, -4), Angle(0, 70, 0) },   -- pied enfoncé dans la neige
    { Vector(-820, 110, -4), Angle(0, 140, 0) }, { Vector(-990, 330, -4), Angle(0, 200, 0) },
    { Vector(-700, 480, -4), Angle(0, 260, 0) }, { Vector(-1160, -10, -4), Angle(0, 310, 0) },
    { Vector(-640, -660, -4), Angle(0, 40, 0) }, { Vector(-1080, -580, -4), Angle(0, 95, 0) },
}
local ANIMAL_DEBUT, ANIMAL_FIN = Vector(14, 210, 0), Vector(14, 14, 0)   -- s'arrête tout contre le perso : un duo
local ANIMAL_LACET_MARCHE, ANIMAL_LACET_FIN = -90, -20
local SCENE_ARRIVEE = 0.35   -- le compagnon part (s après le résultat)
local SCENE_MARCHE = 2.3     -- durée de sa marche
local SCENE_GEMMES = 1.0     -- première gemme
local SCENE_COMPTE = 2.2     -- durée du compteur
local SCENE_NOMS = 2.7       -- noms des cadeaux, puis le bouton
local VUE_ANIMAL = Vector()  -- réutilisés à chaque image (aucune allocation dans le dessin)
local ANG_ANIMAL = Angle()
local V_OMBRE = Vector()

-- lumière des modèles (cube d'ambiance : +X face caméra, -X dos, +Y côté compagnon, -Y côté sapin, dessus, dessous)
local LUM_PERSO  = { { 1.00, 0.94, 0.86 }, { 0.16, 0.19, 0.27 }, { 0.38, 0.48, 0.68 }, { 0.95, 0.74, 0.50 }, { 0.74, 0.78, 0.88 }, { 0.44, 0.49, 0.60 } }
local LUM_SAPIN  = { { 0.98, 0.90, 0.78 }, { 0.20, 0.22, 0.30 }, { 0.52, 0.58, 0.74 }, { 0.74, 0.62, 0.50 }, { 0.82, 0.84, 0.92 }, { 0.40, 0.42, 0.48 } }
local LUM_FORET  = { { 0.17, 0.21, 0.31 }, { 0.06, 0.07, 0.10 }, { 0.12, 0.15, 0.22 }, { 0.12, 0.15, 0.22 }, { 0.24, 0.29, 0.40 }, { 0.08, 0.09, 0.12 } }
local LUM_CADEAU = { { 1.05, 0.92, 0.78 }, { 0.25, 0.22, 0.24 }, { 0.55, 0.55, 0.66 }, { 1.00, 0.80, 0.56 }, { 0.80, 0.80, 0.86 }, { 0.45, 0.45, 0.50 } }

local function Hache(i, k) local v = math.sin(i * 12.9898 + k * 78.233) * 43758.5453 return v - math.floor(v) end
local NEIGE = {}
for i = 1, 90 do
    NEIGE[i] = { x = Hache(i, 1), y = Hache(i, 2), v = 0.02 + Hache(i, 3) * 0.045, r = 1 + math.floor(Hache(i, 4) * 2.6), a = 55 + Hache(i, 5) * 85, o = Hache(i, 6) * 6.28 }
end
local ETOILES = {}
for i = 1, 60 do
    ETOILES[i] = { x = Hache(i, 21), y = Hache(i, 22) * 0.34, a = 30 + Hache(i, 23) * 100, o = Hache(i, 24) * 6.28, r = Hache(i, 25) > 0.85 and 2 or 1 }
end

-- la gemme jaune du solde de la boutique (cl_boutique_design.lua, D.Gemme) : 7 facettes, teintes fixes
local GEMME_TRI = {
    { 256, 4, 408, 215, 197, 264, 1 }, { 256, 4, 197, 264, 88, 160, 1 }, { 256, 4, 378, 112, 408, 215, 2 },
    { 88, 160, 197, 264, 137, 400, 3 }, { 197, 264, 308, 443, 137, 400, 4 }, { 197, 264, 408, 215, 308, 443, 5 },
    { 408, 215, 392, 333, 308, 443, 6 },
}
local GEMME_JAUNE = { { 255, 228, 96 }, { 178, 128, 0 }, { 242, 188, 12 }, { 250, 198, 24 }, { 255, 210, 44 }, { 160, 112, 0 } }
local function NouvellesFacettes() local p = {} for k = 1, #GEMME_TRI do p[k] = { {}, {}, {} } end return p end
-- pluie : une gemme toutes les 0,065 s, en alternance à gauche et à droite du trio, tailles de 12 à 32 px (1080p)
local PLUIE = {}
for i = 1, 36 do
    PLUIE[i] = { gauche = i % 2 == 1, x = Hache(i, 11), d = (i - 1) * 0.065 + Hache(i, 12) * 0.04, s = 12 + Hache(i, 13) * 20,
                 o = Hache(i, 14) * 6.28, sol = Hache(i, 15), poly = NouvellesFacettes() }
end
local ICONE_COMPTE = { poly = NouvellesFacettes() }

--- Une gemme centrée en (x, y), de hauteur ~s, tournée de rot (radians). Aucune table créée.
local function Gemme(g, x, y, s, rot, a)
    local c, sn, k = math.cos(rot), math.sin(rot), s / 512
    draw.NoTexture()
    for i = 1, #GEMME_TRI do
        local t, v = GEMME_TRI[i], g.poly[i]
        for j = 1, 3 do
            local dx, dy = (t[j * 2 - 1] - 248) * k, (t[j * 2] - 224) * k
            v[j].x, v[j].y = x + dx * c - dy * sn, y + dx * sn + dy * c
        end
        local col = GEMME_JAUNE[t[7]]
        surface.SetDrawColor(col[1], col[2], col[3], a)
        surface.DrawPoly(v)
    end
end

local COUL_BLANC = Color(243, 246, 252)
local COUL_GRIS = Color(176, 186, 202)
local COUL_CYAN = Color(143, 208, 255)        -- informer (charte : cyan glacé à plat)
local COUL_OR = Color(240, 184, 82)           -- agir, et les gemmes jaunes
local COUL_OR_TEXTE = Color(36, 24, 6)
local COUL_OMBRE = Color(0, 0, 0, 170)
local COUL_FILET = Color(255, 255, 255, 40)

local function PolicesScene()
    surface.CreateFont("ArkAvent_SceneTitre",  { font = "Chinese Rocks Rg", size = S(76), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_SceneSur",    { font = "Poppins SemiBold", size = S(17), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_SceneNom",    { font = "Poppins SemiBold", size = S(22), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_SceneNote",   { font = "Poppins", size = S(16), weight = 400, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_SceneCompte", { font = "Poppins SemiBold", size = S(38), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_SceneBouton", { font = "Poppins SemiBold", size = S(19), weight = 600, antialias = true, extended = true })
end
PolicesScene()
hook.Add("OnScreenSizeChanged", "ARK_Avent_PolicesScene", PolicesScene)

local function Ombre(txt, police, x, y, coul, ax, ay)
    draw.SimpleText(txt, police, x + 2, y + 2, ColorAlpha(COUL_OMBRE, COUL_OMBRE.a * coul.a / 255), ax, ay)
    draw.SimpleText(txt, police, x, y, coul, ax, ay)
end

local function Milliers(n)
    local s = tostring(math.floor(n))
    local r = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return (r:gsub("^ ", ""))
end

local function ModeleValide(m) return isstring(m) and m ~= "" and util.IsValidModel(m) end

local MODELES_SCENE = { "animal", "sapin", "cadeau1", "cadeau2" }

--- Retire les modèles de la scène (bouton, écran fermé, tirage remplacé, fin de mesure).
function A.FinScene(T)
    if not (T and T.mesure) then timer.Remove("ARK_Avent_Scene") end
    local Sc = T and T.scene
    if not Sc then return end
    T.scene = nil
    if Sc.fp and ARK_RemoveFakePlayer then pcall(ARK_RemoveFakePlayer, Sc.fp) end
    for _, k in ipairs(MODELES_SCENE) do if IsValid(Sc[k]) then Sc[k]:Remove() end end
end

local function HabillerDouble(fp, tenue)
    if not (ModeleValide(tenue) and IsValid(fp.body)) then return end
    fp.body:SetModel(tenue)
    fp.body:SetSubMaterial()
    fp.body:SetSkin(0)
    if ARK_ApplyFakePlayerVisuals then pcall(ARK_ApplyFakePlayerVisuals, fp) end
    -- coiffure : même repli que le double du jeu (crâne nu sous la coupe de la tête)
    local d = _G.ArkPlayerModels and _G.ArkPlayerModels[fp.ownerIndex]
    if d and d.hairBG and ARK_BodygroupCraneNu then
        local bg = ARK_BodygroupCraneNu(d.hairBG)
        for i = 0, fp.body:GetNumBodyGroups() - 1 do
            local n = fp.body:GetBodygroupName(i)
            if n and n:lower():find("headgear") then fp.body:SetBodygroup(i, bg) break end
        end
    end
end

local function Modele(m)
    if not ModeleValide(m) then return nil end
    local e = ClientsideModel(m, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    return e
end

local function MonterScene(T)
    local Sc = { gemmes = 0, autres = {}, lots = {} }
    for _, l in ipairs(T.def and T.def.lots or {}) do
        Sc.lots[#Sc.lots + 1] = l
        -- un cadeau pas encore en jeu (« arrive bientôt ») garde son nom en bas, mais n'entre pas dans la scène
        if l.note == "arrive bientôt" then
            -- rien
        elseif l.type == "gemmes" then
            Sc.gemmes = Sc.gemmes + (tonumber((string.gsub(l.nom or "", "%D", ""))) or 0)
        elseif SCENE_TENUES[l.icone] and not Sc.tenueLot then
            Sc.tenueLot = l
        elseif SCENE_ANIMAUX[l.icone] and not Sc.animalLot then
            Sc.animalLot = l
        else
            Sc.autres[#Sc.autres + 1] = l
        end
    end
    local ply = LocalPlayer()
    if ARK_CreateFakePlayer and IsValid(ply) then
        local ok, fp = pcall(ARK_CreateFakePlayer, ply)
        if ok and fp and IsValid(fp.body) then
            if Sc.tenueLot then HabillerDouble(fp, SCENE_TENUES[Sc.tenueLot.icone]) end
            Sc.fp = fp
        end
    end
    local ad = Sc.animalLot and SCENE_ANIMAUX[Sc.animalLot.icone]
    if ad then
        local e = Modele(ad.mdl)
        if e then
            e:SetModelScale(ad.echelle or 1, 0)
            Sc.animal, Sc.animalDef = e, ad
        end
    end
    Sc.sapin = Modele(SCENE_SAPIN)
    Sc.cadeau1 = Modele(SCENE_CADEAUX[1])
    Sc.cadeau2 = Modele(SCENE_CADEAUX[2])
    if IsValid(Sc.cadeau1) then Sc.cadeau1:SetModelScale(0.8, 0) end
    if IsValid(Sc.cadeau2) then Sc.cadeau2:SetModelScale(0.8, 0) end
    -- noms en bas dans l'ordre de l'image : gemmes et leur compteur à gauche, tenue au centre, compagnon à droite
    local rang = {}
    for i, l in ipairs(Sc.lots) do
        rang[l] = (l.type == "gemmes" and 1 or l == Sc.tenueLot and 2 or l == Sc.animalLot and 4 or 3) * 100 + i
    end
    table.sort(Sc.lots, function(a, b) return rang[a] < rang[b] end)
    T.scene = Sc
    if not T.mesure then
        timer.Create("ARK_Avent_Scene", 1, 0, function()
            local f = A.Ecran
            if not (IsValid(f) and f.Tirage == T) then A.FinScene(T) end
        end)
    end
    return Sc
end

-- ── le décor 3D ──
local function Materiaux()
    if not A.MAT_SOL then
        A.MAT_SOL = CreateMaterial("ark_avent_sol_neige", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$nocull"] = 1 })
        A.MAT_OMBRE = CreateMaterial("ark_avent_ombre_sol", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1, ["$nocull"] = 1 })
    end
    return A.MAT_SOL, A.MAT_OMBRE
end

--- Couleur de la neige : froide et éclairée près de la scène, chaude au pied du sapin, plus sombre au loin mais
--- toujours plus claire que le ciel : la ligne d'horizon se voit et la forêt pose le pied dans la neige.
local function CouleurSol(x, y)
    local proche = math.Clamp(1 - math.sqrt((x + 20) ^ 2 + y ^ 2) / 1700, 0, 1) ^ 1.3
    local chaud = math.Clamp(1 - math.sqrt((x - POS_SAPIN.x) ^ 2 + (y - POS_SAPIN.y) ^ 2) / 280, 0, 1) ^ 2
    local b = (Hache(x * 0.37 + 11, y * 0.53 + 7) - 0.5) * 8 * proche
    return math.Clamp(Lerp(58, 124, proche) + 78 * chaud + b, 0, 255),
           math.Clamp(Lerp(70, 138, proche) + 52 * chaud + b, 0, 255),
           math.Clamp(Lerp(98, 172, proche) + 8 * chaud + b, 0, 255)
end

--- Le sol enneigé : une grille de 24 × 24, construite une fois par session (puis seulement dessinée).
local function Sol()
    if A.SOL_NEIGE then return A.SOL_NEIGE end
    local NX, NY, x0, x1, y0, y1 = 24, 24, -3000, 330, -3500, 3500
    local pts = {}
    for i = 0, NX do
        pts[i] = {}
        for j = 0, NY do
            local x, y = x0 + (x1 - x0) * i / NX, y0 + (y1 - y0) * j / NY
            local r, g, b = CouleurSol(x, y)
            pts[i][j] = { pos = Vector(x, y, 0), normal = Vector(0, 0, 1), u = 0, v = 0, color = Color(r, g, b, 255) }
        end
    end
    local tris = {}
    for i = 0, NX - 1 do
        for j = 0, NY - 1 do
            local a, b, c, d = pts[i][j], pts[i + 1][j], pts[i + 1][j + 1], pts[i][j + 1]
            tris[#tris + 1] = a tris[#tris + 1] = b tris[#tris + 1] = c
            tris[#tris + 1] = a tris[#tris + 1] = c tris[#tris + 1] = d
        end
    end
    local m = Mesh()
    m:BuildFromTriangles(tris)
    A.SOL_NEIGE = m
    return m
end

--- Ombre douce au sol (ellipse, du noir au transparent).
local function OmbreSol(x, y, rx, ry, a)
    mesh.Begin(MATERIAL_TRIANGLES, 14)
    for i = 0, 13 do
        local t1, t2 = i / 14 * 6.2832, (i + 1) / 14 * 6.2832
        V_OMBRE:SetUnpacked(x, y, 0.8) mesh.Position(V_OMBRE) mesh.Color(0, 0, 0, a) mesh.AdvanceVertex()
        V_OMBRE:SetUnpacked(x + math.cos(t1) * rx, y + math.sin(t1) * ry, 0.8) mesh.Position(V_OMBRE) mesh.Color(0, 0, 0, 0) mesh.AdvanceVertex()
        V_OMBRE:SetUnpacked(x + math.cos(t2) * rx, y + math.sin(t2) * ry, 0.8) mesh.Position(V_OMBRE) mesh.Color(0, 0, 0, 0) mesh.AdvanceVertex()
    end
    mesh.End()
end

local function Eclairer(L) for i = 1, 6 do local c = L[i] render.SetModelLighting(i - 1, c[1], c[2], c[3]) end end

--- Dessine un modèle (réutilisé) à une place : plusieurs sapins avec un seul modèle.
local function Poser(e, pos, ang)
    e:SetPos(pos)
    e:SetAngles(ang)
    e:InvalidateBoneCache()
    e:SetupBones()
    e:DrawModel()
end

local function Animer(e, nom, dt)
    local s = e:LookupSequence(nom)
    if s and s >= 0 and e:GetSequence() ~= s then e:ResetSequence(s) e:SetCycle(0) end
    e:FrameAdvance(dt)
end

local function Modeles3D(Sc, ta, dt)
    local matSol, matOmbre = Materiaux()
    -- place du compagnon à cette image
    local u = math.Clamp((ta - SCENE_ARRIVEE) / SCENE_MARCHE, 0, 1)
    local p = 1 - (1 - u) * (1 - u)
    VUE_ANIMAL:Set(ANIMAL_DEBUT)
    VUE_ANIMAL:Mul(1 - p)
    VUE_ANIMAL:Add(ANIMAL_FIN * p)

    render.SuppressEngineLighting(true)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    -- le sol enneigé, puis les ombres
    render.SetMaterial(matSol)
    Sol():Draw()
    render.SetMaterial(matOmbre)
    local tourne = math.Clamp((ta - SCENE_ARRIVEE - SCENE_MARCHE) / 0.45, 0, 1)
    OmbreSol(POS_PERSO.x, POS_PERSO.y, 28, 24, 110)                                  -- sous les deux pieds
    if IsValid(Sc.animal) then OmbreSol(VUE_ANIMAL.x, VUE_ANIMAL.y, Lerp(14, 30, tourne), Lerp(32, 18, tourne), 105) end
    OmbreSol(POS_SAPIN.x, POS_SAPIN.y, 42, 42, 90)
    for i = 1, #CADEAUX do
        local c = CADEAUX[i]
        local r = OMBRE_CADEAU[c[1]]
        OmbreSol(c[2].x, c[2].y, r, r, 95)
    end

    render.SetLightingOrigin(CAM_VISE)
    -- la forêt au loin, puis le sapin de l'Avent
    if IsValid(Sc.sapin) then
        Eclairer(LUM_FORET)
        for i = 1, #FORET do Poser(Sc.sapin, FORET[i][1], FORET[i][2]) end
        Eclairer(LUM_SAPIN)
        Poser(Sc.sapin, POS_SAPIN, ANG_SAPIN)
    end
    -- les cadeaux au pied du sapin
    Eclairer(LUM_CADEAU)
    for i = 1, #CADEAUX do
        local c = CADEAUX[i]
        local e = c[1] == 1 and Sc.cadeau1 or Sc.cadeau2
        if IsValid(e) then Poser(e, c[2], c[3]) end
    end
    -- le perso, dans sa tenue de Noël
    Eclairer(LUM_PERSO)
    if Sc.fp and not Sc.fpPanne then
        local ok = pcall(ARK_DrawFakePlayer, Sc.fp, POS_PERSO, ANG_PERSO, "idle_all_01")
        if not ok then Sc.fpPanne = true end
    end
    -- le compagnon qui arrive
    if IsValid(Sc.animal) then
        render.SuppressEngineLighting(true)
        Eclairer(LUM_PERSO)
        ANG_ANIMAL.y = Lerp(ANIMAL_LACET_MARCHE, ANIMAL_LACET_FIN, EaseOut(tourne))
        Sc.animal:SetPos(VUE_ANIMAL)
        Sc.animal:SetAngles(ANG_ANIMAL)
        Animer(Sc.animal, u < 1 and Sc.animalDef.marche or Sc.animalDef.repos, dt)
        Sc.animal:DrawModel()
    end
end

--- Champ de vision pour ~132 u de haut, quelle que soit la façon dont le moteur lit le champ (mesuré une fois).
local function FovScene(w, h)
    if not RATIO_FOV then
        RATIO_FOV = 0.75
        cam.Start3D(ORIGINE, ANGLE_NUL, 90, 0, 0, w, h, 1, 1000)
        local ok, ps = pcall(POINT_FOV.ToScreen, POINT_FOV)
        cam.End3D()
        if ok and ps and ps.visible then
            local d = h / 2 - ps.y
            if d > 1 then RATIO_FOV = math.Clamp(0.1 / (d / (h / 2)), 0.45, 1.0) end
        end
    end
    return 2 * math.deg(math.atan(TAN_VOULU / RATIO_FOV))
end

--- La caméra est toujours refermée, même si un modèle lève une erreur : alors la scène passe aux cartes.
local function Peindre3D(Sc, w, h, ta, dt)
    local okF, fov = pcall(FovScene, w, h)
    cam.Start3D(CAM_POS, CAM_ANG, okF and fov or 45, 0, 0, w, h, 4, 6000)
    local ok, err = pcall(Modeles3D, Sc, ta, dt)
    render.SetBlend(1)
    render.SetColorModulation(1, 1, 1)
    render.SuppressEngineLighting(false)
    cam.End3D()
    if not ok then
        Sc.panne3D, Sc.fpPanne = true, true
        for _, k in ipairs(MODELES_SCENE) do if IsValid(Sc[k]) then Sc[k]:Remove() end end
        ErrorNoHalt("[ark_avent] scène de Noël, 3D : " .. tostring(err) .. "\n")
    end
end

-- ── le ciel de nuit (2D) ──
local HORIZON = 0.47
local function PeindreCiel(w, h, a, t)
    local n, hz = 16, math.floor(h * HORIZON)
    for i = 0, n - 1 do
        local k = i / (n - 1)
        surface.SetDrawColor(8 + 26 * k, 11 + 33 * k, 20 + 46 * k, a)
        local y0 = math.floor(hz * i / n)
        surface.DrawRect(0, y0, w, math.floor(hz * (i + 1) / n) - y0 + 1)
    end
    surface.SetDrawColor(34, 44, 66, a)
    surface.DrawRect(0, hz, w, h - hz)
    for i = 1, #ETOILES do
        local e = ETOILES[i]
        surface.SetDrawColor(220, 230, 255, e.a * (0.75 + 0.25 * math.sin(t * 1.3 + e.o)) * a / 255)
        surface.DrawRect(math.floor(e.x * w), math.floor(e.y * h), e.r, e.r)
    end
end

function A.PeindreScene(f, w, h, T)
    local UI = ARK_UI
    local maintenant = A.T()
    local dt = maintenant - T.debut
    local cx = w / 2
    local image = math.Clamp(maintenant - (T.dernierePeinture or maintenant), 0, 0.1)
    T.dernierePeinture = maintenant
    local voile = math.Clamp(dt / 0.4, 0, 1)

    -- 0. la nuit d'hiver (le sol, la forêt et le sapin viennent avec la scène 3D)
    PeindreCiel(w, h, 255 * voile, maintenant)

    local ta = (T.resultat and T.tRes) and (maintenant - math.max(T.tRes, T.debut + 0.4)) or -1
    local Sc = T.scene
    if ta >= 0 and not Sc and not T.sceneMontee then
        T.sceneMontee = true
        Sc = MonterScene(T)
        surface.PlaySound(A.SONS.deballer)
    end

    -- 1. la scène 3D
    if Sc and ta >= 0 then
        if not Sc.panne3D then Peindre3D(Sc, w, h, ta, image) end
        -- elle sort de la nuit
        local fondu = 1 - math.Clamp(ta / 0.35, 0, 1)
        if fondu > 0 then
            surface.SetDrawColor(8, 11, 20, 255 * fondu)
            surface.DrawRect(0, 0, w, h)
        end
        -- le bas de l'écran s'assombrit : les noms restent lisibles sur la neige
        for i = 1, 24 do
            local y0 = math.floor(h * (0.72 + 0.28 * (i - 1) / 24))
            surface.SetDrawColor(8, 11, 20, 8.5 * i)
            surface.DrawRect(0, y0, w, math.floor(h * (0.72 + 0.28 * i / 24)) - y0 + 1)
        end
        -- repli : la carte du calendrier à la place d'un modèle absent
        local carte = S(300)
        if (not Sc.fp or Sc.fpPanne) and Sc.tenueLot then
            Image(A.M(Sc.tenueLot.icone), w * 0.47 - carte / 2, h * 0.77 - carte, carte, carte)
        end
        if Sc.animalLot and not IsValid(Sc.animal) then
            local u = EaseOut(math.Clamp((ta - SCENE_ARRIVEE) / SCENE_MARCHE, 0, 1))
            local c2 = S(220)
            Image(A.M(Sc.animalLot.icone), Lerp(w + c2, w * 0.66, u) - c2 / 2, h * 0.77 - c2, c2, c2)
        end
        -- les autres cadeaux (clé, masque…) flottent à gauche, à côté du sapin
        for i, l in ipairs(Sc.autres) do
            local k = EaseOut(math.Clamp((ta - SCENE_ARRIVEE - (i - 1) * 0.25) / 0.5, 0, 1))
            local c3 = S(120)
            local y = h * 0.34 + (i - 1) * S(140) + math.sin(maintenant * 1.6 + i) * S(6)
            Image(A.M(l.icone), w * 0.15 - c3 / 2, y, c3, c3, 255, 255, 255, 255 * k)
        end
    end

    -- 2. la neige qui tombe, discrète
    for i = 1, #NEIGE do
        local n = NEIGE[i]
        local x = (n.x * w + math.sin(maintenant * 0.6 + n.o) * S(18)) % w
        local y = (n.y + maintenant * n.v) % 1 * h
        local r = S(n.r)
        surface.SetDrawColor(236, 243, 255, n.a * voile)
        surface.DrawRect(x, y, r + 1, r + 1)
    end

    -- 3. les gemmes jaunes, une par une, sur les côtés du trio ; elles se posent sur la neige et s'effacent
    local valeur
    if Sc and Sc.gemmes > 0 and ta >= SCENE_GEMMES then
        local tg = ta - SCENE_GEMMES
        local g = 1500 * h / 1080
        local y0 = h * 0.22
        for i = 1, #PLUIE do
            local p = PLUIE[i]
            local t = tg - p.d
            if t > 0 then
                local sol = h * (0.74 + p.sol * 0.05)
                local tChute = math.sqrt(2 * (sol - y0) / g)
                local enVol = t < tChute
                local y, a = y0 + 0.5 * g * t * t, 255
                if t < 0.12 then a = 255 * t / 0.12 end
                if not enVol then y, a = sol, 255 * (1 - math.Clamp((t - tChute - 0.35) / 0.4, 0, 1)) end
                if a > 0 then
                    local x = (p.gauche and (0.05 + p.x * 0.16) or (0.79 + p.x * 0.16)) * w
                    if enVol then x = x + math.sin(t * 3 + p.o) * S(8) end
                    Gemme(p, x, y, S(p.s), math.sin(t * 2.4 + p.o) * (enVol and 0.25 or 0.08), a)
                end
            end
        end
        local u = math.Clamp((tg - 0.2) / SCENE_COMPTE, 0, 1)
        if u > 0 and not T.sonGemmes then T.sonGemmes = true surface.PlaySound(A.SONS.gemmes) end
        if u >= 1 and not T.sonGain then T.sonGain = true surface.PlaySound(A.SONS.grosLot) end
        valeur = math.floor(Sc.gemmes * EaseOut(u) / 10 + 0.5) * 10
    elseif Sc and ta >= SCENE_NOMS + 0.3 and not T.sonGain then
        T.sonGain = true
        surface.PlaySound(A.SONS.grosLot)
    end

    -- 4. le titre
    local kt = EaseOut(math.Clamp((dt - 0.15) / 0.5, 0, 1))
    local sur = (T.j == A.BONUS and "BONUS DE NOËL" or ("CASE " .. T.j)) .. "  ·  TOUT EST POUR TOI"
    Ombre(sur, "ArkAvent_SceneSur", cx, math.floor(h * 0.065), ColorAlpha(COUL_CYAN, 255 * kt), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    Ombre("Joyeux Noël", "ArkAvent_SceneTitre", cx, math.floor(h * 0.115), ColorAlpha(COUL_BLANC, 255 * kt), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- 5. les cadeaux, en ligne ; le compteur des gemmes au-dessus de leur nom ; puis le bouton
    if not Sc then return end
    local n = #Sc.lots
    local ecart = S(330)
    local yn = math.floor(h * 0.86)
    for i, l in ipairs(Sc.lots) do
        local gem = l.type == "gemmes" and valeur ~= nil
        local depart = gem and (SCENE_GEMMES + 0.1) or (SCENE_NOMS + (i - 1) * 0.15)
        local k = EaseOut(math.Clamp((ta - depart) / 0.35, 0, 1))
        if k > 0 then
            local x = cx + (i - (n + 1) / 2) * ecart
            local note = l.possede and "déjà à toi" or (l.note ~= "" and l.note or (LIVRE[l.type] or ""))
            if gem then
                local txt = "+" .. Milliers(valeur)
                surface.SetFont("ArkAvent_SceneCompte")
                local tw = surface.GetTextSize(txt)
                local ic, esp = S(30), S(10)
                local gx, yc = x - (tw + ic + esp) / 2, yn - S(46)
                Gemme(ICONE_COMPTE, gx + ic / 2, yc, ic, 0, 255 * k)
                Ombre(txt, "ArkAvent_SceneCompte", gx + ic + esp, yc, ColorAlpha(COUL_OR, 255 * k), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            Ombre(l.nom or "", "ArkAvent_SceneNom", x, yn - S(8) * (1 - k), ColorAlpha(COUL_BLANC, 255 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            Ombre(note, "ArkAvent_SceneNote", x, yn + S(28), ColorAlpha(l.note == "arrive bientôt" and COUL_CYAN or COUL_GRIS, 255 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            if i < n then
                surface.SetDrawColor(COUL_FILET.r, COUL_FILET.g, COUL_FILET.b, COUL_FILET.a * k)
                surface.DrawRect(x + ecart / 2, yn - S(16), 1, S(56))
            end
        end
    end
    local kb = EaseOut(math.Clamp((ta - SCENE_NOMS - 0.5) / 0.35, 0, 1))
    if kb > 0 then
        local bw, bh = S(220), S(48)
        T.bouton = T.bouton or {}
        T.bouton.x, T.bouton.y, T.bouton.w, T.bouton.h = cx - bw / 2, math.floor(h * 0.925), bw, bh
        UI.Draw(S(8), T.bouton.x, T.bouton.y, bw, bh, ColorAlpha(COUL_OR, 255 * kb))
        draw.SimpleText("Merci !", "ArkAvent_SceneBouton", cx, T.bouton.y + bh / 2, ColorAlpha(COUL_OR_TEXTE, 255 * kb), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- ── mesure du coût chez un joueur ──
-- Rien à l'écran ni dans les oreilles : 3 s sans la scène, puis 3 s avec la scène (compagnon qui marche, gemmes qui
-- tombent) dessinée dans une cible de rendu hors écran. cb(fps_sans, fps_avec, ms_lua_par_image) ; fps_avec = -1 en cas
-- d'erreur. Sert à l'essai sur 3 joueurs avant l'envoi à tous.
local LOTS_MESURE = {
    { nom = "Husky de Noël", note = "compagnon légendaire", type = "compagnon", icone = "lot_animal_noel" },
    { nom = "Tenue de Noël", note = "tenue", type = "exclusif", icone = "lot_tenue_noel" },
    { nom = "1 000 gemmes jaunes", note = "sur ton solde", type = "gemmes", icone = "lot_gemmes" },
}
function A.MesureScene(cb, duree)
    if A.MesureEnCours then return false end
    duree = duree or 3
    local w, h = ScrW(), ScrH()
    local rt = GetRenderTarget("ark_avent_mesure_" .. w .. "x" .. h, w, h)
    local T = { def = { lots = LOTS_MESURE }, tout = true, j = 24, mesure = true, sceneMontee = true, sonGemmes = true, sonGain = true }
    local t1, t2, n1, n2, lua = SysTime(), nil, 0, 0, 0
    A.MesureEnCours = true
    local function Fin(a, b, c)
        hook.Remove("PostRender", "ARK_Avent_Mesure")
        pcall(A.FinScene, T)
        A.MesureEnCours = nil
        if cb then pcall(cb, a, b, c) end
    end
    hook.Add("PostRender", "ARK_Avent_Mesure", function()
        if not t2 then
            n1 = n1 + 1
            if SysTime() - t1 >= duree then
                local fps1 = n1 / (SysTime() - t1)
                T.fps1 = fps1
                T.resultat, T.tRes = true, A.T()
                T.debut = T.tRes - 1
                local ok = pcall(MonterScene, T)
                if not ok then return Fin(fps1, -1, 0) end
                t2 = SysTime()
            end
            return
        end
        n2 = n2 + 1
        local s0 = SysTime()
        render.PushRenderTarget(rt)
        render.Clear(0, 0, 0, 255, true, true)
        cam.Start2D()
        local ok = pcall(A.PeindreScene, nil, w, h, T)
        cam.End2D()
        render.PopRenderTarget()
        lua = lua + (SysTime() - s0)
        if not ok or (T.scene and T.scene.panne3D) then return Fin(T.fps1, -1, 0) end
        if SysTime() - t2 >= duree then Fin(T.fps1, n2 / (SysTime() - t2), lua / n2 * 1000) end
    end)
    return true
end


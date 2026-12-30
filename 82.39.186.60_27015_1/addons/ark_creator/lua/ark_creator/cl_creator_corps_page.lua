-- oink.industries
-- lua source: addons/ark_creator/lua/ark_creator/cl_creator_corps_page.lua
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

--  L'ONGLET « CORPS » DE L'ÉTAPE CICATRICE.
--
--  La page pose ses zones, se dessine et répond aux clics ; l'écran (cl_creator_ui.lua) lui prête ses composants par
--  Brancher() et ne connaît rien d'autre d'elle. On choisit une zone du corps, un dessin, puis on règle. Le mannequin se
--  tourne vers la cicatrice ouverte et la porte tout de suite.
-- ───────────────────────────────────────────────────────────────

ARK_CORPS_PAGE = ARK_CORPS_PAGE or {}
local P, CM = ARK_CORPS_PAGE, ARK_MARQUES_CORPS
if not CM then return end

local PAR_ZONE = 6          -- cicatrices d'une même zone, d'un même côté
local CACHEE   = .30        -- en dessous de cette part visible, on dit que la tenue la cache

local C_OR, C_TXT  = Color(249, 240, 155), Color(255, 255, 255, 235)
local C_PALE, C_BLANC = Color(255, 255, 255, 90), Color(255, 255, 255)
local C_DOUX = Color(255, 255, 255, 180)

-- Points de l'écran 1920 x 1080. Rien au-delà de x = 1784 : la frise des étapes prend les clics à partir de 1785.
local G = {
    zone  = { x = 1300, y = 276, w = 116, h = 34, pas = 122.6, ligne = 38 },
    des   = { x = 1300, y = 356, cols = 8, pas = 62, ligne = 58, w = 49.5, h = 51.5 },
    cote  = { x = 1300, y = 536, w = 88, h = 34, pas = 94 },
    puce  = { x = 1300, xc = 1498, y = 536, w = 31.5, h = 34, pas = 35.4 },
    compte = { x = 1784, y = 544 },
    teinte = { x = 1560, y = 734, w = 47, h = 24, pas = 57.6 },
    bouton = { x = 1300, y = 776, w = 92, h = 34, pas = 98 },
    tenue  = { x = 1662, y = 776, w = 122, h = 34 },
}

-- Les réglages. lire/ecrire passent par une fraction de 0 à 1.
local function Droit(champ, lo, hi)
    return function(m) return (m[champ] - lo) / (hi - lo) end, function(m, f) m[champ] = math.Round(lo + f * (hi - lo)) end
end
local REGLES = {
    { id = "cmR1", nom = "Hauteur",     x = 1302, y = 592 },
    { id = "cmR2", nom = "Position",    x = 1302, y = 650 },
    { id = "cmR3", nom = "Taille",      x = 1302, y = 708 },
    { id = "cmR4", nom = "Inclinaison", x = 1560, y = 592 },
    { id = "cmR5", nom = "Intensité",   x = 1560, y = 650 },
}
local LARGE = 220
-- Le long d'un membre, 0 est en haut (l'épaule, la hanche) ; le long du tronc, 0 est en bas.
REGLES[1].lire   = function(m) return CM.ZONES[m.zone].cote and 1 - m.s / 100 or m.s / 100 end
REGLES[1].ecrire = function(m, f) m.s = math.Round((CM.ZONES[m.zone].cote and 1 - f or f) * 100) end
REGLES[2].lire, REGLES[2].ecrire = Droit("a", 0, 359)
REGLES[3].lire   = function(m) return (m.taille - CM.TAILLE_MIN) / (CM.TailleMax(m.zone) - CM.TAILLE_MIN) end
REGLES[3].ecrire = function(m, f) m.taille = math.Round(CM.TAILLE_MIN + f * (CM.TailleMax(m.zone) - CM.TAILLE_MIN)) end
REGLES[4].lire, REGLES[4].ecrire = Droit("angle", 0, 359)
REGLES[5].lire, REGLES[5].ecrire = Droit("force", CM.FORCE_MIN, 100)
local PAR_ID = {}
for _, r in ipairs(REGLES) do PAR_ID[r.id] = r end

-- Les noms de zone, faits une fois : rien ne se fabrique pendant le dessin.
local ID_ZONE, ID_COTE, ID_DES, ID_PUCE, ID_TEINTE, CHIFFRE = {}, { "cmC1", "cmC2" }, {}, {}, {}, {}
for i = 1, #CM.ZONES do ID_ZONE[i] = "cmZ" .. i end
for i = 1, #CM.DESSINS do ID_DES[i] = "cmD" .. i end
for i = 1, PAR_ZONE + 1 do ID_PUCE[i] = "cmP" .. i CHIFFRE[i] = tostring(i) end
for i = 1, #CM.TEINTES do ID_TEINTE[i] = "cmT" .. i end
local COTES = { "Gauche", "Droite" }

-- Où se place la caméra. tour : de combien le mannequin se tourne pour présenter la zone (côté gauche ; l'inverse à droite).
local CAMERA = {
    { os = "UpperArm", hauteur = -4, approche = .46, zoom = 12, tour = -60 },
    { os = "Forearm",  hauteur = -3, approche = .46, zoom = 12, tour = -60 },
    { os = "UpperArm", hauteur =  0, approche = .50, zoom = 14, tour = -50 },
    { os = "Spine2",   hauteur =  2, approche = .42, zoom = 10, tour = 0 },
    { os = "Spine1",   hauteur =  0, approche = .42, zoom = 10, tour = 0 },
    { os = "Spine2",   hauteur =  0, approche = .36, zoom =  8, tour = 180 },
    { os = "Thigh",    hauteur = -8, approche = .34, zoom =  8, tour = -35 },
    { os = "Calf",     hauteur = -6, approche = .34, zoom =  8, tour = -35 },
}
for i, c in ipairs(CAMERA) do
    local p = "ValveBiped.Bip01_"
    c.gauche = CM.ZONES[i].cote and p .. "L_" .. c.os or p .. c.os
    c.droite = CM.ZONES[i].cote and p .. "R_" .. c.os or c.gauche
end
local LIBRE = 65            -- autour de cette vue, le mannequin suit la cicatrice

-- ── L'ÉTAT ──
local o                                         -- ce que l'écran prête
local liste, zone, cote = {}, 1, 1              -- toutes les cicatrices ; la zone et le côté ouverts
local ici, nbIci = {}, 0                        -- celles de la zone ouverte : leurs places dans la liste
local choix = nil                               -- celle qu'on règle : sa place dans la liste
local texte, cle, compte = "", nil, ""
local porte = {}                                -- [zone] = vrai si elle a une cicatrice
local ouvert, autre = false, false              -- autre : le mannequin porte la tenue de réglage
local vue = { os = "", hauteur = 0, approche = 0, zoom = 0, lateral = .20, tour = 0 }

local function Cote(z) return CM.ZONES[z].cote and cote or 0 end
local function Sexe() return o and o.sexe and o.sexe() == "femme" and "femme" or "homme" end
local function Corps()
    local c = o and o.corps and o.corps()
    return IsValid(c) and c or nil
end

-- Relit la liste : ce que l'écran montre, ce que le mannequin porte, ce qui partira au serveur.
local function Relire()
    nbIci = 0
    for i = 1, #CM.ZONES do porte[i] = false end
    local c, garde = Cote(zone), false
    for i, m in ipairs(liste) do
        porte[m.zone] = true
        if m.zone == zone and m.cote == c then
            nbIci = nbIci + 1
            ici[nbIci] = i
            if choix == i then garde = true end
        end
    end
    if not garde then choix = nil end
    texte = CM.Encoder(liste)
    cle = choix and CM.Texte(liste[choix]) or nil
    compte = #liste .. " / " .. CM.NB_MAX
    if ouvert and Corps() then CM.Poser(Corps(), texte, Sexe(), true) end
end

local function Place(z, c)                      -- reste-t-il une place dans cette zone ?
    local n = 0
    for _, m in ipairs(liste) do if m.zone == z and m.cote == c then n = n + 1 end end
    return #liste < CM.NB_MAX and n < PAR_ZONE
end

local function Ouvrir(z, c)
    zone, cote, choix = z, c or cote, nil
    Relire()
    choix = ici[1]
    Relire()
    if o then o.relancer() end
end

-- ── LA TENUE DU MANNEQUIN ──
local function Mettre(corps, modele, skin, groupes)
    local pose = corps:GetSequenceName(corps:GetSequence())
    corps:SetModel(modele)
    corps:SetSkin(skin)
    for i, v in pairs(groupes) do corps:SetBodygroup(i, v) end
    local s = corps:LookupSequence(pose or "")
    if s and s >= 0 then corps:ResetSequence(s) end
    if ARK_ApplyOutfitShape then ARK_ApplyOutfitShape(corps, Sexe()) end
    o.sale()                                    -- la peau et la silhouette se reposent sur la nouvelle tenue
end

-- Chez le joueur, util.IsValidModel répond non pour un modèle qui n'a encore jamais servi : un corps jetable le charge.
local function Chargee(modele)
    if util.IsValidModel(modele) then return true end
    if not file.Exists(modele, "GAME") then return false end
    local essai = ClientsideModel(modele, RENDERGROUP_OTHER)
    if not IsValid(essai) then return false end
    essai:SetNoDraw(true)
    essai:Remove()
    return true
end

local RIEN = {}
local function Habiller()
    local corps = Corps()
    if not corps then return end
    local voulue = autre and CM.APERCU[Sexe()][zone] or nil
    local sienne = corps.ArkCmTenue
    if voulue then
        if corps:GetModel() == voulue then return end
        if not Chargee(voulue) then autre = false return end
        if not sienne then
            sienne = { modele = corps:GetModel(), skin = corps:GetSkin() or 0, groupes = {} }
            for i = 0, corps:GetNumBodyGroups() - 1 do sienne.groupes[i] = corps:GetBodygroup(i) end
            corps.ArkCmTenue = sienne
        end
        Mettre(corps, voulue, 0, RIEN)
    elseif sienne then
        corps.ArkCmTenue = nil
        Mettre(corps, sienne.modele, sienne.skin, sienne.groupes)
    end
end

-- ── LA POSE DU MANNEQUIN ──
-- Dans le décor, les personnages sont assis, bras repliés : on ne verrait ni le torse ni les jambes. Debout tant que la page
-- est ouverte, puis il reprend sa place. Relevé sur l'entité : elle change avec le sexe.
local POSE = "idle_all_01"
local function Lever(corps)
    if corps.ArkCmPose and corps:GetSequence() == corps.ArkCmDebout then return end
    local s = corps:LookupSequence(POSE)
    if not s or s < 0 then return end
    if not corps.ArkCmPose then corps.ArkCmPose, corps.ArkCmVite = corps:GetSequenceName(corps:GetSequence()), corps:GetPlaybackRate() end
    corps:ResetSequence(s)
    corps:SetPlaybackRate(1)
    corps.ArkCmDebout = corps:GetSequence()
end
local function Rasseoir()
    local corps = Corps()
    local pose = corps and corps.ArkCmPose
    if not pose then return end
    local s = corps:LookupSequence(pose)
    if s and s >= 0 then corps:ResetSequence(s) corps:SetPlaybackRate(corps.ArkCmVite or 1) end
    corps.ArkCmPose, corps.ArkCmDebout = nil, nil
end

-- ── CE QUE L'ÉCRAN APPELLE ──
function P.Brancher(t) o = t end

function P.Reset(t)
    liste = CM.Decoder(t)
    autre = false
    local m = liste[1]
    Ouvrir(m and m.zone or 1, m and m.cote > 0 and m.cote or 1)
end

function P.Texte() return texte end

function P.Fermer()
    autre = false
    Habiller()
    Rasseoir()
    if ouvert then ouvert = false CM.Ecran(false) end
end

function P.Camera()
    local c = CAMERA[zone]
    local sens = Cote(zone) == 2 and -1 or 1
    vue.os = sens == 1 and c.gauche or c.droite
    vue.hauteur, vue.approche, vue.zoom = c.hauteur, c.approche, c.zoom
    local tour, corps = c.tour * sens, Corps()
    if corps and ouvert then Lever(corps) end
    local cap = corps and cle and CM.CapDe(corps, cle)
    if cap then tour = tour + math.Clamp(math.NormalizeAngle(-cap - tour), -LIBRE, LIBRE) end
    vue.tour = tour
    return vue
end

function P.Zones(z)
    if not ouvert then
        ouvert = true
        CM.Ecran(true)
        Relire()
    end
    local g = G.zone
    for i = 1, #ID_ZONE do z(ID_ZONE[i], g.x + ((i - 1) % 4) * g.pas, g.y + math.floor((i - 1) / 4) * g.ligne, g.w, g.h) end
    g = G.des
    for i = 1, #ID_DES do z(ID_DES[i], g.x + ((i - 1) % g.cols) * g.pas, g.y + math.floor((i - 1) / g.cols) * g.ligne, g.w, g.h) end
    local double = CM.ZONES[zone].cote
    if double then for i = 1, 2 do z(ID_COTE[i], G.cote.x + (i - 1) * G.cote.pas, G.cote.y, G.cote.w, G.cote.h) end end
    g = G.puce
    local x = double and g.xc or g.x
    for i = 1, math.min(nbIci + 1, PAR_ZONE) do z(ID_PUCE[i], x + (i - 1) * g.pas, g.y, g.w, g.h) end
    if not choix then return end
    for _, r in ipairs(REGLES) do z(r.id, r.x - 8, r.y + 18, LARGE + 12, 36) end
    g = G.teinte
    for i = 1, #ID_TEINTE do z(ID_TEINTE[i], g.x + (i - 1) * g.pas, g.y, g.w, g.h) end
    g = G.bouton
    z("cmRetirer", g.x, g.y, g.w, g.h)
    if double then z("cmMiroir", g.x + g.pas, g.y, g.w, g.h) end
    z("cmTenue", G.tenue.x, G.tenue.y, G.tenue.w, G.tenue.h)
end

-- ── LE DESSIN ──
local function Bouton(x, y, w, h, nom, id)
    surface.SetDrawColor(255, 255, 255, 14 + 20 * o.hover(id))
    surface.DrawRect(o.X(x), o.Y(y), o.L(w), o.L(h))
    draw.SimpleText(nom, "ArkCr_Lbl", o.X(x + w / 2), o.Y(y + h / 2 - 1), C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- La carnation, une fois la teinte posée : le même calcul que sur le corps.
local function Peau(t, force, r, g, b)
    if t.clair then return math.min(255, r * (1 + t.r * force)), math.min(255, g * (1 + t.g * force)), math.min(255, b * (1 + t.b * force)) end
    return r * (1 - t.r * force), g * (1 - t.g * force), b * (1 - t.b * force)
end

function P.Dessiner()
    if not o then return end
    Habiller()
    local X, Y, L = o.X, o.Y, o.L
    local m = choix and liste[choix]
    local double = CM.ZONES[zone].cote
    local pr, pg, pb = o.peau()

    local g = G.zone
    for i = 1, #ID_ZONE do
        local x, y = g.x + ((i - 1) % 4) * g.pas, g.y + math.floor((i - 1) / 4) * g.ligne
        o.Onglet(x, y, g.w, g.h, CM.ZONES[i].nom, zone == i, ID_ZONE[i], true)
        if porte[i] and zone ~= i then                          -- un trait pâle : cette zone porte une cicatrice
            surface.SetDrawColor(C_OR.r, C_OR.g, C_OR.b, 80)
            surface.DrawRect(X(x), Y(y + g.h - 2), L(g.w), math.max(1, L(2)))
        end
    end

    -- Les dessins, sur la peau du personnage : on voit ce qu'on aura.
    g = G.des
    local mat = CM.Vignette()
    for i = 1, #ID_DES do
        local x, y = g.x + ((i - 1) % g.cols) * g.pas, g.y + math.floor((i - 1) / g.cols) * g.ligne
        if m and m.id == i then o.imgC("ark_cr_slot_hair", x - 4, y - 4, g.w + 8, g.h + 8, C_OR.r, C_OR.g, C_OR.b, 130) end
        o.img("ark_cr_slot_hair", x, y, g.w, g.h)
        surface.SetDrawColor(pr, pg, pb, 255)
        surface.DrawRect(X(x + 4), Y(y + 4), L(g.w - 8), L(g.h - 8))
    end
    if mat then
        local t, T = CM.TEINTES[1], CM.ATLAS_T
        surface.SetMaterial(mat)
        surface.SetDrawColor(t.r ^ .4545 * 255, t.g ^ .4545 * 255, t.b ^ .4545 * 255, 255)      -- relue en sRGB, comme sur la peau
        render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE_MINUS_SRC_COLOR, BLENDFUNC_ADD)
        for i = 1, #ID_DES do
            local d = CM.DESSINS[i]
            local x, y = g.x + ((i - 1) % g.cols) * g.pas + g.w / 2, g.y + math.floor((i - 1) / g.cols) * g.ligne + g.h / 2
            local e = math.min((g.w - 10) / d.w, (g.h - 10) / d.h)
            for _ = 1, 2 do                                 -- deux fois : en petit, un trait fin s'efface
                surface.DrawTexturedRectUV(X(x - d.w * e / 2), Y(y - d.h * e / 2), L(d.w * e), L(d.h * e),
                    d.x / T, d.y / T, (d.x + d.w) / T, (d.y + d.h) / T)
            end
        end
        render.OverrideBlend(false)
    end
    for i = 1, #ID_DES do
        local hv = o.hover(ID_DES[i])
        if hv > .02 and not (m and m.id == i) then
            surface.SetDrawColor(255, 255, 255, 34 * hv)
            surface.DrawRect(X(g.x + ((i - 1) % g.cols) * g.pas), Y(g.y + math.floor((i - 1) / g.cols) * g.ligne), L(g.w), L(g.h))
        end
    end

    -- Le côté, puis les cicatrices déjà posées ici. La dernière case en ajoute une.
    if double then
        for i = 1, 2 do o.Onglet(G.cote.x + (i - 1) * G.cote.pas, G.cote.y, G.cote.w, G.cote.h, COTES[i], cote == i, ID_COTE[i], true) end
    end
    g = G.puce
    local x = double and g.xc or g.x
    for i = 1, math.min(nbIci + 1, PAR_ZONE) do
        local neuve = i > nbIci
        o.Onglet(x + (i - 1) * g.pas, g.y, g.w, g.h, neuve and "+" or CHIFFRE[i], neuve and not choix or not neuve and ici[i] == choix, ID_PUCE[i], not neuve)
    end
    draw.SimpleText(compte, "ArkCr_Lbl", X(G.compte.x), Y(G.compte.y), C_DOUX, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    -- Les réglages, éteints tant qu'aucune cicatrice n'est ouverte.
    local a = m and 255 or 90
    for i = 1, #REGLES do
        local r = REGLES[i]
        draw.SimpleText(r.nom, "ArkCr_Lbl", X(r.x), Y(r.y), m and C_BLANC or C_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        o.img("ark_cr_piste_mini", r.x, r.y + 34.5, LARGE, 3, a)
        if m then o.img("ark_cr_curseur_mini", r.x + math.Clamp(r.lire(m), 0, 1) * LARGE - 17.5, r.y + 18.25, 35, 35.5) end
    end
    g = G.teinte
    draw.SimpleText("Teinte", "ArkCr_Lbl", X(g.x), Y(708), m and C_BLANC or C_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    for i = 1, #ID_TEINTE do
        local cx = g.x + (i - 1) * g.pas
        if m and m.teinte == i then
            surface.SetDrawColor(C_OR.r, C_OR.g, C_OR.b, 255)
            surface.DrawRect(X(cx - 2), Y(g.y - 2), L(g.w + 4), L(g.h + 4))
        end
        local r, v, b = Peau(CM.TEINTES[i], m and m.force / 100 or .85, pr, pg, pb)
        surface.SetDrawColor(r, v, b, a)
        surface.DrawRect(X(cx), Y(g.y), L(g.w), L(g.h))
    end

    g = G.bouton
    if not m then
        draw.SimpleText("Choisissez un dessin", "ArkCr_Lbl", X(1542), Y(g.y + g.h / 2 - 1), C_PALE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    Bouton(g.x, g.y, g.w, g.h, "Retirer", "cmRetirer")
    if double then Bouton(g.x + g.pas, g.y, g.w, g.h, "Miroir", "cmMiroir") end
    local corps = Corps()
    local part = corps and CM.PartVisible(corps, cle)
    if part and part < CACHEE then
        draw.SimpleText("Cette tenue la cache", "ArkCr_Val", X(G.tenue.x - 8), Y(g.y + g.h / 2 - 1), C_OR, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    g = G.tenue
    o.Onglet(g.x, g.y, g.w, g.h, autre and "Sa tenue" or "Autre tenue", autre, "cmTenue", true)
end

-- ── LES GESTES ──
function P.Glisse(quoi, mx)
    local r, m = PAR_ID[quoi], choix and liste[choix]
    if not r then return false end
    if m then
        r.ecrire(m, math.Clamp((mx - o.X(r.x)) / o.L(LARGE), 0, 1))
        Relire()
    end
    return true
end

function P.Molette(id, delta)
    local r, m = PAR_ID[id or ""], choix and liste[choix]
    if not r then return false end
    if m then
        r.ecrire(m, math.Clamp(r.lire(m) + delta * .01, 0, 1))
        Relire()
    end
    return true
end

function P.Clic(id, mx, my)
    if string.sub(id, 1, 2) ~= "cm" then return false end
    local quoi, n = string.sub(id, 3, 3), tonumber(string.sub(id, 4))
    local m = choix and liste[choix]
    if quoi == "R" and n then                                   -- un curseur
        if m then o.drag(id) P.Glisse(id, mx, my) end
    elseif quoi == "Z" and n then
        if n ~= zone then o.Snd("click") Ouvrir(n) end
    elseif quoi == "C" and n then
        if n ~= cote then o.Snd("click") Ouvrir(zone, n) end
    elseif quoi == "P" and n then
        o.Snd("click")
        choix = n <= nbIci and ici[n] or nil
        Relire()
        o.relancer()
    elseif quoi == "D" and n then                               -- un dessin : il remplace, ou il s'ajoute
        if m then
            m.id = n
        elseif not Place(zone, Cote(zone)) then
            o.Snd("error")
            return true
        else
            liste[#liste + 1] = CM.Neuve(zone, cote, n)
            choix = #liste
        end
        o.Snd("click")
        Relire()
        o.relancer()
    elseif quoi == "T" and n then
        if m and m.teinte ~= n then o.Snd("click") m.teinte = n Relire() end
    elseif id == "cmRetirer" then
        if m then
            o.Snd("click")
            table.remove(liste, choix)
            Ouvrir(zone)
        end
    elseif id == "cmMiroir" then
        if m and Place(zone, 3 - m.cote) then
            o.Snd("click")
            local copie = table.Copy(m)
            copie.cote = 3 - m.cote                             -- le repère de droite est déjà le reflet du gauche
            liste[#liste + 1] = copie
            Ouvrir(zone, copie.cote)
            choix = #liste
            Relire()
            o.relancer()
        else
            o.Snd("error")
        end
    elseif id == "cmTenue" then
        o.Snd("click")
        autre = not autre
    end
    return true
end


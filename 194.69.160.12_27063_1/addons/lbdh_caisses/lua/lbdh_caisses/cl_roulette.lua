-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_roulette.lua
--[[
    LBDH - Intendance : la roulette (direction E).

    Le serveur a deja tire : la bande est composee au hasard autour de l'objet gagne,
    qui s'arrete sous le repere laiton. x1 : la bande roule a la place de la bande
    statique de la page, d'un bord a l'autre de l'ecran ; x2 a x5 : colonnes
    verticales sur toute la scene. A l'arret, la page se reconstruit avec le resultat
    (ETAT.resultat) : la bande statique montre le gagnant, le bloc du milieu propose
    Garder / Vendre / Mettre en vente. Pendant la roulette, le nouvel etat (solde,
    collection) attend (cl_caisses.lua).
]]

local C = LBDH_Caisses.Config
local ST = LBDH_Caisses.Style
local P = ST.P
local S, M, Police, Titre, Maj = ST.S, ST.M, ST.Police, ST.Titre, ST.Maj
local Nombre = LBDH_Caisses.Nombre
local ETAT = LBDH_Caisses.Etat

local AVANT = 44   -- cartes avant l'objet gagne
local APRES = 5
local GAP = 16
local DEBORD = 18  -- le repere depasse la bande de chaque cote
-- largeur d'une carte et hauteur de la bande : reglables dans l'editeur de design
local function CARTE() return ST.Design.bandeCarte or 290 end
local function BANDE_H() return ST.Design.bandeH or 360 end
local RATIO = 304 / 290

--------------------------------------------------------------------------------
--                                 DEMANDE                                     --
--------------------------------------------------------------------------------
local Attente -- CurTime() de la demande, jusqu'a la reponse du serveur

function LBDH_Caisses.OuvertureEnAttente()
    return Attente ~= nil and CurTime() - Attente < 4
end

function LBDH_Caisses.LancerOuverture()
    if LBDH_Caisses.RouletteEnCours or LBDH_Caisses.OuvertureEnAttente() then return end
    local c = LBDH_Caisses.CaisseChoisie()
    if c.bientot then return end
    Attente = CurTime()
    LBDH_Caisses.Secousse = CurTime()
    -- ouverture du couvercle (cl_caisse3d.lua) : visible si la page montre la caisse et non un resultat ;
    -- deja = la vitrine vient de la jouer
    LBDH_Caisses.Ouverture = { caisse = c.id, t = CurTime(), deja = ETAT.ouvertureJouee == true,
        visible = not (ETAT.resultat and ETAT.resultat.caisse == c.id) }
    ETAT.ouvertureJouee = nil
    if not LBDH_Caisses.Ouverture.deja then
        ST.Son("secousse", 0.8)
        -- le loquet saute a la fin de la secousse (pas en ouverture rapide : le son dure 2,6 s)
        local o = LBDH_Caisses.Ouverture
        if o.visible and not ETAT.rapide and LBDH_Caisses.ModeleMaison and LBDH_Caisses.ModeleMaison(c) then
            timer.Simple(LBDH_Caisses.DureeSecousse(), function()
                if LBDH_Caisses.Ouverture == o then ST.Son("ouverture", 0.9) end
            end)
        end
    end
    net.Start("lbdh_caisses_ouvrir")
    net.WriteString(c.id)
    net.WriteUInt(ETAT.multiple, 3)
    net.WriteBool(ETAT.rapide == true)
    net.SendToServer()
end

-- Ouverture de cette caisse : nil si rien n'est en cours. Sinon : progression du couvercle (nil
-- tant que la caisse tremble, puis 0..1, puis 1 tant que la demande vit) et la secousse
-- (dx, dy, dlacet ; nuls hors secousse). Horloge commune : LBDH_Caisses.PhasesOuverture.
function LBDH_Caisses.ProgresOuverture(c)
    local o = LBDH_Caisses.Ouverture
    if not o or o.caisse ~= c.id or CurTime() - o.t > 8 then return nil end
    if o.deja then return 1, 0, 0, 0 end
    local ouv, dx, dy, dl = LBDH_Caisses.PhasesOuverture(CurTime() - o.t)
    return ouv and math.Clamp(ouv, 0, 1) or nil, dx, dy, dl
end

-- Refus du serveur (solde, delai) : il renvoie l'etat, la demande est close.
hook.Add("LBDH_Caisses_Etat", "lbdh_caisses_attente", function()
    Attente = nil
    if not LBDH_Caisses.RouletteEnCours then LBDH_Caisses.Ouverture = nil end
end)

--------------------------------------------------------------------------------
--                                  BANDE                                      --
--------------------------------------------------------------------------------
-- Les cartes de remplissage sont de la decoration (le gagnant, lui, vient du serveur) : la rarete de
-- chaque carte suit les chances de la caisse, mais la piece est prise de preference parmi celles dont
-- l'apercu est deja charge (chargement etale, cl_apercu) : sinon la bande defilait avec des cartes
-- vides le temps que leurs skins arrivent (vu le 25/09 en ouverture rapide). Au moins PRETS_MIN pieces
-- pretes dans la rarete, sinon toutes : une bande qui repete trois fois la meme arme se voit.
local PRETS_MIN = 3
local function PiocheParmi(liste, prets)
    if prets and #prets >= PRETS_MIN then return table.Random(prets) end
    return table.Random(liste)
end

local function Remplissage(caisse)
    local parRarete, prets, total = {}, {}, 0
    local ApercuPret = LBDH_Caisses.ApercuPret
    for _, o in ipairs(LBDH_Caisses.Contenu(caisse)) do
        if o.type ~= "lot" then
            parRarete[o.rarete] = parRarete[o.rarete] or {}
            table.insert(parRarete[o.rarete], o)
            if ApercuPret and ApercuPret(o) then
                prets[o.rarete] = prets[o.rarete] or {}
                table.insert(prets[o.rarete], o)
            end
        end
    end
    local raretes = {}
    for id, v in pairs(caisse.chances) do
        if v > 0 and parRarete[id] then raretes[#raretes + 1] = id total = total + v end
    end
    if total <= 0 then return function() return nil end end
    return function()
        local r = math.random() * total
        for _, id in ipairs(raretes) do
            r = r - caisse.chances[id]
            if r <= 0 then return PiocheParmi(parRarete[id], prets[id]) end
        end
        return PiocheParmi(parRarete[raretes[1]], prets[raretes[1]])
    end
end

local function Composer(caisse, gagne)
    local tirer = Remplissage(caisse)
    local cartes = {}
    for i = 1, AVANT + 1 + APRES do cartes[i] = tirer() or gagne end
    cartes[AVANT + 1] = gagne
    local rare, rarePrets = {}, {}
    for _, o in ipairs(LBDH_Caisses.Contenu(caisse)) do
        if o.type ~= "lot" and LBDH_Caisses.RangRarete[o.rarete] >= 4 then
            rare[#rare + 1] = o
            if LBDH_Caisses.ApercuPret and LBDH_Caisses.ApercuPret(o) then rarePrets[#rarePrets + 1] = o end
        end
    end
    if #rare > 0 and math.random() < 0.6 then cartes[AVANT + 2] = PiocheParmi(rare, rarePrets) end
    return cartes
end

-- Bande d'attente : quelques cartes au hasard, sans gagnant.
local function ComposerStatique(caisse, n)
    local tirer = Remplissage(caisse)
    local cartes = {}
    for i = 1, n do cartes[i] = tirer() end
    return cartes
end

local function Freinage(f) return 1 - (1 - f) ^ 4 end

-- A l'arret : la bande se cale sur le gagnant (RECENTRAGE s, avec rebond), un eclat a la couleur de
-- la rarete, des braises (plus il y en a, plus c'est rare), le cadre laiton qui se trace. Tout tient
-- dans les 0,6 s qui separent l'arret de la reconstruction de la page ; les braises, dessinees par
-- le cadre du menu, continuent sur l'ecran du resultat.
local RECENTRAGE, ECLAT = 0.38, 0.55
local BRAISES = { soigne = 8, rare = 20, distinction = 38, legendaire = 90, heroique = 140 }

local function Braises(o, px, py)
    local n = BRAISES[o.rarete] or 0
    if n == 0 then return end
    local col, fort = ST.CouleurRarete(o.rarete), o.rarete == "legendaire" or o.rarete == "heroique"
    ST.Emettre(n, function()
        local a, v = math.Rand(-3.0, -0.14), M(math.Rand(40, fort and 420 or 260))
        return { x = px + M(math.Rand(-90, 90)), y = py + M(math.Rand(-70, 80)),
            vx = math.cos(a) * v, vy = math.sin(a) * v, g = -M(18), frein = 1.1,
            r = M(math.Rand(1, fort and 3.6 or 2.6)), a = math.Rand(0.5, 1), vie = math.Rand(0.9, fort and 3 or 1.9),
            col = math.random() < 0.25 and P.texte or col, ondule = math.Rand(1, 3), ph = math.Rand(0, 6) }
    end)
    -- rarete a effet (Heroique « Nacre », 22/09) : en plus, une gerbe d'eclats de diamant tout autour
    local effet = ST.EFFETS and ST.EFFETS[o.rarete]
    if effet and effet.gerbe then
        ST.Emettre(40, function(i)
            local ang, v = math.Rand(0, math.pi * 2), M(math.Rand(120, 420))
            return { x = px + M(math.Rand(-40, 40)), y = py + M(math.Rand(-40, 40)),
                vx = math.cos(ang) * v, vy = math.sin(ang) * v, g = -M(10), frein = 1.6,
                r = M(math.Rand(2.5, 4.5)), a = math.Rand(0.8, 1), vie = math.Rand(1.2, 2.2),
                col = effet.gerbe[i % #effet.gerbe + 1], eclat = true, rot = math.Rand(-0.4, 0.4) }
        end)
    end
end

--------------------------------------------------------------------------------
--          REVELATION (11/11, sa demande) : un vrai moment pour les gros gains     --
--------------------------------------------------------------------------------
-- Legendaire et Heroique : rayons a la couleur de la rarete qui tournent derriere le gain, deux ondes de
-- choc, le nom de la rarete en grand sous la piece, et pour l'Heroique une pluie d'eclats. Dessine par le
-- cadre du menu (cl_menu), il continue sur l'ecran du resultat. Coupe si les animations sont coupees.
local REVELATION = { legendaire = 3.2, heroique = 4.2 }
local ADD = Material("vgui/white_additive")
local PLEIN = Material("vgui/white")
local Revel

local function Anneau(cx, cy, r, ep, col, k)
    if k <= 0.01 or r <= 1 then return end
    surface.SetMaterial(ADD)
    surface.SetDrawColor(math.min(255, col.r * k), math.min(255, col.g * k), math.min(255, col.b * k), 255)
    local n, ri, re = 72, r - ep / 2, r + ep / 2
    for i = 0, n - 1 do
        local a1, a2 = i / n * math.pi * 2, (i + 1) / n * math.pi * 2
        local c1, s1, c2, s2 = math.cos(a1), math.sin(a1), math.cos(a2), math.sin(a2)
        surface.DrawPoly({
            { x = cx + c1 * re, y = cy + s1 * re }, { x = cx + c2 * re, y = cy + s2 * re },
            { x = cx + c2 * ri, y = cy + s2 * ri }, { x = cx + c1 * ri, y = cy + s1 * ri },
        })
    end
end

-- px, py : centre du gain (ecran) ; ty : ligne du titre (ecran) ; sous : piece et chance.
function LBDH_Caisses.Revelation(rarete, px, py, ty, sous)
    if not REVELATION[rarete] or (ST.Design and ST.Design.animations == false) then return end
    Revel = { rarete = rarete, col = ST.CouleurRarete(rarete), x = px, y = py, ty = ty, sous = sous,
        t = CurTime(), duree = REVELATION[rarete] }
    if rarete == "heroique" then
        local col, W = Revel.col, ScrW()
        ST.Emettre(70, function()
            return { x = math.Rand(0, W), y = -M(math.Rand(10, 260)), vx = M(math.Rand(-20, 20)), vy = M(math.Rand(60, 200)),
                g = M(120), frein = 0.4, r = M(math.Rand(2.5, 4.5)), a = math.Rand(0.7, 1), vie = math.Rand(2.4, 3.8),
                col = math.random() < 0.5 and P.texte or col, eclat = true, rot = math.Rand(-0.4, 0.4) }
        end)
    end
end

-- Encore a l'ecran ? (la page du resultat attend sa fin pour se reconstruire)
function LBDH_Caisses.RevelationEnCours()
    return Revel ~= nil and CurTime() - Revel.t < Revel.duree
end

function LBDH_Caisses.DessinerRevelation(s, w, h)
    local R = Revel
    if not R then return end
    local t = CurTime() - R.t
    if t >= R.duree or not IsValid(LBDH_Caisses.Menu) then Revel = nil return end
    local ox, oy = s:LocalToScreen(0, 0)
    local cx, cy, col = R.x - ox, R.y - oy, R.col
    local heroique = R.rarete == "heroique"
    local sortie = 1 - math.Clamp((t - (R.duree - 0.9)) / 0.9, 0, 1)
    local k = ST.Ease(t / 0.35) * sortie
    -- rayons qui tournent derriere le gain
    -- (vu en jeu : a pleine force les rayons mangeaient tout le menu) doux, et pas plus loin que la scene
    ST.Rayons(cx, cy, math.min(w, h) * 0.62, k * (heroique and 0.95 or 0.75), CurTime() * (heroique and 1.6 or 1.2), col, heroique and 20 or 14)
    -- deux ondes de choc
    for j = 0, 1 do
        local tj = t - j * 0.22
        if tj > 0 and tj < 1 then
            local e = ST.Ease(tj)
            Anneau(cx, cy, M(70) + e * math.min(w, h) * 0.7, M(5) * (1 - e) + 1, col, (1 - e) ^ 2 * (heroique and 0.55 or 0.45))
        end
    end
    -- le nom de la rarete en grand : il se resserre en apparaissant
    local te = math.Clamp((t - 0.15) / 0.5, 0, 1)
    local a = ST.Ease(te) * sortie
    if a <= 0.01 then return end
    local ty = R.ty - oy
    local bh = M(118)
    -- bandeau sombre en matiere pleine (apres les rayons additifs, un DrawRect restait invisible)
    surface.SetMaterial(PLEIN)
    surface.SetDrawColor(0, 0, 0, 170 * a)
    surface.DrawTexturedRect(0, ty - bh / 2, w, bh)
    draw.NoTexture()
    local lw = w * 0.5 * ST.Ease(te)
    ST.Rect(w / 2 - lw, ty - bh / 2, lw * 2, M(2), ST.A(col, 230 * a))
    ST.Rect(w / 2 - lw, ty + bh / 2 - M(2), lw * 2, M(2), ST.A(col, 230 * a))
    local nom = ST.Rarete(R.rarete).nom
    ST.Etiquette(Maj(nom), Titre(56, 700), w / 2, ty - M(14), ST.A(col, 255 * a), M(10) + M(30) * (1 - ST.Ease(te)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    if R.sous then
        ST.Texte(R.sous, Police(20, 500), w / 2, ty + M(32), ST.A(P.texte, 235 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- Contour qui se trace : e = 0..1 du perimetre, en partant du coin haut gauche, dans le sens horaire.
local function ContourTrace(x, y, w, h, col, e)
    local reste = (w + h) * 2 * math.Clamp(e, 0, 1)
    local function Bout(l) local d = math.min(l, reste) reste = reste - d return d end
    local d = Bout(w) if d > 0 then ST.Rect(x, y, d, 2, col) end
    d = Bout(h) if d > 0 then ST.Rect(x + w - 2, y, 2, d, col) end
    d = Bout(w) if d > 0 then ST.Rect(x + w - d, y + h - 2, d, 2, col) end
    d = Bout(h) if d > 0 then ST.Rect(x, y + h - d, 2, d, col) end
end

-- Cartes d'une bande (horizontale) ou d'une colonne (verticale), dans le rectangle
-- zx, zy, zw, zh du panneau. base = position de la premiere carte le long de la piste ;
-- gagnant = indice mis en avant (e : 0..1) ; flou = 0..1 ; cw, ch = taille des cartes.
-- Les cartes loin du repere s'eteignent.
local function DessinerCartes(s, cartes, base, vertical, zx, zy, zw, zh, gagnant, e, flou, cw, ch)
    local ox, oy = s:LocalToScreen(0, 0)
    local pas = (vertical and ch or cw) + M(GAP)
    local clip = { ox + zx, oy + zy, ox + zx + zw, oy + zy + zh }
    local longueur = vertical and zh or zw
    local premier = math.max(1, math.floor(-base / pas))
    for k = premier, #cartes do
        local d = base + (k - 1) * pas
        if d > longueur then break end
        if cartes[k] then
            local x = vertical and (zx + (zw - cw) / 2) or (zx + d)
            local y = vertical and (zy + d) or (zy + (zh - ch) / 2)
            local estGagnant = gagnant == k
            local cx, cy, cwk, chk = x, y, cw, ch
            if estGagnant and e > 0 and e < 1 then
                -- le gagnant pulse a l'arret
                local kk = 1 + 0.06 * math.sin(e * math.pi)
                local dw, dh = cw * (kk - 1), ch * (kk - 1)
                cx, cy, cwk, chk = x - dw / 2, y - dh / 2, cw + dw, ch + dh
            end
            ST.CarteObjet(cartes[k], cx, cy, cwk, chk, ox, oy, { clip = clip, grand = true, gagne = estGagnant and e >= 1 })
            -- a l'arret, le cadre laiton se trace autour du gagnant (il suit sa pulsation) ; a e = 1 la
            -- carte prend son contour plein : c'est aussi l'etat de la page du resultat
            if estGagnant and e > 0 and e < 1 then ContourTrace(cx - 1, cy - 1, cwk + 2, chk + 2, P.accent2, ST.Ease(e)) end
            -- voile : loin du repere, pendant la course, et tout ce qui n'a pas gagne
            local milieu = d + (vertical and ch or cw) / 2
            local loin = math.Clamp((math.abs(milieu - longueur / 2) - pas * 1.6) / (pas * 1.1), 0, 1) * 0.72
            local voilage = math.max(loin, (flou or 0) * 0.35)
            if gagnant and not estGagnant then voilage = math.max(voilage, 0.7 * e) end
            if voilage > 0.01 then ST.Rect(x, y, cw, ch, ST.A(P.fond, ST.Ombre(voilage))) end
        end
    end
end

-- Fond d'une piste : aplat sombre entre deux filets laiton.
-- prestige (25/09) : la piste d'une caisse de prestige est cerclee d'or.
local function FondPiste(x, y, w, h, vertical, prestige)
    ST.Rect(x, y, w, h, P.noir)
    local filet = prestige and ST.A(ST.OR, 210) or P.a30
    if vertical then
        ST.Rect(x, y, 1, h, filet)
        ST.Rect(x + w - 1, y, 1, h, filet)
    else
        ST.Rect(x, y, w, 1, filet)
        ST.Rect(x, y + h - 1, w, 1, filet)
    end
end

-- Repere : un filet laiton qui depasse la piste, un losange a son bout.
-- v3 (07/11, vérif v3) : losange lisse (ST.PolyAA, maillage en points ECRAN : decalage et decoupe du panneau repris
-- de son etat de dessin, le repere au bord de la piste reste coupe a moitie comme avant).
local GetPanelPaintState = surface.GetPanelPaintState
local function Losange(cx, cy, r, col)
    local etat = ST.V3() and GetPanelPaintState and GetPanelPaintState()
    if etat then
        local clip = etat.scissor_enabled and { etat.scissor_left, etat.scissor_top, etat.scissor_right, etat.scissor_bottom } or nil
        ST.PolyAA({ { x = cx, y = cy - r }, { x = cx + r, y = cy }, { x = cx, y = cy + r }, { x = cx - r, y = cy } },
            etat.translate_x or 0, etat.translate_y or 0, col, clip)
        return
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly({ { x = cx, y = cy - r }, { x = cx + r, y = cy }, { x = cx, y = cy + r }, { x = cx - r, y = cy } })
end

local function Repere(x, y, w, h, vertical, e, prestige)
    local col = prestige and ST.Melange(ST.OR, ST.OR2, e or 0) or ST.Melange(P.accent, P.accent2, e or 0)
    if vertical then
        local cy = y + h / 2
        ST.Rect(x - M(10), cy, w + M(20), 1, col)
        Losange(x - M(10), cy, M(6), col)
        Losange(x + w + M(10), cy, M(6), col)
    else
        local cx = math.floor(x + w / 2)
        ST.Rect(cx, y, 1, h, col)
        Losange(cx, y, M(7), col)
        Losange(cx, y + h, M(7), col)
    end
end

-- Bande statique de la page d'une caisse : le gagnant sous le repere apres une
-- ouverture x1, sinon des cartes au hasard qui derivent lentement.
function LBDH_Caisses.BandeStatique(scene, c)
    local b = vgui.Create("DPanel", scene)
    b:SetTall(M(BANDE_H()) + M(DEBORD) * 2)
    b:SetMouseInputEnabled(false)
    scene.bande = b
    local r = ETAT.resultat
    local cartes, gagnant, decalage
    if r and r.caisse == c.id and r.cartes then
        cartes, gagnant, decalage = r.cartes, AVANT + 1, r.decalage or 0
    else
        -- vingt cartes repetees deux fois : la derive boucle sans saut
        cartes, gagnant, decalage = ComposerStatique(c, 20), nil, 0
        for i = 1, #cartes do cartes[#cartes + 1] = cartes[i] end
    end
    b.t0 = CurTime()
    b.Paint = function(s, w, h)
        local cw = M(CARTE())
        local ch = math.floor(cw * RATIO)
        local pas = cw + M(GAP)
        local zy, zh = M(DEBORD), h - M(DEBORD) * 2
        FondPiste(0, zy, w, zh, false, c.prestige)
        local base
        if gagnant then
            base = w / 2 - cw / 2 - (gagnant - 1) * pas - decalage
        else
            -- derive lente, en boucle sur la moitie de la bande
            local derive = ((CurTime() - s.t0) * M(14)) % (pas * 20)
            base = w / 2 - cw / 2 - 7 * pas - derive
        end
        DessinerCartes(s, cartes, base, false, 0, zy, w, zh, gagnant, 1, 0, cw, ch)
        Repere(0, 0, w, h, false, nil, c.prestige)
    end
    return b
end

--------------------------------------------------------------------------------
--                                ROULETTE                                     --
--------------------------------------------------------------------------------
local Resultat

local function AnnonceChat(r)
    for _, t in ipairs(r.objets) do
        local col = ST.CouleurRarete(t.o.rarete)
        chat.AddText(P.accent, "[Caisses] ", color_white, "Tu as obtenu ", col,
            (t.o.titre and t.o.titre ~= "" and (t.o.titre .. " · ") or "") .. t.o.nom, color_white, ".")
    end
end

local function Terminer()
    LBDH_Caisses.RouletteEnCours = false
    LBDH_Caisses.AppliquerEtatEnAttente()
end

function LBDH_Caisses.SurFermeture()
    Revel = nil
    if LBDH_Caisses.RouletteEnCours and Resultat then AnnonceChat(Resultat) end
    Resultat = nil
    ETAT.resultat = nil
    Terminer()
end

-- Efface le resultat affiche (Garder, Echap, apres une vente).
function LBDH_Caisses.FermerGain()
    ETAT.resultat = nil
    LBDH_Caisses.Rafraichir()
end

function LBDH_Caisses.SurResultat(r)
    Attente = nil
    local menu = LBDH_Caisses.Menu
    local caisse = LBDH_Caisses.CaisseInfo(r.caisse)
    if not IsValid(menu) or not caisse or #r.objets == 0 or not IsValid(menu.scene) or menu.scene.caisse ~= caisse then
        AnnonceChat(r)
        return
    end
    Resultat = r
    LBDH_Caisses.RouletteEnCours = true
    -- les pieces gagnees se chargent pendant que le couvercle s'ouvre (chargement etale, cl_apercu)
    if LBDH_Caisses.Precharger then
        for _, t in ipairs(r.objets) do LBDH_Caisses.Precharger(t.o, 2) end
    end
    -- caisse maison : on laisse le couvercle finir de s'ouvrir avant de poser la roulette
    local o = LBDH_Caisses.Ouverture
    local delai = 0
    if o and o.visible and not o.deja and not r.rapide and LBDH_Caisses.ModeleMaison and LBDH_Caisses.ModeleMaison(caisse) then
        delai = math.max(0, o.t + LBDH_Caisses.DureeTotaleOuverture() + 0.1 - CurTime())
    end
    local function Partir()
        if Resultat ~= r or not LBDH_Caisses.RouletteEnCours then return end
        if not IsValid(menu) or not IsValid(menu.scene) or menu.scene.caisse ~= caisse then
            AnnonceChat(r)
            Resultat = nil
            Terminer()
            return
        end
        LBDH_Caisses.OuvrirRoulette(menu, caisse, r)
    end
    if delai > 0 then timer.Simple(delai, Partir) else Partir() end
end

function LBDH_Caisses.OuvrirRoulette(menu, caisse, r)
    local scene = menu.scene
    local n = #r.objets
    local vertical = n > 1
    local duree = r.rapide and C.DureeRapide or C.DureeRoulette
    local W, H = scene:GetWide(), scene:GetTall()
    local mg = ST.MARGE
    -- colonnes : elles se partagent la largeur utile, les cartes retrecissent au besoin
    local pistes = {}
    local cw = M(CARTE())
    if vertical then
        local gap = M(20)
        local pw = math.min(cw + M(28), math.floor((W - mg * 2 - gap * (n - 1)) / n))
        cw = pw - M(28)
        local zw = n * pw + (n - 1) * gap
        local zx, zy = math.floor((W - zw) / 2), M(66)
        for i = 1, n do pistes[i] = { x = zx + (i - 1) * (pw + gap), y = zy, w = pw, h = H - zy - M(40) } end
    else
        -- (28/09) la page de la caisse defile : elle dit elle-meme ou est sa scene
        local by = (scene.PositionBande and scene:PositionBande()) or (IsValid(scene.bande) and scene.bande:GetY()) or M(48)
        pistes[1] = { x = 0, y = by, w = W, h = M(BANDE_H()) + M(DEBORD) * 2 }
    end
    local ch = math.floor(cw * RATIO)
    local pas = (vertical and ch or cw) + M(GAP)

    -- la plus haute rarete tiree : elle seule a sa revelation, a l'arret de sa bande
    local plusRare = r.objets[1].o.rarete
    for _, t in ipairs(r.objets) do
        if (LBDH_Caisses.RangRarete[t.o.rarete] or 0) > (LBDH_Caisses.RangRarete[plusRare] or 0) then plusRare = t.o.rarete end
    end
    local revele = false

    local bandes = {}
    for i, t in ipairs(r.objets) do
        bandes[i] = {
            cartes = Composer(caisse, t.o),
            fin = duree * (1 - 0.24 * (n - i) / math.max(n - 1, 1)),
            decalage = math.Rand(-0.36, 0.36) * (vertical and ch or cw),
            derniere = -1,
        }
    end
    -- chargement etale (cl_apercu) : le gagnant d'abord, puis les cartes dans l'ordre ou elles defilent
    if LBDH_Caisses.Precharger then
        for _, b in ipairs(bandes) do LBDH_Caisses.Precharger(b.cartes[AVANT + 1], 2) end
        for _, b in ipairs(bandes) do
            for _, o in ipairs(b.cartes) do LBDH_Caisses.Precharger(o, 1) end
        end
    end

    -- la page s'efface sous la roulette (elle est reconstruite a l'arret)
    for _, enfant in ipairs(scene:GetChildren()) do enfant:SetVisible(false) end

    local voile = vgui.Create("DPanel", scene)
    voile:SetPos(0, 0)
    voile:SetSize(W, H)
    voile:MoveToFront()
    voile.debut = CurTime()
    ST.Son("roulette_depart", 0.6)

    voile.Paint = function(s, w, h)
        local a = ST.Ease((CurTime() - s.debut) / 0.3)
        local f = Titre(14, 500)
        local x = mg
        x = x + ST.Etiquette("Ouverture" .. (vertical and (" ×" .. n) or ""), f, x, M(34), ST.A(P.texte, 255 * a), M(3.6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        ST.Etiquette("·  " .. caisse.nom .. "  ·  " .. Nombre(caisse.prix * n) .. " pts débités", f, x + M(16), M(34), ST.A(P.dim, 255 * a), M(3.6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        ST.Etiquette("Le tirage est déjà fait par le serveur", f, w - mg, M(34), ST.A(P.dim, 255 * a), M(3.6), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local function PeindrePiste(s, i, b, w, h)
        local t = CurTime() - voile.debut
        local zx, zy, zw, zh = 0, 0, w, h
        if not vertical then zy, zh = M(DEBORD), h - M(DEBORD) * 2 end
        FondPiste(zx, zy, zw, zh, vertical, caisse.prestige)
        local f = math.Clamp(t / b.fin, 0, 1)
        local arrete = f >= 1
        local distance = AVANT * pas + b.decalage
        -- on part de la 5e carte : la bande est pleine des deux cotes du repere des la premiere image
        local depart = 4 * pas
        local pos = depart + Freinage(f) * (distance - depart)
        if arrete then pos = distance - b.decalage * ST.Rebond((t - b.fin) / RECENTRAGE) end
        local idx = math.floor((pos + pas / 2) / pas)
        local vitesse = (distance - depart) * 4 * (1 - f) ^ 3 / b.fin
        if idx ~= b.derniere and not arrete then
            b.derniere = idx
            if i == n then ST.Tic(vitesse / (pas * 12)) end
        end
        -- montee de tension sur la fin de la derniere bande (le son dure 1,7 s) ; rien en ouverture rapide
        if i == n and not b.tension and not r.rapide and b.fin - t <= 1.75 and b.fin - t > 1.2 then
            b.tension = true
            ST.Son("roulette_tension", 0.8)
        end
        local flou = math.Clamp(vitesse / (pas * 22), 0, 1)
        local base = (vertical and (zh / 2 - ch / 2) or (zw / 2 - cw / 2)) - pos
        local e = arrete and math.Clamp((t - b.fin) / 0.3, 0, 1) or 0
        DessinerCartes(s, b.cartes, base, vertical, zx, zy, zw, zh, arrete and (AVANT + 1) or nil, e, flou, cw, ch)
        if vertical then
            -- les cartes naissent et meurent dans l'ombre, en haut et en bas de la colonne
            ST.DegradeBas(1, 0, w - 2, h * 0.2, P.fond, 255)
            ST.DegradeHaut(1, h * 0.8, w - 2, h * 0.2, P.fond, 255)
        end
        if arrete and not b.arret then
            b.arret = true
            b.tArret = CurTime()
            -- (29/09) un seul son d'arret, a la derniere bande : en serie (x2..x5) les arrets se chevauchaient ;
            -- puis un seul son de gain, celui de la plus haute rarete tiree (voile.Think)
            if i == n then timer.Simple(0.06, function() ST.Son("roulette_arret", 0.8) end) end
            local ox, oy = s:LocalToScreen(0, 0)
            Braises(b.cartes[AVANT + 1], ox + zx + zw / 2, oy + zy + zh / 2)
            local o = b.cartes[AVANT + 1]
            if not revele and o.rarete == plusRare and REVELATION[o.rarete] then
                revele = true
                local arme, nom = LBDH_Caisses.ArmeEtNom(o)
                local sous = (arme and (arme .. " · ") or "") .. (nom or "")
                local chance = LBDH_Caisses.ChanceRarete and LBDH_Caisses.UnSur and LBDH_Caisses.UnSur(LBDH_Caisses.ChanceRarete(caisse, o.rarete))
                if chance and chance ~= "" then sous = sous .. "  ·  " .. chance end
                local ty = vertical and (oy + zy + zh / 2) or (oy + zy + zh + M(78))
                LBDH_Caisses.Revelation(o.rarete, ox + zx + zw / 2, oy + zy + zh / 2, ty, sous)
            end
        end
        if arrete then
            local ta = t - b.fin
            local o = b.cartes[AVANT + 1]
            local gx, gy = zx + zw / 2, zy + zh / 2
            if ta < ECLAT and (BRAISES[o.rarete] or 0) > 0 then
                -- l'eclat grandit et s'eteint
                local k = ta / ECLAT
                local ox, oy = s:LocalToScreen(0, 0)
                ST.Lueur(gx, gy, cw * (0.6 + 2.6 * k), ch * (0.6 + 2.6 * k), ST.CouleurRarete(o.rarete), 235 * (1 - k) ^ 1.5,
                    { ox + zx, oy + zy, ox + zx + zw, oy + zy + zh })
            end
        end
    end

    for i, b in ipairs(bandes) do
        local pi = pistes[i]
        local piste = vgui.Create("DPanel", voile)
        piste:SetPos(pi.x, pi.y)
        piste:SetSize(pi.w, pi.h)
        piste:SetMouseInputEnabled(false)
        piste.Paint = function(s, w, h) PeindrePiste(s, i, b, w, h) end
    end

    voile.PaintOver = function()
        for i, pi in ipairs(pistes) do
            local b = bandes[i]
            local e = b.tArret and math.Clamp(1 - (CurTime() - b.tArret) / 0.5, 0, 1) or 0
            Repere(pi.x, pi.y, pi.w, pi.h, vertical, e, caisse.prestige)
        end
    end
    voile.Think = function(s)
        -- 11/11 : le son et l'eclair du gain a l'heure habituelle ; mais la page du resultat attend que la
        -- revelation (Legendaire, Heroique) soit passee : sinon la vue changeait sous l'effet (×2 a ×5)
        if not s.sonne and CurTime() - s.debut > duree + 0.6 then
            s.sonne = true
            local m = r.objets[1].o
            for _, t in ipairs(r.objets) do
                if LBDH_Caisses.RangRarete[t.o.rarete] > LBDH_Caisses.RangRarete[m.rarete] then m = t.o end
            end
            ST.Son("gain_" .. m.rarete)
            if m.rarete == "heroique" then ST.Flash(ST.CouleurRarete("heroique"), 1)
            elseif m.rarete == "legendaire" then ST.Flash(ST.CouleurRarete("legendaire"), 0.8)
            elseif m.rarete == "distinction" then ST.Flash(ST.CouleurRarete("distinction"), 0.45) end
        end
        if not s.fini and s.sonne and not LBDH_Caisses.RevelationEnCours() then
            s.fini = true
            local meilleur = r.objets[1].o
            for _, t in ipairs(r.objets) do
                if LBDH_Caisses.RangRarete[t.o.rarete] > LBDH_Caisses.RangRarete[meilleur.rarete] then meilleur = t.o end
            end
            ETAT.resultat = {
                caisse = caisse.id, objets = r.objets, t = CurTime(),
                cartes = (not vertical) and bandes[1].cartes or nil, decalage = 0,   -- la bande s'est calee sur le gagnant
            }
            Resultat = nil
            LBDH_Caisses.Ouverture = nil
            local pendant = LBDH_Caisses.EtatEnAttente ~= nil
            Terminer()
            -- meme ecran, sans fondu : la bande statique reprend exactement la ou la roulette s'arrete
            if not pendant and menu.Reconstruire then menu.Reconstruire(true) end
            if IsValid(s) then s:Remove() end
        end
    end
    voile.OnMousePressed = function() end
end

--------------------------------------------------------------------------------
--                                 VENTE                                       --
--------------------------------------------------------------------------------
local function VendreIds(ids)
    net.Start("lbdh_caisses_vendre")
    net.WriteUInt(#ids, 8)
    for _, id in ipairs(ids) do net.WriteString(id) end
    net.SendToServer()
end
LBDH_Caisses.VendreIds = VendreIds


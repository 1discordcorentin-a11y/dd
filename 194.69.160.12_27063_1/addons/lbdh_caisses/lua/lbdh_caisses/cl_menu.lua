-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_menu.lua
--[[
    LBDH - Intendance : le menu (direction « E », 17/09).

    Plein ecran, sans panneau flottant : le jeu floute et tres sombre derriere, une
    barre de 94 px (marque, onglets Caisses / Paquetage / Marche / Echanges / Collection /
    Registre, solde, « + » vers la page des points du site, reglages, sons, fermer) soulignee d'un filet laiton,
    puis l'ecran courant (LBDH_Caisses.Ecrans[id], construits dans cl_ecran_*.lua).
    Le corps prend toute la largeur : chaque ecran pose ses marges (ST.MARGE), la
    bande de la roulette va d'un bord a l'autre. La roulette (cl_roulette.lua) se pose
    par-dessus la scene de la page d'une caisse.
]]

local C = LBDH_Caisses.Config
local ST = LBDH_Caisses.Style
local P = ST.P
local S, M, Police, Titre, Maj = ST.S, ST.M, ST.Police, ST.Titre, ST.Maj

local ETAT = LBDH_Caisses.Etat or {}
LBDH_Caisses.Etat = ETAT
ETAT.caisse = ETAT.caisse or C.Caisses[1].id
ETAT.multiple = ETAT.multiple or 1
ETAT.rapide = cookie.GetNumber("lbdh_caisses_rapide", 0) == 1
ETAT.sons = cookie.GetNumber("lbdh_caisses_sons", 1) == 1
ETAT.ecran = ETAT.ecran or "caisses"

local D = ST.Design
LBDH_Caisses.Ecrans = LBDH_Caisses.Ecrans or {}

function LBDH_Caisses.CaisseChoisie() return LBDH_Caisses.CaisseInfo(ETAT.caisse) or C.Caisses[1] end

--------------------------------------------------------------------------------
--                                 OUTILS                                      --
--------------------------------------------------------------------------------
-- 1250 -> « 1 250 »
function LBDH_Caisses.Nombre(n)
    local s = tostring(math.floor(n or 0))
    local signe = ""
    if string.sub(s, 1, 1) == "-" then signe, s = "-", string.sub(s, 2) end
    local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
    return signe .. string.Trim(out)
end
local Nombre = LBDH_Caisses.Nombre

local function Pct(p)
    local v = p * 100
    -- 7/100*100 vaut 7,000000000000001 : un entier reste un entier
    if v >= 9.95 or math.abs(v - math.Round(v)) < 0.005 then return math.Round(v) .. " %" end
    if v >= 0.995 then return (string.gsub(string.format("%.1f %%", v), "%.", ",")) end
    return (string.gsub(string.format("%.2f %%", v), "%.", ","))
end
LBDH_Caisses.Pct = Pct

-- « il y a 4 min », depuis un os.time() du serveur.
function LBDH_Caisses.IlYA(t)
    local d = math.max(0, os.time() - (t or 0))
    if d < 60 then return "à l'instant" end
    if d < 3600 then return "il y a " .. math.floor(d / 60) .. " min" end
    if d < 86400 then return "il y a " .. math.floor(d / 3600) .. " h" end
    return "il y a " .. math.floor(d / 86400) .. " j"
end

-- « Aujourd'hui 21:14 », « Hier 23:02 », « 11 sept. 19:20 ».
local MOIS = { "janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août", "sept.", "oct.", "nov.", "déc." }
function LBDH_Caisses.DateCourte(t)
    t = t or 0
    local now = os.time()
    local jour, hm = os.date("%Y-%m-%d", t), os.date("%H:%M", t)
    if jour == os.date("%Y-%m-%d", now) then return "Aujourd'hui " .. hm end
    if jour == os.date("%Y-%m-%d", now - 86400) then return "Hier " .. hm end
    return tonumber(os.date("%d", t)) .. " " .. (MOIS[tonumber(os.date("%m", t))] or "") .. " " .. hm
end

-- Objets d'une caisse : toutes les raretes qu'elle peut donner (sans les extras tant
-- que lbdh_extras n'est pas la, comme le tirage du serveur).
function LBDH_Caisses.Contenu(caisse)
    local liste = {}
    for _, o in ipairs(LBDH_Caisses.Objets) do
        if (caisse.chances[o.rarete] or 0) > 0 and LBDH_Caisses.ObjetDisponible(o, caisse) then liste[#liste + 1] = o end
    end
    return liste
end

-- Chance reelle de chaque objet POUR MOI : ce que je possede sort du tirage.
function LBDH_Caisses.ChancesObjets(caisse)
    local total = 0
    for _, v in pairs(caisse.chances) do total = total + v end
    local poids, res = {}, {}
    local contenu = LBDH_Caisses.Contenu(caisse)
    for _, o in ipairs(contenu) do
        if o.repetable or not LBDH_Caisses.JePossede(o.id) then
            poids[o.rarete] = (poids[o.rarete] or 0) + o.poids
        end
    end
    for _, o in ipairs(contenu) do
        if o.repetable or not LBDH_Caisses.JePossede(o.id) then
            res[o.id] = caisse.chances[o.rarete] / total * o.poids / poids[o.rarete]
        end
    end
    return res
end

-- Chance d'une rarete dans une caisse (0..1).
function LBDH_Caisses.ChanceRarete(caisse, rarete)
    local total = 0
    for _, v in pairs(caisse.chances) do total = total + v end
    if total <= 0 then return 0 end
    return (caisse.chances[rarete] or 0) / total
end

-- Rarete la plus haute que la caisse peut donner.
function LBDH_Caisses.RareteMax(caisse)
    local meilleure
    for _, r in ipairs(C.Raretes) do
        if (caisse.chances[r.id] or 0) > 0 then meilleure = r.id end
    end
    return meilleure or C.Raretes[1].id
end

-- Ma collection : objets possedes (hors lots), tries par rarete puis nom.
function LBDH_Caisses.MesObjets()
    local out = {}
    for _, o in ipairs(LBDH_Caisses.Collectionnables()) do
        if LBDH_Caisses.JePossede(o.id) then out[#out + 1] = o end
    end
    return out
end

function LBDH_Caisses.ValeurInventaire()
    local total = 0
    for _, o in ipairs(LBDH_Caisses.MesObjets()) do total = total + LBDH_Caisses.ValeurObjet(o) end
    return total
end

function LBDH_Caisses.TrierObjets(liste, tri)
    table.sort(liste, function(a, b)
        if tri == "nom" then
            if (a.titre or "") ~= (b.titre or "") then return (a.titre or "") < (b.titre or "") end
            return a.nom < b.nom
        end
        -- (03/10) plus de cote affichee : les tris « plus / moins rares » suivent la rarete
        local ra, rb = LBDH_Caisses.RangRarete[a.rarete] or 0, LBDH_Caisses.RangRarete[b.rarete] or 0
        -- ce qui ne se revend pas (extras, lots) reste a la fin, comme du temps de la cote
        local va = LBDH_Caisses.Vendable(a) and ra or 0
        local vb = LBDH_Caisses.Vendable(b) and rb or 0
        if tri == "valeur_asc" then
            if va ~= vb then return va < vb end
        elseif tri == "valeur" then
            if va ~= vb then return va > vb end
        end
        if ra ~= rb then return ra > rb end
        if (a.titre or "") ~= (b.titre or "") then return (a.titre or "") < (b.titre or "") end
        return a.nom < b.nom
    end)
    return liste
end

-- Recherche « garand den » : tous les mots dans arme + nom.
function LBDH_Caisses.Correspond(o, recherche)
    if not recherche or recherche == "" then return true end
    local texte = string.lower((o.titre or "") .. " " .. (o.nom or ""))
    for mot in string.gmatch(string.lower(recherche), "%S+") do
        if not string.find(texte, mot, 1, true) then return false end
    end
    return true
end

-- « Kar98k », « Feuillage » : l'arme (ou rien pour un extra / un lot) et le nom.
function LBDH_Caisses.ArmeEtNom(o)
    local t = o.titre
    if not t or t == "" or t == "Extra" or t == "Lot" then return nil, o.nom or "" end
    return t, o.nom or ""
end

local function AcheterPoints()
    if IsValid(LBDH_Caisses.Menu) then LBDH_Caisses.Menu:Remove() end
    if concommand.GetTable()["lbdh_boutique"] then
        RunConsoleCommand("lbdh_boutique")
    else
        gui.OpenURL(C.URLBoutique)
    end
end
LBDH_Caisses.AcheterPoints = AcheterPoints

function LBDH_Caisses.Aller(ecran)
    if ETAT.ecran ~= ecran then ST.Son("onglet") end
    -- 11/11 : l'onglet Caisses, recliqué sur un résultat, ramène à la vitrine
    if ETAT.ecran == ecran and ecran == "caisses" and ETAT.resultat and not LBDH_Caisses.RouletteEnCours then
        ETAT.resultat = nil
    end
    ETAT.ecran = ecran
    local fr = LBDH_Caisses.Menu
    if IsValid(fr) and fr.Reconstruire then fr.Reconstruire() end
end

function LBDH_Caisses.Rafraichir()
    local fr = LBDH_Caisses.Menu
    if IsValid(fr) and fr.Reconstruire then fr.Reconstruire(true) end
end

--------------------------------------------------------------------------------
--                            BRIQUES D'INTERFACE                              --
--------------------------------------------------------------------------------
-- Bouton generique (DButton sans texte natif). sonSurvol : petit son a l'entree
-- (boutons principaux seulement, jamais dans les listes qui defilent).
function LBDH_Caisses.Bouton(parent, peindre, clic, sonSurvol)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetCursor("hand")
    b.Paint = peindre
    b.DoClick = function(s)
        ST.Son("clic")
        if clic then clic(s) end
    end
    if sonSurvol then b.OnCursorEntered = function() ST.Son("survol", 0.25) end end
    return b
end

-- Bouton dimensionne par son texte. style : plein | contour | gris | texte.
-- textes : le texte, ou une liste (le bouton prend la largeur du plus long) ; lire()
-- renvoie le texte courant ; actif : bool ou fonction.
function LBDH_Caisses.BoutonTexte(parent, textes, style, taille, clic, lire, actif)
    taille = taille or 16
    local larg = 0
    for _, t in ipairs(istable(textes) and textes or { textes }) do
        larg = math.max(larg, ST.LargeurBouton(t, taille))
    end
    local b = LBDH_Caisses.Bouton(parent, function(s, w, h)
        ST.Bouton(s, w, h, lire and lire() or (istable(textes) and textes[1] or textes), style, taille, isfunction(actif) and actif() or actif)
    end, clic, true)
    b:SetSize(larg, M(taille * 1.25 + 30))
    return b
end

-- Rangee de puces (filtres, onglets secondaires). choix = { {id, nom|fonction} } ;
-- lire() -> id courant. Le panneau prend la largeur de ses puces.
function LBDH_Caisses.Puces(parent, choix, lire, surChoix)
    local p = vgui.Create("DPanel", parent)
    p.Paint = function() end
    local x = 0
    for _, c in ipairs(choix) do
        local nom = c[2]
        local b = LBDH_Caisses.Bouton(p, function(s, w, h)
            ST.Chip(s, w, h, nom, lire() == c[1])
        end, function() surChoix(c[1]) end)
        b:SetSize(ST.LargeurChip(ST.TexteBouton(nom)), M(36))
        b:SetPos(x, 0)
        x = x + b:GetWide() + M(10)
    end
    p:SetSize(math.max(0, x - M(10)), M(36))
    return p
end

-- En-tete d'un ecran : grand titre Oswald a gauche, outils a droite (tete:Ajouter(panel)).
function LBDH_Caisses.Tete(parent, titre, sous)
    local tete = vgui.Create("DPanel", parent)
    tete:Dock(TOP)
    tete:SetTall(M(52))
    tete:DockMargin(0, 0, 0, M(22))
    tete.t0 = LBDH_Caisses.DebutCascade()
    tete.Paint = function(s, w, h)
        local f = Titre(40, 600)
        local e = ST.Ease((CurTime() - s.t0) / 0.35)
        -- une barre d'accent devant le titre : elle grandit a l'arrivee
        if ST.V3() then
            if e > 0.05 then ST.Pilule(0, h / 2 - M(15) * e, M(4), M(30) * e, ST.A(P.accent, 255 * e)) end
        else
            ST.Rect(0, h / 2 - M(15) * e, M(4), M(30) * e, ST.A(P.accent, 255 * e))
        end
        local tw = M(20) + ST.Etiquette(titre, f, M(20) - M(14) * (1 - e), h / 2, ST.A(P.texte, 255 * e), M(3.2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if sous then
            local x = tw + M(22)
            if isfunction(sous) then sous(x, h / 2, w) else ST.Texte(sous, Police(15, 400), x, h / 2 + M(7), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        end
    end
    tete.Ajouter = function(self, panel, largeur)
        panel:SetParent(self)
        panel:Dock(RIGHT)
        panel:SetWide(largeur or panel:GetWide())
        local marge = (self:GetTall() - panel:GetTall()) / 2
        panel:DockMargin(M(14), marge, 0, marge)
        return panel
    end
    return tete
end

-- Zone d'un ecran a colonne : colonne a gauche (filet ivoire), contenu a droite.
-- Renvoie colonne, zone.
function LBDH_Caisses.DeuxZones(corps)
    local cadre = vgui.Create("DPanel", corps)
    cadre:Dock(FILL)
    cadre:DockPadding(ST.MARGE, M(34), ST.MARGE, M(40))
    cadre.Paint = function() end
    local col = vgui.Create("DPanel", cadre)
    col:Dock(LEFT)
    col:SetWide(M(D.colonneGauche))
    col:DockPadding(0, 0, M(30), 0)
    col.Paint = function(_, w, h) ST.Rect(w - 1, 0, 1, h, ST.V3() and P.ligne or P.i10) end
    local zone = vgui.Create("DPanel", cadre)
    zone:Dock(FILL)
    zone:DockMargin(M(34), 0, 0, 0)
    zone.Paint = function() end
    return col, zone
end

-- Etiquette de section (« RARETÉ », « ÉTAT DE SERVICE »).
function LBDH_Caisses.Section(parent, texte, haut)
    local e = vgui.Create("DPanel", parent)
    e:Dock(TOP)
    e:SetTall(M(18))
    e:DockMargin(0, haut or M(8), 0, M(10))
    e.Paint = function(_, w, h) ST.Sur(texte, 0, h / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    return e
end

-- Liste de filtres d'une colonne : { {id, nom, couleur?, nombre?}, ... }, lire() -> id courant.
function LBDH_Caisses.ListeFiltre(parent, choix, lire, surChoix)
    for _, c in ipairs(choix) do
        local b = LBDH_Caisses.Bouton(parent, function(s, w, h)
            local on = lire() == c[1]
            local e = ST.Lisser(s, "survolE", (on or s:IsHovered()) and 1 or 0, 14)
            local x = M(14)
            if ST.V3() then
                -- v3 : ligne choisie en Surface3, survol en Surface2, coins ronds ; rarete en point rond
                if on then ST.Boite(0, 0, w, h, P.s3, M(6))
                elseif e > 0.01 then ST.Boite(0, 0, w, h, ST.Melange(P.s1, P.s2, e), M(6)) end
                if c[3] then
                    ST.Point(x + M(5), h / 2, M(10), c[3])
                    x = x + M(22)
                end
            else
                ST.Rect(0, 0, w, h, ST.V(P.texte, (on and 0.08 or 0.04) * e))
                if on then ST.Rect(0, 0, M(2), h, P.accent) end
                if c[3] then
                    ST.Carre(x, h / 2 - M(5), M(10), c[3])
                    x = x + M(22)
                end
            end
            ST.Texte(c[2], Police(16, on and 500 or 400), x, h / 2, on and P.texte or ST.Melange(P.texte2, P.texte, e), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if c[4] then ST.Texte(tostring(c[4]), Police(14, 400), w - M(14), h / 2, P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
        end, function() surChoix(c[1]) end)
        b:Dock(TOP)
        b:SetTall(M(40))
        b:DockMargin(0, 0, 0, M(2))
    end
end

-- Carte de chiffre (« VALEUR TOTALE », « CAISSES OUVERTES »). style : nil | "accent".
-- valeur et sous : texte ou fonction ; jauge : 0..1 ou fonction (facultatif).
function LBDH_Caisses.CarteValeur(parent, etiquette, valeur, sous, style, jauge)
    local c = vgui.Create("DPanel", parent)
    c:Dock(TOP)
    c:SetTall(M((style == "accent" and 124 or 104) + (jauge and 14 or 0)))
    c:DockMargin(0, 0, 0, M(14))
    c.t0 = LBDH_Caisses.DebutCascade()
    c.Paint = function(s, w, h)
        if ST.V3() then
            -- v3 : carte opaque a coins ronds (l'accent : teintee d'or, filet or)
            if style == "accent" then ST.BoiteFilet(0, 0, w, h, ST.Melange(P.s1, P.accent, 0.08), ST.Melange(P.ligne, P.accent, 0.55), M(10))
            else ST.BoiteFilet(0, 0, w, h, P.s1, P.ligne, M(10)) end
        elseif style == "accent" then
            ST.DegradeBas(0, 0, w, h, ST.V(P.accent, 0.14))
            ST.Contour(0, 0, w, h, P.a60)
        else
            ST.Cadre(0, 0, w, h, P.i4, P.i10)
        end
        local x, y = M(20), M(18)
        ST.Sur(etiquette, x, y, P.dim)
        local v = isfunction(valeur) and valeur() or valeur
        local fv = style == "accent" and Titre(38, 600) or Titre(26, 600)
        ST.Texte(ST.Tronquer(v, fv, w - x * 2), fv, x, y + M(20), style == "accent" and P.accent or P.texte)
        local s2 = isfunction(sous) and sous() or sous
        if s2 then ST.Texte(ST.Tronquer(s2, Police(14, 400), w - x * 2), Police(14, 400), x, y + (style == "accent" and M(66) or M(54)), P.dim) end
        if jauge then
            local part = math.Clamp(isfunction(jauge) and jauge() or jauge, 0, 1) * ST.Ease((CurTime() - s.t0) / 0.8)
            if ST.V3() then
                ST.Pilule(x, h - M(19), w - x * 2, M(4), P.s3)
                if part > 0 then ST.Pilule(x, h - M(19), math.max(M(4), (w - x * 2) * part), M(4), P.accent) end
            else
                ST.Rect(x, h - M(18), w - x * 2, M(3), P.i10)
                if part > 0 then ST.Rect(x, h - M(18), math.max(M(3), (w - x * 2) * part), M(3), P.accent) end
            end
        end
    end
    return c
end

-- Texte d'aide d'une colonne, coupe a sa largeur.
function LBDH_Caisses.Aide(parent, texte, cote)
    local a = vgui.Create("DPanel", parent)
    a:Dock(cote or TOP)
    a:SetTall(M(62))
    a:DockMargin(0, M(4), 0, M(10))
    a.Paint = function(s, w, h)
        local f = Police(14, 400)
        local y = 0
        for ligne in string.gmatch(ST.Couper(texte, f, w), "[^\n]+") do
            ST.Texte(ligne, f, 0, y, P.dim)
            y = y + M(19)
        end
        if s:GetTall() ~= y + M(2) then s:SetTall(y + M(2)) end
    end
    return a
end

-- Champ de recherche (DTextEntry habille). surChangement(texte). cle : ETAT[cle].
function LBDH_Caisses.Recherche(parent, largeur, texte, surChangement, cle)
    cle = cle or "recherche"
    local cadre = vgui.Create("DPanel", parent)
    local champ
    cadre.Paint = function(s, w, h)
        local e = ST.Lisser(s, "focusE", (IsValid(champ) and champ:HasFocus()) and 1 or 0, 12)
        if ST.V3() then
            -- v3 : champ opaque a coins ronds, filet or au focus, loupe Phosphor (sinon la loupe dessinee)
            ST.BoiteFilet(0, 0, w, h, P.s1, ST.Melange(P.ligne, P.accent, e), M(8))
            if ST.Icone("magnifying-glass", M(19), h / 2, M(18), ST.Melange(P.dim, P.texte2, e)) then return end
        else
            ST.Cadre(0, 0, w, h, P.noir, ST.Melange(P.i16, P.accent, e))
        end
        surface.SetDrawColor(P.dim)
        surface.DrawOutlinedRect(M(13), h / 2 - M(6), M(10), M(10), 1)
        surface.DrawLine(M(21), h / 2 + M(3), M(26), h / 2 + M(8))
    end
    champ = vgui.Create("DTextEntry", cadre)
    champ:Dock(FILL)
    champ:DockMargin(M(34), M(2), M(8), M(2))
    champ:SetFont(ST.PoliceChamp(15, 400))   -- (dessinee telle quelle : taille Manrope saine)
    champ:SetTextColor(P.texte)
    champ:SetCursorColor(P.accent)
    champ:SetHighlightColor(Color(P.accent.r, P.accent.g, P.accent.b, 40))
    champ:SetPlaceholderText(texte or "Chercher…")
    champ:SetPlaceholderColor(P.dim)
    champ:SetPaintBackground(false)
    champ:SetDrawLanguageID(false)
    champ:SetValue(ETAT[cle] or "")
    -- l'ecran se reconstruit apres une courte pause de frappe, puis le champ reprend
    -- le clavier (un rendu a chaque touche perdrait le curseur)
    champ.OnChange = function(s)
        local v = s:GetValue()
        ETAT[cle] = v
        timer.Create("lbdh_caisses_recherche_" .. cle, 0.35, 1, function()
            ETAT[cle .. "Active"] = true
            surChangement(v)
        end)
    end
    champ.OnLoseFocus = function() ETAT[cle .. "Active"] = false end
    if ETAT[cle .. "Active"] then
        champ:RequestFocus()
        champ:SetCaretPos(#(ETAT[cle] or ""))
    end
    cadre.champ = champ
    cadre:SetSize(largeur or M(250), M(36))
    return cadre
end

-- Tableau (marche, registre). colonnes = { { nom, w = px | nil (reste), droite = bool } }.
-- Renvoie { Ligne(couleur, peindre, clic) -> rangee, Vide(msg), defil } ; peindre(s, w, h, cols)
-- avec cols[i] = { x, w, droite }.
function LBDH_Caisses.Tableau(parent, colonnes, hauteurLigne)
    local tab = {}
    local function Cols(w)
        local fixe, libres = M(20) + M(20), 0
        for _, c in ipairs(colonnes) do
            if c.w then fixe = fixe + M(c.w) else libres = libres + 1 end
        end
        local reste = math.max(0, w - fixe - M(16) * (#colonnes - 1))
        local out, x = {}, M(20)
        for i, c in ipairs(colonnes) do
            local cw = c.w and M(c.w) or math.floor(reste / math.max(libres, 1))
            out[i] = { x = x, w = cw, droite = c.droite }
            x = x + cw + M(16)
        end
        return out
    end
    tab.Cols = Cols

    local tete = vgui.Create("DPanel", parent)
    tete:Dock(TOP)
    tete:SetTall(M(30))
    tete:DockMargin(0, 0, 0, M(8))
    tete.Paint = function(_, w, h)
        for i, c in ipairs(Cols(tab.largeurLigne or (w - M(14)))) do
            local def = colonnes[i]
            ST.Etiquette(def.nom, Titre(13, 500), def.droite and (c.x + c.w) or c.x, h / 2 - M(2), P.dim, M(3.4), def.droite and TEXT_ALIGN_RIGHT or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        ST.Rect(0, h - 1, w - M(14), 1, ST.V3() and P.ligne or P.a30)
    end

    local defil = ST.Defilement(parent)
    defil:Dock(FILL)
    tab.defil = defil

    local nb = 0
    function tab.Ligne(couleur, peindre, clic)
        local r = clic and LBDH_Caisses.Bouton(nil, nil, clic) or vgui.Create("DPanel")
        defil:AddItem(r)
        r:Dock(TOP)
        r:SetTall(M(hauteurLigne or 56))
        r:DockMargin(0, 0, 0, M(6))
        nb = nb + 1
        r.t0, r.rang = LBDH_Caisses.DebutCascade(), math.min(nb, 14)
        r.Paint = function(s, w, h)
            tab.largeurLigne = w
            -- les lignes arrivent l'une apres l'autre
            ST.Entree(s, 0.25, 0.03)
            local he = ST.Lisser(s, "survolE", (s:IsHovered() or s:IsChildHovered()) and 1 or 0, 12)
            if ST.V3() then
                -- v3 : ligne opaque a coins ronds ; la couleur en trait arrondi a gauche
                ST.BoiteFilet(0, 0, w, h, ST.Melange(P.s1, P.s2, he), ST.Melange(P.ligne, P.ligne2, he), M(8))
                if couleur then ST.Pilule(M(6), M(10), M(3), h - M(20), couleur) end
            else
                ST.Rect(0, 0, w, h, ST.V(P.texte, 0.03 + 0.04 * he))
                ST.Contour(0, 0, w, h, ST.V(P.texte, 0.08 + 0.12 * he))
                if couleur then ST.Rect(0, 0, M(3), h, couleur) end
            end
            peindre(s, w, h, Cols(w))
        end
        return r
    end

    function tab.Vide(msg)
        local v = vgui.Create("DPanel")
        defil:AddItem(v)
        v:Dock(TOP)
        v:SetTall(M(120))
        v.Paint = function(_, w, h)
            ST.Cadre(0, 0, w, h, P.i4, P.i10)
            ST.Texte(msg, Police(16, 400), w / 2, h / 2, P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return v
    end
    return tab
end

-- Message centre quand une grille est vide.
function LBDH_Caisses.MessageVide(parent, msg)
    local v = vgui.Create("DPanel", parent)
    v:Dock(FILL)
    v.Paint = function(_, w, h)
        ST.Cadre(0, 0, w, M(140), P.i4, P.i10)
        ST.Texte(msg, Police(16, 400), w / 2, M(70), P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return v
end

-- Clip ecran d'un panneau (pour les apercus 3D dans une liste qui defile).
function LBDH_Caisses.Clip(p)
    local dx, dy = p:LocalToScreen(0, 0)
    return { dx, dy, dx + p:GetWide(), dy + p:GetTall() }
end

-- Fleche de retour, pointe a gauche en (fx, fy) : icone Phosphor en v3 (lisse), sinon dessinee (« ← » n'existe ni
-- dans Oswald ni dans Barlow). Elle recule au survol (fx).
function LBDH_Caisses.FlecheRetour(fx, fy, col)
    if ST.V3() and ST.Icone("arrow-left", fx + M(9), fy, M(20), col) then return end
    surface.SetDrawColor(col)
    surface.DrawRect(fx, fy, M(16), 1)
    for i = 0, 1 do
        surface.DrawLine(fx, fy + i, fx + M(6), fy - M(6) + i)
        surface.DrawLine(fx, fy - i, fx + M(6), fy + M(6) - i)
    end
end

-- Fil d'Ariane d'une page de caisse : « ← CAISSES / NOM · suite ». Renvoie le panneau
-- (Dock TOP) ; droite : panneau facultatif aligne a droite.
function LBDH_Caisses.FilAriane(parent, nom, suite)
    local fil = vgui.Create("DPanel", parent)
    fil:Dock(TOP)
    fil:SetTall(M(36))
    fil.Paint = function() end
    local f = Titre(14, 500)
    local retour = LBDH_Caisses.Bouton(fil, function(s, w, h)
        local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
        local col = ST.Melange(P.dim, P.accent, e)
        LBDH_Caisses.FlecheRetour(M(4) - M(3) * e, math.floor(h / 2), col)
        ST.Etiquette("Caisses", f, M(28), h / 2, col, M(3.6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end, function() LBDH_Caisses.Aller("caisses") end, true)
    retour:Dock(LEFT)
    retour:SetWide(M(28) + ST.LargeurEtiquette("Caisses", f, M(3.6)) + M(14))
    local reste = vgui.Create("DPanel", fil)
    reste:Dock(FILL)
    reste.Paint = function(_, w, h)
        local x = 0
        ST.Texte("/", Police(15, 400), x, h / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + M(20)
        x = x + ST.Etiquette(nom, f, x, h / 2, P.texte, M(3.6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if suite then ST.Etiquette("·  " .. suite, f, x + M(16), h / 2, P.dim, M(3.6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end
    fil.Ajouter = function(self, panel)
        panel:SetParent(self)
        panel:Dock(RIGHT)
        local marge = math.max(0, (self:GetTall() - panel:GetTall()) / 2)
        panel:DockMargin(M(10), marge, 0, marge)
        return panel
    end
    return fil
end

--------------------------------------------------------------------------------
--                                 BARRE                                       --
--------------------------------------------------------------------------------
local ONGLETS = {
    { id = "caisses", nom = "Caisses", alias = { caisse = true, contenu = true } },
    -- compteur : les gains des caisses qui attendent d'etre reclames (01/10)
    { id = "inventaire", nom = "Paquetage", compteur = function() return LBDH_Caisses.NbGains and LBDH_Caisses.NbGains() or 0 end },
    { id = "marche", nom = "Marché" },
    -- echanges entre joueurs (23/10) : compteur = invitations recues
    { id = "echanges", nom = "Échanges", compteur = function() return LBDH_Caisses.NbInvitations and LBDH_Caisses.NbInvitations() or 0 end },
    { id = "collection", nom = "Collection" },
    { id = "registre", nom = "Registre" },
    -- argent du serveur -> points de caisses (22/11, cl_ecran_change.lua) ; cache si C.Change n'a aucun palier
    { id = "change", nom = "Conversion", visible = function() return #LBDH_Caisses.PaliersChange() > 0 end },
    -- reglages des raretes, caisses et skins (22/09) : gestionnaires seulement (C.Gestionnaires)
    { id = "gestion", nom = "Gestion", visible = function() return LBDH_Caisses.EstGestionnaire and LBDH_Caisses.EstGestionnaire(LocalPlayer()) end },
    -- qui a acces a la Gestion (02/10) : le proprietaire seulement (C.Proprietaires)
    { id = "acces", nom = "Accès", visible = function() return LBDH_Caisses.EstProprietaire and LBDH_Caisses.EstProprietaire(LocalPlayer()) end },
}
local function OngletActif(def) return ETAT.ecran == def.id or (def.alias and def.alias[ETAT.ecran]) or false end

local function Croix(s, w, h)
    local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
    surface.SetDrawColor(ST.Melange(P.dim, P.texte, e))
    local d = M(8)
    for i = 0, 1 do
        surface.DrawLine(w / 2 - d + i, h / 2 - d, w / 2 + d + i, h / 2 + d)
        surface.DrawLine(w / 2 - d + i, h / 2 + d, w / 2 + d + i, h / 2 - d)
    end
end

local function HautParleur(s, w, h)
    local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
    local on = ETAT.sons
    local col = ST.Melange(P.dim, P.texte, e)
    if not on then col = ST.A(P.dim, 150) end
    local cx, cy = w / 2 - M(3), h / 2
    ST.Rect(cx - M(7), cy - M(3.5), M(4), M(7), col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly({ { x = cx - M(3), y = cy - M(3.5) }, { x = cx + M(3), y = cy - M(8) }, { x = cx + M(3), y = cy + M(8) }, { x = cx - M(3), y = cy + M(3.5) } })
    if on then
        ST.Rect(cx + M(6), cy - M(4), M(2), M(8), col)
        ST.Rect(cx + M(10), cy - M(7), M(2), M(14), col)
    else
        surface.SetDrawColor(P.rouge)
        surface.DrawLine(cx - M(8), cy + M(9), cx + M(12), cy - M(10))
        surface.DrawLine(cx - M(7), cy + M(9), cx + M(13), cy - M(10))
    end
end

-- Engrenage (reglages) : anneau et huit dents en formes lissees (cl_style, PolyAA / ContourAA).
local function Engrenage(s, w, h)
    local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
    local col = ST.Melange(P.dim, P.texte, e)
    local ox, oy = s:LocalToScreen(0, 0)
    local cx, cy, r = w / 2, h / 2, M(6.5)
    local cercle = {}
    for i = 0, 23 do
        local a = i / 24 * math.pi * 2
        cercle[#cercle + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
    end
    ST.ContourAA(cercle, ox, oy, col, M(3.2))
    -- les dents tournent doucement au survol
    local rot = (s.rot or 0) + e * FrameTime() * 1.5
    s.rot = rot
    for i = 0, 7 do
        local a = i / 8 * math.pi * 2 + rot
        local ca, sa = math.cos(a), math.sin(a)
        local function Q(d, l) return { x = cx + ca * d - sa * l, y = cy + sa * d + ca * l } end
        local r1, r2, l = r + M(0.5), r + M(4), M(2.1)
        ST.PolyAA({ Q(r1, -l), Q(r2, -l * 0.75), Q(r2, l * 0.75), Q(r1, l) }, ox, oy, col)
    end
end

-- Carre borde de la barre (reglages, son, fermer) : fond sombre, filet qui passe au laiton au survol.
local function CarreBarre(icone)
    return function(s, w, h)
        local e = ST.Lisser(s, "cadreE", s:IsHovered() and 1 or 0, 14)
        ST.Rect(0, 0, w, h, ST.A(P.voile, 110 + 70 * e))
        ST.Contour(0, 0, w, h, ST.Melange(P.i16, P.a60, e))
        icone(s, w, h)
    end
end

-- Reglages du menu (bouton engrenage, 02/10) : decor anime, animations, sons, volume, ouverture rapide.
-- Animations et volume passent par la rubrique « Caisses » de LimuleLib quand elle existe (memes valeurs).
local function Regler(cle, v, defaut)
    if LimuleLib and LimuleLib.Settings and LimuleLib.Settings.GetCategory and LimuleLib.Settings.GetCategory("lbdh_caisses") then
        LimuleLib.Settings.Set("lbdh_caisses", cle, v)
    end
    defaut()
end
function LBDH_Caisses.Parametres()
    local p = LBDH_Caisses.Dialogue(M(560), M(470))
    if not p then return end
    local DEC = LBDH_Caisses.Decor
    local lignes = {
        { "Décor animé", "le dépôt derrière les caisses", function() return not (DEC and DEC.coupe) end, function(v) if DEC then DEC.Couper(not v) end end },
        { "Animations", "secousse, particules, reflets", function() return D.animations ~= false end, function(v) Regler("Animations", v, function() D.animations = v end) end },
        { "Sons", "sons du menu", function() return ETAT.sons end, function(v) ETAT.sons = v cookie.Set("lbdh_caisses_sons", v and "1" or "0") end },
        { "Ouverture rapide", "la roulette s'arrête tout de suite", function() return ETAT.rapide end, function(v) ETAT.rapide = v cookie.Set("lbdh_caisses_rapide", v and "1" or "0") end },
    }
    local x0, y0, lh = M(34), M(96), M(58)
    p.Contenu = function(s, pw, ph)
        LBDH_Caisses.TitreDialogue("Paramètres", x0, M(46))
        local vy = y0 + #lignes * lh + M(26)
        ST.Texte("Volume", Police(17, 500), x0, vy, P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    for i, l in ipairs(lignes) do
        local b = LBDH_Caisses.Bouton(p, function(s, w, h)
            local on = l[3]()
            local e = ST.Lisser(s, "onE", on and 1 or 0, 14)
            local sv = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
            ST.Rect(0, h - 1, w, 1, ST.V3() and P.ligne or P.i8)
            ST.Texte(l[1], Police(17, 500), 0, h / 2 - M(9), ST.Melange(P.texte2, P.texte, math.max(e, sv)), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Texte(l[2], Police(14, 400), 0, h / 2 + M(12), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Interrupteur(w - M(44), h / 2 - M(11), on, e)
        end, function() l[4](not l[3]()) end)
        b:SetPos(x0, y0 + (i - 1) * lh)
        b:SetSize(p:GetWide() - x0 * 2, lh)
    end
    -- volume : cinq crans
    local crans = { 0, 0.25, 0.5, 0.75, 1 }
    local cw = M(62)
    for i, v in ipairs(crans) do
        local b = LBDH_Caisses.Bouton(p, function(s, w, h)
            ST.Chip(s, w, h, v == 0 and "Muet" or (math.Round(v * 100) .. " %"), math.abs((ST.volume or 1) - v) < 0.13)
        end, function() Regler("Volume", v, function() ST.volume = v end) ST.Son("onglet") end)
        b:SetSize(cw, M(34))
        b:SetPos(p:GetWide() - x0 - (#crans - i + 1) * (cw + M(6)) + M(6), y0 + #lignes * lh + M(26) - M(17))
    end
    local ok = LBDH_Caisses.BoutonTexte(p, "Fermer", "plein", 16, LBDH_Caisses.FermerDialogue)
    ok:SetSize(M(180), M(50))
    ok:SetPos(p:GetWide() - x0 - M(180), p:GetTall() - M(30) - M(50))
end

-- Barre v3 (07/11, ébauche A de CAISSES-V3-EBAUCHES.html) : bandeau opaque de 76 px, pastille LBDH en or,
-- onglets icône + nom (soulignement or qui glisse), solde dans une pastille (pièces, nombre, « pts », « + » or),
-- réglages, son et fermer en boutons ronds. Mêmes onglets et mêmes actions que la barre d'avant.
local ICONES_ONGLETS = { caisses = "package", inventaire = "backpack", marche = "storefront", echanges = "arrows-left-right",
    collection = "books", registre = "scroll", change = "hand-coins", gestion = "sliders-horizontal", acces = "key" }

-- repli : sans la police Phosphor chez le joueur, le dessin de la barre d'avant (croix, haut-parleur, engrenage)
local function BoutonRond(parent, icone, clic, repli, bulle)
    local b = LBDH_Caisses.Bouton(parent, function(s, w, h)
        local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
        if e > 0.01 then ST.Boite(0, 0, w, h, ST.Melange(P.s1, P.s3, e), M(6)) end
        local nom, col = icone(s)
        if not ST.Icone(nom, w / 2, h / 2, M(22), col or ST.Melange(P.texte2, P.texte, e)) and repli then repli(s, w, h) end
        if bulle then
            local t = isfunction(bulle) and bulle() or bulle
            if s.bulle ~= t then s.bulle = t s:SetTooltip(t) end
        end
    end, clic, true)
    return b
end

local function BarreV3(cadre)
    local H = ST.HauteurBarre()
    local barre = vgui.Create("DPanel", cadre)
    barre:Dock(TOP)
    barre:SetTall(H)
    -- (même marge que la page : la marque et Fermer tombent au droit de la fiche, du fil et du rail)
    barre:DockPadding(ST.MARGE, 0, ST.MARGE, 0)
    barre.Paint = function(_, w, h)
        ST.Rect(0, 0, w, h, ST.A(P.fond, 240))
        ST.Rect(0, h - 1, w, 1, P.ligne)
    end

    -- marque (11/11, « le logo LBDH est moche ») : le vrai logo du serveur (lettres seules, sans la devise),
    -- un filet, puis « Caisses ». Repli sur le mot LBDH si le logo manque.
    local marque = vgui.Create("DPanel", barre)
    marque:Dock(LEFT)
    local fN = Police(16, 700)
    local logo = Material(C.Logo or "lbdh/intendance/logo.png", "smooth mips")
    local v0, v1 = 0.03, 0.62                                -- bande des lettres dans l'image 1024x512
    local lh = math.floor(H * 0.42)
    local lw = math.floor(lh * 1024 / ((v1 - v0) * 512))
    marque:SetWide(lw + M(32) + ST.Largeur("Caisses", fN) + M(36))
    marque.Paint = function(_, w, h)
        if logo and not logo:IsError() then
            surface.SetMaterial(logo)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRectUV(0, math.floor((h - lh) / 2), lw, lh, 0, v0, 1, v1)
        else
            ST.Texte("LBDH", Police(20, 700), 0, h / 2, P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        ST.Rect(lw + M(16), math.floor(h / 2 - M(12)), 1, M(24), P.ligne2)
        ST.Texte("Caisses", fN, lw + M(32), h / 2, P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local cote = M(44)
    local marge = (H - cote) / 2
    local fermer = BoutonRond(barre, function() return "x" end, function() LBDH_Caisses.Menu:Remove() end, Croix, "Fermer (Échap)")
    fermer:Dock(RIGHT)
    fermer:SetWide(cote)
    fermer:DockMargin(M(6), marge, 0, marge)

    -- editeur de design (cl_design.lua, commande lbdh_design) : proprietaires seulement, quand l'editeur est ouvert
    if LBDH_Caisses.OuvrirDesign and LBDH_Caisses.EditeurOuvert and LBDH_Caisses.EstProprietaire(LocalPlayer()) then
        local design = LBDH_Caisses.Bouton(barre, function(s, w, h) ST.Chip(s, w, h, "Design", false) end, function() LBDH_Caisses.OuvrirDesign() end)
        design:Dock(RIGHT)
        design:SetWide(ST.LargeurChip("Design"))
        design:DockMargin(M(10), (H - M(36)) / 2, 0, (H - M(36)) / 2)
    end

    local son = BoutonRond(barre, function()
        if ETAT.sons then return "speaker-high" end
        return "speaker-slash", P.dim
    end, function()
        ETAT.sons = not ETAT.sons
        cookie.Set("lbdh_caisses_sons", ETAT.sons and "1" or "0")
    end, HautParleur, function() return ETAT.sons and "Couper le son" or "Remettre le son" end)
    son:Dock(RIGHT)
    son:SetWide(cote)
    son:DockMargin(M(6), marge, 0, marge)
    local reglages = BoutonRond(barre, function() return "gear-six" end, function() LBDH_Caisses.Parametres() end, Engrenage, "Paramètres")
    reglages:Dock(RIGHT)
    reglages:SetWide(cote)
    reglages:DockMargin(M(20), marge, 0, marge)

    -- solde : pièces or, nombre (il défile et s'éclaire quand il change), « pts », « + » vers le site
    local points = vgui.Create("DPanel", barre)
    points:Dock(RIGHT)
    local ph = M(46)
    points:DockMargin(M(20), (H - ph) / 2, 0, (H - ph) / 2)
    local fNb, fP = Titre(20, 600), Police(13, 600)
    points.Paint = function(s, w, h)
        local e = ST.Lisser(s, "survolE", (s:IsHovered() or s:IsChildHovered()) and 1 or 0, 14)
        ST.BoiteFilet(0, 0, w, h, P.s1, ST.Melange(P.ligne, P.ligne2, e), M(7))
        local cible = LBDH_Caisses.Moi.points or 0
        local v = ST.Lisser(s, "valeur", cible, 8)
        if math.abs(v - cible) < 0.6 then v = cible end
        local txt = Nombre(math.Round(v))
        local bouge = math.Clamp(math.abs(v - cible) / 40, 0, 1)
        local x = M(14)
        if ST.Icone("coins", x + M(10), h / 2, M(20), P.accent) then x = x + M(30) end
        ST.Texte(txt, fNb, x, h / 2, ST.Melange(P.texte, P.accent, bouge), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + ST.Largeur(txt, fNb) + M(6)
        ST.Texte("pts", fP, x, h / 2 + M(2), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local largeur = math.ceil(x + ST.Largeur("pts", fP) + M(12) + s.plus:GetWide() + M(6))
        if s:GetWide() ~= largeur then
            s:SetWide(largeur)
            s:GetParent():InvalidateLayout()
        end
    end
    local plus = LBDH_Caisses.Bouton(points, function(s, w, h)
        local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
        local dy = s.Depressed and 1 or 0
        ST.Boite(0, dy, w, h - dy, ST.Melange(P.accent, P.accent2, e), M(5))
        if not ST.Icone("plus", w / 2, h / 2 + dy, M(18), P.accentFg) then
            local d, ep = M(7), math.max(2, M(3))
            ST.Rect(w / 2 - d, h / 2 + dy - ep / 2, d * 2, ep, P.accentFg)
            ST.Rect(w / 2 - ep / 2, h / 2 + dy - d, ep, d * 2, P.accentFg)
        end
    end, function() gui.OpenURL(C.URLPoints or C.URLBoutique) end, true)
    plus:Dock(RIGHT)
    plus:SetWide(ph - M(12))
    plus:DockMargin(0, M(6), M(6), M(6))
    plus:SetTooltip("Acheter des points sur le site")
    points.plus = plus
    points:SetWide(M(170))
    if IsValid(LBDH_Caisses.Menu) then LBDH_Caisses.Menu.soldePanneau = points end   -- cible des points qui volent

    -- onglets : icône + nom, compteur or, soulignement or qui glisse sur le filet
    local onglets = vgui.Create("DPanel", barre)
    onglets:Dock(FILL)
    onglets:DockMargin(M(10), 0, 0, 0)
    onglets.Paint = function() end
    local boutons = {}
    local ft, fc = Police(16, 600), Police(12, 700)
    local ic = M(20)
    -- marge de chaque cote d'un onglet : 16 px, resserree (jusqu'a 5) quand tous les onglets ne tiennent plus dans
    -- la barre (22/11 : neuf onglets pour un proprietaire avec « Conversion »)
    local pad = M(16)
    for _, def in ipairs(ONGLETS) do
        if def.visible and not def.visible() then continue end
        local icone = ICONES_ONGLETS[def.id]
        local base = ic + M(9) + ST.Largeur(def.nom, ft)
        local b = LBDH_Caisses.Bouton(onglets, function(s, w, h)
            local actif = OngletActif(def)
            local e = ST.Lisser(s, "onE", (actif or s:IsHovered()) and 1 or 0, 12)
            local col = ST.Melange(P.texte2, P.texte, e)
            local x = pad
            if icone and ST.Icone(icone, x + ic / 2, h / 2, ic, actif and P.accent or col) then x = x + ic + M(9) end
            ST.Texte(def.nom, ft, x, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + ST.Largeur(def.nom, ft)
            local n = def.compteur and def.compteur() or 0
            local cw = n > 0 and math.max(M(22), ST.Largeur(tostring(n), fc) + M(12)) or 0
            s.contenu = base + (n > 0 and M(8) + cw or 0)
            local voulu = pad * 2 + s.contenu
            if s:GetWide() ~= voulu then s:SetWide(voulu) s:GetParent():InvalidateLayout() end
            if n > 0 then
                local bh = M(22)
                ST.Pilule(x + M(8), h / 2 - bh / 2, cw, bh, P.accent)
                ST.Texte(tostring(n), fc, x + M(8) + cw / 2, h / 2, P.accentFg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end, function() LBDH_Caisses.Aller(def.id) end, true)
        b:SetSize(pad * 2 + base, H)
        b.def, b.contenu = def, base
        boutons[#boutons + 1] = b
    end
    onglets.PaintOver = function(s, w, h)
        local actif
        for _, b in ipairs(boutons) do if OngletActif(b.def) then actif = b end end
        if not actif then return end
        local retrait = math.min(pad, M(12))
        local x = ST.Lisser(s, "px", actif:GetX() + retrait, 14)
        local pw = ST.Lisser(s, "pw", actif:GetWide() - retrait * 2, 14)
        ST.Pilule(x, h - M(3), pw, M(3), P.accent)
    end
    onglets.PerformLayout = function(s, w, h)
        -- la marge qui fait tenir tous les onglets : chaque bouton reprend sa largeur a son prochain dessin
        local contenu = M(4) * math.max(0, #boutons - 1)
        for _, b in ipairs(boutons) do contenu = contenu + (b.contenu or 0) end
        pad = math.Clamp(math.floor((w - contenu) / math.max(1, 2 * #boutons)), M(5), M(16))
        local x = 0
        for _, b in ipairs(boutons) do
            b:SetPos(x, 0)
            x = x + b:GetWide() + M(4)
        end
    end
    return barre
end

local function Barre(cadre)
    if ST.V3() then return BarreV3(cadre) end
    local barre = vgui.Create("DPanel", cadre)
    barre:Dock(TOP)
    barre:SetTall(M(94))
    barre:DockPadding(ST.MARGE, 0, ST.MARGE, 0)
    -- barre pleine d'un bord a l'autre (comme les fenetres de LimuleLib) : panneau, reflet leger en
    -- haut, filet d'accent dessous, plus vif au milieu
    barre.Paint = function(_, w, h)
        ST.Rect(0, 0, w, h, ST.A(P.panneau, ST.Ombre(0.86)))
        ST.DegradeBas(0, 0, w, h * 0.6, ST.V(P.texte, 0.03))
        ST.Rect(0, h - 1, w, 1, P.a30)
        ST.FiletFondu(w / 2, h - 1, w * 0.62, P.accent, 230)
    end

    local fm = Titre(30, 600)
    local marque = vgui.Create("DPanel", barre)
    marque:Dock(LEFT)
    marque:SetWide(math.max(ST.LargeurEtiquette("LBDH", fm, M(6)), ST.LargeurEtiquette("La Bataille des Haies", Police(12, 500), M(4.1))) + M(100))
    marque.Paint = function(_, w, h)
        ST.Etiquette("LBDH", fm, 0, h / 2 - M(9), P.texte, M(6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        ST.Etiquette("La Bataille des Haies", Police(12, 500), M(1), h / 2 + M(19), P.dim, M(4.1), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- a droite (02/10, sa demande) : solde, « + » (page d'achat des points sur le site), reglages, son, fermer ;
    -- les trois derniers dans des carres bordes. « Ajouter des points » est retire.
    local cote = M(46)
    local marge = (M(94) - cote) / 2
    local fermer = LBDH_Caisses.Bouton(barre, CarreBarre(Croix), function() LBDH_Caisses.Menu:Remove() end, true)
    fermer:Dock(RIGHT)
    fermer:SetWide(cote)
    fermer:DockMargin(M(10), marge, 0, marge)

    -- editeur de design (cl_design.lua) : commande console lbdh_design ; le bouton
    -- n'est montre qu'aux proprietaires et seulement si l'editeur est deja ouvert
    if LBDH_Caisses.OuvrirDesign and LBDH_Caisses.EditeurOuvert and LBDH_Caisses.EstProprietaire(LocalPlayer()) then
        local design = LBDH_Caisses.Bouton(barre, function(s, w, h) ST.Chip(s, w, h, "Design", false) end, function() LBDH_Caisses.OuvrirDesign() end)
        design:Dock(RIGHT)
        design:SetWide(ST.LargeurChip("Design"))
        design:DockMargin(M(14), M(29), 0, M(29))
    end

    local son = LBDH_Caisses.Bouton(barre, CarreBarre(HautParleur), function()
        ETAT.sons = not ETAT.sons
        cookie.Set("lbdh_caisses_sons", ETAT.sons and "1" or "0")
    end)
    son:Dock(RIGHT)
    son:SetWide(cote)
    son:DockMargin(M(10), marge, 0, marge)

    local reglages = LBDH_Caisses.Bouton(barre, CarreBarre(Engrenage), function() LBDH_Caisses.Parametres() end, true)
    reglages:Dock(RIGHT)
    reglages:SetWide(cote)
    reglages:DockMargin(M(28), marge, 0, marge)

    -- points (02/10, sa demande : « le solde est mal affiché, juste le nombre de points et le + dans un encadré ») :
    -- un cadre laiton avec le nombre (il defile et brille quand il change), « PTS », et le « + » laiton qui ouvre la
    -- page des points du site. Le cadre suit la largeur du nombre ; il reste la cible des points qui volent.
    local points = vgui.Create("DPanel", barre)
    points:Dock(RIGHT)
    points:DockMargin(M(26), marge, 0, marge)
    local fN, fP, espP = Titre(24, 600), Titre(13, 500), M(1.6)
    points.Paint = function(s, w, h)
        local e = ST.Lisser(s, "survolE", (s:IsHovered() or s:IsChildHovered()) and 1 or 0, 14)
        ST.Rect(0, 0, w, h, ST.A(P.voile, 150))
        ST.Contour(0, 0, w, h, ST.Melange(P.a40, P.a60, e))
        local cible = LBDH_Caisses.Moi.points or 0
        local v = ST.Lisser(s, "valeur", cible, 8)
        if math.abs(v - cible) < 0.6 then v = cible end
        local txt = Nombre(math.Round(v))
        -- le nombre brille un instant quand il bouge
        local bouge = math.Clamp(math.abs(v - cible) / 40, 0, 1)
        local x = M(16)
        ST.Texte(txt, fN, x, h / 2, ST.Melange(P.texte, P.accent, bouge), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + ST.Largeur(txt, fN) + M(7)
        ST.Etiquette("PTS", fP, x, h / 2 + M(3), P.dim, espP, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local largeur = math.ceil(x + ST.LargeurEtiquette("PTS", fP, espP) + M(14) + s.plus:GetWide() + M(5))
        if s:GetWide() ~= largeur then
            s:SetWide(largeur)
            s:GetParent():InvalidateLayout()
        end
    end
    local plus = LBDH_Caisses.Bouton(points, function(s, w, h)
        local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
        local dy = s.Depressed and 1 or 0
        ST.Rect(0, dy, w, h - dy, ST.Melange(P.accent, P.accent2, e))
        ST.Rect(0, dy, w, 1, ST.V(P.texte, 0.30))
        local d, ep = M(8), math.max(2, M(3))
        ST.Rect(w / 2 - d, h / 2 + dy - ep / 2, d * 2, ep, P.accentFg)
        ST.Rect(w / 2 - ep / 2, h / 2 + dy - d, ep, d * 2, P.accentFg)
    end, function() gui.OpenURL(C.URLPoints or C.URLBoutique) end, true)
    plus:Dock(RIGHT)
    plus:SetWide(cote - M(10))
    plus:DockMargin(0, M(5), M(5), M(5))
    plus:SetTooltip("Acheter des points sur le site")
    points.plus = plus
    points:SetWide(M(160))
    if IsValid(LBDH_Caisses.Menu) then LBDH_Caisses.Menu.soldePanneau = points end   -- cible des points qui volent

    -- onglets : le soulignement laiton glisse de l'un a l'autre, sur le filet de la barre
    local onglets = vgui.Create("DPanel", barre)
    onglets:Dock(FILL)
    onglets.Paint = function() end
    local boutons = {}
    local ft = Titre(18, 500)
    for _, def in ipairs(ONGLETS) do
        if def.visible and not def.visible() then continue end
        local lw = ST.LargeurEtiquette(def.nom, ft, M(2.9)) + M(4)
        local fc = Titre(13, 600)
        local b = LBDH_Caisses.Bouton(onglets, function(s, w, h)
            local e = ST.Lisser(s, "onE", (OngletActif(def) or s:IsHovered()) and 1 or 0, 12)
            ST.Etiquette(def.nom, ft, lw / 2, h / 2, ST.Melange(P.dim, P.texte, e), M(2.9), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local n = def.compteur and def.compteur() or 0
            -- le bouton s'elargit pour le compteur (et se resserre sans lui)
            local cw = n > 0 and math.max(M(22), ST.Largeur(tostring(n), fc) + M(12)) or 0
            local voulu = lw + (n > 0 and M(8) + cw or 0)
            if s:GetWide() ~= voulu then s:SetWide(voulu) s:GetParent():InvalidateLayout() end
            if n > 0 then
                local cy = h / 2 - M(11)
                ST.Rect(lw + M(8), cy, cw, M(22), P.accent)
                ST.Texte(tostring(n), fc, lw + M(8) + cw / 2, cy + M(11), P.accentFg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end, function() LBDH_Caisses.Aller(def.id) end, true)
        b:SetSize(lw, M(94))
        b.def = def
        boutons[#boutons + 1] = b
    end
    onglets.PaintOver = function(s, w, h)
        local actif
        for _, b in ipairs(boutons) do if OngletActif(b.def) then actif = b end end
        if not actif then return end
        local x = ST.Lisser(s, "px", actif:GetX(), 14)
        local pw = ST.Lisser(s, "pw", actif:GetWide(), 14)
        ST.Rect(x, h - M(3), pw, M(3), P.accent)
    end
    onglets.PerformLayout = function(s, w, h)
        -- 42 px entre deux onglets, moins (jusqu'a 12) quand ils ne tiennent plus tous dans la barre (22/11)
        local total = 0
        for _, b in ipairs(boutons) do total = total + b:GetWide() end
        local ecart = math.Clamp(math.floor((w - total) / math.max(1, #boutons - 1)), M(12), M(42))
        local x = 0
        for _, b in ipairs(boutons) do
            b:SetPos(x, 0)
            x = x + b:GetWide() + ecart
        end
    end
    return barre
end

--------------------------------------------------------------------------------
--                        DERNIERS GAINS DU SERVEUR                            --
--------------------------------------------------------------------------------
-- Rangee de six cartes (ecran Caisses). Un nouveau gain pousse les autres vers la droite.
function LBDH_Caisses.RangeeGains(parent)
    local fil = vgui.Create("DPanel", parent)
    fil:SetTall(M(28) + M(170))
    fil.t0 = LBDH_Caisses.DebutCascade()
    fil:SetMouseInputEnabled(false)
    fil.Paint = function(s, w, h)
        ST.Sur("Derniers gains du serveur", 0, 0, P.dim)
        if #LBDH_Caisses.Fil == 0 then
            ST.Cadre(0, M(28), w, h - M(28), P.i4, P.i10)
            ST.Texte("Aucun gain pour l'instant : sois le premier à ouvrir une caisse.", Police(16, 400), w / 2, M(28) + (h - M(28)) / 2, P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- les cartes dans un sous-panneau : VGUI les coupe a ses bords pendant qu'elles glissent
    local bande = vgui.Create("DPanel", fil)
    bande:Dock(FILL)
    bande:DockMargin(0, M(28), 0, 0)
    bande:SetMouseInputEnabled(false)
    bande.Paint = function(s, w, h)
        local liste = LBDH_Caisses.Fil
        if #liste == 0 then return end
        local n, gap = 6, M(16)
        local cw = math.floor((w - gap * (n - 1)) / n)
        local t0 = liste[1].t or 0
        local nouveaux = 0
        for i, g in ipairs(liste) do
            if (g.t or 0) ~= t0 then break end
            nouveaux = i
        end
        local recent = ST.Ease((CurTime() - t0) / 0.5)
        local x = -(1 - recent) * math.min(nouveaux, n) * (cw + gap)
        local ox, oy = s:LocalToScreen(0, 0)
        local clip = { ox, oy, ox + w, oy + h }
        local fa, fs, fq = Titre(18, 500), Police(14, 400), Police(13, 400)
        for i, g in ipairs(liste) do
            if x > w then break end
            if x + cw > 0 then
                local a = ST.Apparition(fil.t0, i, 0.35, 0.05)
                if i <= nouveaux then a = math.min(a, recent) end
                local o = g.o
                local col = ST.CouleurRarete(o.rarete)
                local cc = { math.max(clip[1], ox + x), clip[2], math.min(clip[3], ox + x + cw), clip[4] }
                ST.Rect(x, 0, cw, h, ST.A(P.noir, 64 * a))
                ST.Lueur(x + cw / 2, h * 0.34, cw * 1.2, h * 0.9, P.texte, 26 * a, cc)
                ST.Contour(x, 0, cw, h, ST.V(P.texte, 0.10 * a))
                ST.Rect(x, h - M(3), cw, M(3), ST.A(col, 255 * a))
                LBDH_Caisses.DessinerVisuel(o, ox + x + M(34), oy + M(18), cw - M(68), M(84), cc, a, x + M(34), M(18))
                local arme, nom = LBDH_Caisses.ArmeEtNom(o)
                local qui = ST.Tronquer(g.nom or "", fq, cw * 0.42)
                ST.Texte(ST.Tronquer(arme or nom, fa, cw - M(36)), fa, x + M(18), h - M(3) - M(62), ST.A(P.texte, 255 * a))
                ST.Texte(ST.Tronquer(arme and nom or ST.Rarete(o.rarete).nom, fs, cw - M(36) - ST.Largeur(qui, fq) - M(10)), fs, x + M(18), h - M(3) - M(36), ST.A(P.dim, 255 * a))
                ST.Texte(qui, fq, x + cw - M(16), h - M(3) - M(35), ST.A(P.dim, 255 * a), TEXT_ALIGN_RIGHT)
            end
            x = x + cw + gap
        end
    end
    return fil
end

--------------------------------------------------------------------------------
--                          POINTS QUI VOLENT, REGLAGES                        --
--------------------------------------------------------------------------------
-- Apres une vente : des points de lumiere partent du panneau `depuis` et rejoignent le solde de la
-- barre (qui, lui, defile et brille deja quand il change). Particules en coordonnees ecran : elles
-- survivent a la reconstruction de l'ecran que la vente declenche.
function LBDH_Caisses.PointsVersSolde(depuis, somme)
    local fr = LBDH_Caisses.Menu
    if not IsValid(fr) or not IsValid(fr.soldePanneau) or not IsValid(depuis) then return end
    local x0, y0 = depuis:LocalToScreen(depuis:GetWide() / 2, depuis:GetTall() / 2)
    local x1, y1 = fr.soldePanneau:LocalToScreen(fr.soldePanneau:GetWide() * 0.6, fr.soldePanneau:GetTall() * 0.55)
    ST.Emettre(math.Clamp(8 + math.floor((somme or 0) / 40), 8, 26), function()
        local vie = math.Rand(0.55, 0.9)
        local dx, dy = M(math.Rand(-70, 70)), M(math.Rand(-18, 18))
        -- elle arrive sur le solde a la fin de sa vie : vitesse = distance / vie, sans frein ni gravite
        return { x = x0 + dx, y = y0 + dy, vx = (x1 - x0 - dx) / vie, vy = (y1 - y0 - dy) / vie,
            r = M(math.Rand(1.4, 3)), a = math.Rand(0.6, 1), vie = vie, col = math.random() < 0.3 and P.texte or P.accent2 }
    end)
end

-- Rubrique « Caisses » dans les reglages de LimuleLib (menu de la lib, persistes par joueur).
-- Enregistree a la premiere ouverture du menu : cet addon se charge avant limulelibv2.
-- Pas d'option « ouverture rapide » ici : l'interrupteur de la page d'une caisse la memorise deja
-- (cookie), deux reglages pour la meme chose se contrediraient.
local reglagesPoses
local function PoserReglages()
    if reglagesPoses or not (LimuleLib and LimuleLib.Settings and LimuleLib.Settings.Register) then return end
    reglagesPoses = true
    LimuleLib.Settings.Register({
        id = "lbdh_caisses", name = "Caisses",
        options = {
            { key = "Animations", name = "Animations du menu (secousse, particules, reflets)", type = "bool", default = true,
                onChange = function(v) D.animations = v ~= false end },
            { key = "Volume", name = "Volume des sons du menu", type = "float", default = 1, min = 0, max = 1, decimals = 2,
                onChange = function(v) ST.volume = math.Clamp(tonumber(v) or 1, 0, 1) end },
        },
    })
end
LBDH_Caisses.PoserReglages = PoserReglages

--------------------------------------------------------------------------------
--                                 TOAST                                       --
--------------------------------------------------------------------------------
-- Reponses du serveur (vente, achat, annonce, refus). Avec LimuleLib : la file de notifications du
-- serveur, comme partout ailleurs sur LBDH (choix du 17/09), passee sous la barre du menu (voir
-- OuvrirMenu), au premier plan (le menu est une fenetre « popup », une notification ordinaire
-- passerait derriere) et silencieuse (le menu joue deja son propre son). Sinon : message bref en bas.
function LBDH_Caisses.Toast(msg, ok)
    local fr = LBDH_Caisses.Menu
    if not IsValid(fr) or not msg or msg == "" then return end
    -- Menu en v3 avec le pont lbdh_limule3 prêt : le message bref du bas, au style v3 (les pilules v3 sont fixées
    -- en haut à droite, sur la barre du menu ; le pont laisse la file v2 servir tant que le menu est ouvert).
    local v3 = ST.V3() and LBDH_Limule3 and LBDH_Limule3.V3Pret and LBDH_Limule3.V3Pret()
    if not v3 and LimuleLib and LimuleLib.AddNotification and LIMULE_NOTIFY_SUCCESS ~= nil and LIMULE_NOTIFY_ERROR ~= nil then   -- SUCCESS vaut 0
        local pnl = LimuleLib.AddNotification(msg, ok and LIMULE_NOTIFY_SUCCESS or LIMULE_NOTIFY_ERROR, 4.5, true)
        if IsValid(pnl) then
            pnl:SetDrawOnTop(true)
            -- elle recouvre les outils de l'ecran (recherche, tri) pendant 4,5 s : au moins elle ne
            -- bloque pas la souris, les clics passent au travers
            pnl:SetMouseInputEnabled(false)
        end
        return
    end
    if IsValid(fr.toast) then fr.toast:Remove() end
    local t = vgui.Create("DPanel", fr)
    fr.toast = t
    t.debut = CurTime()
    t:SetMouseInputEnabled(false)
    local f = Police(16, 500)
    local tw = ST.Largeur(msg, f)
    t:SetSize(tw + M(64), M(52))
    local x, y = (fr:GetWide() - t:GetWide()) / 2, fr:GetTall() - M(60) - M(52)
    t:SetPos(x, y)
    t.Paint = function(s, w, h)
        local age = CurTime() - s.debut
        local a = ST.Ease(age / 0.25) * math.Clamp((4.5 - age) / 0.5, 0, 1)
        s:SetPos(x, y + M(16) * (1 - ST.Ease(age / 0.25)))
        if ST.V3() then
            ST.BoiteFilet(0, 0, w, h, ST.A(P.s1, 250 * a), ST.A(P.ligne, 250 * a), M(10))
            ST.Pilule(M(8), M(12), M(3), h - M(24), ST.A(ok and P.accent or P.rouge, 255 * a))
        else
            ST.Cadre(0, 0, w, h, ST.A(P.panneau, 250 * a), ST.A(ok and P.accent or P.rouge, 140 * a))
            ST.Rect(0, 0, M(3), h, ST.A(ok and P.accent or P.rouge, 255 * a))
        end
        ST.Texte(msg, f, w / 2 + M(2), h / 2, ST.A(P.texte, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if age > 4.5 then s:Remove() end
    end
end

local SONS_RETOUR = { vente = "vente", annonce = "annonce", achat = "achat", vendu = "points", retrait = "clic", reclamer = "points", echange = "achat", change = "points" }
hook.Add("LBDH_Caisses_Retour", "lbdh_caisses_menu_retour", function(ok, code, msg)
    if not IsValid(LBDH_Caisses.Menu) then return end
    ST.Son(ok and (SONS_RETOUR[code] or "clic") or "erreur", ok and 1 or 0.5)
    LBDH_Caisses.Toast(msg, ok)
    if ok and code == "annonce" then LBDH_Caisses.FermerDialogue() end
end)

--------------------------------------------------------------------------------
--                                 DIALOGUE                                    --
--------------------------------------------------------------------------------
-- Voile + panneau centre (mise en vente, confirmation). Renvoie le panneau ; son
-- Paint dessine deja le cadre, l'appelant dessine par-dessus (p.Contenu).
function LBDH_Caisses.Dialogue(w, h)
    local fr = LBDH_Caisses.Menu
    if not IsValid(fr) then return end
    LBDH_Caisses.FermerDialogue()
    local voile = vgui.Create("DPanel", fr)
    fr.dialogue = voile
    voile:SetPos(0, 0)
    voile:SetSize(fr:GetWide(), fr:GetTall())
    voile:MoveToFront()
    voile.debut = CurTime()
    voile.Paint = function(s, vw, vh)
        local a = math.Clamp((CurTime() - s.debut) / 0.18, 0, 1)
        ST.Rect(0, 0, vw, vh, ST.A(P.voile, ST.Ombre(0.72 * a)))
    end
    voile.OnMousePressed = function() LBDH_Caisses.FermerDialogue() end
    local p = vgui.Create("DPanel", voile)
    p:SetSize(w, h)
    p:SetPos((voile:GetWide() - w) / 2, (voile:GetTall() - h) / 2)
    p.t0 = CurTime()
    p:SetAlpha(0)
    p.Paint = function(s, pw, ph)
        if ST.V3() then
            -- v3 (07/11, vérif v3) : fenetre opaque a coins ronds, filet Line ; plus de bande ni de degrade dores
            ST.BoiteFilet(0, 0, pw, ph, P.s1, P.ligne, M(10))
        else
            ST.Cadre(0, 0, pw, ph, P.panneau, P.a40)
            ST.DegradeBas(1, 1, pw - 2, M(120), ST.V(P.accent, 0.08))
            ST.Rect(0, 0, pw, M(2), P.accent)
        end
        if s.Contenu then s.Contenu(s, pw, ph) end
    end
    -- le dialogue tombe en place
    p.Think = function(s)
        local e = ST.Ease((CurTime() - s.t0) / 0.22)
        s:SetAlpha(255 * e)
        s:SetPos((voile:GetWide() - w) / 2, (voile:GetTall() - h) / 2 - M(14) * (1 - e))
    end
    p.OnMousePressed = function() end
    voile.panneau = p
    return p
end

function LBDH_Caisses.FermerDialogue()
    local fr = LBDH_Caisses.Menu
    if IsValid(fr) and IsValid(fr.dialogue) then fr.dialogue:Remove() end
end

-- Titre d'un dialogue (Oswald, capitales). Renvoie le y sous le titre.
function LBDH_Caisses.TitreDialogue(texte, x, y)
    ST.Etiquette(texte, Titre(28, 600), x, y, P.texte, M(2))
    return y + M(44)
end

-- Boutons du bas d'un dialogue : principal (droite) et « Annuler ».
function LBDH_Caisses.BoutonsDialogue(p, texte, style, clic, actif)
    local ok = LBDH_Caisses.BoutonTexte(p, isfunction(texte) and texte() or texte, style or "plein", 16, clic, isfunction(texte) and texte or nil, actif)
    ok:SetSize(math.max(ok:GetWide(), M(220)), M(50))
    ok:SetPos(p:GetWide() - M(34) - ok:GetWide(), p:GetTall() - M(30) - M(50))
    local non = LBDH_Caisses.BoutonTexte(p, "Annuler", "texte", 16, LBDH_Caisses.FermerDialogue)
    non:SetSize(M(130), M(50))
    non:SetPos(ok:GetX() - M(130) - M(6), ok:GetY())
    return ok, non
end

--------------------------------------------------------------------------------
--                       FOND FIGE DERRIERE LE MENU (25/09)                    --
--------------------------------------------------------------------------------
-- Le menu couvre tout l'ecran : le jeu n'y passe qu'a travers le flou et un voile presque opaque.
-- Le redessiner a chaque image (toute la map, les joueurs, les effets) coutait l'essentiel de l'image
-- pour une scene a peine devinee. A l'ouverture on photographie la scene une fois, puis tant que CE
-- menu est ouvert on repose la photo au lieu de dessiner le monde ; le flou et le voile passent dessus
-- comme avant. Seulement si le voile cache l'essentiel (fondAlpha >= 200 dans le design) : avec un
-- voile leger on verrait le jeu fige. Sans photo (hook d'effets jamais appele), rien ne change.
local FOND = {}
local function FigerFond(fr)
    FOND.menu, FOND.pret = fr, false
    hook.Remove("RenderScene", "lbdh_caisses_fond")
    hook.Remove("RenderScreenspaceEffects", "lbdh_caisses_fond")
    if (D.fondAlpha or 0) < 200 then return end
    if not FOND.rt then
        FOND.rt = GetRenderTargetEx("lbdh_caisses_fond", ScrW(), ScrH(), RT_SIZE_FULL_FRAME_BUFFER, MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGB888)
        FOND.mat = CreateMaterial("lbdh_caisses_fond", "UnlitGeneric", { ["$basetexture"] = FOND.rt:GetName(), ["$ignorez"] = 1 })
    end
    -- la photo : la scene 3D finie (monde, arme en main, effets), avant le HUD et le menu
    hook.Add("RenderScreenspaceEffects", "lbdh_caisses_fond", function()
        hook.Remove("RenderScreenspaceEffects", "lbdh_caisses_fond")
        if FOND.menu ~= fr or not IsValid(fr) then return end
        render.CopyRenderTargetToTexture(FOND.rt)
        FOND.pret = true
    end)
    hook.Add("RenderScene", "lbdh_caisses_fond", function()
        if FOND.menu ~= fr or not IsValid(fr) then
            hook.Remove("RenderScene", "lbdh_caisses_fond")
            if FOND.menu == fr then FOND.pret = false end
            return
        end
        if not FOND.pret then return end
        render.Clear(0, 0, 0, 255, true, true)
        render.SetMaterial(FOND.mat)
        render.DrawScreenQuad()
        return true
    end)
end

--------------------------------------------------------------------------------
--                                  MENU                                       --
--------------------------------------------------------------------------------
-- silencieux : reconstruction par l'editeur de design (pas de son, meme ecran).
function LBDH_Caisses.OuvrirMenu(silencieux)
    if IsValid(LBDH_Caisses.Menu) then
        LBDH_Caisses.Menu.muet = silencieux
        LBDH_Caisses.Menu:Remove()
    end
    ST.MajEchelle()
    ST.AppliquerDesign()
    ST.ViderParticules()
    PoserReglages()
    -- les notifications LimuleLib passent sous la barre du menu tant qu'il est ouvert. Une FONCTION,
    -- pas une valeur posee puis retiree : elle vaut 0 des que le menu n'existe plus, rien ne peut
    -- rester decale si le menu disparait sur une erreur. (Posee ici et non au chargement : cet addon
    -- se charge avant limulelibv2.)
    if LimuleLib and LimuleLib.GetNotificationOffsetY then
        LimuleLib.NotificationOffsetY = function()
            return IsValid(LBDH_Caisses.Menu) and (ST.HauteurBarre() + M(10)) or 0
        end
    end
    if not LBDH_Caisses.Marche.recu then LBDH_Caisses.DemanderMarche() end
    if not silencieux then ST.Son("menu_ouvrir", 0.7) end

    local fr = vgui.Create("EditablePanel")
    LBDH_Caisses.Menu = fr
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    fr.debut = SysTime()
    fr.t0 = CurTime()
    fr.menu = fr
    FigerFond(fr)
    fr.Paint = function(s, w, h)
        local e = silencieux and 1 or ST.Ease((CurTime() - s.t0) / 0.3)
        -- onglet Caisses : le depot anime (cl_decor.lua) remplace le flou et le voile, s'il est la
        local DEC = LBDH_Caisses.Decor
        if DEC and DEC.Actif(ETAT.ecran) and DEC.Dessiner(w, h, e) then return end   -- (son voile assombrit deja sous la barre)
        if D.flou then Derma_DrawBackgroundBlur(s, s.debut) end
        -- voile noir chaud : le jeu reste devine au milieu, le haut et le bas se ferment
        ST.Rect(0, 0, w, h, ST.A(P.fond, D.fondAlpha * e))
        ST.DegradeBas(0, 0, w, h * 0.42, P.fond, 225 * e)
        ST.DegradeHaut(0, h * 0.45, w, h * 0.55, P.fond, 250 * e)
        -- un halo d'accent tres leger derriere la barre, les bords de l'ecran qui se ferment (vignette),
        -- l'ombre de la barre sur l'ecran
        ST.Lueur(w / 2, M(70), w * 1.1, M(560), P.accent, 24 * e)
        ST.DegradeH(0, 0, w * 0.14, h, P.fond, 170 * e)
        ST.DegradeH(w * 0.86, 0, w * 0.14, h, P.fond, 170 * e, true)
        ST.DegradeBas(0, ST.HauteurBarre(), w, M(46), P.voile, 200 * e)
    end
    fr.Think = function(s)
        if input.IsKeyDown(KEY_ESCAPE) then
            gui.HideGameUI()
            if not s.escTenu then
                if IsValid(s.dialogue) then LBDH_Caisses.FermerDialogue()
                elseif IsValid(s.echange) then LBDH_Caisses.QuitterEchange()
                elseif ETAT.resultat and LBDH_Caisses.FermerGain then LBDH_Caisses.FermerGain()
                else s:Remove() end
            end
            s.escTenu = true
        else
            s.escTenu = false
        end
    end
    fr.OnRemove = function(s)
        if s.muet then return end
        -- la fenetre d'echange part avec le menu : on quitte l'echange
        if LBDH_Caisses.Echange and LBDH_Caisses.Echange.session then LBDH_Caisses.OpEchange("quitter") end
        ST.Son("menu_fermer", 0.6)
        if LBDH_Caisses.SurFermeture then LBDH_Caisses.SurFermeture() end
        hook.Remove("LBDH_Caisses_Etat", "lbdh_caisses_menu")
        hook.Remove("LBDH_Caisses_Marche", "lbdh_caisses_menu")
        hook.Remove("LBDH_Caisses_Registre", "lbdh_caisses_menu")
        hook.Remove("LBDH_Caisses_Echange", "lbdh_caisses_menu")
        hook.Remove("LBDH_Caisses_EchangeJoueurs", "lbdh_caisses_menu")
    end

    -- tout le menu : il monte et apparait a l'ouverture
    local cadre = vgui.Create("DPanel", fr)
    fr.cadre = cadre
    cadre:SetPos(0, 0)
    cadre:SetSize(fr:GetWide(), fr:GetTall())
    cadre.t0 = CurTime()
    cadre:SetAlpha(silencieux and 255 or 0)
    cadre.Paint = function() end
    cadre.PaintOver = function(s, w, h)
        if LBDH_Caisses.DessinerRevelation then LBDH_Caisses.DessinerRevelation(s, w, h) end   -- (11/11, cl_roulette)
        ST.DessinerParticules()
        ST.DessinerFlash(w, h)
    end
    cadre.Think = function(s)
        if silencieux or s.pose then return end
        local e = ST.Ease((CurTime() - s.t0 - 0.05) / 0.32)
        s:SetAlpha(255 * e)
        s:SetPos(0, M(18) * (1 - e))
        if e >= 1 then s.pose = true end
    end

    Barre(cadre)

    local corps = vgui.Create("DPanel", cadre)
    corps:Dock(FILL)
    corps.Paint = function() end
    fr.corps = corps

    -- doux : meme ecran, nouvel etat (filtre, selection, solde) : pas de fondu, pas de
    -- cascade rejouee (les cartes naissent deja posees)
    local function Reconstruire(doux)
        if not IsValid(corps) then return end
        if LBDH_Caisses.RouletteEnCours then return end
        local meme = doux and fr.ecranConstruit == ETAT.ecran
        corps:Clear()
        fr.scene = nil
        fr.ecranConstruit = ETAT.ecran
        LBDH_Caisses.SansCascade = meme or nil
        local construire = LBDH_Caisses.Ecrans[ETAT.ecran] or LBDH_Caisses.Ecrans.caisses
        if construire then construire(corps, fr) end
        corps:InvalidateLayout(true)
        if not meme then
            corps:SetAlpha(0)
            corps:AlphaTo(255, 0.2, 0)
        end
    end
    fr.Reconstruire = Reconstruire
    Reconstruire()
    hook.Run("LBDH_Caisses_MenuOuvert", fr)

    hook.Add("LBDH_Caisses_Etat", "lbdh_caisses_menu", function() if IsValid(fr) then Reconstruire(true) end end)
    hook.Add("LBDH_Caisses_Marche", "lbdh_caisses_menu", function()
        if IsValid(fr) and ETAT.ecran == "marche" and not IsValid(fr.dialogue) then Reconstruire(true) end
    end)
    hook.Add("LBDH_Caisses_Registre", "lbdh_caisses_menu", function()
        if IsValid(fr) and ETAT.ecran == "registre" and not IsValid(fr.dialogue) then Reconstruire(true) end
    end)
    local function SurEchange()
        if IsValid(fr) and ETAT.ecran == "echanges" and not IsValid(fr.dialogue) then Reconstruire(true) end
    end
    hook.Add("LBDH_Caisses_Echange", "lbdh_caisses_menu", SurEchange)
    hook.Add("LBDH_Caisses_EchangeJoueurs", "lbdh_caisses_menu", SurEchange)
end

-- t0 d'une cascade : maintenant, ou « il y a longtemps » si l'ecran est seulement rafraichi.
function LBDH_Caisses.DebutCascade()
    return LBDH_Caisses.SansCascade and (CurTime() - 10) or CurTime()
end


-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_ecran_gestion.lua
--[[
    LBDH - Caisses : ecran « Gestion » (22/09). Ebauche retenue par le proprietaire : « C · Fiche »
    (Desktop\Claude code\CAISSES-GESTION-EBAUCHES.html).

    - A gauche, l'arbre : Armes (par arme), Vehicules (par char), Extras et lots ; une mini-barre montre
      les raretes de chaque groupe. En bas : Raretes, Caisses.
    - Au milieu, les cartes du groupe (recherche, filtre de rarete). A droite, la fiche du skin choisi :
      rarete (puces), caisses d'ou il sort (interrupteurs), retire de toutes les caisses, retour a l'origine.
    - Raretes : couleur, nom, reprise, repli, poids par caisse, ordre, creation, suppression.
    - Caisses : prix, ouverte / bientot, poids par rarete, skins retires.

    Le client ne fait que DEMANDER (LBDH_Caisses.Gerer) : le serveur verifie, enregistre et renvoie les
    reglages a tous (sv_gestion.lua), l'ecran se reconstruit a la reception.
]]

local C = LBDH_Caisses.Config
local ST = LBDH_Caisses.Style
local P = ST.P
local M, Police, Titre = ST.M, ST.Police, ST.Titre
local Nombre, Pct = LBDH_Caisses.Nombre, LBDH_Caisses.Pct
local ETAT = LBDH_Caisses.Etat

ETAT.gestion = ETAT.gestion or { vue = "groupe", ouvert = { armes = true, chars = true, autres = false } }
local GE = ETAT.gestion

--------------------------------------------------------------------------------
--                                  RESEAU                                     --
--------------------------------------------------------------------------------
function LBDH_Caisses.Gerer(op)
    local brut = util.Compress(util.TableToJSON(op))
    if not brut or #brut > 60000 then return end
    net.Start("lbdh_caisses_gestion_op")
    net.WriteUInt(#brut, 16)
    net.WriteData(brut, #brut)
    net.SendToServer()
end

-- Couleurs du menu : ST.Raretes est la palette desaturee de l'editeur de design. Une rarete dont la
-- Gestion a CHANGE la couleur (differente de la configuration) prend celle-ci ; une rarete creee aussi.
-- Des qu'une rarete est creee ou deplacee, la liste entiere est enregistree avec ses couleurs : comparer
-- a l'origine, sinon toute la palette repasserait aux couleurs brutes de la configuration.
-- Rejoue a l'ouverture du menu (AppliquerDesign remet la palette du design) et a chaque reception.
function LBDH_Caisses.CouleursGestion()
    for _, r in ipairs(C.Raretes) do
        local c, base = ST.Raretes[r.id], LBDH_Caisses.BaseRarete(r.id)
        local change = not base or base.couleur.r ~= r.couleur.r or base.couleur.g ~= r.couleur.g or base.couleur.b ~= r.couleur.b
        if not c then
            ST.Raretes[r.id] = Color(r.couleur.r, r.couleur.g, r.couleur.b)
        elseif change then
            c.r, c.g, c.b = r.couleur.r, r.couleur.g, r.couleur.b
        end
    end
end
hook.Add("LBDH_Caisses_MenuOuvert", "lbdh_caisses_gestion_couleurs", function() LBDH_Caisses.CouleursGestion() end)

net.Receive("lbdh_caisses_gestion", function()
    local n = net.ReadUInt(32)
    local brut = util.Decompress(net.ReadData(n) or "", 400000)
    local g = brut and util.JSONToTable(brut)
    if not istable(g) then return end
    LBDH_Caisses.AppliquerGestion(g)
    ST.AppliquerDesign()
    LBDH_Caisses.CouleursGestion()
    local fr = LBDH_Caisses.Menu
    if IsValid(fr) and not IsValid(fr.dialogue) then LBDH_Caisses.Rafraichir() end
end)

net.Receive("lbdh_caisses_gestion_retour", function()
    local ok, msg = net.ReadBool(), net.ReadString()
    if not IsValid(LBDH_Caisses.Menu) then return end
    ST.Son(ok and "clic" or "erreur", ok and 0.6 or 0.5)
    LBDH_Caisses.Toast(msg, ok)
end)

--------------------------------------------------------------------------------
--                                 DONNEES                                     --
--------------------------------------------------------------------------------
local function EstExclu(o)
    for _, c in ipairs(C.Caisses) do if c.exclus and c.exclus[o.id] then return true end end
    return false
end
local function EstRegle(o) return o.rarete ~= o.rareteBase or o.retire or EstExclu(o) end

-- Armes (par famille, ordre de la config), vehicules (par char), extras et lots.
local function Groupes()
    local armes, chars, autres, index = {}, {}, {}, {}
    for _, o in ipairs(LBDH_Caisses.Objets) do
        local cle, liste, nom
        if o.genre == "char" then
            cle, liste, nom = "char:" .. tostring(o.vehicule), chars, o.titre
        elseif o.genre == "char_nom" then
            cle, liste, nom = "char:_tous", chars, "Tous les chars"
        elseif o.type == "skin" then
            cle, liste, nom = "arme:" .. tostring(o.famille), armes, o.titre
        else
            cle, liste, nom = "autre:" .. o.type, autres, o.type == "extra" and "Extras" or "Lots"
        end
        local g = index[cle]
        if not g then
            g = { id = cle, nom = nom or cle, objets = {}, regles = 0 }
            index[cle] = g
            liste[#liste + 1] = g
        end
        g.objets[#g.objets + 1] = o
        if EstRegle(o) then g.regles = g.regles + 1 end
    end
    return armes, chars, autres, index
end

local function TrierParRarete(liste)
    local rang = LBDH_Caisses.RangRarete
    table.sort(liste, function(a, b)
        local ra, rb = rang[a.rarete] or 0, rang[b.rarete] or 0
        if ra ~= rb then return ra < rb end
        return (a.nom or "") < (b.nom or "")
    end)
    return liste
end

-- Mini-barre des raretes d'une liste d'objets (arbre).
local function MiniBarre(x, y, w, h, objets)
    local nb, total = {}, #objets
    for _, o in ipairs(objets) do nb[o.rarete] = (nb[o.rarete] or 0) + 1 end
    if total == 0 then return end
    local cx = x
    for _, r in ipairs(C.Raretes) do
        local n = nb[r.id] or 0
        if n > 0 then
            local lw = math.max(M(2), (w - M(1) * (#C.Raretes - 1)) * n / total)
            ST.Rect(cx, y, lw, h, ST.CouleurRarete(r.id))
            cx = cx + lw + M(1)
        end
    end
end

--------------------------------------------------------------------------------
--                                 BRIQUES                                     --
--------------------------------------------------------------------------------
-- Champ de saisie habille ; surValider(valeur) a Entree ou a la perte du focus, si la valeur a change.
local function Champ(parent, valeur, numerique, surValider, largeur)
    local cadre = vgui.Create("DPanel", parent)
    local champ = vgui.Create("DTextEntry", cadre)
    cadre.Paint = function(s, w, h)
        local e = ST.Lisser(s, "focusE", champ:HasFocus() and 1 or 0, 12)
        ST.Cadre(0, 0, w, h, P.noir, ST.Melange(P.i16, P.accent, e))
    end
    champ:Dock(FILL)
    champ:DockMargin(M(10), M(2), M(8), M(2))
    champ:SetFont(ST.PoliceChamp(15, 400))   -- (dessinee telle quelle : taille Manrope saine)
    champ:SetTextColor(P.texte)
    champ:SetCursorColor(P.accent)
    champ:SetHighlightColor(Color(P.accent.r, P.accent.g, P.accent.b, 40))
    champ:SetPaintBackground(false)
    champ:SetDrawLanguageID(false)
    if numerique then champ:SetNumeric(true) end
    local initial = tostring(valeur)
    champ:SetValue(initial)
    local function Valider()
        local v = champ:GetValue()
        if v == initial then return end
        initial = v
        surValider(numerique and tonumber(v) or v)
    end
    champ.OnEnter = Valider
    local base = champ.OnLoseFocus
    champ.OnLoseFocus = function(s)
        if base then base(s) end
        Valider()
    end
    cadre:SetSize(largeur or M(90), M(34))
    cadre.champ = champ
    return cadre
end

-- Petit bouton carre dessine (fleches, croix).
local function BoutonIcone(parent, dessin, clic, actif)
    local b = LBDH_Caisses.Bouton(parent, function(s, w, h)
        local on = actif == nil or (isfunction(actif) and actif() or actif)
        local e = ST.Lisser(s, "survolE", (on and s:IsHovered()) and 1 or 0, 14)
        local col = on and ST.Melange(P.dim, P.texte, e) or ST.A(P.dim, 70)
        surface.SetDrawColor(col)
        dessin(w, h)
    end, function() if actif == nil or (isfunction(actif) and actif() or actif) then clic() end end)
    b:SetSize(M(26), M(26))
    return b
end
local function Fleche(haut)
    return function(w, h)
        local cx, cy, d = w / 2, h / 2, M(5)
        for i = 0, 1 do
            if haut then
                surface.DrawLine(cx - d, cy + d / 2 + i, cx, cy - d / 2 + i)
                surface.DrawLine(cx, cy - d / 2 + i, cx + d, cy + d / 2 + i)
            else
                surface.DrawLine(cx - d, cy - d / 2 + i, cx, cy + d / 2 + i)
                surface.DrawLine(cx, cy + d / 2 + i, cx + d, cy - d / 2 + i)
            end
        end
    end
end
local function Croix(w, h)
    local d = M(6)
    for i = 0, 1 do
        surface.DrawLine(w / 2 - d + i, h / 2 - d, w / 2 + d + i, h / 2 + d)
        surface.DrawLine(w / 2 + d + i, h / 2 - d, w / 2 - d + i, h / 2 + d)
    end
end

-- Fenetre de confirmation (suppression, retour a l'origine).
local function Confirmer(titre, texte, bouton, clic)
    local p = LBDH_Caisses.Dialogue(M(620), M(280))
    if not p then return end
    p.Contenu = function(_, w)
        local y = LBDH_Caisses.TitreDialogue(titre, M(34), M(30))
        local f = Police(16, 400)
        for ligne in string.gmatch(ST.Couper(texte, f, w - M(68)), "[^\n]+") do
            ST.Texte(ligne, f, M(34), y, P.texte2)
            y = y + M(24)
        end
    end
    LBDH_Caisses.BoutonsDialogue(p, bouton, "plein", function()
        LBDH_Caisses.FermerDialogue()
        clic()
    end)
end

-- Choix d'une couleur (DColorMixer habille).
local function ChoisirCouleur(titre, couleur, surChoix)
    local p = LBDH_Caisses.Dialogue(M(520), M(470))
    if not p then return end
    p.Contenu = function() LBDH_Caisses.TitreDialogue(titre, M(34), M(30)) end
    local mix = vgui.Create("DColorMixer", p)
    mix:SetPos(M(34), M(90))
    mix:SetSize(M(452), M(250))
    mix:SetPalette(false)
    mix:SetAlphaBar(false)
    mix:SetWangs(true)
    mix:SetColor(Color(couleur.r, couleur.g, couleur.b))
    LBDH_Caisses.BoutonsDialogue(p, "Appliquer", "plein", function()
        local c = mix:GetColor()
        LBDH_Caisses.FermerDialogue()
        surChoix({ c.r, c.g, c.b })
    end)
end

-- ST.Tronquer ignore l'espacement des capitales : une etiquette trop longue deborde sur la colonne voisine.
local function TronquerEtiquette(texte, police, espace, maxW)
    texte = ST.Maj(texte or "")
    if ST.LargeurEtiquette(texte, police, espace) <= maxW then return texte end
    local lettres = {}
    for _, code in utf8.codes(texte) do lettres[#lettres + 1] = utf8.char(code) end
    while #lettres > 1 and ST.LargeurEtiquette(table.concat(lettres) .. "…", police, espace) > maxW do
        lettres[#lettres] = nil
    end
    return string.TrimRight(table.concat(lettres)) .. "…"
end

-- Chaque reglage renvoie les donnees et reconstruit tout l'ecran : chaque liste qui defile garde sa
-- position (par cle). Le canevas n'a sa taille qu'une ou deux images plus tard (grilles construites en
-- differe) : on reessaie quelques images avant de recommencer a noter la position.
GE.defil = GE.defil or {}
local function GarderDefilement(defil, cle)
    local vbar = defil:GetVBar()
    local voulu, essais = GE.defil[cle] or 0, 0
    if voulu <= 0 then voulu = nil end
    defil.Think = function(s)
        if voulu then
            essais = essais + 1
            s:InvalidateLayout(true)
            vbar:SetScroll(voulu)
            if math.abs(vbar:GetScroll() - voulu) < 1 or essais > 20 then voulu = nil end
            return
        end
        GE.defil[cle] = vbar:GetScroll()
    end
end

-- Grille de cartes qui defile (colonnes au choix) ; construire(o, defil) -> carte.
local function Grille(parent, liste, colonnes, hauteur, construire, cle)
    local defil = ST.Defilement(parent)
    defil:Dock(FILL)
    GarderDefilement(defil, cle)
    local grille = defil:Add("DIconLayout")
    grille:SetStretchHeight(true)
    grille:SetSpaceX(M(14))
    grille:SetSpaceY(M(14))
    local t0 = LBDH_Caisses.DebutCascade()
    timer.Simple(0, function()
        if not IsValid(grille) then return end
        local chaine, p = {}, defil
        while IsValid(p) do table.insert(chaine, 1, p) p = p:GetParent() end
        for _, x in ipairs(chaine) do x:InvalidateLayout(true) end
        local largeur = defil:GetWide() - defil:GetVBar():GetWide() - M(14)
        grille:SetWide(largeur)
        local cw = math.floor((largeur - M(14) * (colonnes - 1)) / colonnes)
        for i, o in ipairs(liste) do
            local carte = construire(o, defil)
            carte:SetParent(grille)
            carte:SetSize(cw, hauteur)
            carte.t0, carte.rang = t0, math.min(i - 1, 20)
        end
        grille:InvalidateLayout(true)
    end)
    return defil
end

--------------------------------------------------------------------------------
--                                  ARBRE                                      --
--------------------------------------------------------------------------------
local function Arbre(parent, armes, chars, autres)
    local bas = vgui.Create("DPanel", parent)
    bas:Dock(BOTTOM)
    bas:SetTall(M(96))
    bas:DockPadding(0, M(14), 0, 0)
    bas.Paint = function(_, w) ST.Rect(0, 0, w, 1, P.i10) end
    -- deux rangees : Raretes, Caisses ; Joueurs (points de la boutique ; 05/10 : tout gestionnaire)
    local rangees = { { { "raretes", "Raretés" }, { "caisses", "Caisses" } }, { { "ambiance", "Ambiance" } } }
    table.insert(rangees[2], { "joueurs", "Joueurs" })
    for k, rangee in ipairs(rangees) do
        local r = vgui.Create("DPanel", bas)
        r:Dock(TOP)
        r:SetTall(M(36))
        if k > 1 then r:DockMargin(0, M(10), 0, 0) end
        r.Paint = function() end
        for i, v in ipairs(rangee) do
            local b = LBDH_Caisses.Bouton(r, function(s, w, h) ST.Chip(s, w, h, v[2], GE.vue == v[1]) end, function()
                GE.vue = v[1]
                LBDH_Caisses.Rafraichir()
            end)
            b:Dock(LEFT)
            b:SetWide(ST.LargeurChip(v[2]) + M(18))
            if i == 1 then b:DockMargin(0, 0, M(10), 0) end
        end
    end

    local defil = ST.Defilement(parent)
    defil:Dock(FILL)
    GarderDefilement(defil, "arbre")
    local function Section(cle, titre, liste)
        local n = 0
        for _, g in ipairs(liste) do n = n + #g.objets end
        local t = LBDH_Caisses.Bouton(nil, function(s, w, h)
            local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
            local col = ST.Melange(P.accent, P.accent2, e)
            -- chevron : vers le bas si la section est ouverte, vers la droite sinon
            surface.SetDrawColor(col)
            local cx, cy, d = M(6), h / 2, M(4)
            for i = 0, 1 do
                if GE.ouvert[cle] then
                    surface.DrawLine(cx - d, cy - d / 2 + i, cx, cy + d / 2 + i)
                    surface.DrawLine(cx, cy + d / 2 + i, cx + d, cy - d / 2 + i)
                else
                    surface.DrawLine(cx - d / 2 + i, cy - d, cx + d / 2 + i, cy)
                    surface.DrawLine(cx + d / 2 + i, cy, cx - d / 2 + i, cy + d)
                end
            end
            ST.Sur(titre, M(22), h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Texte(Nombre(n), Police(13, 400), w - M(10), h / 2, P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end, function()
            GE.ouvert[cle] = not GE.ouvert[cle]
            LBDH_Caisses.Rafraichir()
        end)
        defil:AddItem(t)
        t:Dock(TOP)
        t:SetTall(M(40))
        if not GE.ouvert[cle] then return end
        for _, g in ipairs(liste) do
            local b = LBDH_Caisses.Bouton(nil, function(s, w, h)
                local on = GE.vue == "groupe" and GE.groupe == g.id
                local e = ST.Lisser(s, "survolE", (on or s:IsHovered()) and 1 or 0, 14)
                ST.Rect(0, 0, w, h, ST.V(P.texte, (on and 0.08 or 0.04) * e))
                if on then ST.Rect(0, 0, M(2), h, P.accent) end
                local f = Police(15, on and 500 or 400)
                ST.Texte(ST.Tronquer(g.nom, f, w - M(80)), f, M(14), h / 2 - M(4), on and P.texte or ST.Melange(P.texte2, P.texte, e), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                ST.Texte(tostring(#g.objets), Police(13, 400), w - M(10), h / 2 - M(4), P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                -- point laiton : des reglages dans ce groupe
                if g.regles > 0 then ST.Carre(w - M(36), h / 2 - M(7), M(6), P.accent) end
                MiniBarre(M(14), h - M(9), w - M(24), M(3), g.objets)
            end, function()
                GE.vue, GE.groupe, GE.fiche = "groupe", g.id, nil
                LBDH_Caisses.Rafraichir()
            end)
            defil:AddItem(b)
            b:Dock(TOP)
            b:SetTall(M(46))
            b:DockMargin(0, 0, 0, M(2))
        end
    end
    Section("armes", "Armes", armes)
    Section("chars", "Véhicules", chars)
    if #autres > 0 then Section("autres", "Extras et lots", autres) end
end

--------------------------------------------------------------------------------
--                                   FICHE                                     --
--------------------------------------------------------------------------------
local function Ligne(parent, hauteur)
    local l = vgui.Create("DPanel", parent)
    l:Dock(TOP)
    l:SetTall(hauteur)
    return l
end

local function ConstruireFiche(fiche, g)
    fiche:Clear()
    local o = GE.fiche and LBDH_Caisses.ObjetParId[GE.fiche]
    if not o then
        LBDH_Caisses.Section(fiche, g and g.nom or "Gestion", 0)
        LBDH_Caisses.Aide(fiche, "Choisis un skin pour régler sa rareté, les caisses d'où il sort, ou le retirer. Les réglages s'appliquent tout de suite à tous les joueurs ; ceux qui ont déjà un skin le gardent.")
        if g and g.regles > 0 then
            local ids = {}
            for _, x in ipairs(g.objets) do if EstRegle(x) then ids[#ids + 1] = x.id end end
            local b = LBDH_Caisses.BoutonTexte(fiche, "Tout rétablir (" .. #ids .. ")", "gris", 14, function()
                Confirmer("Rétablir " .. g.nom, #ids .. " skin" .. (#ids > 1 and "s reprennent" or " reprend") .. " la rareté de la configuration et reviennent dans toutes les caisses.", "Rétablir", function()
                    LBDH_Caisses.Gerer({ op = "origine_objets", ids = ids })
                end)
            end)
            b:Dock(TOP)
            b:DockMargin(0, M(10), M(120), 0)
        end
        return
    end

    -- visuel : la carte en grand
    local vis = Ligne(fiche, M(250))
    vis.Paint = function(s, w, h)
        local ox, oy = s:LocalToScreen(0, 0)
        ST.CarteObjet(o, 0, 0, w, h, ox, oy, { grand = true, valeur = false, alpha = o.retire and 0.55 or 1 })
    end
    local titre = Ligne(fiche, M(64))
    titre.Paint = function(_, w, h)
        local arme, nom = LBDH_Caisses.ArmeEtNom(o)
        ST.Texte(ST.Tronquer(nom, Titre(22, 600), w), Titre(22, 600), 0, M(14), P.texte)
        local genre = o.genre == "peinture" and "Peinture" or (o.genre == "char" and "Camouflage" or (o.type == "skin" and "Finition" or (o.type == "extra" and "Extra" or "Lot")))
        ST.Texte(ST.Tronquer((arme and (arme .. " · ") or "") .. genre, Police(14, 400), w), Police(14, 400), 0, M(44), P.dim)
    end

    -- nom affiche (28/09) : Entree pour valider, vide = nom d'origine
    LBDH_Caisses.Section(fiche, "Nom", M(8))
    local ligneNom = Ligne(fiche, M(34))
    ligneNom.Paint = function() end
    local champNom = Champ(ligneNom, o.nom or "", false, function(v)
        LBDH_Caisses.Gerer({ op = "objet_nom", id = o.id, nom = v or "" })
    end, M(250))
    champNom:Dock(LEFT)
    if o.nomBase and o.nom ~= o.nomBase then
        local b = LBDH_Caisses.BoutonTexte(ligneNom, "Rétablir", "texte", 13, function()
            LBDH_Caisses.Gerer({ op = "objet_nom", id = o.id, nom = "" })
        end)
        b:Dock(RIGHT)
        local orig = Ligne(fiche, M(22))
        orig.Paint = function(_, w, h)
            ST.Texte(ST.Tronquer("D'origine : " .. o.nomBase, Police(13, 400), w), Police(13, 400), 0, h / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    -- rarete : une puce par rarete, a la ligne quand il faut
    LBDH_Caisses.Section(fiche, "Rareté", M(12))
    local puces = vgui.Create("DPanel", fiche)
    puces:Dock(TOP)
    puces.Paint = function() end
    local boutons = {}
    for _, r in ipairs(C.Raretes) do
        local b = LBDH_Caisses.Bouton(puces, function(s, w, h)
            local on = o.rarete == r.id
            local col = ST.CouleurRarete(r.id)
            local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
            if on then
                ST.Cadre(0, 0, w, h, ST.V(col, 0.18), col)
            else
                ST.Cadre(0, 0, w, h, ST.V(P.texte, 0.05 * e), ST.Melange(P.i16, ST.A(col, 200), e))
            end
            ST.Etiquette(r.nom, Titre(13, 500), w / 2, h / 2, on and col or ST.Melange(P.dim, P.texte, e), M(2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end, function()
            if o.rarete ~= r.id then LBDH_Caisses.Gerer({ op = "rarete_objets", ids = { o.id }, rarete = r.id }) end
        end)
        b:SetSize(ST.LargeurEtiquette(r.nom, Titre(13, 500), M(2)) + M(26), M(32))
        boutons[#boutons + 1] = b
    end
    puces.PerformLayout = function(s, w)
        local x, y = 0, 0
        for _, b in ipairs(boutons) do
            if x > 0 and x + b:GetWide() > w then x, y = 0, y + M(40) end
            b:SetPos(x, y)
            x = x + b:GetWide() + M(8)
        end
        local h = y + M(32)
        if s:GetTall() ~= h then s:SetTall(h) end
    end
    if o.rarete ~= o.rareteBase then
        local orig = Ligne(fiche, M(40))
        orig:DockMargin(0, M(8), 0, 0)
        orig.Paint = function(_, w, h)
            local r = ST.Rarete(o.rareteBase)
            ST.Texte("D'origine : " .. (r and r.nom or o.rareteBase), Police(14, 400), 0, h / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local b = LBDH_Caisses.BoutonTexte(orig, "Rétablir", "texte", 13, function()
            LBDH_Caisses.Gerer({ op = "rarete_objets", ids = { o.id }, rarete = o.rareteBase })
        end)
        b:Dock(RIGHT)
    end

    -- caisses d'ou il sort
    LBDH_Caisses.Section(fiche, "Sort de", M(20))
    for _, c in ipairs(C.Caisses) do
        if LBDH_Caisses.CaisseVise(c, o) then
            local l = LBDH_Caisses.Bouton(fiche, function(s, w, h)
                local exclu = c.exclus and c.exclus[o.id]
                local on = not exclu and not o.retire
                local e = ST.Lisser(s, "onE", on and 1 or 0, 14)
                ST.Texte(ST.Tronquer(c.nom, Police(15, 400), w - M(160)), Police(15, 400), 0, h / 2 - M(7), c.bientot and P.dim or P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local ch = LBDH_Caisses.ChanceRarete(c, o.rarete)
                local sous = c.bientot and "caisse pas encore ouverte" or (ch > 0 and (ST.Rarete(o.rarete).nom .. " : " .. Pct(ch) .. " des tirages") or "cette rareté n'y sort pas")
                ST.Texte(sous, Police(12, 400), 0, h / 2 + M(10), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                ST.Interrupteur(w - M(44), h / 2 - M(11), on, e)
                ST.Rect(0, h - 1, w, 1, P.i8)
            end, function()
                local exclu = c.exclus and c.exclus[o.id]
                LBDH_Caisses.Gerer({ op = "exclure", caisse = c.id, ids = { o.id }, valeur = not exclu })
            end)
            l:Dock(TOP)
            l:SetTall(M(52))
        end
    end
    local ret = LBDH_Caisses.Bouton(fiche, function(s, w, h)
        local e = ST.Lisser(s, "onE", o.retire and 1 or 0, 14)
        ST.Texte("Retiré de toutes les caisses", Police(15, 500), 0, h / 2 - M(8), P.rouge, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        ST.Texte("Ceux qui l'ont le gardent.", Police(12, 400), 0, h / 2 + M(10), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        ST.Interrupteur(w - M(44), h / 2 - M(11), o.retire, e)
    end, function()
        LBDH_Caisses.Gerer({ op = "retirer", ids = { o.id }, valeur = not o.retire })
    end)
    ret:Dock(TOP)
    ret:SetTall(M(58))
    ret:DockMargin(0, M(6), 0, 0)
    local info = Ligne(fiche, M(30))
    info:DockMargin(0, M(10), 0, 0)
    info.Paint = function(_, w, h)
        local v = LBDH_Caisses.ValeurObjet(o)
        ST.Texte(v > 0 and ("Cote : " .. Nombre(v) .. " pts") or "Invendable (lot ou extra)", Police(14, 400), 0, h / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

--------------------------------------------------------------------------------
--                                 GROUPE                                      --
--------------------------------------------------------------------------------
local function VueGroupe(cadre, g)
    local fiche = vgui.Create("DPanel", cadre)
    fiche:Dock(RIGHT)
    fiche:SetWide(M(420))
    fiche:DockPadding(M(28), 0, 0, 0)
    fiche.Paint = function(_, w, h) ST.Rect(0, 0, 1, h, P.i10) end
    local zone = vgui.Create("DPanel", cadre)
    zone:Dock(FILL)
    zone:DockMargin(M(30), 0, M(28), 0)
    zone.Paint = function() end
    if not g then
        LBDH_Caisses.MessageVide(zone, "Choisis une arme ou un char dans la liste.")
        ConstruireFiche(fiche, nil)
        return
    end

    local tete = LBDH_Caisses.Tete(zone, g.nom, #g.objets .. " skin" .. (#g.objets > 1 and "s" or "") .. (g.regles > 0 and (" · " .. g.regles .. " réglé" .. (g.regles > 1 and "s" or "")) or ""))
    tete:Ajouter(LBDH_Caisses.Recherche(nil, M(230), "Chercher un skin…", function() LBDH_Caisses.Rafraichir() end, "gRecherche"))
    -- filtre : les seules raretes presentes dans le groupe (plus celle du filtre en cours)
    local presentes = {}
    for _, o in ipairs(g.objets) do presentes[o.rarete] = true end
    local choix = { { nil, "Toutes" } }
    for _, r in ipairs(C.Raretes) do
        if presentes[r.id] or GE.rarete == r.id then choix[#choix + 1] = { r.id, r.nom } end
    end
    local puces = LBDH_Caisses.Puces(zone, choix, function() return GE.rarete end, function(v) GE.rarete = v LBDH_Caisses.Rafraichir() end)
    puces:Dock(TOP)
    puces:DockMargin(0, 0, 0, M(18))

    local liste = {}
    for _, o in ipairs(g.objets) do
        if (not GE.rarete or o.rarete == GE.rarete) and LBDH_Caisses.Correspond(o, ETAT.gRecherche) then liste[#liste + 1] = o end
    end
    TrierParRarete(liste)
    ConstruireFiche(fiche, g)
    if #liste == 0 then
        LBDH_Caisses.MessageVide(zone, "Aucun skin ne correspond.")
        return
    end
    Grille(zone, liste, 4, M(232), function(o, defil)
        local carte = LBDH_Caisses.Bouton(nil, nil, function()
            GE.fiche = o.id
            ConstruireFiche(fiche, g)
        end)
        carte.Paint = function(s, w, h)
            local ox, oy = s:LocalToScreen(0, 0)
            local ap = ST.Entree(s, 0.3, 0.02)
            local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 12)
            local choisi = GE.fiche == o.id
            ST.CarteObjet(o, 0, (1 - ap) * M(10), w, h, ox, oy, { valeur = true, alpha = ap * (o.retire and 0.45 or 1), survolE = e,
                clip = LBDH_Caisses.Clip(defil), gagne = choisi })
            local pad = M(16)
            if o.retire then
                ST.Etiquette("Retiré", Police(10, 600), w - pad, pad, P.rouge, M(2), TEXT_ALIGN_RIGHT)
            elseif o.rarete ~= o.rareteBase or EstExclu(o) then
                ST.Etiquette("Réglé", Police(10, 600), w - pad, pad, P.accent, M(2), TEXT_ALIGN_RIGHT)
            end
        end
        return carte
    end, "grille:" .. g.id)
end

--------------------------------------------------------------------------------
--                                 RARETES                                     --
--------------------------------------------------------------------------------
local function VueRaretes(cadre)
    local zone = vgui.Create("DPanel", cadre)
    zone:Dock(FILL)
    zone:DockMargin(M(30), 0, 0, 0)
    zone.Paint = function() end
    local tete = LBDH_Caisses.Tete(zone, "Raretés", "de la plus commune à la plus rare")
    tete:Ajouter(LBDH_Caisses.BoutonTexte(nil, "Nouvelle rareté", "plein", 15, function()
        LBDH_Caisses.Gerer({ op = "rarete_ajouter", nom = "Nouvelle rareté" })
    end))
    tete:Ajouter(LBDH_Caisses.BoutonTexte(nil, "Raretés d'origine", "texte", 14, function()
        Confirmer("Raretés d'origine", "Noms, couleurs, cotes, lots de repli et ordre reviennent à la configuration. Les raretés créées disparaissent (refusé si des skins y sont encore).", "Rétablir", function()
            LBDH_Caisses.Gerer({ op = "reinitialiser", portee = "raretes" })
        end)
    end))

    local caisses = {}
    for _, c in ipairs(C.Caisses) do if not c.bientot then caisses[#caisses + 1] = c end end
    local colonnes = { { "", 64 }, { "Couleur", 80 }, { "Nom", 230 }, { "Cote", 110 }, { "Repli ($)", 120 } }
    for _, c in ipairs(caisses) do colonnes[#colonnes + 1] = { c.nom, 170, caisse = c } end
    colonnes[#colonnes + 1] = { "Skins", 80 }
    colonnes[#colonnes + 1] = { "", 40 }
    local function Xs()
        local out, x = {}, 0
        for i, c in ipairs(colonnes) do out[i] = { x = x, w = M(c[2]) } x = x + M(c[2]) + M(14) end
        return out
    end

    local entete = vgui.Create("DPanel", zone)
    entete:Dock(TOP)
    entete:SetTall(M(30))
    entete:DockMargin(0, 0, 0, M(8))
    entete.Paint = function(_, w, h)
        for i, x in ipairs(Xs()) do
            ST.Etiquette(TronquerEtiquette(colonnes[i][1], Titre(13, 500), M(1.6), x.w), Titre(13, 500), x.x, h / 2 - M(2), P.dim, M(1.6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        ST.Rect(0, h - 1, w, 1, P.a30)
    end

    local defil = ST.Defilement(zone)
    defil:Dock(FILL)
    GarderDefilement(defil, "raretes")
    for i, r in ipairs(C.Raretes) do
        local nb = #(LBDH_Caisses.ParRarete[r.id] or {})
        local ligne = vgui.Create("DPanel")
        defil:AddItem(ligne)
        ligne:Dock(TOP)
        ligne:SetTall(M(58))
        ligne:DockMargin(0, 0, 0, M(6))
        local col = ST.CouleurRarete(r.id)
        ligne.Paint = function(s, w, h)
            ST.Rect(0, 0, w, h, ST.V(P.texte, 0.03))
            ST.Rect(0, 0, M(3), h, col)
            local xs = Xs()
            for k, c in ipairs(colonnes) do
                if c.caisse then
                    local ch = LBDH_Caisses.ChanceRarete(c.caisse, r.id)
                    ST.Texte(ch > 0 and Pct(ch) or "—", Police(13, 400), xs[k].x + M(78), h / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end
            local k = #colonnes - 1
            ST.Texte(tostring(nb), Police(15, 400), xs[k].x, h / 2, P.texte2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local enfants = {}
        local function Poser(k, p) enfants[#enfants + 1] = { k, p } end
        -- ordre
        local ordre = vgui.Create("DPanel", ligne)
        ordre.Paint = function() end
        local monter = BoutonIcone(ordre, Fleche(true), function() LBDH_Caisses.Gerer({ op = "rarete_deplacer", id = r.id, sens = -1 }) end, i > 1)
        local descendre = BoutonIcone(ordre, Fleche(false), function() LBDH_Caisses.Gerer({ op = "rarete_deplacer", id = r.id, sens = 1 }) end, i < #C.Raretes)
        monter:SetPos(0, 0)
        descendre:SetPos(M(28), 0)
        ordre:SetSize(M(56), M(26))
        Poser(1, ordre)
        -- couleur
        local pastille = LBDH_Caisses.Bouton(ligne, function(s, w, h)
            local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
            ST.Rect(0, 0, w, h, col)
            ST.Contour(0, 0, w, h, ST.Melange(P.i16, P.texte, e))
        end, function()
            ChoisirCouleur("Couleur · " .. r.nom, col, function(c) LBDH_Caisses.Gerer({ op = "rarete_modifier", id = r.id, couleur = c }) end)
        end)
        pastille:SetSize(M(52), M(30))
        Poser(2, pastille)
        Poser(3, Champ(ligne, r.nom, false, function(v) LBDH_Caisses.Gerer({ op = "rarete_modifier", id = r.id, nom = v }) end, M(230)))
        Poser(4, Champ(ligne, C.Valeurs[r.id] or 0, true, function(v) LBDH_Caisses.Gerer({ op = "rarete_modifier", id = r.id, valeur = v or 0 }) end, M(110)))
        local repli = C.Repli[r.id]
        Poser(5, Champ(ligne, istable(repli) and repli.valeur or 0, true, function(v) LBDH_Caisses.Gerer({ op = "rarete_modifier", id = r.id, repli = v or 0 }) end, M(120)))
        for k, c in ipairs(colonnes) do
            if c.caisse then
                local cid = c.caisse.id
                Poser(k, Champ(ligne, c.caisse.chances[r.id] or 0, true, function(v)
                    LBDH_Caisses.Gerer({ op = "caisse_modifier", id = cid, chances = { [r.id] = v or 0 } })
                end, M(70)))
            end
        end
        local suppr = BoutonIcone(ligne, Croix, function()
            Confirmer("Supprimer « " .. r.nom .. " »", nb > 0 and (nb .. " skin" .. (nb > 1 and "s sont" or " est") .. " encore dans cette rareté : le serveur refusera. Déplace-les d'abord.") or "La rareté disparaît de toutes les caisses.", "Supprimer", function()
                LBDH_Caisses.Gerer({ op = "rarete_supprimer", id = r.id })
            end)
        end, #C.Raretes > 1)
        Poser(#colonnes, suppr)
        ligne.PerformLayout = function(s, w, h)
            local xs = Xs()
            for _, e in ipairs(enfants) do
                local p = e[2]
                p:SetPos(xs[e[1]].x + (e[1] == 1 and M(10) or 0), (h - p:GetTall()) / 2)
            end
        end
    end
    LBDH_Caisses.Aide(zone, "Les chances sont des poids : le pourcentage se recalcule seul. La cote est le prix conseillé au marché (proposé par défaut dans une annonce) ; le repli est la prime en $ quand un joueur possède déjà toute la rareté tirée. Une rareté qui contient des skins ne se supprime pas.", BOTTOM)
end

--------------------------------------------------------------------------------
--                                 CAISSES                                     --
--------------------------------------------------------------------------------
local function VueCaisses(cadre)
    local zone = vgui.Create("DPanel", cadre)
    zone:Dock(FILL)
    zone:DockMargin(M(30), 0, 0, 0)
    zone.Paint = function() end
    local tete = LBDH_Caisses.Tete(zone, "Caisses", "prix, ouverture et chances par rareté")
    tete:Ajouter(LBDH_Caisses.BoutonTexte(nil, "Caisses d'origine", "texte", 14, function()
        Confirmer("Caisses d'origine", "Prix, ouverture, chances et skins retirés de chaque caisse reviennent à la configuration.", "Rétablir", function()
            LBDH_Caisses.Gerer({ op = "reinitialiser", portee = "caisses" })
        end)
    end))
    local defil = ST.Defilement(zone)
    defil:Dock(FILL)
    GarderDefilement(defil, "caisses")
    local grille = defil:Add("DIconLayout")
    grille:SetStretchHeight(true)
    grille:SetSpaceX(M(18))
    grille:SetSpaceY(M(18))
    timer.Simple(0, function()
        if not IsValid(grille) then return end
        local chaine, p = {}, defil
        while IsValid(p) do table.insert(chaine, 1, p) p = p:GetParent() end
        for _, x in ipairs(chaine) do x:InvalidateLayout(true) end
        local largeur = defil:GetWide() - defil:GetVBar():GetWide() - M(14)
        grille:SetWide(largeur)
        local cw = math.floor((largeur - M(18) * 2) / 3)
        for _, c in ipairs(C.Caisses) do
            local contenu, exclus = {}, 0
            for _, o in ipairs(LBDH_Caisses.Objets) do
                if LBDH_Caisses.CaisseVise(c, o) then
                    if LBDH_Caisses.ObjetDisponible(o, c) then contenu[o.rarete] = (contenu[o.rarete] or 0) + 1
                    elseif o.retire or (c.exclus and c.exclus[o.id]) then exclus = exclus + 1 end
                end
            end
            local carte = grille:Add("DPanel")
            carte:SetSize(cw, M(150) + #C.Raretes * M(44))
            carte.Paint = function(s, w, h)
                ST.Cadre(0, 0, w, h, P.i4, c.bientot and P.i10 or P.a30)
                -- (le nom est un champ depuis le 28/09 : voir plus bas)
                ST.Texte("Prix", Police(13, 400), M(20), M(66), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                ST.Texte("pts", Police(13, 400), M(156), M(66), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                ST.Texte(c.bientot and "Bientôt" or "Ouverte", Police(13, 400), w - M(70), M(66), P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                ST.Interrupteur(w - M(20) - M(44), M(55), not c.bientot, s.ouvE or (c.bientot and 0 or 1))
                local y = M(100)
                for _, r in ipairs(C.Raretes) do
                    local rc = ST.CouleurRarete(r.id)
                    ST.Etiquette(TronquerEtiquette(r.nom, Titre(13, 500), M(1.6), M(130)), Titre(13, 500), M(20), y + M(17), rc, M(1.6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    local ch = LBDH_Caisses.ChanceRarete(c, r.id)
                    ST.Texte(ch > 0 and Pct(ch) or "—", Police(14, 500), M(250), y + M(17), ch > 0 and P.texte or P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    ST.Texte((contenu[r.id] or 0) .. " skins", Police(12, 400), w - M(20), y + M(17), P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    y = y + M(44)
                end
                ST.Texte(exclus > 0 and (exclus .. " skin" .. (exclus > 1 and "s" or "") .. " retiré" .. (exclus > 1 and "s" or "") .. " de cette caisse") or "Aucun skin retiré", Police(13, 400), M(20), h - M(26), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            -- nom de la caisse (28/09) : Entree pour valider, vide = nom d'origine
            local nom = Champ(carte, c.nom, false, function(v) LBDH_Caisses.Gerer({ op = "caisse_modifier", id = c.id, nom = v or "" }) end, cw - M(40))
            nom:SetPos(M(20), M(9))
            nom.champ:SetFont(ST.TitreChamp(17, 600))
            local prix = Champ(carte, c.prix, true, function(v) LBDH_Caisses.Gerer({ op = "caisse_modifier", id = c.id, prix = v or 0 }) end, M(90))
            prix:SetPos(M(58), M(66) - M(17))
            local ouv = LBDH_Caisses.Bouton(carte, function() end, function()
                LBDH_Caisses.Gerer({ op = "caisse_modifier", id = c.id, bientot = not c.bientot })
            end)
            ouv:SetPos(cw - M(20) - M(44), M(55))
            ouv:SetSize(M(44), M(22))
            local y = M(100)
            for _, r in ipairs(C.Raretes) do
                local rid = r.id
                local ch = Champ(carte, c.chances[rid] or 0, true, function(v)
                    LBDH_Caisses.Gerer({ op = "caisse_modifier", id = c.id, chances = { [rid] = v or 0 } })
                end, M(80))
                ch:SetPos(M(158), y)
                y = y + M(44)
            end
        end
        grille:InvalidateLayout(true)
    end)
    LBDH_Caisses.Aide(zone, "Les chances sont des poids par rareté : le pourcentage se recalcule seul. « skins » = ce qui peut vraiment sortir (retirés et exclus comptés à part). Une caisse « bientôt » s'affiche mais ne s'ouvre pas.", BOTTOM)
end

--------------------------------------------------------------------------------
--                    AMBIANCE DU DECOR ANIME (02/10)                          --
--------------------------------------------------------------------------------
-- Sa demande : « le serveur ouvre de 18 h à 00 h, des fois ça change, faudrait pouvoir modifier ». L'heure de
-- chaque ambiance (heure du SERVEUR) et une ambiance forcee ; le serveur valide (sv_gestion.lua, OPS.ambiance).
local NOMS_AMBIANCE = { { "jour", "Crépuscule", "soleil bas, rayons et poussière dorée" }, { "brume", "Brume", "nappes de brume" },
    { "nuit", "Nuit", "pluie et lanternes" } }
local function HeureTexte(m) return string.format("%02d:%02d", math.floor((m or 0) / 60) % 24, (m or 0) % 60) end
-- « 21:30 », « 21h30 », « 21 » -> minutes, ou nil
local function LireHeure(s)
    local h, m = string.match(tostring(s or ""), "^%s*(%d%d?)%s*[:hH]?%s*(%d?%d?)%s*$")
    h, m = tonumber(h), tonumber(m ~= "" and m or "0")
    if not h or not m or h > 23 or m > 59 then return nil end
    return h * 60 + m
end
local function VueAmbiance(cadre)
    local DEC = LBDH_Caisses.Decor
    local zone = vgui.Create("DPanel", cadre)
    zone:Dock(FILL)
    zone:DockMargin(M(30), 0, 0, 0)
    zone.Paint = function() end
    local tete = LBDH_Caisses.Tete(zone, "Ambiance", "décor animé de l'onglet Caisses, selon l'heure du serveur")
    tete:Ajouter(LBDH_Caisses.BoutonTexte(nil, "Horaires d'origine", "texte", 14, function()
        Confirmer("Horaires d'origine", "Les heures des ambiances reviennent à la configuration et plus aucune n'est forcée.", "Rétablir", function()
            LBDH_Caisses.Gerer({ op = "reinitialiser", portee = "ambiance" })
        end)
    end))
    local corps = vgui.Create("DPanel", zone)
    corps:Dock(FILL)
    corps:DockMargin(0, M(10), 0, 0)
    local lh, y0 = M(64), M(70)
    corps.Paint = function(s, w, h)
        local A = C.Ambiance or {}
        local m = DEC and DEC.MinuteServeur() or 0
        local en = DEC and DEC.Ambiance() or "jour"
        local nomEn = "—"
        for _, a in ipairs(NOMS_AMBIANCE) do if a[1] == en then nomEn = a[2] end end
        ST.Texte("Heure du serveur : " .. HeureTexte(m) .. "   ·   en ce moment : " .. nomEn .. (A.force and " (forcée)" or ""), Police(16, 500), 0, M(24), P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        for i, a in ipairs(NOMS_AMBIANCE) do
            local y = y0 + (i - 1) * lh
            ST.Rect(0, y + lh - 1, math.min(w, M(720)), 1, P.i8)
            ST.Texte(a[2], Titre(19, 600), 0, y + lh / 2 - M(9), en == a[1] and P.accent or P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Texte(a[3], Police(14, 400), 0, y + lh / 2 + M(12), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Texte("dès", Police(15, 400), M(300), y + lh / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        ST.Texte("Forcer", Titre(19, 600), 0, y0 + #NOMS_AMBIANCE * lh + M(40), P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    for i, a in ipairs(NOMS_AMBIANCE) do
        local cle = a[1]
        local champ = Champ(corps, HeureTexte((C.Ambiance or {})[cle]), false, function(v)
            local mn = LireHeure(v)
            if not mn then LBDH_Caisses.Toast("Heure invalide : écris par exemple 21:30.", false) return end
            LBDH_Caisses.Gerer({ op = "ambiance", [cle] = mn })
        end, M(110))
        champ:SetPos(M(340), y0 + (i - 1) * lh + (lh - M(34)) / 2)
    end
    local choix = { { "", "Automatique" }, { "jour", "Crépuscule" }, { "brume", "Brume" }, { "nuit", "Nuit" } }
    local x = M(120)
    for _, ch in ipairs(choix) do
        local b = LBDH_Caisses.Bouton(corps, function(s, w, h) ST.Chip(s, w, h, ch[2], ((C.Ambiance or {}).force or "") == ch[1]) end, function()
            LBDH_Caisses.Gerer({ op = "ambiance", force = ch[1] })
        end)
        local bw = ST.LargeurChip(ch[2]) + M(18)
        b:SetSize(bw, M(36))
        b:SetPos(x, y0 + #NOMS_AMBIANCE * lh + M(40) - M(18))
        x = x + bw + M(10)
    end
    LBDH_Caisses.Aide(zone, "Chaque ambiance commence à son heure et dure jusqu'à la suivante ; après minuit, la dernière continue. « Forcer » garde une seule ambiance quelle que soit l'heure. Sans les images du pack, le menu garde son fond noir.", BOTTOM)
end

--------------------------------------------------------------------------------
--                        JOUEURS : POINTS (28/09)                             --
--------------------------------------------------------------------------------
-- Sa demande : « pouvoir ajouter ou modifier les points boutique des joueurs ». Le serveur (sv_gestion.lua)
-- n'accepte que les proprietaires et passe par LBDH_Caisses.DonnerPoints (journal du joueur).
LBDH_Caisses.GestionJoueurs = LBDH_Caisses.GestionJoueurs or { lignes = {}, recu = false }
local GJ = LBDH_Caisses.GestionJoueurs

function LBDH_Caisses.DemanderJoueurs(cherche)
    GJ.t = CurTime()
    net.Start("lbdh_caisses_gestion_joueurs")
    net.WriteString(cherche or "")
    net.SendToServer()
end

net.Receive("lbdh_caisses_gestion_joueurs", function()
    local lignes = {}
    for i = 1, net.ReadUInt(8) do
        lignes[i] = { sid = net.ReadString(), nom = net.ReadString(), points = net.ReadInt(32), enLigne = net.ReadBool(), offertes = net.ReadUInt(16) }
    end
    GJ.lignes, GJ.recu = lignes, true
    -- (03/10) destinataires d'un cadeau « a tous » : joueurs connectes, comptes deja venus
    GJ.nConnectes, GJ.nTous = net.ReadUInt(16), net.ReadUInt(24)
    local fr = LBDH_Caisses.Menu
    if IsValid(fr) and ETAT.ecran == "gestion" and GE.vue == "joueurs" and not IsValid(fr.dialogue) then LBDH_Caisses.Rafraichir() end
end)

-- mode : 0 ajouter, 1 retirer, 2 definir
local function EnvoyerPoints(l, mode, champ)
    local v = tonumber(champ:GetValue())
    if not v or v < 0 or v ~= math.floor(v) or v > 10000000 then
        ST.Son("erreur", 0.5)
        LBDH_Caisses.Toast("Entre un nombre entier de points (10 000 000 au plus).", false)
        return
    end
    local function Partir()
        net.Start("lbdh_caisses_gestion_points")
        net.WriteString(l.sid)
        net.WriteUInt(mode, 2)
        net.WriteUInt(v, 32)
        net.SendToServer()
    end
    if mode == 0 then return Partir() end
    -- retirer et definir : on montre le solde qui en resulte
    local apres = mode == 1 and math.max(0, l.points - v) or v
    local qui = l.nom ~= "" and l.nom or l.sid
    Confirmer(mode == 1 and "Retirer des points" or "Définir le solde", qui .. " passe de " .. Nombre(l.points) .. " à " .. Nombre(apres) .. " points. Le mouvement est noté dans son journal.", "Confirmer", Partir)
end

-- Offrir une caisse (02/10, sa demande) : le joueur l'ouvre ensuite sans points. Choix de la caisse et du nombre.
local NOMBRES_OFFERTS = { 1, 2, 3, 5, 10 }
local function DialogueCaisse(l)
    local ouvertes = {}
    for _, c in ipairs(C.Caisses) do if not c.bientot then ouvertes[#ouvertes + 1] = c end end
    if #ouvertes == 0 then return end
    local choix = { caisse = ouvertes[1].id, n = 1 }
    local qui = l.nom ~= "" and l.nom or l.sid
    local hl = M(56)
    local p = LBDH_Caisses.Dialogue(M(640), M(210) + #ouvertes * (hl + M(6)) + M(70))
    if not p then return end
    p.Contenu = function(_, w)
        local y = LBDH_Caisses.TitreDialogue("Offrir une caisse", M(34), M(30))
        ST.Texte(ST.Tronquer("À " .. qui .. " : elle s'ouvre sans points, depuis !caisses.", Police(16, 400), w - M(68)), Police(16, 400), M(34), y, P.texte2)
    end
    local y = M(30) + M(44) + M(36)
    for _, c in ipairs(ouvertes) do
        local b = LBDH_Caisses.Bouton(p, function(s, w, h)
            local on = choix.caisse == c.id
            local e = ST.Lisser(s, "survolE", (on or s:IsHovered()) and 1 or 0, 14)
            local ox, oy = s:LocalToScreen(0, 0)
            ST.Rect(0, 0, w, h, on and ST.A(P.accent, 40) or ST.Melange(P.i4, P.i8, e))
            if on then ST.Contour(0, 0, w, h, P.accent) end
            LBDH_Caisses.DessinerCaisse(c, ox + M(6), oy + M(3), M(80), h - M(6), { ox, oy, ox + w, oy + h }, 0, 1.15, 1)
            ST.Texte(c.nom, Titre(17, 600), M(100), h / 2, c.prestige and ST.OR2 or P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Texte(Nombre(c.prix) .. " pts", Police(14, 400), w - M(14), h / 2, P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end, function() choix.caisse = c.id end)
        b.caisseOfferte = c.id
        b:SetPos(M(34), y)
        b:SetSize(p:GetWide() - M(68), hl)
        y = y + hl + M(6)
    end
    local x = M(34)
    for _, n in ipairs(NOMBRES_OFFERTS) do
        local b = LBDH_Caisses.Bouton(p, function(s, w, h)
            local on = choix.n == n
            local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
            ST.Rect(0, 0, w, h, on and ST.A(P.accent, 60) or ST.Melange(P.i8, P.i16, e))
            if on then ST.Contour(0, 0, w, h, P.accent) end
            ST.Texte("×" .. n, Titre(16, 600), w / 2, h / 2, on and P.texte or P.texte2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end, function() choix.n = n end)
        b.nombreOffert = n
        b:SetPos(x, y + M(8))
        b:SetSize(M(52), M(44))
        x = x + M(58)
    end
    local function Libelle()
        local c = LBDH_Caisses.CaisseInfo(choix.caisse)
        return "Offrir " .. choix.n .. " × " .. (c and c.nom or "?")
    end
    local ok = LBDH_Caisses.BoutonsDialogue(p, Libelle, "plein", function()
        net.Start("lbdh_caisses_gestion_caisse")
        net.WriteString(l.sid)
        net.WriteString(choix.caisse)
        net.WriteUInt(choix.n, 8)
        net.SendToServer()
        LBDH_Caisses.FermerDialogue()
    end)
    ok:SetWide(math.max(ok:GetWide(), ST.LargeurBouton("Offrir 10 × Valise du permissionnaire", 16)))
    ok:SetPos(p:GetWide() - M(34) - ok:GetWide(), ok:GetY())
    p.boutonOffrir = ok
    return p, choix
end
LBDH_Caisses.DialogueCaisseOfferte = DialogueCaisse

-- Points a tout le monde (03/10, sa demande : « donner des points de caisse a tout le monde d'un coup »). Bandeau en
-- tete de la vue Joueurs : montant, destinataires (connectes / tous les joueurs deja venus), confirmation.
GE.tousMode = GE.tousMode or "connectes"
local function BandeauTous(zone)
    local b = vgui.Create("DPanel", zone)
    b:Dock(TOP)
    b:SetTall(M(70))
    b:DockMargin(0, 0, 0, M(18))
    local function Nombre2(mode) return (mode == "tous" and GJ.nTous or GJ.nConnectes) or 0 end
    b.Paint = function(s, w, h)
        ST.DegradeH(0, 0, w * 0.6, h, ST.V(P.accent, 0.10))
        ST.Contour(0, 0, w, h, P.a40)
        ST.Sur("Donner à tout le monde", M(20), h / 2, P.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local montant = Champ(b, "", true, function() end, M(130))
    montant.champ:SetPlaceholderText("points chacun")
    montant.champ:SetPlaceholderColor(P.dim)
    local choix = {}
    for _, c in ipairs({ { "connectes", "Joueurs connectés" }, { "tous", "Tous les joueurs déjà venus" } }) do
        local id, nom = c[1], c[2]
        local function Texte() return nom .. " · " .. Nombre(Nombre2(id)) end
        local ch = LBDH_Caisses.Bouton(b, function(s, w, h) ST.Chip(s, w, h, Texte(), GE.tousMode == id) end,
            function() GE.tousMode = id end)
        ch.modeTous = id
        ch.Think = function(s)
            local voulu = ST.LargeurChip(Texte())
            if s:GetWide() ~= voulu then s:SetWide(voulu) b:InvalidateLayout() end
        end
        ch:SetSize(ST.LargeurChip(Texte()), M(36))
        choix[#choix + 1] = ch
    end
    local donner = LBDH_Caisses.BoutonTexte(b, "Donner à tous", "plein", 14, function()
        local v = tonumber(montant.champ:GetValue())
        if not v or v < 1 or v ~= math.floor(v) or v > 100000 then
            ST.Son("erreur", 0.5)
            LBDH_Caisses.Toast("Entre un nombre entier de points, de 1 à 100 000.", false)
            return
        end
        local mode, n = GE.tousMode, Nombre2(GE.tousMode)
        if n < 1 then
            ST.Son("erreur", 0.5)
            LBDH_Caisses.Toast("Personne à qui donner.", false)
            return
        end
        local qui = mode == "tous" and (Nombre(n) .. " joueurs (tous ceux déjà venus sur le serveur, connectés ou non)")
            or (Nombre(n) .. " joueur" .. (n > 1 and "s" or "") .. " connecté" .. (n > 1 and "s" or ""))
        Confirmer("Donner à tout le monde", qui .. " reçoivent " .. Nombre(v) .. " points chacun, soit " .. Nombre(v * n)
            .. " points en tout. Les joueurs connectés sont prévenus ; tout passe au journal de chacun.", "Donner " .. Nombre(v) .. " pts à " .. Nombre(n), function()
            net.Start("lbdh_caisses_gestion_tous")
            net.WriteUInt(mode == "tous" and 1 or 0, 1)
            net.WriteUInt(v, 32)
            net.SendToServer()
        end)
    end)
    donner.donnerTous = true
    b.montant = montant
    b.PerformLayout = function(s, w, h)
        local x = M(20) + ST.LargeurEtiquette("Donner à tout le monde", Titre(14, 500), M(5)) + M(26)
        montant:SetPos(x, (h - montant:GetTall()) / 2)
        x = x + montant:GetWide() + M(14)
        for _, ch in ipairs(choix) do
            ch:SetPos(x, (h - ch:GetTall()) / 2)
            x = x + ch:GetWide() + M(8)
        end
        donner:SetTall(M(40))
        donner:SetPos(w - M(16) - donner:GetWide(), (h - donner:GetTall()) / 2)
    end
    return b
end
LBDH_Caisses.BandeauPointsTous = BandeauTous

local function VueJoueurs(cadre)
    local zone = vgui.Create("DPanel", cadre)
    zone:Dock(FILL)
    zone:DockMargin(M(30), 0, 0, 0)
    zone.Paint = function() end
    local tete = LBDH_Caisses.Tete(zone, "Joueurs", "points de la boutique et caisses offertes")
    tete:Ajouter(LBDH_Caisses.Recherche(nil, M(320), "Nom, ou SteamID (même hors ligne)…", function(v)
        -- un SteamID : le serveur ajoute ce joueur a la liste, meme s'il n'est pas connecte
        if LBDH_Caisses.NormaliserSid(v or "") then LBDH_Caisses.DemanderJoueurs(v) else LBDH_Caisses.Rafraichir() end
    end, "jRecherche"))
    tete:Ajouter(LBDH_Caisses.BoutonTexte(nil, "Actualiser", "texte", 14, function() LBDH_Caisses.DemanderJoueurs(ETAT.jRecherche) end))
    if not GJ.t or CurTime() - GJ.t > 5 then LBDH_Caisses.DemanderJoueurs(ETAT.jRecherche) end
    BandeauTous(zone)

    LBDH_Caisses.Aide(zone, "« Ajouter » et « Retirer » : le montant saisi. « Définir » : le solde devient ce montant. « Offrir une caisse » : il l'ouvre ensuite sans points. Tout passe au journal du joueur (son Registre) et au journal de la Gestion. Un SteamID dans la recherche montre un joueur hors ligne.", BOTTOM)

    local tab = LBDH_Caisses.Tableau(zone, {
        { nom = "Joueur" }, { nom = "SteamID", w = 210 }, { nom = "Points", w = 140, droite = true }, { nom = "", w = 760 },
    }, 60)
    if not GJ.recu then tab.Vide("Chargement…") return end
    local filtre = string.lower(ETAT.jRecherche or "")
    local sidCherche = LBDH_Caisses.NormaliserSid(filtre)
    local n = 0
    for _, l in ipairs(GJ.lignes) do
        local garde = filtre == "" or (sidCherche and l.sid == sidCherche)
            or string.find(string.lower(l.nom), filtre, 1, true) or string.find(l.sid, filtre, 1, true)
        if garde then
            n = n + 1
            local r = tab.Ligne(l.enLigne and P.accent or P.i16, function(s, w, h, cols)
                local f = Police(16, 500)
                ST.Texte(ST.Tronquer(l.nom ~= "" and l.nom or "(pseudo inconnu)", f, cols[1].w), f, cols[1].x, h / 2 - M(7), P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                ST.Texte(l.enLigne and "en ligne" or "hors ligne", Police(12, 400), cols[1].x, h / 2 + M(11), l.enLigne and P.accent or P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                ST.Texte(l.sid, Police(14, 400), cols[2].x, h / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local off = l.offertes or 0
                ST.Texte(Nombre(l.points), Titre(20, 600), cols[3].x + cols[3].w, h / 2 - (off > 0 and M(7) or 0), P.texte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                if off > 0 then
                    ST.Texte("+ " .. off .. " caisse" .. (off > 1 and "s" or "") .. " offerte" .. (off > 1 and "s" or ""), Police(12, 500), cols[3].x + cols[3].w, h / 2 + M(12), P.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end)
            local montant = Champ(r, "", true, function() end, M(120))
            montant.champ:SetPlaceholderText("montant")
            montant.champ:SetPlaceholderColor(P.dim)
            local boutons = {
                LBDH_Caisses.BoutonTexte(r, "Ajouter", "plein", 13, function() EnvoyerPoints(l, 0, montant.champ) end),
                LBDH_Caisses.BoutonTexte(r, "Retirer", "gris", 13, function() EnvoyerPoints(l, 1, montant.champ) end),
                LBDH_Caisses.BoutonTexte(r, "Définir", "gris", 13, function() EnvoyerPoints(l, 2, montant.champ) end),
            }
            -- (02/10) offrir une caisse
            local offrir = LBDH_Caisses.BoutonTexte(r, "Offrir une caisse", "contour", 13, function() DialogueCaisse(l) end)
            offrir.offrirCaisse = l.sid
            boutons[#boutons + 1] = offrir
            r.PerformLayout = function(s, w, h)
                local c = tab.Cols(w)[4]
                local x = c.x
                montant:SetPos(x, (h - montant:GetTall()) / 2)
                x = x + montant:GetWide() + M(10)
                for _, b in ipairs(boutons) do
                    b:SetTall(M(38))
                    b:SetPos(x, (h - b:GetTall()) / 2)
                    x = x + b:GetWide() + M(8)
                end
            end
        end
    end
    if n == 0 then tab.Vide(filtre ~= "" and "Aucun joueur ne correspond. Un SteamID complet montre aussi un joueur hors ligne." or "Aucun joueur connecté.") end
end

--------------------------------------------------------------------------------
--                          ACCES A LA GESTION (02/10)                         --
--------------------------------------------------------------------------------
-- Sa demande : « pouvoir ajouter ou retirer des gens au truc de gestion, un onglet en plus juste pour moi ».
-- Proprietaire seulement (C.Proprietaires). Les gestionnaires de la config restent ; ceux ajoutes ici vont dans
-- les reglages (g.gestionnaires, sv_gestion.lua). Ils reglent raretes, caisses, skins et decor ; les points
-- et les caisses offertes (vue Joueurs) restent au proprietaire.
local function GestionnairesAjoutes()
    return LBDH_Caisses.ListeGestionnaires(LBDH_Caisses.Gestion.donnees)
end

local function NomEnLigne(sid)
    for _, p in player.Iterator() do
        if p:SteamID64() == sid then return p:Nick() end
    end
end

LBDH_Caisses.Ecrans.acces = function(corps, fr)
    if not LBDH_Caisses.EstProprietaire(LocalPlayer()) then
        LBDH_Caisses.MessageVide(corps, "Réservé.")
        return
    end
    local ajoutes = GestionnairesAjoutes()
    local lignes = {}
    for sid in pairs(C.Gestionnaires or {}) do
        lignes[#lignes + 1] = { sid = sid, nom = NomEnLigne(sid) or "", config = true, proprio = (C.Proprietaires or {})[sid] == true }
    end
    for _, e in ipairs(ajoutes) do
        local sid = e.sid
        if not (C.Gestionnaires or {})[sid] then
            lignes[#lignes + 1] = { sid = sid, nom = NomEnLigne(sid) or e.nom or "", t = e.t, enLigne = NomEnLigne(sid) ~= nil }
        end
    end
    table.sort(lignes, function(a, b)
        if (a.config == true) ~= (b.config == true) then return a.config == true end
        return string.lower(a.nom) < string.lower(b.nom)
    end)

    -- a gauche : nombre, ajout par SteamID, ce que peut un gestionnaire
    local col, zone = LBDH_Caisses.DeuxZones(corps)
    LBDH_Caisses.CarteValeur(col, "Gestionnaires", tostring(#lignes), "règlent les caisses avec toi", "accent")
    LBDH_Caisses.Section(col, "Ajouter par SteamID", M(16))
    local largeur = M(ST.Design.colonneGauche or 300) - M(30)
    local champSid = Champ(col, "", false, function() end, largeur)
    champSid:Dock(TOP)
    champSid:DockMargin(0, 0, 0, M(8))
    champSid.champ:SetPlaceholderText("SteamID ou SteamID64")
    champSid.champ:SetPlaceholderColor(P.dim)
    local champNom = Champ(col, "", false, function() end, largeur)
    champNom:Dock(TOP)
    champNom:DockMargin(0, 0, 0, M(10))
    champNom.champ:SetPlaceholderText("Nom (facultatif)")
    champNom.champ:SetPlaceholderColor(P.dim)
    local ajouter = LBDH_Caisses.BoutonTexte(col, "Ajouter", "plein", 15, function()
        local sid = LBDH_Caisses.NormaliserSid(champSid.champ:GetValue())
        if not sid then
            ST.Son("erreur", 0.5)
            LBDH_Caisses.Toast("SteamID illisible : STEAM_0:1:12345 ou 7656119…", false)
            return
        end
        LBDH_Caisses.Gerer({ op = "gestionnaire_ajouter", sid = sid, nom = champNom.champ:GetValue() })
    end)
    ajouter:Dock(TOP)
    ajouter.ajouterSid = true
    LBDH_Caisses.Aide(col, "Un gestionnaire voit l'onglet Gestion : raretés, caisses, skins et décor. Il donne aussi des points et des caisses (Gestion > Joueurs), noté à son nom au journal. Il doit rouvrir !caisses pour voir l'onglet.", BOTTOM)

    -- a droite : les gestionnaires, puis les joueurs connectes a ajouter
    LBDH_Caisses.Tete(zone, "Accès", "qui peut régler les caisses")
    local haut = vgui.Create("DPanel", zone)
    haut:Dock(TOP)
    haut:SetTall(M(30) + M(8) + math.min(#lignes, 5) * M(62) + M(4))
    haut.Paint = function() end
    local tab = LBDH_Caisses.Tableau(haut, { { nom = "Gestionnaire" }, { nom = "SteamID", w = 220 }, { nom = "", w = 260 } }, 56)
    for _, l in ipairs(lignes) do
        local r = tab.Ligne(l.config and P.accent or P.i16, function(s, w, h, cols)
            local f = Police(16, 500)
            ST.Texte(ST.Tronquer(l.nom ~= "" and l.nom or "(pseudo inconnu)", f, cols[1].w), f, cols[1].x, h / 2 - M(7), P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local sous = l.proprio and "propriétaire" or (l.config and "configuration du serveur") or ("ajouté le " .. os.date("%d/%m/%Y", tonumber(l.t) or 0))
            ST.Texte(sous, Police(12, 400), cols[1].x, h / 2 + M(11), l.config and P.accent or P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Texte(l.sid, Police(14, 400), cols[2].x, h / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end)
        if not l.config then
            local retirer = LBDH_Caisses.BoutonTexte(r, "Retirer l'accès", "gris", 13, function()
                local qui = l.nom ~= "" and l.nom or l.sid
                Confirmer("Retirer l'accès", qui .. " ne pourra plus régler les caisses. Ses réglages déjà faits restent.", "Retirer", function()
                    LBDH_Caisses.Gerer({ op = "gestionnaire_retirer", sid = l.sid })
                end)
            end)
            retirer.retirerSid = l.sid
            r.PerformLayout = function(s, w, h)
                local c = tab.Cols(w)[3]
                retirer:SetTall(M(38))
                retirer:SetPos(c.x + c.w - retirer:GetWide(), (h - retirer:GetTall()) / 2)
            end
        end
    end

    LBDH_Caisses.Section(zone, "Joueurs connectés", M(22))
    local tab2 = LBDH_Caisses.Tableau(zone, { { nom = "Joueur" }, { nom = "SteamID", w = 220 }, { nom = "", w = 260 } }, 56)
    local n = 0
    for _, p in player.Iterator() do
        local sid = p:SteamID64()
        if sid and not p:IsBot() and not LBDH_Caisses.EstGestionnaire(p) then
            n = n + 1
            local nom = p:Nick()
            local r = tab2.Ligne(nil, function(s, w, h, cols)
                local f = Police(16, 500)
                ST.Texte(ST.Tronquer(nom, f, cols[1].w), f, cols[1].x, h / 2, P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                ST.Texte(sid, Police(14, 400), cols[2].x, h / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end)
            local b = LBDH_Caisses.BoutonTexte(r, "Donner l'accès", "contour", 13, function()
                LBDH_Caisses.Gerer({ op = "gestionnaire_ajouter", sid = sid, nom = nom })
            end)
            b.donnerSid = sid
            r.PerformLayout = function(s, w, h)
                local c = tab2.Cols(w)[3]
                b:SetTall(M(38))
                b:SetPos(c.x + c.w - b:GetWide(), (h - b:GetTall()) / 2)
            end
        end
    end
    if n == 0 then tab2.Vide("Tous les joueurs connectés ont déjà accès, ou personne d'autre n'est en ligne.") end
end

--------------------------------------------------------------------------------
--                                  ECRAN                                      --
--------------------------------------------------------------------------------
LBDH_Caisses.Ecrans.gestion = function(corps, fr)
    if not LBDH_Caisses.EstGestionnaire(LocalPlayer()) then
        LBDH_Caisses.MessageVide(corps, "Réservé.")
        return
    end
    local armes, chars, autres, index = Groupes()
    if not GE.groupe or not index[GE.groupe] then GE.groupe = armes[1] and armes[1].id or nil end

    local cadre = vgui.Create("DPanel", corps)
    cadre:Dock(FILL)
    cadre:DockPadding(ST.MARGE, M(34), ST.MARGE, M(40))
    cadre.Paint = function() end
    local arbre = vgui.Create("DPanel", cadre)
    arbre:Dock(LEFT)
    arbre:SetWide(M(300))
    arbre:DockPadding(0, 0, M(24), 0)
    arbre.Paint = function(_, w, h) ST.Rect(w - 1, 0, 1, h, P.i10) end
    Arbre(arbre, armes, chars, autres)

    if GE.vue == "raretes" then
        VueRaretes(cadre)
    elseif GE.vue == "caisses" then
        VueCaisses(cadre)
    elseif GE.vue == "ambiance" then
        VueAmbiance(cadre)
    elseif GE.vue == "joueurs" then
        VueJoueurs(cadre)
    else
        VueGroupe(cadre, index[GE.groupe])
    end
end


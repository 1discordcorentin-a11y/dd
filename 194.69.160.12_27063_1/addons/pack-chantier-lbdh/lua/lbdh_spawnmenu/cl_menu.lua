-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/lbdh_spawnmenu/cl_menu.lua
--[[ LBDH — Menu Q : la fenêtre (plein écran), ses onglets, l'ouverture et la fermeture à la place du menu
     Sandbox. Disposition B « Le comptoir » (choix du 07/11) : barre du haut (titre, onglets, compteur de props,
     croix), arbre des catégories à gauche, vitrine + grille au centre, outils à droite.

     Refait le 10/11 avec LimuleLib v3 seulement (sa demande : « il faut les refaire avec la lib v3, pas
     simplement les convertir ») :
       - les onglets, les boutons de la vitrine (Favoris, Récents, Poser devant moi) sont des LimuleUIButton
         (plein = onglet ouvert / action principale), la croix un LimuleUIIconButton ;
       - l'en-tête suit la recette des autres menus LBDH : icône dans un rond, titre UI.Font(20, 700), aide
         UI.Font(13, 500) ;
       - fonds, cartes, compteur et fil d'Ariane sont dessinés par UI.RoundRect, UI.DrawIcon, UI.TextMid et
         UI.TextMidFit, couleurs lues dans UI.Colors au dessin, tailles en UI.S ;
       - Échap ferme le menu par le hook OnPauseMenuShow (posé à l'ouverture, retiré à la fermeture).
     Avant : DButton peints à la main, palette et polices maison, teintes de la vitrine en dur, filigrane
     géant, matériau gui/gradient_down, libellés en capitales.
     Sans la lib v3, c'est le menu Q de GMod qui s'ouvre. ]]--

local SM = LBDH_SpawnMenu
local T, D, I, ST = SM.T, SM.D, SM.Icones, SM.Staff

SM.Menu = SM.Menu or {}
local M = SM.Menu

local cvClassique = CreateClientConVar("lbdh_spawnmenu_classique", "0", true, false,
    "1 = menu Q de GMod à la place du menu LBDH (reprend effet à la prochaine ouverture)")

local TITRE, AIDE = "Menu de construction", "Props, outils et réglages"

local ONGLETS = {
    { id = "props", nom = "Props", icone = "cube" },
    { id = "addons", nom = "Addons", icone = "package" },
    { id = "entites", nom = "Entités", icone = "shapes", perm = "entites" },
    { id = "vehicules", nom = "Véhicules", icone = "jeep", perm = "vehicules" },
    { id = "armes", nom = "Armes", icone = "crosshair", perm = "armes" },
    { id = "pnj", nom = "PNJ", icone = "user", perm = "pnj" },
}

local function ClePermissions()
    local ply = LocalPlayer()
    local k = ""
    for _, o in ipairs(ONGLETS) do
        if o.perm then k = k .. (SM.APermission(ply, o.perm) and "1" or "0") end
    end
    return k
end

-- ------------------------------------------------------------------ vitrine (en tête de grille)

local VITRINE = {}
VITRINE.Hauteur = 96

function VITRINE:Init()
    self.titre, self.morceaux, self.icone = "", {}, "cube"
    self.boutons = {}
    -- grand aperçu : icône de modèle du jeu en attendant la vignette nette
    self.apercu = vgui.Create("SpawnIcon", self)
    self.apercu:SetMouseInputEnabled(false)
    self.apercu:SetKeyboardInputEnabled(false)
    self.apercu:SetTooltip(false)
    self.apercu.PaintOver = function() end
    self.apercu:SetVisible(false)
end

-- Modèle montré en grand : le survolé, sinon le dernier cliqué.
function VITRINE:Modele()
    local it = SM.Survol or SM.Dernier
    -- Props, et entités / véhicules dont on rend la vignette depuis le modèle (pas d'image entities/<classe>.png).
    if it and isstring(it.modele) and (it.type == "prop" or not it.material) then return it.modele end
    return nil
end

--[[ titre, morceaux du sous-titre (dessinés l'un après l'autre, séparés par un point médian : chacun se
     traduit seul), icône Phosphor, boutons = { { texte | fonction, icone, principal, action }, ... } ]]
function VITRINE:Setup(titre, morceaux, icone, boutons)
    self.titre, self.morceaux, self.icone = titre or "", morceaux or {}, icone or "cube"
    for _, b in ipairs(self.boutons) do if IsValid(b) then b:Remove() end end
    self.boutons = {}
    for _, d in ipairs(boutons or {}) do
        local b = vgui.Create("LimuleUIButton", self)
        b:SetVariant(d[3] and "primary" or "secondary")
        b:SetIcon(d[2])
        b.texte = d[1]
        b:SetLabel(isfunction(d[1]) and d[1]() or d[1])
        b.DoClick = function() if d[4] then d[4]() end end
        self.boutons[#self.boutons + 1] = b
    end
    self:InvalidateLayout()
end

-- Les compteurs des boutons (Favoris 3, Récents 12) suivent les listes.
function VITRINE:Think()
    for _, b in ipairs(self.boutons) do
        if IsValid(b) and isfunction(b.texte) then
            local txt = b.texte()
            if txt ~= b:GetLabel() then
                b:SetLabel(txt)
                self:InvalidateLayout()
            end
        end
    end
end

function VITRINE:PerformLayout(w, h)
    local S = Limule.UI.S
    local s = S(76)
    self.apercu:SetSize(s, s)
    self.apercu:SetPos(S(10) + S(5), math.floor((h - s) / 2))
    -- Les boutons se rangent depuis la droite. À grande échelle la place manque : le bouton principal reste,
    -- les autres (Favoris, Récents, aussi dans l'arbre) s'effacent plutôt que de recouvrir le titre.
    local gauche = S(10) + S(86) + S(16) + S(200)
    local x = w - S(16)
    for i = #self.boutons, 1, -1 do
        local b = self.boutons[i]
        local tient = i == #self.boutons or x - b:GetWide() - S(8) >= gauche
        b:SetVisible(tient)
        if tient then
            x = x - b:GetWide()
            b:SetPos(x, math.floor((h - b:GetTall()) / 2))
            x = x - S(8)
        else
            gauche = w -- un bouton effacé : ceux à sa gauche aussi
        end
    end
    self.droite = x
end

function VITRINE:Paint(w, h)
    local UI = Limule.UI
    local C, S = UI.Colors, UI.S
    -- carte teintée par l'accent (les proportions de la vitrine de la lib), bord d'un pixel
    local fond = UI.Mix(C.Bg, C.Accent, 0.10)
    local bord = UI.Mix(C.Bg, C.Accent, 0.22)
    UI.RoundRect(0, 0, w, h, S(12), bord)
    UI.RoundRect(1, 1, w - 2, h - 2, S(12) - 1, fond)

    -- grand aperçu du modèle survolé / dernier cliqué, sinon l'icône de la catégorie
    local x = S(10)
    local cadre = S(86)
    local cyc = math.floor((h - cadre) / 2)
    local mdl = self:Modele()
    UI.RoundRect(x, cyc, cadre, cadre, S(10), bord)
    UI.RoundRect(x + 1, cyc + 1, cadre - 2, cadre - 2, S(10) - 1, UI.Mix(C.Bg, C.Accent, 0.16))
    if mdl then
        local mat = I.Get(mdl)
        if mat then
            if self.apercu:IsVisible() then self.apercu:SetVisible(false) end
            local s = S(78)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(mat)
            surface.DrawTexturedRect(x + math.floor((cadre - s) / 2), math.floor((h - s) / 2), s, s)
        else
            if self.apercuModele ~= mdl then
                self.apercuModele = mdl
                self.apercu:SetModel(mdl)
            end
            if not self.apercu:IsVisible() then self.apercu:SetVisible(true) end
        end
    else
        if self.apercu:IsVisible() then self.apercu:SetVisible(false) end
        UI.DrawIcon(self.icone, x + cadre / 2, h / 2, 18, C.Accent)
    end

    x = x + cadre + S(16)
    local maxW = (self.droite or w) - x - S(16)
    if maxW < S(40) then return end
    UI.TextMidFit(self, self.titre, UI.Font(20, 700), x, h / 2 - S(12), maxW, C.Text)

    -- sous-titre : morceaux séparés par un point médian, puis le dernier modèle posé
    local police = UI.Font(13, 500)
    local col, colSep = UI.Mix(C.Text2, C.Accent, 0.25), C.Text3
    local cy = h / 2 + S(14)
    local x0 = x
    local function Morceau(txt, premier)
        if not premier then
            if x - x0 + S(18) + S(30) > maxW then return false end
            UI.TextMid("·", police, x + S(9), cy, colSep, TEXT_ALIGN_CENTER)
            x = x + S(18)
        end
        local reste = maxW - (x - x0)
        if reste < S(30) then return false end
        x = x + UI.TextMidFit(self, txt, police, x, cy, reste, col)
        return true
    end
    local premier = true
    for _, m in ipairs(self.morceaux) do
        if not Morceau(m, premier) then return end
        premier = false
    end
    local dernier = SM.Dernier
    if dernier and dernier.nom then Morceau("Dernier : " .. dernier.nom, premier) end
end

vgui.Register("LBDH_SM_Vitrine", VITRINE, "Panel")

-- ------------------------------------------------------------------ fil d'Ariane (au-dessus de la grille)

local FIL = {}

function FIL:Init()
    self.chemin = {}
    self:SetMouseInputEnabled(false)
end

function FIL:Setup(chemin)
    self.chemin = chemin or {}
end

function FIL:Paint(w, h)
    local UI = Limule.UI
    local C, S = UI.Colors, UI.S
    local x = S(2)
    local n = #self.chemin
    for i, nom in ipairs(self.chemin) do
        local dernier = i == n
        x = x + UI.TextMid(nom, UI.Font(13, dernier and 700 or 600), x, h / 2, dernier and C.Text or C.Text3) + S(8)
        if not dernier then
            UI.DrawIcon("caret-right", x + S(6), h / 2, 14, C.Text3)
            x = x + S(18)
        end
    end
end

vgui.Register("LBDH_SM_Fil", FIL, "Panel")

-- ------------------------------------------------------------------ fenêtre

local FRAME = {}

function FRAME:Init()
    local UI = Limule.UI
    local S = UI.S
    self:SetSize(ScrW(), ScrH())
    self:SetPos(0, 0)
    -- skin sombre pour les panneaux d'options des outils, qui restent ceux de GMod
    if T.Skin() then self:SetSkin(T.SkinNom) end
    self.clePerms = ClePermissions()
    self.noeuds = {}
    self.selection = {}
    self.colle = false
    self.largeurMarque = S(16) + S(36) + S(12)
        + math.max(UI.TextW(TITRE, UI.Font(20, 700)), UI.TextW(AIDE, UI.Font(13, 500))) + S(18)

    self.onglets = {}
    local ply = LocalPlayer()
    for _, def in ipairs(ONGLETS) do
        if not def.perm or SM.APermission(ply, def.perm) then
            local b = vgui.Create("LimuleUIButton", self)
            b:SetVariant("ghost")
            b:SetIcon(def.icone)
            b:SetLabel(def.nom)
            b.noClickSound = true -- le son d'onglet est joué par Onglet()
            b.def = def
            b.DoClick = function() self:Onglet(def.id) end
            self.onglets[#self.onglets + 1] = b
        end
    end

    self.fermer = vgui.Create("LimuleUIIconButton", self)
    self.fermer:SetIcon("x", 16)
    self.fermer:SetSize(S(36), S(36))
    self.fermer.noClickSound = true -- le son de fermeture suffit
    self.fermer.DoClick = function() M.Fermer(true) end

    self.arbre = vgui.Create("LBDH_SM_Arbre", self)
    self.arbre.OnSelection = function(n) self:Afficher(n) end
    self.arbre.OnRecherche = function(q) self:Recherche(q) end

    self.vitrine = vgui.Create("LBDH_SM_Vitrine", self)
    self.fil = vgui.Create("LBDH_SM_Fil", self)
    self.grille = vgui.Create("LBDH_SM_Grille", self)
    self.outils = vgui.Create("LBDH_SM_Outils", self)

    self:Onglet("props", true)
end

function FRAME:PerformLayout(w, h)
    local S = Limule.UI.S
    local barre = S(64)
    local x = self.largeurMarque + S(16)
    for _, b in ipairs(self.onglets) do
        b:SetPos(x, math.floor((barre - b:GetTall()) / 2))
        x = x + b:GetWide() + S(4)
    end
    self.finOnglets = x
    self.fermer:SetPos(w - S(48), math.floor((barre - S(36)) / 2))

    local gauche, droite = S(300), S(440)
    local marge = S(14)
    local y = barre + 1 + marge
    local hb = h - y - marge
    self.arbre:SetPos(marge, y)
    self.arbre:SetSize(gauche, hb)
    self.outils:SetPos(w - droite - marge, y)
    self.outils:SetSize(droite, hb)
    local cx = marge + gauche + S(18)
    local cw = w - cx - droite - marge - S(18)
    local hv = S(VITRINE.Hauteur)
    self.vitrine:SetPos(cx, y)
    self.vitrine:SetSize(cw, hv)
    self.fil:SetPos(cx, y + hv + S(8))
    self.fil:SetSize(cw, S(22))
    local gy = y + hv + S(8) + S(22) + S(4)
    self.grille:SetPos(cx, gy)
    self.grille:SetSize(cw + S(10), h - gy - marge)
end

function FRAME:Paint(w, h)
    local UI = Limule.UI
    local C, S = UI.Colors, UI.S
    -- plein écran (07/11 : « ne fait pas toute la taille de l'écran ») : fond uni, barre du haut sur Surface1
    surface.SetDrawColor(C.Bg)
    surface.DrawRect(0, 0, w, h)
    local barre = S(64)
    surface.SetDrawColor(C.Surface1)
    surface.DrawRect(0, 0, w, barre)
    surface.SetDrawColor(C.Line)
    surface.DrawRect(0, barre, w, 1)
    local cy = math.floor(barre / 2)

    -- en-tête : icône dans un rond, titre, aide
    local bx, r = S(16), S(18)
    UI.RoundRect(bx, cy - r, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
    UI.DrawIcon("hammer", bx + r, cy, 18, C.Accent)
    local tx = bx + r * 2 + S(12)
    UI.TextMid(TITRE, UI.Font(20, 700), tx, cy - S(10), C.Text)
    UI.TextMid(AIDE, UI.Font(13, 500), tx, cy + S(12), C.Text2)
    surface.SetDrawColor(C.Line)
    surface.DrawRect(self.largeurMarque, math.floor((barre - S(36)) / 2), 1, S(36))

    -- compteur de props, en pastille : libellé, posés / limite, jauge
    local n, lim = D.Quota()
    local limTxt = (lim == nil and "–") or (lim < 0 and "∞") or tostring(lim)
    local plein = lim and lim >= 0 and n >= lim
    -- à grande échelle, les onglets du staff arrivent jusqu'au compteur : il se resserre (la jauge s'efface d'abord)
    local droite = w - S(48) - S(12)
    local pw, ph = math.Clamp(droite - (self.finOnglets or 0) - S(8), S(150), S(270)), S(38)
    local px, py = droite - pw, math.floor((barre - ph) / 2)
    UI.RoundRect(px, py, pw, ph, S(9), C.Line)
    UI.RoundRect(px + 1, py + 1, pw - 2, ph - 2, S(9) - 1, C.Surface2)
    local x = px + S(14)
    x = x + UI.TextMid("Props", UI.Font(13, 600), x, cy, C.Text3) + S(10)
    x = x + UI.TextMid(tostring(n), UI.Font(14, 700), x, cy, plein and C.Bad or C.Text) + S(6)
    x = x + UI.TextMid("/ " .. limTxt, UI.Font(13, 400, { mono = true }), x, cy, C.Text3) + S(12)
    local bw = px + pw - S(14) - x
    if bw >= S(24) then
        UI.RoundRect(x, cy - S(2), bw, S(5), S(2), C.Surface3)
        if lim and lim > 0 then
            UI.RoundRect(x, cy - S(2), math.max(S(5), math.floor(bw * math.Clamp(n / lim, 0, 1))), S(5), S(2),
                plein and C.Bad or C.Accent)
        end
    end
end

-- ------------------------------------------------------------------ nœuds de chaque onglet

-- Icône Phosphor par catégorie racine (nom sans accents, en minuscules).
local ICONE_CAT = {
    ["bois"] = "log", ["beton & coffrage"] = "wall", ["metal & ferraillage"] = "stack", ["construction & fortif"] = "barricade",
    ["batiment"] = "buildings", ["franchissement"] = "bridge", ["scierie"] = "warehouse", ["vehicules"] = "jeep",
    ["mobilier"] = "armchair", ["eclairage"] = "lightbulb", ["vegetation"] = "plant", ["decor"] = "flag",
    ["outillage"] = "wrench", ["divers"] = "cube", ["plastic"] = "drop", ["a trier"] = "dots-three",
}

-- Icône d'une catégorie : la sienne, sinon celle de son ancêtre racine.
local function IconeCategorie(c)
    local k = D.Catalogue()
    local cur, garde = c, 0
    while cur and garde < 10 do
        local ic = ICONE_CAT[D.Normaliser(cur.name or "")]
        if ic then return ic end
        cur = k and k.byid[cur.pid] or nil
        garde = garde + 1
    end
    return "cube"
end

-- Chaîne des parents (racine exclue) pour le fil d'Ariane.
local function CheminCategorie(c)
    local k = D.Catalogue()
    local chemin, cur, garde = {}, c, 0
    while cur and k and cur ~= k.root and garde < 10 do
        table.insert(chemin, 1, cur.name)
        cur = k.byid[cur.pid]
        garde = garde + 1
    end
    return chemin
end

local function NoeudCategorie(c, racine)
    local n = { id = "cat:" .. c.id, nom = c.name, compte = D.Compte(c), verrou = D.Verrou(c.name), donnees = { cat = c } }
    if racine then n.icone = IconeCategorie(c) end
    local enfants = D.Enfants(c)
    if #enfants > 0 then
        n.enfants = {}
        for _, e in ipairs(enfants) do n.enfants[#n.enfants + 1] = NoeudCategorie(e) end
    end
    return n
end

function FRAME:Noeuds(id)
    if self.noeuds[id] then return self.noeuds[id] end
    local noeuds = {}
    if id == "props" then
        noeuds[1] = { id = "favoris", nom = "Favoris", icone = "star", compte = #D.Favoris, donnees = { favoris = true } }
        noeuds[2] = { id = "recents", nom = "Récents", icone = "clock", compte = #D.Recents, donnees = { recents = true }, separateur = true }
        local k = D.Catalogue()
        if k then
            for _, c in ipairs(k.tops) do noeuds[#noeuds + 1] = NoeudCategorie(c, true) end
        end
    elseif id == "addons" then noeuds = ST.Addons()
    elseif id == "entites" then noeuds = ST.Entites()
    elseif id == "vehicules" then noeuds = ST.Vehicules()
    elseif id == "armes" then noeuds = ST.Armes()
    elseif id == "pnj" then noeuds = ST.PNJ()
    end
    self.noeuds[id] = noeuds
    return noeuds
end

function FRAME:Onglet(id, silencieux)
    self.ongletActif = id
    for _, b in ipairs(self.onglets) do
        b:SetVariant(b.def.id == id and "primary" or "ghost")
    end
    if not silencieux then Limule.UI.Sound("tab") end
    local noeuds = self:Noeuds(id)
    local sel = self.selection[id]
    if not sel then
        if id == "props" then
            sel = (#D.Favoris > 0) and noeuds[1] or noeuds[3] or noeuds[1]
        else
            sel = noeuds[1]
        end
        if sel and sel.enfants then sel.ouvert = true end
    end
    self.arbre:ViderRecherche()
    self.arbre:Construire(noeuds, sel)
    self:Afficher(sel)
end

-- ------------------------------------------------------------------ contenu de la grille

local function ItemsProps(mdls)
    local items = {}
    for _, m in ipairs(mdls) do items[#items + 1] = { type = "prop", modele = m, nom = D.Nom(m) } end
    return items
end

local ICONE_ONGLET = { props = "cube", addons = "package", entites = "shapes", vehicules = "jeep", armes = "crosshair", pnj = "user" }

local function Pluriel(n, mot)
    return n .. " " .. mot .. (n > 1 and "s" or "")
end

-- Boutons de la vitrine : « Poser devant moi » partout, Favoris / Récents dans l'onglet Props.
function FRAME:BoutonsVitrine()
    local p = {}
    if self.ongletActif == "props" then
        local noeuds = self:Noeuds("props")
        p[#p + 1] = { function() return "Favoris " .. #D.Favoris end, "star", false, function()
            if noeuds[1] then self.arbre:Selectionner(noeuds[1]) end
        end }
        p[#p + 1] = { function() return "Récents " .. #D.Recents end, "clock", false, function()
            if noeuds[2] then self.arbre:Selectionner(noeuds[2]) end
        end }
    end
    p[#p + 1] = { "Poser devant moi", "plus", true, function()
        if not SM.Dernier then
            T.Notifier("Clique d'abord une vignette : la dernière posée se remet devant toi.")
            Limule.UI.Sound("hint")
            return
        end
        SM.Actions.PoserDevant(SM.Dernier)
    end }
    return p
end

local NOM_ONGLET = { props = "Props", addons = "Addons", entites = "Entités", vehicules = "Véhicules", armes = "Armes", pnj = "PNJ" }

-- n = nœud affiché (nil : rien) ; titre et morceaux forcés pour les résultats d'une recherche.
function FRAME:Vitrine(n, titre, morceaux)
    local v = self.vitrine
    if not IsValid(v) then return end
    local d = n and n.donnees or {}
    local icone = ICONE_ONGLET[self.ongletActif] or "cube"
    if n and n.icone then icone = n.icone end
    if d.cat then icone = IconeCategorie(d.cat) end
    local chemin = { NOM_ONGLET[self.ongletActif] or "" }
    if titre then chemin[#chemin + 1] = titre
    elseif d.cat then for _, nom in ipairs(CheminCategorie(d.cat)) do chemin[#chemin + 1] = nom end
    elseif n then chemin[#chemin + 1] = n.nom end
    self.fil:Setup(chemin)
    if not titre then
        morceaux = {}
        if not n then
            titre = "Catalogue"
        elseif d.favoris then
            titre = "Favoris"
            morceaux = { Pluriel(#D.Favoris, "modèle"), "clic droit sur une vignette pour en ajouter" }
        elseif d.recents then
            titre = "Récents"
            morceaux = { Pluriel(#D.Recents, "modèle") .. " posés en dernier" }
        elseif d.cat then
            local enfants = D.Enfants(d.cat)
            morceaux[1] = Pluriel(n.compte or D.Compte(d.cat), "modèle")
            if #enfants > 0 then morceaux[#morceaux + 1] = Pluriel(#enfants, "sous-catégorie") end
            if n.verrou then
                morceaux[#morceaux + 1] = "réservé : " .. tostring(n.verrou.label or "autre poste")
            end
            titre = n.nom
        else
            titre = n.nom
            if d.items then morceaux[1] = Pluriel(#d.items, "élément") end
        end
    end
    v:Setup(titre, morceaux, icone, self:BoutonsVitrine())
end

function FRAME:Afficher(n)
    self.selection[self.ongletActif] = n
    local g = self.grille
    g:Vider()
    I.ViderFile()
    self:Vitrine(n)

    if not n then
        g:Message(self.ongletActif == "props" and "Catalogue absent (pack-chantier-lbdh)." or "Rien ici.")
        return
    end
    local d = n.donnees or {}

    if d.favoris then
        if #D.Favoris == 0 then
            g:Message("Aucun favori : clic droit sur une vignette, « Ajouter aux favoris ».")
            return
        end
        g:AjouterLot(g:Section("Favoris", #D.Favoris, "star"), ItemsProps(D.Favoris))
        return
    end
    if d.recents then
        if #D.Recents == 0 then
            g:Message("Rien de posé récemment.")
            return
        end
        g:AjouterLot(g:Section("Récents", #D.Recents, "clock"), ItemsProps(D.Recents))
        return
    end
    if d.cat then
        local c = d.cat
        local propres = D.Modeles(c, false)
        local enfants = D.Enfants(c)
        local ic = IconeCategorie(c)
        if #propres > 0 or #enfants == 0 then
            g:AjouterLot(g:Section(c.name, #propres, ic), ItemsProps(propres))
        end
        for _, e in ipairs(enfants) do
            local mdls = D.Modeles(e, true)
            if #mdls > 0 then g:AjouterLot(g:Section(e.name, #mdls, D.Verrou(e.name) and "lock" or ic), ItemsProps(mdls)) end
        end
        return
    end
    if d.charger and not d.items then
        d.items = d.charger()
        d.charger = nil
    end
    if d.items then
        self:Vitrine(n)
        if #d.items == 0 then g:Message("Aucun modèle.") return end
        g:AjouterLot(g:Section(n.nom, #d.items, n.icone or ICONE_ONGLET[self.ongletActif]), d.items)
        return
    end
    -- nœud intermédiaire : rien à afficher
    g:Message("Choisis une entrée à gauche.")
end

function FRAME:Recherche(q)
    if q == "" then
        self:Afficher(self.selection[self.ongletActif])
        return
    end
    local g = self.grille
    local id = self.ongletActif
    g:Vider()
    I.ViderFile()
    local qn = D.Normaliser(q)

    if id == "props" then
        local mdls, total = D.Chercher(q)
        self:Vitrine(nil, "Résultats", { Pluriel(total, "modèle") .. " pour « " .. q .. " »" })
        if #mdls == 0 then g:Message("Rien pour « " .. q .. " ».") return end
        g:AjouterLot(g:Section("Résultats" .. (total > #mdls and (" (" .. #mdls .. " sur " .. total .. ")") or ""), total, "magnifying-glass"), ItemsProps(mdls))
        return
    end

    local trouves = {}
    for _, n in ipairs(self:Noeuds(id)) do
        local d = n.donnees or {}
        if d.charger and not d.items and id == "addons" then
            -- les modèles des addons se lisent à la demande : on ne fouille que ceux déjà ouverts
            continue
        end
        for _, it in ipairs(d.items or {}) do
            if string.find(D.Normaliser(it.nom), qn, 1, true) or string.find(D.Normaliser(it.modele or it.classe or ""), qn, 1, true) then
                trouves[#trouves + 1] = it
                if #trouves >= (SM.Config.MaxResultats or 300) then break end
            end
        end
    end
    self:Vitrine(nil, "Résultats", { Pluriel(#trouves, "élément") .. " pour « " .. q .. " »" })
    if #trouves == 0 then
        g:Message(id == "addons" and "Rien dans les addons déjà ouverts." or ("Rien pour « " .. q .. " »."))
        return
    end
    g:AjouterLot(g:Section("Résultats", #trouves, "magnifying-glass"), trouves)
end

vgui.Register("LBDH_SM_Menu", FRAME, "EditablePanel")

-- ------------------------------------------------------------------ ouverture / fermeture

function M.EstOuvert()
    return IsValid(M.Frame) and M.Frame:IsVisible()
end

function M.FavorisChanges()
    local f = M.Frame
    if not IsValid(f) then return end
    local noeuds = f.noeuds.props
    if noeuds and noeuds[1] then noeuds[1].compte = #D.Favoris end
    local sel = f.selection.props
    if f.ongletActif == "props" and sel and sel.donnees and sel.donnees.favoris then f:Afficher(sel) end
end

--[[ Échap : le menu du jeu ne s'ouvre pas, le menu Q se ferme (comme les fenêtres de la lib). Si le menu
     contextuel est ouvert, c'est lui qui se ferme d'abord. Hook posé à l'ouverture, retiré à la fermeture. ]]
local function Echap()
    if not M.EstOuvert() then
        hook.Remove("OnPauseMenuShow", "lbdh_spawnmenu")
        return
    end
    if T.ContexteOuvert() then
        T.FermerContexte()
        return false
    end
    M.Fermer(true)
    return false
end

-- Faux : la lib v3 n'est pas prête, le menu LBDH ne peut pas s'ouvrir (le menu Q de GMod prend le relais).
function M.Ouvrir()
    local UI = T.UI()
    if not UI then return false end
    if IsValid(M.Frame) and M.Frame.clePerms ~= ClePermissions() then M.Reconstruire() end
    if not IsValid(M.Frame) then
        M.Frame = vgui.Create("LBDH_SM_Menu")
        M.Frame:SetVisible(false) -- un panneau naît visible : sans ça la première ouverture s'arrêtait ci-dessous
    end
    local f = M.Frame
    if f:IsVisible() then return true end
    CloseDermaMenus()
    f.colle = false
    f:SetVisible(true)
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    f:SetMouseInputEnabled(true)
    f:SetAlpha(255)
    RestoreCursorPosition()
    if f.outils and f.outils.MontrerActif then f.outils:MontrerActif() end
    D.DemanderLimite()
    hook.Add("OnPauseMenuShow", "lbdh_spawnmenu", Echap)
    UI.Sound("open")
    return true
end

function M.Fermer(force)
    local f = M.Frame
    if not IsValid(f) or not f:IsVisible() then return end
    if f.colle and not force then return end
    RememberCursorPosition()
    CloseDermaMenus()
    T.FermerContexte()
    f.colle = false
    f:SetKeyboardInputEnabled(false)
    f:SetMouseInputEnabled(false)
    f:SetVisible(false)
    I.ViderFile()
    hook.Remove("OnPauseMenuShow", "lbdh_spawnmenu")
    local UI = T.UI()
    if UI then UI.Sound("close") end
end

function M.Reconstruire()
    if IsValid(M.Frame) then
        if M.Frame:IsVisible() then M.Fermer(true) end
        M.Frame:Remove()
    end
    M.Frame = nil
    hook.Remove("OnPauseMenuShow", "lbdh_spawnmenu")
end

hook.Add("SpawnMenuOpen", "lbdh_spawnmenu", function()
    if not SM.CvActif:GetBool() or cvClassique:GetBool() then return end -- menu GMod d'origine
    if M.EstOuvert() then
        -- Q de nouveau pendant le mode « collant » (recherche, champ d'un outil), ou en mode
        -- spawnmenu_toggle (une pression ouvre, la suivante ferme) : on ferme.
        local toggle = GetConVar("spawnmenu_toggle")
        if M.Frame.colle or (toggle and toggle:GetBool()) then M.Fermer(true) end
        return false
    end
    local ok, res = pcall(M.Ouvrir)
    if not ok then
        ErrorNoHalt("[lbdh_spawnmenu] ouverture : " .. tostring(res) .. "\n")
        M.Reconstruire()
        return -- repli : menu GMod
    end
    if res == false then return end -- sans LimuleLib v3 : menu GMod
    return false
end)

hook.Add("SpawnMenuClosed", "lbdh_spawnmenu", function()
    M.Fermer(false)
end)

-- Un champ de texte du menu prend le clavier : le menu devient « collant » (ne se ferme plus au relâchement
-- de Q ; Q de nouveau, Échap ou la croix le ferment).
hook.Add("OnTextEntryGetFocus", "lbdh_spawnmenu", function(pnl)
    local f = M.Frame
    if not (IsValid(f) and f:IsVisible() and IsValid(pnl) and pnl:HasParent(f)) then return end
    f.colle = true
    f:SetKeyboardInputEnabled(true)
end)

hook.Add("OnTextEntryLoseFocus", "lbdh_spawnmenu", function(pnl)
    local f = M.Frame
    if not (IsValid(f) and f:IsVisible() and IsValid(pnl) and pnl:HasParent(f)) then return end
    f:SetKeyboardInputEnabled(false)
end)

-- La taille de l'écran, l'échelle ou le thème de la lib, la langue ou les outils changent : le menu se refait
-- à la prochaine ouverture (tailles, largeurs des libellés, couleurs de texte du skin).
local function Refaire()
    T.OublierSkin()
    M.Reconstruire()
end
hook.Add("OnScreenSizeChanged", "lbdh_spawnmenu", Refaire)
hook.Add("PostReloadToolsMenu", "lbdh_spawnmenu", Refaire)
hook.Add("Limule.UI.ScaleChanged", "lbdh_spawnmenu", Refaire)
hook.Add("Limule.UI.ThemeChanged", "lbdh_spawnmenu", Refaire)
hook.Add("LBDH_LangueChangee", "lbdh_spawnmenu", Refaire)

concommand.Add("lbdh_spawnmenu_reconstruire", Refaire)


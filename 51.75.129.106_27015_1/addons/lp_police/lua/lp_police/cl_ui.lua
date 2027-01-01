-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_ui.lua
--[[-------------------------------------------------------------------------
    lp_police : kit d'interface (client)
    Même direction artistique que lp_hud et la maquette du CAD : bleu nuit,
    Manrope, coins arrondis, animations courtes (apparition, survol, cases).
    Toutes les fenêtres de lp_police utilisent ces composants.
---------------------------------------------------------------------------]]
local H = LPHud
local U = {}
LPPolice.UI = U

---------------------------------------------------------------- couleurs (maquette du CAD)
U.C = {
    Voile   = { 6, 8, 12 },
    Fond    = { 11, 20, 40 },     -- fenêtre
    Nav     = { 11, 20, 40 },     -- barre latérale
    Carte   = { 19, 30, 54 },
    Bord    = { 34, 48, 77 },
    Champ   = { 19, 30, 54 },
    Actif   = { 38, 55, 83 },
    Survol  = { 27, 41, 66 },
    Texte   = { 243, 239, 227 },
    Gris    = { 155, 164, 185 },
    Doux    = { 155, 164, 185 },
    Bleu    = { 91, 141, 239 },
    BleuF   = { 43, 76, 155 },
    BleuC   = { 169, 194, 246 },
    Rouge   = { 217, 71, 77 },
    RougeC  = { 243, 163, 166 },
    RougeF  = { 90, 42, 46 },
    Ambre   = { 235, 196, 138 },
    AmbreF  = { 74, 58, 34 },
    Vert    = { 70, 190, 110 },
    VertC   = { 143, 214, 168 },
    VertF   = { 31, 58, 44 },
    Blanc   = { 243, 239, 227 },
}
local C = U.C
C.Or = { 198, 163, 94 }

function U.S(v) return H and H.S(v) or v end
local S = U.S

---------------------------------------------------------------- polices (recréées au changement de résolution par lp_hud)
U.P = {}
local function polices()
    local P = U.P
    P.Titre  = H.Police("PolTitre", 800, 24)
    P.Grand  = H.Police("PolGrand", 800, 32)
    P.Moyen  = H.Police("PolMoyen", 800, 18)
    P.Texte  = H.Police("PolTexte", 600, 14)
    P.Gras   = H.Police("PolGras", 700, 14)
    P.Petit  = H.Police("PolPetit", 600, 12)
    P.Label  = H.Police("PolLabel", 800, 11)
    P.Bouton = H.Police("PolBouton", 700, 14)
    P.Ecran  = H.Police("PolEcran", 800, 38)    -- annonces de carrière
    P.Sur    = H.Police("PolSurtitre", 800, 13)
    U.LH = {}
    for k, v in pairs(P) do U.LH[k] = H.Hauteur(v) end
end
if H then polices() hook.Add("LPHud_Echelle", "LPPolice.UI", polices) end

---------------------------------------------------------------- courbes d'animation
function U.Sortie(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end                    -- easeOutCubic
function U.Rebond(t) t = math.Clamp(t, 0, 1) local c = 1.4 return 1 + (c + 1) * (t - 1) ^ 3 + c * (t - 1) ^ 2 end -- easeOutBack
function U.Approche(cur, cible, vitesse) return Lerp(math.min(1, FrameTime() * (vitesse or 12)), cur, cible) end

---------------------------------------------------------------- dessin
function U.Boite(x, y, w, h, r, c, a) H.Boite(x, y, w, h, r, c, a) end
function U.BoiteBord(x, y, w, h, r, fond, bord, a) H.BoiteBord(x, y, w, h, r, fond, bord, a) end
function U.Texte(t, police, x, y, c, a, aligne) return H.Texte(t, police, x, y, c, a, aligne) end
function U.Couper(t, police, w) return H.Couper(t, police, w) end

-- pastille « texte » à fond coloré ; renvoie la largeur
-- 1.16.0 : pastille Contravention / Délit / Crime ; renvoie sa largeur
function U.PastilleClasse(classe, x, y, a)
    local d = LPPolice.Bareme.Classes[classe]
    if not d then return 0 end
    return U.Pastille(d.court, x, y, d.fond, d.texte, a)
end

function U.Pastille(texte, x, y, fond, texteC, a, police)
    police = police or U.P.Label
    local w = H.Largeur(texte, police) + S(16)
    local h = S(20)
    H.Boite(x, y, w, h, h / 2, fond, a)
    H.Texte(texte, police, x + S(8), y + (h - U.LH.Label) / 2, texteC, a)
    return w
end

-- arc (anneau de progression) : cx, cy, rayon, épaisseur, de 0 à p (0..1)
local arc = {}
function U.Anneau(cx, cy, r, ep, p, c, a)
    p = math.Clamp(p, 0, 1)
    if p <= 0 then return end
    local seg = math.max(8, math.floor(64 * p))
    draw.NoTexture()
    surface.SetDrawColor(c[1], c[2], c[3], a or 255)
    local debut = -math.pi / 2
    for i = 0, seg - 1 do
        local a1 = debut + (i / seg) * p * math.pi * 2
        local a2 = debut + ((i + 1) / seg) * p * math.pi * 2
        local c1, s1, c2, s2 = math.cos(a1), math.sin(a1), math.cos(a2), math.sin(a2)
        arc[1] = arc[1] or {} arc[2] = arc[2] or {} arc[3] = arc[3] or {} arc[4] = arc[4] or {}
        arc[1].x, arc[1].y = cx + c1 * r, cy + s1 * r
        arc[2].x, arc[2].y = cx + c2 * r, cy + s2 * r
        arc[3].x, arc[3].y = cx + c2 * (r - ep), cy + s2 * (r - ep)
        arc[4].x, arc[4].y = cx + c1 * (r - ep), cy + s1 * (r - ep)
        surface.DrawPoly(arc)
    end
end

-- emblème du CAD : image fournie par le serveur (materials/lp_police/logo.png) sinon écusson original
local logo
function U.Embleme(x, y, taille, a)
    if logo == nil then
        local m = Material("lp_police/logo.png", "smooth mips")
        logo = (m and not m:IsError()) and m or false
    end
    if logo then
        surface.SetDrawColor(255, 255, 255, a or 255)
        surface.SetMaterial(logo)
        surface.DrawTexturedRect(x, y, taille, taille)
        return
    end
    -- écusson : bouclier bleu nuit, liseré clair, étoile à cinq branches
    local w, h = taille * 0.82, taille
    local x0 = x + (taille - w) / 2
    local pts = {}
    local n = 12
    pts[#pts + 1] = { x = x0, y = y + h * 0.14 }
    pts[#pts + 1] = { x = x0 + w / 2, y = y }
    pts[#pts + 1] = { x = x0 + w, y = y + h * 0.14 }
    for i = 0, n do              -- flanc droit : vertical puis courbe jusqu'à la pointe
        local t = i / n
        pts[#pts + 1] = { x = x0 + w / 2 + (w / 2) * math.cos(t * math.pi / 2), y = y + h * 0.5 + h * 0.5 * math.sin(t * math.pi / 2) }
    end
    for i = n - 1, 0, -1 do      -- flanc gauche, symétrique
        local t = i / n
        pts[#pts + 1] = { x = x0 + w / 2 - (w / 2) * math.cos(t * math.pi / 2), y = y + h * 0.5 + h * 0.5 * math.sin(t * math.pi / 2) }
    end
    draw.NoTexture()
    -- polygone convexe : on dessine en éventail depuis le centre
    local cx, cy = x0 + w / 2, y + h * 0.48
    surface.SetDrawColor(C.BleuC[1], C.BleuC[2], C.BleuC[3], a or 255)
    for i = 1, #pts do
        local p1, p2 = pts[i], pts[i % #pts + 1]
        surface.DrawPoly({ { x = cx, y = cy }, p1, p2 })
    end
    surface.SetDrawColor(C.BleuF[1], C.BleuF[2], C.BleuF[3], a or 255)
    local k = 0.86
    for i = 1, #pts do
        local p1, p2 = pts[i], pts[i % #pts + 1]
        surface.DrawPoly({ { x = cx, y = cy },
            { x = cx + (p1.x - cx) * k, y = cy + (p1.y - cy) * k },
            { x = cx + (p2.x - cx) * k, y = cy + (p2.y - cy) * k } })
    end
    -- étoile
    local re, ri = taille * 0.2, taille * 0.085
    surface.SetDrawColor(C.Blanc[1], C.Blanc[2], C.Blanc[3], a or 255)
    for i = 0, 4 do
        local a1 = -math.pi / 2 + i * (2 * math.pi / 5)
        local a0 = a1 - math.pi / 5
        local a2 = a1 + math.pi / 5
        surface.DrawPoly({
            { x = cx, y = cy },
            { x = cx + math.cos(a0) * ri, y = cy + math.sin(a0) * ri },
            { x = cx + math.cos(a1) * re, y = cy + math.sin(a1) * re },
        })
        surface.DrawPoly({
            { x = cx, y = cy },
            { x = cx + math.cos(a1) * re, y = cy + math.sin(a1) * re },
            { x = cx + math.cos(a2) * ri, y = cy + math.sin(a2) * ri },
        })
    end
end

---------------------------------------------------------------- voile + fenêtre animée
-- U.Ouvrir(largeur, hauteur, options) → voile, fenêtre
-- options.fermer : function() appelée à la fermeture ; options.garder : function() → false = fermer
function U.Ouvrir(w, h, opts)
    opts = opts or {}
    local voile = vgui.Create("EditablePanel")
    voile:SetSize(ScrW(), ScrH())
    voile:MakePopup()
    voile:SetKeyboardInputEnabled(opts.clavier ~= false)
    voile.t0 = RealTime()
    voile.Paint = function(self, pw, ph)
        local p = U.Sortie((RealTime() - self.t0) / 0.25) * (self.sortie and math.max(0, 1 - (RealTime() - self.sortie) / 0.15) or 1)
        surface.SetDrawColor(C.Voile[1], C.Voile[2], C.Voile[3], 170 * p)
        surface.DrawRect(0, 0, pw, ph)
    end
    voile.OnMousePressed = function(self) if not opts.modal then self:Fermer() end end
    function voile:Fermer()
        if self.sortie then return end
        self.sortie = RealTime()
        self:SetMouseInputEnabled(false)
        self:SetKeyboardInputEnabled(false)
        if IsValid(self.fenetre) then self.fenetre:AlphaTo(0, 0.12, 0) end
        timer.Simple(0.16, function() if IsValid(self) then self:Remove() end end)
        if opts.fermer then opts.fermer() end
    end
    voile.Think = function(self)
        if self.sortie then return end
        if input.IsKeyDown(KEY_ESCAPE) then
            if gui.IsGameUIVisible() then gui.HideGameUI() end
            self:Fermer()
            return
        end
        if opts.garder and not opts.garder() then self:Fermer() end
    end

    w, h = math.min(w, ScrW() - S(40)), math.min(h, ScrH() - S(40))
    local f = vgui.Create("EditablePanel", voile)
    f:SetSize(w, h)
    local xf, yf = (ScrW() - w) / 2, (ScrH() - h) / 2
    f:SetPos(xf, yf + S(18))
    f:SetAlpha(0)
    f:AlphaTo(255, 0.2, 0)
    f.Think = function(self)
        local p = U.Sortie((RealTime() - voile.t0) / 0.32)
        self:SetPos(xf, yf + S(18) * (1 - p))
    end
    f.OnMousePressed = function() end
    voile.fenetre = f
    return voile, f
end

---------------------------------------------------------------- bouton
-- style : "primaire" | "danger" | "succes" | "neutre" | "clair" | "fantome"
local STYLES = {
    primaire = { C.Or, C.Fond },  danger = { { 160, 37, 52 }, C.Texte }, succes = { C.Vert, { 11, 26, 16 } },
    neutre = { C.Actif, C.Texte },   clair = { C.Blanc, { 17, 17, 17 } }, fantome = { C.Champ, C.Gris },
}
function U.Bouton(parent, texte, style, fn)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.texte, b.style = texte, style or "neutre"
    b.survol, b.appui = 0, 0
    b.actif = true
    b.Paint = function(self, w, h)
        self.survol = U.Approche(self.survol, (self:IsHovered() and self.actif) and 1 or 0, 14)
        self.appui = U.Approche(self.appui, self:IsDown() and 1 or 0, 20)
        local st = STYLES[self.style] or STYLES.neutre
        local a = self.actif and 255 or 110
        local fond = H.Melange(st[1], C.Blanc, self.survol * 0.1)
        local r = h / 2
        local m = math.floor(self.appui * S(1))
        H.Boite(m, m, w - m * 2, h - m * 2, r, fond, a)
        H.Texte(H.Couper(self.texte, U.P.Bouton, w - U.S(12)), U.P.Bouton, w / 2, (h - U.LH.Bouton) / 2, st[2], a, 1)
    end
    b.DoClick = function(self)
        if not self.actif then return end
        surface.PlaySound("ui/buttonclick.wav")
        if fn then fn(self) end
    end
    b.SetActif = function(self, v) self.actif = v and true or false self:SetCursor(self.actif and "hand" or "no") end
    return b
end

---------------------------------------------------------------- champ de texte
function U.Champ(parent, indication, multi)
    local e = vgui.Create("DTextEntry", parent)
    e:SetFont(U.P.Texte)
    e:SetPlaceholderText(indication or "")
    e:SetMultiline(multi == true)
    e:SetDrawLanguageID(false)
    e.focus = 0
    e.Paint = function(self, w, h)
        self.focus = U.Approche(self.focus, self:HasFocus() and 1 or 0, 14)
        H.Boite(0, 0, w, h, multi and S(12) or h / 2, H.Melange(C.Bord, C.Or, self.focus), 255)
        H.Boite(1, 1, w - 2, h - 2, (multi and S(12) or h / 2) - 1, C.Champ, 255)
        if self:GetText() == "" and not self:HasFocus() then
            H.Texte(self.indication or indication or "", U.P.Texte, multi and S(12) or S(16), multi and S(10) or (h - U.LH.Texte) / 2, C.Doux)
        end
        self:DrawTextEntryText(Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(49, 67, 97), Color(C.Or[1], C.Or[2], C.Or[3]))
    end
    e:SetTextInset(multi and S(12) or S(16), 0)
    if multi then e:SetVerticalScrollbarEnabled(false) end
    return e
end

---------------------------------------------------------------- défilement à barre fine
function U.Defilement(parent)
    local sp = vgui.Create("DScrollPanel", parent)
    local vb = sp:GetVBar()
    vb:SetWide(S(6))
    vb:SetHideButtons(true)
    vb.Paint = function() end
    vb.btnGrip.Paint = H.Poignee
    return sp
end

---------------------------------------------------------------- apparition échelonnée d'un élément
-- dans Paint : local p = U.Progression(self) → 0..1 ; décaler le dessin de (1 - p) * S(12)
function U.Echelonner(pnl, rang)
    pnl.t0 = RealTime() + (rang or 0) * 0.035
end
function U.Progression(pnl)
    return U.Sortie((RealTime() - (pnl.t0 or 0)) / 0.3)
end

---------------------------------------------------------------- case à cocher animée
function U.DessinerCase(x, y, taille, p, a)
    H.Boite(x, y, taille, taille, S(5), H.Melange(C.Doux, C.Bleu, p), a)
    H.Boite(x + 2, y + 2, taille - 4, taille - 4, S(4), H.Melange(C.Carte, C.Bleu, p), a)
    if p > 0.05 then
        local cx, cy = x + taille / 2, y + taille / 2
        surface.SetDrawColor(255, 255, 255, (a or 255) * p)
        local e = math.max(2, math.floor(taille / 7))
        for i = 0, e - 1 do
            surface.DrawLine(cx - taille * 0.24, cy + i - e / 2, cx - taille * 0.06, cy + taille * 0.18 + i - e / 2)
            surface.DrawLine(cx - taille * 0.06, cy + taille * 0.18 + i - e / 2, cx + taille * 0.26, cy - taille * 0.18 + i - e / 2)
        end
    end
end

---------------------------------------------------------------- nombre animé (compteurs du récapitulatif)
function U.Compteur(pnl, cle, cible)
    pnl[cle] = pnl[cle] or 0
    pnl[cle] = U.Approche(pnl[cle], cible, 10)
    if math.abs(pnl[cle] - cible) < 0.5 then pnl[cle] = cible end
    return math.floor(pnl[cle] + 0.5)
end

---------------------------------------------------------------- sélecteur d'infractions (écrou et PV)
--[[ U.Selecteur(parent, opts) → panneau
     opts.filtre(inf) → bool : infractions proposées
     opts.change(ids)       : appelé à chaque coche
     panneau:Ids() → liste cochée ]]
function U.Selecteur(parent, opts)
    local B = LPPolice.Bareme
    local p = vgui.Create("EditablePanel", parent)
    p.coche = {}
    p.cat = "tout"
    p.recherche = ""

    local onglets = vgui.Create("EditablePanel", p)
    onglets:Dock(TOP)
    onglets:SetTall(S(30))
    onglets:DockMargin(0, 0, 0, S(8))
    local cats = { { id = "tout", nom = "Tout" } }
    for _, c in ipairs(B.Categories) do cats[#cats + 1] = c end
    for _, c in ipairs(cats) do
        local o = vgui.Create("DButton", onglets)
        o:SetText("")
        o:Dock(LEFT)
        o:DockMargin(0, 0, S(6), 0)
        o:SetWide(H.Largeur(c.nom, U.P.Gras) + S(26))
        o.v = 0
        o.Paint = function(self, w, h)
            self.v = U.Approche(self.v, p.cat == c.id and 1 or (self:IsHovered() and 0.25 or 0), 14)
            H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, C.Blanc, self.v * 0.92))
            H.Texte(c.nom, U.P.Gras, w / 2, (h - U.LH.Gras) / 2, H.Melange(C.Gris, { 17, 17, 17 }, self.v), 255, 1)
        end
        o.DoClick = function() p.cat = c.id p:Remplir() surface.PlaySound("ui/buttonclick.wav") end
    end

    local champ = U.Champ(p, "Chercher une infraction…")
    champ:Dock(TOP)
    champ:SetTall(S(36))
    champ:DockMargin(0, 0, 0, S(8))
    champ.OnChange = function(self) p.recherche = string.lower(self:GetText()) p:Remplir() end

    local cadre = vgui.Create("EditablePanel", p)
    cadre:Dock(FILL)
    cadre.Paint = function(_, w, h) H.BoiteBord(0, 0, w, h, S(14), C.Carte, C.Bord) end
    local liste = U.Defilement(cadre)
    liste:Dock(FILL)
    liste:DockMargin(S(6), S(6), S(4), S(6))

    function p:Ids()
        local l = {}
        for _, inf in ipairs(B.Liste) do if self.coche[inf.id] then l[#l + 1] = inf.id end end
        return l
    end

    function p:Remplir()
        liste:Clear()
        local rang = 0
        for _, inf in ipairs(B.Liste) do
            local ok = (p.cat == "tout" or inf.cat == p.cat) and (not opts.filtre or opts.filtre(inf))
            if ok and p.recherche ~= "" then ok = string.find(string.lower(inf.nom), p.recherche, 1, true) ~= nil end
            if ok then
                rang = rang + 1
                local l = liste:Add("DButton")
                l:SetText("")
                l:Dock(TOP)
                l:SetTall(S(38))
                l:DockMargin(0, 0, S(6), S(2))
                l.c = p.coche[inf.id] and 1 or 0
                l.s = 0
                U.Echelonner(l, math.min(rang, 14))
                local montant = B.Montant(inf)
                l.Paint = function(self, w, h)
                    local pr = U.Progression(self)
                    local a = 255 * pr
                    local dx = (1 - pr) * S(14)
                    self.c = U.Approche(self.c, p.coche[inf.id] and 1 or 0, 16)
                    self.s = U.Approche(self.s, self:IsHovered() and 1 or 0, 14)
                    if self.s > 0.01 or self.c > 0.01 then
                        H.Boite(dx, 0, w, h, S(10), H.Melange(C.Survol, C.BleuF, self.c * 0.45), (self.s * 0.7 + self.c * 0.6) * a)
                    end
                    local t = S(18)
                    U.DessinerCase(dx + S(10), (h - t) / 2, t, self.c, a)
                    local xn = dx + S(38)
                    local droite = w - S(12)
                    local cellule = inf.cellule > 0 and (inf.cellule .. " min") or "—"
                    H.Texte(cellule, U.P.Gras, droite, (h - U.LH.Gras) / 2, inf.cellule > 0 and C.RougeC or C.Doux, a, 2)
                    droite = droite - S(64)
                    H.Texte(montant > 0 and H.Argent(montant) or "—", U.P.Gras, droite, (h - U.LH.Gras) / 2, montant > 0 and C.Ambre or C.Doux, a, 2)
                    droite = droite - S(86)
                    if inf.points > 0 then
                        H.Texte("−" .. inf.points .. " pts", U.P.Petit, droite, (h - U.LH.Petit) / 2, C.BleuC, a, 2)
                    end
                    -- 1.16.0 : classe de l'infraction, juste avant les points
                    local d = LPPolice.Bareme.Classes[inf.classe]
                    local pw = d and (H.Largeur(d.court, U.P.Label) + S(16)) or 0
                    U.PastilleClasse(inf.classe, droite - S(60) - pw, (h - S(20)) / 2, a)
                    local nomW = droite - S(60) - pw - S(10) - xn
                    H.Texte(H.Couper(inf.nom, U.P.Texte, nomW), U.P.Texte, xn, (h - U.LH.Texte) / 2, self.c > 0.5 and C.Texte or { 214, 219, 228 }, a)
                end
                l.DoClick = function()
                    p.coche[inf.id] = not p.coche[inf.id] or nil
                    surface.PlaySound(p.coche[inf.id] and "ui/buttonclickrelease.wav" or "ui/buttonclick.wav")
                    if opts.change then opts.change(p:Ids()) end
                end
            end
        end
        if rang == 0 then
            local v = liste:Add("DPanel")
            v:Dock(TOP) v:SetTall(S(60))
            v.Paint = function(_, w) H.Texte("Aucune infraction ne correspond.", U.P.Texte, w / 2, S(20), C.Doux, 255, 1) end
        end
    end
    p:Remplir()
    return p
end

---------------------------------------------------------------- insignes de grade et logos de spécialité
-- image absente (pas encore téléchargée) : nouvel essai toutes les 5 s, repli sur le texte en attendant
local mats, essais = {}, {}
local function mat(chemin)
    local m = mats[chemin]
    if m then return m end
    if (essais[chemin] or 0) > RealTime() then return nil end
    essais[chemin] = RealTime() + 5
    m = Material(chemin, "smooth mips")
    if m and not m:IsError() then mats[chemin] = m return m end
end
U.Mat = mat
-- insigne d'un grade ; nil si l'image n'est pas encore téléchargée.
-- 1.14.21 : les opérateurs du RAID ont l'insigne de leur grade (mêmes grades que la PN) ; le Chef du RAID, le logo du RAID.
function U.Insigne(corps, grade, chefRaid)
    if chefRaid then return mat("lp_police/specialites/raid.png") end
    local def = LPPolice.GradeDef(corps, grade)
    if def and def.insigne then return mat("lp_police/grades/" .. def.insigne .. ".png") end
    if corps == "raid" then return mat("lp_police/specialites/raid.png") end
end
-- 1.14.21 : petit logo du RAID posé en bas à droite d'un insigne (x, y, taille de l'insigne) : grade RAID ≠ grade PN
function U.MarqueRaid(x, y, t, a)
    local m = mat("lp_police/specialites/raid.png")
    if not m then return end
    local r = math.floor(t * 0.55)
    local cx, cy = x + t - r * 0.62, y + t - r * 0.62
    H.Rond(cx, cy, r * 0.55, { 17, 17, 17 }, a)
    U.Image(m, cx - r / 2, cy - r / 2, r, r, a)
end
-- tracé seul de l'insigne (fond transparent, net à petite taille) : pastille du HUD, annonces de carrière.
-- materials/lp_police/grades/hud/<insigne>.png ; PA (policier adjoint) n'a pas de tracé (écusson uni) → nil.
local GLYPHES = { gpx = true, sbc = true, bc = true, maj = true, elt = true, ltn = true, cne = true, cdt = true,
                  com = true, cdv = true, cg = true,
                  gpxs = true, bier = true, rulp = true, lts = true, cdtdiv = true, ecp = true }   -- 1.22.0
function U.Glyphe(corps, grade, chefRaid)
    if corps == "raid" or chefRaid then return mat("lp_police/specialites/raid.png"), true end
    local def = LPPolice.GradeDef(corps, grade)
    if def and GLYPHES[def.insigne] then return mat("lp_police/grades/hud/" .. def.insigne .. ".png"), false end
end
function U.LogoSpe(id)
    local def = LPPolice.Config.Specialites[id]
    if def and def.logo then return mat("lp_police/specialites/" .. def.logo .. ".png") end
end
function U.Image(m, x, y, w, h, a)
    surface.SetDrawColor(255, 255, 255, a or 255)
    surface.SetMaterial(m)
    surface.DrawTexturedRect(math.floor(x + 0.5), math.floor(y + 0.5), math.floor(w + 0.5), math.floor(h + 0.5))
end
-- pastille de spécialité : logo + nom ; renvoie la largeur
function U.PastilleSpe(id, x, y, a, chef)
    local def = LPPolice.Config.Specialites[id]
    if not def then return 0 end
    local P = U.P
    local logo = U.LogoSpe(id)
    local texte = def.nom .. (chef and " · chef" or "")
    local h = S(22)
    local w = H.Largeur(texte, P.Label) + S(16) + (logo and (h - S(4) + S(4)) or 0)
    local c = def.couleur
    H.Boite(x, y, w, h, h / 2, { c[1] * 0.3, c[2] * 0.3, c[3] * 0.3 }, a)
    local tx = x + S(8)
    if logo then U.Image(logo, x + S(3), y + S(2), h - S(4), h - S(4), a) tx = x + h + S(2) end
    H.Texte(texte, P.Label, tx, y + (h - U.LH.Label) / 2, c, a)
    return w
end

---------------------------------------------------------------- grade et progression (HUD, tablette)
-- renvoie { code, nom, couleur, sous, p (0..1 ou nil), texte } pour un agent en service, ou nil
function U.InfosGrade(ply)
    local corps = LPPolice.Corps(ply)
    if not corps then return nil end
    local cfg = LPPolice.Config
    local n = ply:GetNW2Int("LPPol_GradeNum", 0)
    local def = LPPolice.GradeDef(corps, n)
    local info = LPPolice.InfoMetier(ply) or {}
    local r = {
        code = def and def.court or "…", nom = ply:GetNW2String("LPPol_Grade", ""),
        couleur = corps == "raid" and C.Blanc or (corps == "commissaire" and C.Ambre or C.Bleu),
        matricule = ply:GetNW2String("LPPol_Matricule", ""),
    }
    if info.chefRaid then r.code = "CHEF" end
    r.insigne = U.Insigne(corps, n, info.chefRaid)
    if n == 0 or r.nom == "" then
        r.nom, r.texte = "Fiche en cours de chargement", "Si ça dure : commande lp_police_moi"
        return r
    end
    local temps = ply:GetNW2Int("LPPol_Temps", 0)
    local suivant = cfg.Grades[corps] and cfg.Grades[corps][n + 1]
    if corps == "police" and suivant and suivant.auto then
        local actuel = cfg.Grades.police[n].auto or 0
        local debut, fin = actuel * 3600, suivant.auto * 3600
        r.p = math.Clamp((temps - debut) / math.max(1, fin - debut), 0, 1)
        r.texte = suivant.nom .. " dans " .. H.Duree(math.max(0, fin - temps))
    elseif suivant and not info.chefRaid then
        r.texte = suivant.nom .. (corps == "raid" and " : sur promotion du Chef du RAID" or " : sur promotion")
    else
        r.texte = "Grade le plus élevé"
    end
    r.service = H.Duree(temps) .. " de service"
    return r
end

-- carte « grade » : x, y, largeur ; a = opacité ; eclat = 0..1 (promotion) ; renvoie la hauteur
function U.CarteGrade(x, y, w, ply, a, eclat)
    local g = U.InfosGrade(ply)
    if not g then return 0 end
    local P, LH = U.P, U.LH
    a = a or 255
    local h = S(100)
    if (eclat or 0) > 0 then H.Boite(x - S(3), y - S(3), w + S(6), h + S(6), S(17), g.couleur, 90 * eclat * a / 255) end
    H.BoiteBord(x, y, w, h, S(14), C.Fond, C.Bord, a)
    -- insigne du grade (image), sinon code du grade sur la couleur du corps
    local ins = S(46)
    if g.insigne then
        U.Image(g.insigne, x + S(12), y + S(12), ins, ins, a)
    else
        H.Boite(x + S(12), y + S(12), ins, ins, S(12), { g.couleur[1] * 0.25, g.couleur[2] * 0.25, g.couleur[3] * 0.25 }, a)
        H.Boite(x + S(12), y + S(12) + ins - S(4), ins, S(4), S(2), g.couleur, a)
        local pol = H.Largeur(g.code, P.Gras) > ins - S(8) and P.Label or P.Gras
        H.Texte(g.code, pol, x + S(12) + ins / 2, y + S(12) + (ins - H.Hauteur(pol)) / 2 - S(2), g.couleur, a, 1)
    end
    local tx = x + S(12) + ins + S(12)
    local tw = w - (tx - x) - S(12)
    H.Texte(H.Couper(g.nom, P.Moyen, tw), P.Moyen, tx, y + S(12), C.Texte, a)
    local sous = g.matricule ~= "" and (g.matricule .. (g.service and (" · " .. g.service) or "")) or ""
    H.Texte(H.Couper(sous, P.Petit, tw), P.Petit, tx, y + S(12) + LH.Moyen + S(2), C.Gris, a)
    -- progression
    local by = y + h - S(30)
    if g.p then
        H.Boite(x + S(12), by, w - S(24), S(4), S(2), C.Champ, a)
        H.Boite(x + S(12), by, (w - S(24)) * g.p, S(4), S(2), g.couleur, a)
    end
    H.Texte(H.Couper(g.texte or "", P.Petit, w - S(24)), P.Petit, x + S(12), by + (g.p and S(7) or S(2)), C.Doux, a)
    return h
end

---------------------------------------------------------------- sons du serveur (téléchargés)
-- Si le fichier n'est pas chez le joueur (pack Workshop pas à jour, téléchargement direct coupé
-- sur le serveur), on joue un son du jeu de base à la place et on le signale une fois en console.
local presents, avertis = {}, {}
function LPPolice.SonPresent(chemin)
    if presents[chemin] == nil then presents[chemin] = file.Exists("sound/" .. chemin, "GAME") end
    return presents[chemin]
end
function LPPolice.JouerSon(chemin, secours, volume)
    local s = chemin
    if not chemin or not LPPolice.SonPresent(chemin) then
        if chemin and not avertis[chemin] then
            avertis[chemin] = true
            MsgC(Color(255, 180, 80), "[LP:police] Son absent sur ton jeu : sound/" .. chemin .. " — son de secours utilisé (pack Workshop à mettre à jour).\n")
        end
        s = secours
    end
    local lp = LocalPlayer()
    if s and IsValid(lp) then lp:EmitSound(s, 75, 100, volume or 1, CHAN_STATIC) end
end
concommand.Add("lp_police_sons", function()
    local cfg = LPPolice.Config
    for _, c in ipairs({ cfg.Panique.Son, cfg.Radio.Bip }) do
        MsgC(LPPolice.SonPresent(c) and Color(120, 220, 140) or Color(255, 110, 110), (LPPolice.SonPresent(c) and "présent  " or "ABSENT   ") .. "sound/" .. c .. "\n")
    end
end)

---------------------------------------------------------------- réception des données serveur
LPPolice.Recu = LPPolice.Recu or {}
net.Receive("LPPolice.Donnees", function()
    local typ = net.ReadString()
    local n = net.ReadUInt(16)
    local brut = net.ReadData(n)
    local json = util.Decompress(brut or "")
    local t = json and util.JSONToTable(json)
    if not t then return end
    local f = LPPolice.Recu[typ]
    if f then
        local ok, err = pcall(f, t)
        if not ok then ErrorNoHalt("[LP:police] " .. typ .. " : " .. tostring(err) .. "\n") end
    end
end)

function U.Requete(typ, ecrire)
    net.Start("LPPolice.Requete")
        net.WriteUInt(typ, 4)
        if ecrire then ecrire() end
    net.SendToServer()
end

-- date courte « 17/10 14:32 »
function U.Date(ts) return ts and os.date("%d/%m %H:%M", ts) or "" end


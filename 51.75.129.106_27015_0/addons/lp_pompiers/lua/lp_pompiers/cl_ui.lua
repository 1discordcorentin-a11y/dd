-- oink.industries
-- lua source: addons/lp_pompiers/lua/lp_pompiers/cl_ui.lua
--[[-------------------------------------------------------------------------
    lp_pompiers : kit d'interface (client)
    Même direction artistique que lp_hud et la tablette police (bleu nuit, Manrope, coins arrondis,
    animations courtes), avec l'accent rouge des sapeurs-pompiers.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = {}
LPPompiers.UI = U

U.C = {
    Voile   = { 6, 8, 12 },
    Fond    = { 11, 20, 40 },
    Nav     = { 11, 20, 40 },
    Carte   = { 19, 30, 54 },
    Bord    = { 34, 48, 77 },
    Champ   = { 19, 30, 54 },
    Actif   = { 38, 55, 83 },
    Survol  = { 27, 41, 66 },
    Texte   = { 243, 239, 227 },
    Gris    = { 155, 164, 185 },
    Doux    = { 155, 164, 185 },
    Accent  = { 222, 74, 60 },     -- rouge pompier
    AccentF = { 92, 36, 32 },
    AccentC = { 246, 170, 160 },
    Ambre   = { 236, 186, 92 },
    AmbreF  = { 76, 58, 30 },
    Vert    = { 70, 190, 110 },
    VertC   = { 143, 214, 168 },
    VertF   = { 31, 58, 44 },
    Bleu    = { 110, 160, 240 },
    BleuC   = { 175, 200, 246 },
    Blanc   = { 243, 239, 227 },
}
local C = U.C
C.Or = { 198, 163, 94 }

function U.S(v) return H.S(v) end
local S = U.S

U.P = {}
local function polices()
    local P = U.P
    P.Titre  = H.Police("PomTitre", 800, 24)
    P.Grand  = H.Police("PomGrand", 800, 32)
    P.Moyen  = H.Police("PomMoyen", 800, 18)
    P.Texte  = H.Police("PomTexte", 600, 14)
    P.Gras   = H.Police("PomGras", 700, 14)
    P.Petit  = H.Police("PomPetit", 600, 12)
    P.Label  = H.Police("PomLabel", 800, 11)
    P.Bouton = H.Police("PomBouton", 700, 14)
    P.Ecran  = H.Police("PomEcran", 800, 38)
    P.Sur    = H.Police("PomSurtitre", 800, 13)
    U.LH = {}
    for k, v in pairs(P) do U.LH[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPPompiers.UI", polices)

function U.Sortie(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end
function U.Rebond(t) t = math.Clamp(t, 0, 1) local c = 1.4 return 1 + (c + 1) * (t - 1) ^ 3 + c * (t - 1) ^ 2 end
function U.Approche(cur, cible, vitesse) return Lerp(math.min(1, FrameTime() * (vitesse or 12)), cur, cible) end

function U.Pastille(texte, x, y, fond, texteC, a, police)
    police = police or U.P.Label
    local w = H.Largeur(texte, police) + S(16)
    local h = S(20)
    H.Boite(x, y, w, h, h / 2, fond, a)
    H.Texte(texte, police, x + S(8), y + (h - U.LH.Label) / 2, texteC, a)
    return w
end

local arc = { {}, {}, {}, {} }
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
        arc[1].x, arc[1].y = cx + c1 * r, cy + s1 * r
        arc[2].x, arc[2].y = cx + c2 * r, cy + s2 * r
        arc[3].x, arc[3].y = cx + c2 * (r - ep), cy + s2 * (r - ep)
        arc[4].x, arc[4].y = cx + c1 * (r - ep), cy + s1 * (r - ep)
        surface.DrawPoly(arc)
    end
end

---------------------------------------------------------------- images (insignes, écusson)
-- image pas encore téléchargée : nouvel essai toutes les 5 s, repli sur du texte en attendant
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
function U.Image(m, x, y, w, h, a)
    surface.SetDrawColor(255, 255, 255, a or 255)
    surface.SetMaterial(m)
    surface.DrawTexturedRect(math.floor(x + 0.5), math.floor(y + 0.5), math.floor(w + 0.5), math.floor(h + 0.5))
end
function U.Insigne(branche, n)
    local d = LPPompiers.GradeDef(branche, n)
    return d and mat("lp_pompiers/grades/" .. d.insigne .. ".png")
end
-- tracé seul (fond transparent) pour les petites tailles ; SAP2 n'a pas de galon → nil
function U.Glyphe(branche, n)
    local d = LPPompiers.GradeDef(branche, n)
    if not d or d.insigne == "sap2" then return nil end
    return mat("lp_pompiers/grades/hud/" .. d.insigne .. ".png")
end

-- écusson original « Sapeurs-pompiers · Liberty Paris » (materials/lp_pompiers/ecusson.png), sinon dessin de secours
function U.Embleme(x, y, taille, a)
    local m = mat("lp_pompiers/ecusson.png")
    if m then return U.Image(m, x, y, taille, taille, a) end
    local cx, cy = x + taille / 2, y + taille / 2
    H.Rond(cx, cy, taille / 2, { 26, 32, 52 }, a)
    U.Anneau(cx, cy, taille / 2, S(3), 1, C.Accent, a)
    -- flamme stylisée
    draw.NoTexture()
    surface.SetDrawColor(C.Accent[1], C.Accent[2], C.Accent[3], a or 255)
    local h = taille * 0.5
    surface.DrawPoly({ { x = cx, y = cy - h * 0.55 }, { x = cx + h * 0.32, y = cy + h * 0.15 }, { x = cx, y = cy + h * 0.45 }, { x = cx - h * 0.32, y = cy + h * 0.15 } })
    surface.SetDrawColor(C.Ambre[1], C.Ambre[2], C.Ambre[3], a or 255)
    surface.DrawPoly({ { x = cx, y = cy - h * 0.1 }, { x = cx + h * 0.15, y = cy + h * 0.2 }, { x = cx, y = cy + h * 0.4 }, { x = cx - h * 0.15, y = cy + h * 0.2 } })
end

---------------------------------------------------------------- fenêtre animée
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
    voile.OnMousePressed = function(self) self:Fermer() end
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
            return self:Fermer()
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
    f.Think = function(self) self:SetPos(xf, yf + S(18) * (1 - U.Sortie((RealTime() - voile.t0) / 0.32))) end
    f.OnMousePressed = function() end
    voile.fenetre = f
    return voile, f
end

local STYLES = {
    primaire = { C.Or, C.Fond }, danger = { { 160, 37, 52 }, C.Texte }, succes = { C.Vert, { 11, 26, 16 } },
    neutre = { C.Actif, C.Texte }, fantome = { C.Champ, C.Gris }, ambre = { C.AmbreF, C.Ambre },
}
function U.Bouton(parent, texte, style, fn)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.texte, b.style = texte, style or "neutre"
    b.survol, b.appui, b.actif = 0, 0, true
    b.Paint = function(self, w, h)
        self.survol = U.Approche(self.survol, (self:IsHovered() and self.actif) and 1 or 0, 14)
        self.appui = U.Approche(self.appui, self:IsDown() and 1 or 0, 20)
        local st = STYLES[self.style] or STYLES.neutre
        local a = self.actif and 255 or 110
        local m = math.floor(self.appui * S(1))
        H.Boite(m, m, w - m * 2, h - m * 2, h / 2, H.Melange(st[1], C.Blanc, self.survol * 0.1), a)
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

function U.Champ(parent, indication)
    local e = vgui.Create("DTextEntry", parent)
    e:SetFont(U.P.Texte)
    e:SetDrawLanguageID(false)
    e.focus = 0
    e.Paint = function(self, w, h)
        self.focus = U.Approche(self.focus, self:HasFocus() and 1 or 0, 14)
        H.Boite(0, 0, w, h, h / 2, H.Melange(C.Bord, C.Or, self.focus), 255)
        H.Boite(1, 1, w - 2, h - 2, h / 2 - 1, C.Champ, 255)
        if self:GetText() == "" and not self:HasFocus() then
            H.Texte(self.indication or indication or "", U.P.Texte, S(16), (h - U.LH.Texte) / 2, C.Doux)
        end
        self:DrawTextEntryText(Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(49, 67, 97), Color(C.Or[1], C.Or[2], C.Or[3]))
    end
    e:SetTextInset(S(16), 0)
    return e
end

function U.Defilement(parent)
    local sp = vgui.Create("DScrollPanel", parent)
    local vb = sp:GetVBar()
    vb:SetWide(S(6))
    vb:SetHideButtons(true)
    vb.Paint = function() end
    vb.btnGrip.Paint = H.Poignee
    return sp
end

function U.Echelonner(pnl, rang) pnl.t0 = RealTime() + (rang or 0) * 0.035 end
function U.Progression(pnl) return U.Sortie((RealTime() - (pnl.t0 or 0)) / 0.3) end

---------------------------------------------------------------- grade du joueur (HUD, tablette)
function U.InfosGrade(ply)
    if not LPPompiers.EstPompier(ply) then return nil end
    if LPPompiers.EstVolontaire and LPPompiers.EstVolontaire(ply) then
        local cfgP = LPPompiers.Config
        return { branche = "sp", n = 0, code = cfgP.VolontaireCourt, nom = cfgP.VolontaireNom, matricule = "", couleur = C.Accent,
            texte = "Volontaire : pas de grade ni de carrière" }
    end
    local b, n = ply:GetNW2String("LPPom_Branche", "sp"), ply:GetNW2Int("LPPom_GradeNum", 0)
    local d = LPPompiers.GradeDef(b, n)
    local r = { branche = b, n = n, code = d and d.court or "…", nom = ply:GetNW2String("LPPom_Grade", ""),
        matricule = ply:GetNW2String("LPPom_Matricule", ""), couleur = ply:GetNW2Bool("LPPom_Medecin", false) and C.Ambre or C.Accent }
    r.insigne = U.Insigne(b, n)
    if n == 0 or r.nom == "" then
        r.nom, r.texte = "Fiche en cours de chargement", "Si ça dure : commande lp_pompiers_moi"
        return r
    end
    local suivant = LPPompiers.GradeDef(b, n + 1)
    r.texte = suivant and (suivant.nom .. " : sur promotion") or "Grade le plus élevé"
    r.service = H.Duree(ply:GetNW2Int("LPPom_Temps", 0)) .. " de service"
    return r
end

function U.CarteGrade(x, y, w, ply, a)
    local g = U.InfosGrade(ply)
    if not g then return 0 end
    local P, LH = U.P, U.LH
    a = a or 255
    local h = S(92)
    H.BoiteBord(x, y, w, h, S(14), C.Fond, C.Bord, a)
    local ins = S(46)
    if g.insigne then
        H.Masque(x + S(12), y + S(12), ins, ins, S(10))
        U.Image(g.insigne, x + S(12), y + S(12), ins, ins, a)
        H.FinMasque()
    else
        H.Boite(x + S(12), y + S(12), ins, ins, S(10), { g.couleur[1] * 0.25, g.couleur[2] * 0.25, g.couleur[3] * 0.25 }, a)
        H.Texte(g.code, P.Gras, x + S(12) + ins / 2, y + S(12) + (ins - LH.Gras) / 2, g.couleur, a, 1)
    end
    local tx = x + S(12) + ins + S(12)
    local tw = w - (tx - x) - S(12)
    H.Texte(H.Couper(g.nom, P.Gras, tw), P.Gras, tx, y + S(14), C.Texte, a)
    local sous = g.matricule .. (g.service and (" · " .. g.service) or "")
    H.Texte(H.Couper(sous, P.Petit, tw), P.Petit, tx, y + S(16) + LH.Gras, C.Gris, a)
    H.Texte(H.Couper(g.texte or "", P.Petit, w - S(24)), P.Petit, x + S(12), y + h - S(12) - LH.Petit, C.Doux, a)
    return h
end

---------------------------------------------------------------- sons (fichier absent → son de secours)
local presents, avertis = {}, {}
function U.JouerSon(chemin, secours, volume)
    local s = chemin
    if chemin then
        if presents[chemin] == nil then presents[chemin] = file.Exists("sound/" .. chemin, "GAME") end
        if not presents[chemin] then
            if not avertis[chemin] then avertis[chemin] = true MsgC(Color(255, 180, 80), "[LP:pompiers] Son absent : sound/" .. chemin .. " — son de secours utilisé.\n") end
            s = secours
        end
    else
        s = secours
    end
    local lp = LocalPlayer()
    if s and IsValid(lp) then lp:EmitSound(s, 75, 100, volume or 1, CHAN_STATIC) end
end

---------------------------------------------------------------- données serveur
LPPompiers.Recu = LPPompiers.Recu or {}
net.Receive("LPPompiers.Donnees", function()
    local typ = net.ReadString()
    local n = net.ReadUInt(16)
    local json = util.Decompress(net.ReadData(n) or "")
    local t = json and util.JSONToTable(json)
    if not t then return end
    local f = LPPompiers.Recu[typ]
    if f then
        local ok, err = pcall(f, t)
        if not ok then ErrorNoHalt("[LP:pompiers] " .. typ .. " : " .. tostring(err) .. "\n") end
    end
end)

function U.Requete(typ)
    net.Start("LPPompiers.Requete")
        net.WriteUInt(typ, 4)
    net.SendToServer()
end

function U.Date(ts) return ts and os.date("%d/%m %H:%M", ts) or "" end


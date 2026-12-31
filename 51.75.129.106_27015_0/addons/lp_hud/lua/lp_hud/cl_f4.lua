-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_f4.lua
--[[-------------------------------------------------------------------------
    LP HUD : menu F4 (Derma) — v2.0 « Vitrine Liberty Paris »

    ┌ logo (tour + LIBERTY PARIS) ·  [Profil|Métiers|Entités|Armement|Boutique|Règlement] · argent · avatar · × ┐
    │  GRAND NOM EN FOND                                         │ Choisis ton métier        [recherche] │
    │  ● CATÉGORIE                  ( halo couleur              │ (Tous)(Civils)(Police)…               │
    │  Nom du métier                  de la catégorie )          │ ┌carte┐ ┌carte┐                       │
    │  description                     modèle 3D                 │ └─────┘ └─────┘                       │
    │  Salaire  Agents  Accès         orientable                 │                                       │
    │  [Prendre le poste →] [Tenue]                              │                                       │
    │ ┌ Ton personnage │ raccourci │ raccourci │ raccourci ┐                                              │
    └──────────────────────────────────────────────────────────────────────────────────────────────────────┘
      Paris · 22:48 · Pluie                                                          F4 ou Échap pour fermer
    Couleurs : celles du logo (bleu nuit, ivoire, or), cf. sh_config Couleurs.Marine / Ivoire / Or.
    Mêmes sections qu'avant ; données et actions : cl_f4_data.lua (commandes DarkRP officielles,
    le serveur DarkRP reste seul juge). Solde bancaire demandé au serveur à l'ouverture (sv_menu).
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local C   = cfg.Couleurs
local D   = H.F4Data
local S   = H.S
local floor, max, min, ceil = math.floor, math.max, math.min, math.ceil

H.F4 = H.F4 or {}
local F4 = H.F4

-- palette (logo) avec repli sur les couleurs du HUD
local MARINE  = C.Marine or { 11, 20, 40 }
local CARTE   = C.MarineCarte or { 19, 30, 54 }
local BORD    = C.MarineBord or { 34, 48, 77 }
local IVOIRE  = C.Ivoire or { 243, 239, 227 }
local OR      = C.Or or { 198, 163, 94 }
local GRIS    = C.TexteMarine or { 155, 164, 185 }
local DOUX    = C.DouxMarine or { 155, 164, 185 }
local SOMBRE  = MARINE                                  -- texte sur bouton ivoire

---------------------------------------------------------------- polices
local P, L = {}, {}
local function polices()
    P.Nav      = H.Police("F4Nav", 600, 14)
    P.NavActif = H.Police("F4NavA", 800, 14)
    P.Argent   = H.Police("F4Argent", 800, 15)
    P.Petit    = H.Police("F4Petit", 600, 13)
    P.Mini     = H.Police("F4Mini", 700, 12)
    P.Geant    = H.Police("F4Geant", 800, min(120, 128 / math.max(0.01, S(1000) / 1000)))
    P.Cat      = H.Police("F4Cat", 700, 13)
    P.Hero     = H.Police("F4Hero", 800, 62)
    P.Hero2    = H.Police("F4Hero2", 800, 44)
    P.Desc     = H.Police("F4Desc", 500, 15)
    P.StatL    = H.Police("F4StatL", 600, 12)
    P.StatV    = H.Police("F4StatV", 800, 25)
    P.Puce     = H.Police("F4Puce", 600, 13)
    P.CTA      = H.Police("F4CTA", 800, 15)
    P.Bouton   = H.Police("F4Bouton", 700, 14)
    P.Titre    = H.Police("F4Titre", 800, 19)
    P.Filtre   = H.Police("F4Filtre", 600, 13)
    P.FiltreA  = H.Police("F4FiltreA", 800, 13)
    P.CarteNom = H.Police("F4CarteNom", 800, 17)
    P.CarteMeta= H.Police("F4CarteMeta", 600, 12)
    P.Badge    = H.Police("F4Badge", 700, 12)
    P.BandeNom = H.Police("F4BandeNom", 800, 22)
    P.BandeSous= H.Police("F4BandeSous", 500, 13)
    P.Racc     = H.Police("F4Racc", 800, 17)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPHud.F4", function() polices() if IsValid(F4.fond) then F4.Fermer() end end)

local matHaut   = Material("vgui/gradient-u")      -- opaque en bas, transparent en haut
local matGauche = Material("vgui/gradient-l")      -- opaque à gauche, transparent à droite

-- logo (images du pack) ; si absentes, le nom est écrit en texte
local LOGO = cfg.F4.Logo or {}
-- images du logo : materials/ si le jeu les a, sinon la copie intégrée (cl_logo.lua → data/lp_hud/)
local function matLogo(nom) return H.MatLogo and H.MatLogo(nom) or Material("lp_hud/" .. nom .. ".png", "smooth mips") end
local matEmbleme = matLogo("embleme")
local matTexte   = matLogo("texte")
-- couches d'effet (même cadrage que l'emblème ; les halos ont 96 px de marge sur une image 363 × 613)
local matEclat, matHaloE = matLogo("embleme_eclat"), matLogo("embleme_halo")
local matOrE, matOrHalo, matTexteEclat = matLogo("embleme_or"), matLogo("embleme_or_halo"), matLogo("texte_eclat")
local EMB_W, EMB_H, HALO_MARGE = 363, 613, 96
local TXT_W, TXT_H = 754, 89
local function matOK(m) return m ~= nil and not m:IsError() end

---------------------------------------------------------------- aides de dessin
-- mélanges de couleurs mis en cache (clés faibles : rien ne s'accumule)
local faible = { __mode = "k" }
local cacheM = setmetatable({}, faible)
local function M(a, b, t)
    local ka = cacheM[a] or setmetatable({}, faible)
    cacheM[a] = ka
    local kb = ka[b] or {}
    ka[b] = kb
    local r = kb[t]
    if not r then r = H.Melange(a, b, t) kb[t] = r end
    return r
end

---------------------------------------------------------------- animations
-- courbe « ease out cubic » ; prog(t0, délai, durée) → 0..1
local function ease(p) if p <= 0 then return 0 elseif p >= 1 then return 1 end p = 1 - p return 1 - p * p * p end
local function easeIO(p) if p <= 0 then return 0 elseif p >= 1 then return 1 end return p < 0.5 and 4 * p * p * p or 1 - (-2 * p + 2) ^ 3 / 2 end
local function prog(t0, delai, duree) return ease((RealTime() - (t0 or 0) - (delai or 0)) / (duree or 0.4)) end
-- arrondi au 1/20 : les mélanges de couleurs animés restent dans le cache (pas d'allocation par image)
local function q(t) return floor(t * 20 + 0.5) / 20 end
-- survol lissé (0..1) stocké sur le panneau
local function survolLisse(p, actif, vitesse)
    p.hv = Lerp(min(1, FrameTime() * (vitesse or 12)), p.hv or 0, actif and 1 or 0)
    return p.hv
end
-- entrée d'un panneau : fondu + glissement (dx, dy), une fois
local function animerEntree(p, delai, dy, dx, duree, sansFondu)
    local x, y = p:GetPos()
    p.ent = { x = x, y = y, t0 = RealTime(), d = delai or 0, dy = dy or S(16), dx = dx or 0, du = duree or 0.45, opaque = sansFondu }
    if not sansFondu then p:SetAlpha(0) end
    if not p.entInstalle then
        p.entInstalle = true
        local avant = p.Think
        p.Think = function(self)
            local e = self.ent
            if e then
                local k = prog(e.t0, e.d, e.du)
                if not e.opaque then self:SetAlpha(255 * k) end
                self:SetPos(e.x + (1 - k) * e.dx, e.y + (1 - k) * e.dy)
                if k >= 1 then self.ent = nil end
            end
            if avant then avant(self) end
        end
    end
end
-- reflet lumineux : bande verticale douce qui traverse une image (texture blanche du même contour)
local function eclat(panneau, mat, x, y, w, h, centre, largeur, force)
    if not (mat and not mat:IsError()) then return end
    local sx, sy = panneau:LocalToScreen(0, 0)
    local n = 9
    local pas = largeur / (2 * n + 1)
    surface.SetMaterial(mat)
    for i = -n, n do
        local a = force * math.exp(-((i / n) * 2.1) ^ 2)
        local x1 = centre + i * pas
        render.SetScissorRect(sx + x1, sy + y - 2, sx + x1 + pas + 1, sy + y + h + 2, true)
        surface.SetDrawColor(255, 255, 255, a)
        surface.DrawTexturedRect(x, y, w, h)
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    draw.NoTexture()
end
-- logo complet (halo, emblème, lueur de l'or, mot, reflet) dessiné à (x, y) avec une hauteur d'emblème eh
local function dessinerLogo(panneau, x, y, eh, alpha, t, eclatForce, avecTexte)
    local f = eh / EMB_H
    local ew = EMB_W * f
    local pul = 0.5 + 0.5 * math.sin(t * 1.5)
    if matOK(matHaloE) then
        surface.SetMaterial(matHaloE)
        surface.SetDrawColor(236, 214, 160, alpha * (0.22 + 0.16 * pul))
        surface.DrawTexturedRect(x - HALO_MARGE * f, y - HALO_MARGE * f, (EMB_W + 2 * HALO_MARGE) * f, (EMB_H + 2 * HALO_MARGE) * f)
    end
    if matOK(matEmbleme) then
        surface.SetMaterial(matEmbleme)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.DrawTexturedRect(x, y, ew, eh)
    end
    if matOK(matOrHalo) then
        surface.SetMaterial(matOrHalo)
        surface.SetDrawColor(OR[1], OR[2], OR[3], alpha * (0.35 + 0.45 * pul))
        surface.DrawTexturedRect(x - HALO_MARGE * f, y - HALO_MARGE * f, (EMB_W + 2 * HALO_MARGE) * f, (EMB_H + 2 * HALO_MARGE) * f)
    end
    if matOK(matOrE) then
        surface.SetMaterial(matOrE)
        surface.SetDrawColor(255, 255, 255, alpha * 0.35 * pul)
        surface.DrawTexturedRect(x, y, ew, eh)
    end
    local tx, ty, tw, th = x + ew + eh * 0.25, y + eh * 0.5 - eh * 0.17, eh * 0.34 * TXT_W / TXT_H, eh * 0.34
    if avecTexte then
        if matOK(matTexte) then
            surface.SetMaterial(matTexte)
            surface.SetDrawColor(255, 255, 255, alpha)
            surface.DrawTexturedRect(tx, ty, tw, th)
        else
            draw.NoTexture()
            H.Texte((cfg.F4.LogoA or "LIBERTY") .. " " .. (cfg.F4.LogoB or "PARIS"), P.Titre, tx, y + (eh - L.Titre) / 2, IVOIRE, alpha)
        end
    end
    draw.NoTexture()
    -- reflet : toutes les 7 s, une bande de lumière traverse l'emblème puis le mot
    if eclatForce and eclatForce > 0 then
        local cycle = (t % 7) / 1.3
        if cycle < 1 then
            local fin = avecTexte and (tx + tw) or (x + ew)
            local larg = eh * 0.9
            local c = (x - larg) + (fin - x + 2 * larg) * easeIO(cycle)
            eclat(panneau, matEclat, x, y, ew, eh, c - larg / 2, larg, eclatForce * alpha / 255)
            if avecTexte then eclat(panneau, matTexteEclat, tx, ty, tw, th, c - larg / 2, larg, eclatForce * alpha / 255) end
        end
    end
    return tx + tw
end
F4.DessinerLogo = dessinerLogo

-- fond d'aperçu (aussi utilisé par le TAB) : base opaque + couleur qui monte du bas
local function Apercu(x, y, w, h, r, c, force)
    H.Boite(x, y, w, h, r, C.Apercu)
    H.Masque(x + 1, y + 1, w - 2, h - 2, max(0, r - 1))
    surface.SetMaterial(matHaut)
    surface.SetDrawColor(c[1], c[2], c[3], force or 70)
    surface.DrawTexturedRect(x, y, w, h)
    draw.NoTexture()
    H.FinMasque()
end
H.Apercu = Apercu

-- dégradé horizontal découpé à l'arrondi
local function Reflet(x, y, w, h, r, c, a)
    H.Masque(x, y, w, h, r)
    surface.SetMaterial(matGauche)
    surface.SetDrawColor(c[1], c[2], c[3], a)
    surface.DrawTexturedRect(x, y, w, h)
    draw.NoTexture()
    H.FinMasque()
end

-- halo : disques concentriques très transparents (lumière douce derrière le personnage)
local function Halo(cx, cy, rayon, c, alpha)
    rayon = rayon * (1 + 0.035 * math.sin(RealTime() * 1.3))
    local a = 5 * (alpha or 1)
    for i = 0, 15 do
        local r = rayon * (1 - i / 17)
        H.Rond(cx, cy, r, c, a)
    end
end

-- majuscules avec accents (string.upper ne gère pas l'UTF-8)
local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["ç"] = "Ç",
    ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ" }
local function MAJ(s)
    s = string.upper(tostring(s or ""))
    for a, b in pairs(ACCENTS) do s = string.gsub(s, a, b) end
    return s
end

-- nom en très grand : une ligne en P.Hero, sinon jusqu'à deux lignes en P.Hero2
local function nomHero(texte, largeur)
    if H.Largeur(texte, P.Hero) <= largeur then return P.Hero, { texte } end
    return P.Hero2, H.Lignes(texte, P.Hero2, largeur, 2)
end
local function hauteurNom(pol, lignes) return #lignes * H.Hauteur(pol) end

-- grand mot en filigrane, coupé avant la colonne de droite
local function motGeant(zone, texte, limiteX, basY, t0)
    local k = prog(t0, 0, 0.8)
    local sx, sy = zone:LocalToScreen(0, 0)
    render.SetScissorRect(sx, sy, sx + limiteX, sy + basY, true)
    H.Texte(texte, P.Geant, S(40) - (1 - k) * S(70) + math.sin(RealTime() * 0.35) * S(6), S(92), IVOIRE, 15 * k)
    render.SetScissorRect(0, 0, 0, 0, false)
end

local function url(cle) local u = cfg.F4[cle] return (isstring(u) and u ~= "") and u or nil end
local function ouvrirURL(u) if not string.find(u, "^https?://") then u = "https://" .. u end gui.OpenURL(u) end

local function boutonVide(parent)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetCursor("hand")
    return b
end

local function salutation()
    local h = tonumber(os.date("%H")) or 12
    return (h >= 18 or h < 5) and "Bonsoir" or "Bonjour"
end

-- heure en jeu et météo (lp_meteo), sinon l'heure réelle
local function heureMeteo()
    local M2 = LPMeteo
    if M2 and M2.Etat and M2.Etat.recu and M2.Heure and M2.Format then
        local ok, h = pcall(M2.Heure, CurTime())
        local nom = M2.NomTemps and M2.NomTemps(M2.Etat.temps) or nil
        if ok and h then return M2.Format(h), nom end
    end
    return os.date("%H:%M"), nil
end

-- bouton principal (ivoire) ou secondaire (contour) ; texte et icône peints à chaque image
local function Bouton(parent, principal, libelle, icone)
    local b = boutonVide(parent)
    b.principal, b.libelle, b.icone = principal, libelle, icone
    b.Paint = function(self, w, h)
        local lab = isfunction(self.libelle) and self.libelle() or self.libelle
        local actif = not self.inactif
        local hv = survolLisse(self, actif and self:IsHovered())
        if self.principal and actif then
            H.Boite(0, 0, w, h, S(14), M(IVOIRE, OR, q(0.28 * hv)))
            -- reflet qui passe toutes les 5 s
            local cycle = ((RealTime() + (self.dephasage or 0)) % 5) / 0.9
            if cycle < 1 then
                local c = -w * 0.3 + w * 1.6 * easeIO(cycle)
                H.Masque(0, 0, w, h, S(14))
                for i = -6, 6 do
                    surface.SetDrawColor(255, 255, 255, 70 * math.exp(-((i / 6) * 2) ^ 2))
                    surface.DrawRect(c + i * S(5), 0, S(5), h)
                end
                H.FinMasque()
            end
            local tw = H.Largeur(lab, P.CTA)
            local total = tw + (self.icone and S(26) or 0)
            H.Texte(lab, P.CTA, (w - total) / 2, (h - L.CTA) / 2, SOMBRE)
            if self.icone then H.Icone(self.icone, (w - total) / 2 + tw + S(17) + S(4) * hv, h / 2, S(15), SOMBRE) end
        else
            H.BoiteBord(0, 0, w, h, S(14), M(CARTE, IVOIRE, q(0.06 * hv)), M(BORD, OR, q(0.6 * hv)))
            H.Texte(H.Couper(lab, P.Bouton, w - S(24)), P.Bouton, w / 2, (h - L.Bouton) / 2, actif and IVOIRE or DOUX, 255, 1)
        end
    end
    b.dephasage = math.random() * 5
    return b
end

-- largeur naturelle d'un bouton
local function largeurBouton(lab, principal, icone)
    return H.Largeur(lab, principal and P.CTA or P.Bouton) + S(principal and 56 or 44) + (icone and S(26) or 0)
end

-- modèle 3D orientable à la souris ; cadrage « personnage » ou « objet »
local function apercuPersonnalise(it)
    if not isstring(it.classe) then return end
    local def = scripted_ents.GetStored(it.classe)
    return def and def.t.DessinerApercuF4
end

local function panneauModele(parent)
    local mp = vgui.Create("DModelPanel", parent)
    mp:SetFOV(26)
    mp.lacet = 25
    mp.LayoutEntity = function(self, ent)
        if self.glisse then
            local x = gui.MousePos()
            self.lacet = self.lacet + (x - (self.dernierX or x)) * 0.6
            self.dernierX = x
            if not input.IsMouseDown(MOUSE_LEFT) then self.glisse = false end
        else
            self.lacet = self.lacet + RealFrameTime() * 10
        end
        ent:SetAngles(Angle(0, self.lacet, 0))
        if self.anime then self:RunAnimation() end
    end
    mp.OnMousePressed = function(self, code)
        if code == MOUSE_LEFT then self.glisse = true self.dernierX = gui.MousePos() end
    end
    mp.Afficher = function(self, modele, objet)
        if not isstring(modele) or modele == "" then self:SetVisible(false) self.actuel = nil return end
        -- Le rendu 3D peut rester opaque même quand le cadre est transparent.
        local attendre = F4.intro and not F4.cadre.fini
        self:SetVisible(not attendre)
        if attendre then F4.intro.modele = self end
        if self.actuel == modele then return end
        self.actuel = modele
        self:SetModel(modele)
        local ent = self.Entity
        if not IsValid(ent) then return end
        local mn, mx = ent:GetModelBounds()
        local w, h = self:GetSize()
        if objet then
            -- objet : vu de trois quarts, tout l'objet dans le cadre
            self.anime = false
            local centre = (mn + mx) * 0.5
            local rayon = math.max(4, (mx - mn):Length() * 0.5)
            local dist = rayon / math.tan(math.rad(self:GetFOV()) / 2) * 1.15
            self:SetLookAt(centre)
            self:SetCamPos(centre + Vector(dist * 0.75, dist * 0.45, dist * 0.45))
        else
            self.anime = true
            local seq = ent:LookupSequence("idle_all_01")
            if seq and seq > 0 then ent:ResetSequence(seq) end
            local haut = math.max(40, mx.z - mn.z)
            local centre = Vector(0, 0, mn.z + haut * 0.5)
            local fovV = math.rad(self:GetFOV()) * math.min(1, h / math.max(1, w))
            local dist = (haut * 0.5) / math.tan(fovV / 2) * 1.12
            self:SetLookAt(centre)
            self:SetCamPos(centre + Vector(dist, 0, haut * 0.04))
        end
    end
    return mp
end

---------------------------------------------------------------- état
local st = { page = "jobs", requete = "", filtre = nil, choix = nil, objet = nil, confirme = nil, achete = nil }
local filtreFavoris = {}

---------------------------------------------------------------- solde bancaire (lp_economie / Blue's ATM, via sv_menu)
F4.banque = nil          -- nil : inconnu · false : pas de banque · nombre : solde
local derniereDemande = -math.huge
local function demanderBanque()
    if RealTime() - derniereDemande < 5 then return end
    derniereDemande = RealTime()
    net.Start("LPHud.Banque")
    net.SendToServer()
end
net.Receive("LPHud.Banque", function()
    if net.ReadBool() then F4.banque = net.ReadDouble() else F4.banque = false end
end)

---------------------------------------------------------------- ouverture
-- La suppression VGUI est différée. Neutraliser le navigateur dès la sortie
-- de l'onglet, même si le document est encore en cours de chargement.
local function libererReglement()
    local site = F4.siteReglement
    F4.siteReglement = nil
    if not IsValid(site) then return end
    site:MouseCapture(false)
    site:KillFocus()
    site:SetKeyboardInputEnabled(false)
    site:SetMouseInputEnabled(false)
    site:SetVisible(false)
    return true
end

function F4.EstOuvert() return IsValid(F4.fond) end
function F4.Fermer()
    libererReglement()
    if IsValid(F4.fond) then F4.fond:Remove() end
    F4.fond = nil
end
function F4.Basculer() if F4.EstOuvert() then F4.Fermer() else F4.Ouvrir() end end

local construirePage

local NAV = {
    { id = "profile", label = "Profil" },
    { id = "jobs", label = "Métiers" },
    { id = "entities", label = "Entités" },
    { id = "shop", label = "Boutique" },
    { id = "rules", label = "Règlement" },
    { id = "workshop", label = "Workshop", url = "WorkshopURL" },     -- 2.3.14 : collection Workshop du serveur (lien Steam)
}

local function allerA(id)
    if LPTuto and LPTuto.etape and id ~= "jobs" then return end
    if id == "workshop" then
        local u = url("WorkshopURL")
        if u then ouvrirURL(u) else H.Notifier("Workshop : lien non configuré.", 0) end
    else
        F4.Page(id)
    end
end

function F4.Ouvrir(page)
    if LPTuto and LPTuto.etape then
        if LPTuto.etape ~= 2 then return end
        page = "profile"
    end
    if F4.EstOuvert() then return end
    st.requete, st.confirme = "", nil
    demanderBanque()

    local W = min(S(cfg.F4.Largeur or 1720), ScrW() - S(60))
    local Ht = min(S(cfg.F4.Hauteur or 928), ScrH() - S(100))
    local ply = LocalPlayer()

    local debutVol, dureeVol = 1.20, 0.90
    local finIntro = debutVol + dureeVol
    local intro
    local function tempsIntro()
        return intro.t0 and RealTime() - intro.t0 or 0
    end
    local fond = vgui.Create("EditablePanel")
    fond:SetSize(ScrW(), ScrH())
    fond:SetAlpha(0)
    fond:AlphaTo(255, 0.18, 0)
    fond:MakePopup()
    fond.OnMousePressed = function()
        if F4.intro then intro.t0 = RealTime() - finIntro - 1 return end
        F4.Fermer()
    end
    fond.OnKeyCodePressed = function(_, code)
        local bind = input.LookupBinding("gm_showspare2")
        if code == KEY_F4 or (bind and code == input.GetKeyCode(bind)) then F4.Fermer() end
    end
    fond.Think = function()
        if input.IsKeyDown(KEY_ESCAPE) then
            if gui.IsGameUIVisible() then gui.HideGameUI() end
            F4.Fermer()
        end
    end
    F4.fond = fond

    local cx, cy = floor((ScrW() - W) / 2), floor((ScrH() - Ht) / 2) - S(8)
    -- intro du logo : à la première ouverture de la session (Config.F4.Intro = "session" | "toujours" | false)
    local modeIntro = cfg.F4.Intro == nil and "session" or cfg.F4.Intro
    F4.intro = nil
    if matOK(matEmbleme) and (modeIntro == "toujours" or (modeIntro == "session" and not F4.introVue)) then
        intro = {}
        F4.intro = intro
        F4.introVue = true
    end
    fond.Paint = function(_, w, h)
        -- Le chargement initial de la page ne doit pas entamer le fondu.
        if intro and not intro.t0 then intro.t0 = RealTime() end
        surface.SetDrawColor(5, 10, 24, 214)
        surface.DrawRect(0, 0, w, h)
        local py = cy + Ht + S(14)
        local heure, temps = heureMeteo()
        H.Texte((cfg.F4.Ville or "Paris") .. "  ·  " .. heure .. (temps and ("  ·  " .. temps) or ""), P.Petit, cx + S(4), py, DOUX)
        H.Texte("F4 ou Échap pour fermer", P.Petit, cx + W - S(4), py, DOUX, 255, 2)
    end

    -- intro : l'emblème naît au centre (halo, or qui s'allume, reflet) puis rejoint l'en-tête
    fond.PaintOver = function(self, w, h)
        if not F4.intro then return end
        local t = tempsIntro()
        if t >= finIntro then F4.intro = nil return end
        if not IsValid(F4.logo) then return end
        local lx, ly = F4.logo:LocalToScreen(F4.logo.embX or 0, F4.logo.embY or 0)
        local gH = min(S(300), h * 0.32)
        local p = math.Clamp((t - 0.12) / 0.70, 0, 1)
        local aIn = p * p * (3 - 2 * p)
        local taille = gH * (0.95 + 0.05 * aIn)
        local gx, gy = (w - EMB_W * taille / EMB_H) / 2, h * 0.5 - gH * 0.12 - taille / 2
        local vol = easeIO((t - debutVol) / dureeVol)
        local eh = Lerp(vol, taille, F4.logo.embH or S(56))
        local x = Lerp(vol, gx, lx)
        local y = Lerp(vol, gy, ly)
        -- voile plus sombre au début
        surface.SetDrawColor(5, 10, 24, 140 * (1 - vol))
        surface.DrawRect(0, 0, w, h)
        dessinerLogo(self, x, y, eh, 255 * aIn, RealTime(), 230 * aIn * (1 - vol), false)
        -- le mot apparaît sous l'emblème puis s'efface quand il rejoint l'en-tête
        local aT = easeIO((t - 0.48) / 0.48) * (1 - easeIO((t - debutVol + 0.18) / 0.36))
        if aT > 0 and matOK(matTexte) then
            local th = gH * 0.13
            local tw = th * TXT_W / TXT_H
            surface.SetMaterial(matTexte)
            surface.SetDrawColor(255, 255, 255, 255 * aT)
            surface.DrawTexturedRect((w - tw) / 2, h * 0.5 + gH * 0.5, tw, th)
            draw.NoTexture()
        end
    end

    local cadre = vgui.Create("EditablePanel", fond)
    cadre:SetSize(W, Ht)
    cadre:SetPos(cx, cy + S(16))
    cadre:SetAlpha(0)
    cadre.t0 = RealTime()
    cadre.Think = function(self)
        if self.fini then return end
        local k = intro and easeIO((tempsIntro() - debutVol) / 0.55) or prog(self.t0, 0, 0.5)
        self:SetAlpha(255 * k)
        self:SetPos(cx, cy + (1 - k) * S(18))
        if k >= 1 then
            self.fini = true
            local mp = intro and intro.modele
            if IsValid(mp) and mp.actuel then
                -- Lancer le glissement quand le logo a quitté le centre.
                if mp.ent then mp.ent.t0 = RealTime() end
                mp:SetVisible(true)
            end
        end
    end
    F4.t0Ouverture = RealTime()
    cadre.OnMousePressed = function() end
    cadre.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(22), MARINE, BORD)
    end
    F4.cadre = cadre

    -- zone des pages (sous l'en-tête dans l'ordre d'affichage : créée d'abord)
    local zone = vgui.Create("EditablePanel", cadre)
    zone:SetPos(1, 1)
    zone:SetSize(W - 2, Ht - 2)
    F4.zone = zone
    F4.dims = { W = W - 2, Ht = Ht - 2 }

    ------------------------------------------------ en-tête : logo (halo qui respire, or qui scintille, reflet)
    local logo = vgui.Create("DPanel", cadre)
    logo:SetMouseInputEnabled(false)
    logo:SetPos(S(10), 0)
    logo:SetSize(S(360), S(92))
    logo.embX, logo.embY, logo.embH = S(20), S(17), S(58)
    logo.Paint = function(self, w, h)
        if F4.intro and tempsIntro() < finIntro then
            -- pendant l'intro, seul le mot est dessiné ici (l'emblème vole vers sa place)
            local k = easeIO((tempsIntro() - finIntro + 0.45) / 0.45)
            if k > 0 and matOK(matTexte) then
                local eh = self.embH
                local th = eh * 0.34
                surface.SetMaterial(matTexte)
                surface.SetDrawColor(255, 255, 255, 255 * k)
                surface.DrawTexturedRect(self.embX + EMB_W * eh / EMB_H + eh * 0.25, self.embY + eh * 0.5 - eh * 0.17, th * TXT_W / TXT_H, th)
                draw.NoTexture()
            end
            return
        end
        dessinerLogo(self, self.embX, self.embY, self.embH, 255, RealTime(), 150, true)
    end
    F4.logo = logo

    ------------------------------------------------ en-tête : sections (pastilles)
    local navH, navPad = S(42), S(5)
    local largeurs, total = {}, navPad * 2
    for i, n in ipairs(NAV) do
        largeurs[i] = H.Largeur(n.label, P.NavActif) + S(36)
        total = total + largeurs[i] + (i > 1 and S(4) or 0)
    end
    local nav = vgui.Create("DPanel", cadre)
    nav:SetSize(total, navH + navPad * 2)
    nav:SetPos(floor((W - total) / 2), S(18))
    local positions = {}
    nav.Paint = function(self, w, h)
        H.BoiteBord(0, 0, w, h, S(16), M(MARINE, CARTE, 0.6), BORD)
        local cible = positions[st.page]
        if cible then
            local k = min(1, FrameTime() * 14)
            self.px = self.px and Lerp(k, self.px, cible[1]) or cible[1]
            self.pw = self.pw and Lerp(k, self.pw, cible[2]) or cible[2]
            H.Boite(self.px, navPad, self.pw, navH, S(12), IVOIRE)
        end
    end
    local nx = navPad
    for i, n in ipairs(NAV) do
        local b = boutonVide(nav)
        b:SetPos(nx, navPad)
        b:SetSize(largeurs[i], navH)
        positions[n.id] = { nx, largeurs[i] }
        b.Paint = function(self, w, h)
            local actif = st.page == n.id
            local hv = survolLisse(self, self:IsHovered() and not actif)
            -- texte sombre seulement quand la pastille est arrivée sous l'onglet
            local sous = actif and nav.px and math.abs(nav.px - positions[n.id][1]) < w * 0.35
            if sous then
                H.Texte(n.label, P.NavActif, w / 2, (h - L.NavActif) / 2, SOMBRE, 255, 1)
            else
                if hv > 0.02 then H.Boite(0, 0, w, h, S(12), M(CARTE, IVOIRE, 0.05), 255 * hv) end
                H.Texte(n.label, P.Nav, w / 2, (h - L.Nav) / 2, M(GRIS, IVOIRE, q(hv)), 255, 1)
            end
        end
        if n.id == "jobs" then F4.ongletMetiers = b end
        b.DoClick = function() allerA(n.id) end
        nx = nx + largeurs[i] + S(4)
    end

    ------------------------------------------------ en-tête : argent, avatar, fermer
    local fermer = boutonVide(cadre)
    local hb = S(46)
    fermer:SetSize(hb, hb)
    fermer:SetPos(W - S(30) - hb, S(21))
    fermer.Paint = function(self, w, h)
        local hv = survolLisse(self, self:IsHovered())
        H.BoiteBord(0, 0, w, h, S(14), M(CARTE, IVOIRE, q(0.06 * hv)), M(BORD, OR, q(hv)))
        H.Icone("cross", w / 2, h / 2, S(16), M(GRIS, IVOIRE, q(hv)))
    end
    fermer.DoClick = function() F4.Fermer() end

    local avatar = boutonVide(cadre)
    avatar:SetSize(hb, hb)
    avatar:SetPos(W - S(30) - hb - S(10) - hb, S(21))
    local av = vgui.Create("AvatarImage", avatar)
    av:SetSize(hb - S(6), hb - S(6))
    av:SetPos(S(3), S(3))
    av:SetPlayer(ply, 64)
    av:SetPaintedManually(true)
    av:SetMouseInputEnabled(false)
    avatar.Paint = function(self, w, h)
        H.Boite(0, 0, w, h, S(14), (self:IsHovered() or st.page == "profile") and IVOIRE or OR)
        H.Masque(S(3), S(3), w - S(6), h - S(6), S(11))
        av:PaintManual()
        H.FinMasque()
    end
    avatar.DoClick = function() F4.Page("profile") end

    local bourse = vgui.Create("DPanel", cadre)
    bourse:SetMouseInputEnabled(false)
    bourse.Paint = function(self, w, h)
        H.BoiteBord(0, 0, w, h, S(14), M(MARINE, CARTE, 0.6), BORD)
        H.Icone("wallet", S(18) + S(8), h / 2, S(15), GRIS)
        local x = S(18) + S(16) + S(10)
        local aw = H.Texte(self.argent or "", P.Argent, x, (h - L.Argent) / 2, IVOIRE)
        if self.banque and self.banque ~= "" then
            x = x + aw + S(12)
            H.Rect(x, (h - S(18)) / 2, 1, S(18), BORD)
            H.Texte(self.banque, P.Petit, x + S(12), (h - L.Petit) / 2, GRIS)
        end
    end
    local function placerBourse()
        bourse.argent = H.Argent(D.Money(ply))
        bourse.banque = (F4.banque == nil and "Banque …") or (F4.banque == false and "") or ("Banque " .. H.Argent(F4.banque))
        local w = S(18) + S(16) + S(10) + H.Largeur(bourse.argent, P.Argent) + S(18)
        if bourse.banque ~= "" then w = w + S(24) + H.Largeur(bourse.banque, P.Petit) end
        bourse:SetSize(w, hb)
        bourse:SetPos(W - S(30) - hb - S(10) - hb - S(10) - w, S(21))
    end
    placerBourse()
    bourse.Think = function(self)
        if (self.prochain or 0) < RealTime() then self.prochain = RealTime() + 1 placerBourse() end
    end

    F4.Page(page or st.page or "jobs", true)
end

---------------------------------------------------------------- disposition commune des pages
local function dispo()
    local d = F4.dims
    local W, Ht = d.W, d.Ht
    local l = {}
    l.W, l.Ht = W, Ht
    l.bandeH = S(172)
    l.bandeY = Ht - S(26) - l.bandeH
    l.haut = S(98)                                    -- sous l'en-tête
    l.colW = min(S(640), floor(W * 0.37))
    l.colX = W - S(32) - l.colW
    l.colY = S(108)
    l.colH = l.bandeY - S(20) - l.colY
    l.texteX = S(56)
    l.texteW = min(S(470), floor((l.colX - S(56)) * 0.5))
    l.modX = l.texteX + l.texteW
    l.modW = l.colX - S(16) - l.modX
    l.modY = S(104)
    l.modH = l.bandeY - S(4) - l.modY
    return l
end

function F4.Page(page, forcer)
    if LPTuto and LPTuto.etape and not forcer and page ~= "jobs" then return end
    F4.pageActive = page
    if not IsValid(F4.zone) then return end
    if page == st.page and not forcer then return end
    if page ~= st.page then st.filtre = nil end
    st.page, st.confirme = page, nil
    st.requete = ""
    construirePage()
end

-- barre de défilement fine
local function styliserDefilement(scroll)
    local vb = scroll:GetVBar()
    vb:SetWide(S(8))
    vb:SetHideButtons(true)
    vb.Paint = function() end
    vb.btnGrip.Paint = H.Poignee
end

---------------------------------------------------------------- bande du bas : personnage + raccourcis
local RACCOURCIS = {
    { id = "jobs", l1 = "Métiers", l2 = "Changer de métier" },
    { id = "entities", l1 = "Équipement", l2 = "Entités du métier" },
    { id = "profile", l1 = "Profil", l2 = "Ton personnage" },
    { id = "shop", l1 = "Boutique", l2 = "Avantages VIP", or_ = true },
}
local function bande(zone, l)
    local ply = LocalPlayer()
    local p = vgui.Create("DPanel", zone)
    p:SetPos(S(32), l.bandeY)
    p:SetSize(l.W - S(64), l.bandeH)
    local gauche = S(300)
    local A = cfg.F4.Aide or {}
    p.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(18), M(MARINE, CARTE, 0.55), BORD)
        local x, y = S(26), S(22)
        H.Texte("TON PERSONNAGE", P.Mini, x, y, DOUX)
        H.Texte(H.Couper(ply:Nick(), P.BandeNom, gauche - S(30)), P.BandeNom, x, y + L.Mini + S(6), IVOIRE)
        local metier = tostring(H.DV(ply, "job", team.GetName(ply:Team())))
        H.Texte(H.Couper(metier .. " · " .. H.Duree(H.TempsJeu(ply)) .. " de jeu", P.BandeSous, gauche - S(30)), P.BandeSous, x, y + L.Mini + S(6) + L.BandeNom + S(4), GRIS)
        if A.commande then
            H.Texte(H.Couper(A.commande, P.BandeSous, gauche - S(30)), P.BandeSous, x, h - S(22) - L.BandeSous, OR)
        end
        H.Rect(gauche, S(20), 1, h - S(40), BORD)
    end
    animerEntree(p, 0.24, S(22))
    local liste = {}
    for _, r in ipairs(RACCOURCIS) do if r.id ~= st.page and #liste < 3 then liste[#liste + 1] = r end end
    local gap = S(14)
    local tx = gauche + S(22)
    local tw = (p:GetWide() - tx - S(22) - gap * (#liste - 1)) / #liste
    for i, r in ipairs(liste) do
        local b = boutonVide(p)
        b:SetPos(tx + (i - 1) * (tw + gap), S(22))
        b:SetSize(tw, l.bandeH - S(44))
        b.Paint = function(self, w, h)
            local hv = survolLisse(self, self:IsHovered())
            if r.or_ then
                H.BoiteBord(0, 0, w, h, S(16), M(CARTE, OR, q(0.14 + 0.1 * hv)), M(BORD, OR, q(0.5 + 0.4 * hv)))
                Reflet(0, 0, w, h, S(16), OR, 26 + 20 * hv)
            else
                H.BoiteBord(0, 0, w, h, S(16), M(CARTE, IVOIRE, q(0.05 * hv)), M(BORD, OR, q(0.6 * hv)))
            end
            H.Texte(r.l1, P.Petit, S(20), S(18), r.or_ and OR or DOUX)
            H.Texte(H.Couper(r.l2, P.Racc, w - S(60)), P.Racc, S(20), h - S(20) - L.Racc, IVOIRE)
            H.Icone("right", w - S(26) + S(5) * hv, h - S(20) - L.Racc / 2, S(16), M(DOUX, IVOIRE, q(hv)))
        end
        b.DoClick = function() allerA(r.id) end
    end
end

---------------------------------------------------------------- colonne de droite : titre, recherche, filtres, grille
-- fnSecs(requete) : sections filtrées par la recherche
local function colonne(zone, l, titre, fnSecs, carte, carteH, colonnes, avecFavoris)
    local col = vgui.Create("EditablePanel", zone)
    col:SetPos(l.colX, l.colY)
    col:SetSize(l.colW, l.colH)
    local enteteH = S(42)
    col.Paint = function() H.Texte(titre, P.Titre, 0, (enteteH - L.Titre) / 2, IVOIRE) end
    animerEntree(col, 0.1, 0, S(26), 0.5)

    -- recherche
    local champ = vgui.Create("DPanel", col)
    local cw = min(S(250), floor(l.colW * 0.42))
    champ:SetSize(cw, enteteH)
    champ:SetPos(l.colW - cw, 0)
    local saisie = vgui.Create("DTextEntry", champ)
    saisie:SetPos(S(36), S(4))
    saisie:SetSize(cw - S(70), enteteH - S(8))
    saisie:SetFont(P.Petit)
    saisie:SetDrawLanguageID(false)
    saisie:SetUpdateOnType(true)
    saisie:SetText(st.requete or "")
    local cT, cS, cC = Color(IVOIRE[1], IVOIRE[2], IVOIRE[3]), Color(OR[1], OR[2], OR[3], 110), Color(IVOIRE[1], IVOIRE[2], IVOIRE[3])
    saisie.Paint = function(self) self:DrawTextEntryText(cT, cS, cC) end
    saisie.OnKeyCodeTyped = function(_, code) if code == KEY_F4 then F4.Fermer() return true end end
    champ.Paint = function(_, w, h)
        local actif = saisie:HasFocus()
        H.BoiteBord(0, 0, w, h, S(13), M(MARINE, CARTE, 0.6), actif and OR or BORD)
        H.Icone("search", S(14) + S(6), h / 2, S(14), actif and IVOIRE or DOUX)
        if saisie:GetValue() == "" and not actif then H.Texte("Rechercher", P.Petit, S(36), (h - L.Petit) / 2, DOUX) end
    end
    champ.OnMousePressed = function() saisie:RequestFocus() end

    local effacer = boutonVide(champ)
    effacer:SetSize(S(32), enteteH)
    effacer:SetPos(cw - S(34), 0)
    effacer:SetTooltip("Effacer la recherche")
    effacer.Paint = function(self, w, h)
        H.Icone("cross", w / 2, h / 2, S(14), self:IsHovered() and OR or GRIS)
    end
    local function reinitialiser(tout)
        if tout then st.filtre = nil end
        st.requete = ""
        saisie:SetText("")
        col.remplir()
        saisie:RequestFocus()
    end
    effacer.DoClick = function() reinitialiser(false) end

    -- pastilles de catégories (Tous + chaque catégorie), sur une ou deux lignes
    local secsTout = fnSecs("")
    local pastilles = vgui.Create("DPanel", col)
    pastilles.Paint = function() end
    pastilles:SetPos(0, enteteH + S(14))
    local ph = S(34)
    local scroll = vgui.Create("DScrollPanel", col)
    styliserDefilement(scroll)
    function col.actualiserPastilles()
        pastilles:Clear()
        local items = { { titre = nil, label = "Tous", n = 0 } }
        local fav = { titre = filtreFavoris, label = "Favoris", n = 0 }
        if avecFavoris then items[#items + 1] = fav end
        for _, s in ipairs(secsTout) do
            items[1].n = items[1].n + #s.items
            items[#items + 1] = { titre = s.title, label = s.title, n = #s.items, color = s.color }
            if avecFavoris then
                for _, it in ipairs(s.items) do
                    if D.JobIsFavorite(it.data) then fav.n = fav.n + 1 end
                end
            end
        end
        local x, y = 0, 0
        for _, it in ipairs(items) do
            local w = H.Largeur(it.label, P.FiltreA) + H.Largeur(tostring(it.n), P.Filtre) + S(36)
            if x > 0 and x + w > l.colW then x, y = 0, y + ph + S(8) end
            local b = boutonVide(pastilles)
            b:SetPos(x, y)
            b:SetSize(w, ph)
            b.Paint = function(self, bw, bh)
                local actif = st.filtre == it.titre
                local ac = survolLisse(self, actif, 16)                -- remplissage ivoire qui monte
                local hv = (self.hvS or 0)
                self.hvS = Lerp(min(1, FrameTime() * 12), hv, (self:IsHovered() and not actif) and 1 or 0)
                H.BoiteBord(0, 0, bw, bh, bh / 2, M(MARINE, CARTE, q(0.8 * self.hvS)), M(BORD, OR, q(0.5 * self.hvS)))
                if ac > 0.02 then H.Boite(0, 0, bw, bh, bh / 2, IVOIRE, 255 * ac) end
                local lw = H.Texte(it.label, ac > 0.5 and P.FiltreA or P.Filtre, S(14), (bh - L.Filtre) / 2, M(M(GRIS, IVOIRE, q(self.hvS)), SOMBRE, q(ac)))
                H.Texte(tostring(it.n), P.Filtre, S(14) + lw + S(8), (bh - L.Filtre) / 2, M(GRIS, SOMBRE, q(ac)))
            end
            b.DoClick = function() st.filtre = it.titre col.remplir() end
            x = x + w + S(8)
        end
        pastilles:SetSize(l.colW, y + ph)
        local gy = enteteH + S(14) + y + ph + S(16)
        scroll:SetPos(0, gy)
        scroll:SetSize(l.colW, l.colH - gy)
    end
    col.actualiserPastilles()

    -- grille
    local premiereFois = true
    function col.remplir()
        scroll:Clear()
        scroll:GetVBar():SetScroll(0)
        effacer:SetVisible(st.requete ~= "")
        local secs = fnSecs(st.requete or "")
        local gap = S(12)
        local largeur = l.colW - S(14)
        local cartW = floor((largeur - gap * (colonnes - 1)) / colonnes)
        local n, liste = 0, {}
        local favorisActifs = avecFavoris and st.filtre == filtreFavoris
        for _, s in ipairs(secs) do
            if st.filtre == nil or st.filtre == s.title or favorisActifs then
                for _, it in ipairs(s.items) do
                    if not favorisActifs or D.JobIsFavorite(it.data) then
                        it.sec = s
                        liste[#liste + 1] = it
                    end
                end
            end
        end
        for i, it in ipairs(liste) do
            local c = (i - 1) % colonnes
            local r = floor((i - 1) / colonnes)
            local b = carte(scroll, it, c * (cartW + gap), r * (carteH + gap), cartW, carteH)
            if i == 1 and it.kind == "job" then F4.premiereFiche = b end
            if b then animerEntree(b, (premiereFois and 0.16 or 0) + min(i, 14) * 0.035, S(16), 0, 0.4) end
            n = n + 1
        end
        col.liste = liste
        if n == 0 then
            local vide = vgui.Create("DPanel", scroll)
            local filtre = st.requete ~= "" or st.filtre ~= nil
            local msg = filtre and "Aucun résultat" or "Rien à afficher pour ton métier."
            if favorisActifs and st.requete == "" then msg = "Aucun métier en favori." end
            vide:SetSize(largeur, S(144))
            vide.Paint = function(_, w)
                H.Icone("search", w / 2, S(28), S(22), GRIS)
                H.Texte(msg, P.Desc, w / 2, S(50), IVOIRE, 255, 1)
            end
            if filtre then
                local reset = boutonVide(vide)
                reset:SetSize(S(164), S(38))
                reset:SetPos((largeur - S(164)) / 2, S(84))
                reset.Paint = function(self, w, h)
                    H.Boite(0, 0, w, h, S(10), self:IsHovered() and IVOIRE or OR)
                    H.Texte("Tout afficher", P.Bouton, w / 2, (h - L.Bouton) / 2, MARINE, 255, 1)
                end
                reset.DoClick = function() reinitialiser(true) end
            end
        end
        premiereFois = false
        local fin = vgui.Create("DPanel", scroll)
        fin:SetPos(0, ceil(n / colonnes) * (carteH + gap))
        fin:SetSize(1, S(10))
        fin.Paint = function() end
        return liste
    end
    saisie.OnValueChange = function(_, v)
        local terme = string.lower(string.sub(v or "", 1, 40))
        if terme == st.requete then return end
        st.requete = terme
        col.remplir()
    end
    col.liste = col.remplir()
    return col
end

-- pastille d'état sur une carte (« Sélectionné », « Actuel », « VIP »…)
local function Badge(texte, x, y, fond, couleur)
    local w = H.Largeur(texte, P.Badge) + S(14)
    local h = L.Badge + S(8)
    H.Boite(x - w, y, w, h, h / 2, fond)
    H.Texte(texte, P.Badge, x - w / 2, y + S(4), couleur, 255, 1)
    return w
end

---------------------------------------------------------------- page Métiers
local function libelleMetier()
    local it = st.choix
    if not it then return "", false end
    if it.current then return "Métier actuel", false end
    if it.disabled then return it.reason or "Indisponible", false end
    if D.JobAccess(it.data) == "Vote" then return "Lancer un vote", true end
    return "Prendre le poste", true
end

local function pageMetiers(zone, l)
    local hero = {}
    local col
    local avecFavoris = not (LPTuto and LPTuto.etape)
    local mp = panneauModele(zone)
    mp:SetPos(l.modX, l.modY)
    mp:SetSize(l.modW, l.modH)

    local cta = Bouton(zone, true, function() return (libelleMetier()) end, "arrow")
    local tenue = Bouton(zone, false, function()
        local n = #(hero.modeles or {})
        return "Tenue " .. (hero.idx or 1) .. " / " .. n
    end)
    cta.DoClick = function()
        if LPTuto and LPTuto.etape then return end
        local _, ok = libelleMetier()
        if ok and st.choix then D.BecomeJob(st.choix.data) F4.Fermer() end
    end
    tenue.DoClick = function()
        if LPTuto and LPTuto.etape then return end
        local n = #(hero.modeles or {})
        if n < 2 or not st.choix then return end
        hero.idx = hero.idx % n + 1
        local m = hero.modeles[hero.idx]
        D.SetPreferredModel(st.choix.data, m)
        mp:Afficher(m)
    end

    -- mise en page du texte (recalculée à chaque choix)
    local function preparer()
        local it = st.choix
        if not it then return end
        local job = it.data
        hero.cPrec = hero.c or it.sec.color
        hero.c = it.sec.color
        hero.t0 = RealTime()
        hero.modeles = D.JobModels(job)
        hero.idx = D.PreferredModelIndex(job)
        mp:Afficher(hero.modeles[hero.idx])
        hero.nomP, hero.nom = nomHero(job.name or "", l.texteW)
        hero.desc = H.Lignes(string.Trim(tostring(job.description or "")), P.Desc, l.texteW - S(10), 3)
        local armes = {}
        for _, w in ipairs(job.weapons or {}) do
            local n = D.WeaponName(w)
            if n and n ~= "" then armes[#armes + 1] = n end
        end
        hero.armes = armes
        local maxp = tonumber(job.max) or 0
        local n = team.NumPlayers(job.team)
        hero.stats = {
            { "Salaire", H.Argent(job.salary or 0) },
            { maxp > 0 and "Places" or "En poste", maxp > 0 and (n .. "/" .. maxp) or tostring(n) },
            { "Accès", D.JobAccess(job) },
        }
        -- hauteur du bloc pour le centrer verticalement
        local hN = hauteurNom(hero.nomP, hero.nom)
        local bloc = L.Cat + S(14) + hN + S(14) + #hero.desc * (L.Desc + S(6)) + S(14) + L.StatL + S(4) + L.StatV
            + (#armes > 0 and (S(20) + S(30)) or 0) + S(28) + S(54)
        hero.y = max(l.haut + S(20), floor(l.haut + (l.bandeY - l.haut - bloc) / 2))
        hero.boutonsY = hero.y + bloc - S(54)
        local lab = libelleMetier()
        local w1 = max(S(200), largeurBouton(lab, true, "arrow"))
        cta:SetPos(l.texteX, hero.boutonsY)
        cta:SetSize(w1, S(54))
        cta.inactif = not select(2, libelleMetier())
        tenue:SetVisible(#hero.modeles > 1)
        tenue:SetPos(l.texteX + w1 + S(12), hero.boutonsY)
        tenue:SetSize(largeurBouton("Tenue 10 / 10", false), S(54))
        animerEntree(cta, 0.24, S(14))
        animerEntree(tenue, 0.3, S(14))
        mp:SetPos(l.modX, l.modY)
        animerEntree(mp, 0, 0, S(46), 0.55, true)
    end

    zone.Paint = function(_, w, h)
        local it = st.choix
        if not it then
            H.Texte("Aucun métier disponible.", P.Desc, l.texteX, l.haut + S(60), GRIS)
            return
        end
        local job, c = it.data, it.sec.color
        -- chaque élément du texte arrive l'un après l'autre (fondu + montée)
        local function k(i) return prog(hero.t0, 0.045 * i, 0.5) end
        local cHalo = H.Melange(hero.cPrec or c, c, prog(hero.t0, 0, 0.7))
        Halo(l.modX + l.modW / 2, l.modY + l.modH * 0.55, min(l.modW, l.modH) * 0.62, cHalo, prog(F4.t0Page, 0.05, 0.8))
        motGeant(zone, MAJ(job.name or ""), l.colX - S(24), l.bandeY, hero.t0)
        local y = hero.y
        local k1 = k(0)
        H.Rond(l.texteX + S(4), y + L.Cat / 2 + (1 - k1) * S(18), S(4), c, 255 * k1)
        H.Texte(MAJ(it.sec.title or ""), P.Cat, l.texteX + S(18), y + (1 - k1) * S(18), M(c, IVOIRE, 0.45), 255 * k1)
        y = y + L.Cat + S(14)
        local k2 = k(1)
        for _, li in ipairs(hero.nom) do H.Texte(li, hero.nomP, l.texteX - S(2), y + (1 - k2) * S(22), IVOIRE, 255 * k2) y = y + H.Hauteur(hero.nomP) end
        y = y + S(14)
        local k3 = k(2)
        for _, ligne in ipairs(hero.desc) do H.Texte(ligne, P.Desc, l.texteX, y + (1 - k3) * S(18), GRIS, 255 * k3) y = y + L.Desc + S(6) end
        y = y + S(14)
        local sx = l.texteX
        for i, s in ipairs(hero.stats) do
            local ks = k(2 + i)
            local dy = (1 - ks) * S(16)
            H.Texte(s[1], P.StatL, sx, y + dy, DOUX, 255 * ks)
            local vw = H.Texte(s[2], P.StatV, sx, y + L.StatL + S(4) + dy, IVOIRE, 255 * ks)
            sx = sx + max(vw, H.Largeur(s[1], P.StatL)) + S(30)
        end
        y = y + L.StatL + S(4) + L.StatV
        if #hero.armes > 0 then
            y = y + S(20)
            local kp = k(5)
            y = y + (1 - kp) * S(14)
            surface.SetAlphaMultiplier(kp)
            local px = l.texteX
            for i, a in ipairs(hero.armes) do
                local pw = H.Largeur(a, P.Puce) + S(24)
                if px + pw > l.texteX + l.texteW then
                    local reste = "+" .. (#hero.armes - i + 1)
                    local rw = H.Largeur(reste, P.Puce) + S(24)
                    H.Boite(px, y, rw, S(30), S(15), CARTE)
                    H.Texte(reste, P.Puce, px + rw / 2, y + (S(30) - L.Puce) / 2, GRIS, 255, 1)
                    break
                end
                H.Boite(px, y, pw, S(30), S(15), CARTE)
                H.Texte(a, P.Puce, px + S(12), y + (S(30) - L.Puce) / 2, M(IVOIRE, GRIS, 0.3))
                px = px + pw + S(8)
            end
            surface.SetAlphaMultiplier(1)
        end
        if mp:IsVisible() then
            H.Texte("Glisser pour tourner", P.Mini, l.modX + l.modW / 2, l.bandeY - S(24), DOUX, 255, 1)
        end
    end

    local function carte(parent, it, x, y, w, h)
        local b = boutonVide(parent)
        b:SetPos(x, y)
        b:SetSize(w, h)
        local etoile
        if avecFavoris and D.JobCanFavorite(it.data) then
            etoile = boutonVide(b)
            etoile:SetSize(S(28), S(28))
            etoile:SetPos(w - S(38), h - S(38))
            local function actualiserInfobulle()
                etoile:SetTooltip(D.JobIsFavorite(it.data) and "Retirer des favoris" or "Ajouter aux favoris")
            end
            actualiserInfobulle()
            etoile.Paint = function(self, ew, eh)
                local actif = D.JobIsFavorite(it.data)
                if self:IsHovered() then H.Boite(0, 0, ew, eh, S(8), M(CARTE, OR, 0.18)) end
                H.Icone("star", ew / 2, eh / 2, S(18), actif and OR or (self:IsHovered() and IVOIRE or DOUX))
            end
            etoile.DoClick = function()
                D.ToggleJobFavorite(it.data)
                actualiserInfobulle()
                col.actualiserPastilles()
                if st.filtre == filtreFavoris then col.remplir() end
            end
        end
        b.Paint = function(self, pw, ph)
            if (self.prochain or 0) < RealTime() then
                self.prochain = RealTime() + 1
                local ok, raison, sorte = D.JobStatus(it.data, LocalPlayer())
                it.current = sorte == "current"
                it.disabled = (not ok) and sorte ~= "current"
                it.reason = raison
            end
            local choisi = st.choix and st.choix.id == it.id
            local c = it.sec.color
            local hv = survolLisse(self, self:IsHovered() and not choisi)
            local ch = (self.ch or 0)
            self.ch = Lerp(min(1, FrameTime() * 10), ch, choisi and 1 or 0)
            local fondC = M(M(CARTE, IVOIRE, q(0.045 * hv)), M(CARTE, c, 0.22), q(self.ch))
            -- liseré or qui respire doucement quand la carte est choisie
            local orVif = M(OR, IVOIRE, q(0.18 + 0.18 * math.sin(RealTime() * 2.4)))
            local bordC = M(M(BORD, OR, q(0.5 * hv)), orVif, q(self.ch))
            H.BoiteBord(0, 0, pw, ph, S(16), fondC, bordC)
            if self.ch > 0.02 then Reflet(1, 1, pw - 2, ph - 2, S(15), c, 40 * self.ch) end
            local a = it.disabled and 120 or 255
            local droite = pw - S(16)
            if choisi then droite = droite - Badge("Sélectionné", pw - S(16), S(16), M(CARTE, OR, 0.25), OR) - S(6)
            elseif it.current then droite = droite - Badge("Actuel", pw - S(16), S(16), IVOIRE, SOMBRE) - S(6)
            elseif it.badge and it.badge ~= "ACTUEL" then droite = droite - Badge(it.badge, pw - S(16), S(16), OR, SOMBRE) - S(6)
            elseif it.disabled then H.Icone("lock", pw - S(16) - S(7), S(16) + S(9), S(14), DOUX) droite = droite - S(22)
            elseif D.JobAccess(it.data) == "Vote" then droite = droite - Badge("Vote", pw - S(16), S(16), M(CARTE, IVOIRE, 0.1), IVOIRE) - S(6) end
            H.Rond(S(16) + S(3.5), S(18) + L.CarteNom / 2, S(3.5), c, a)
            H.Texte(H.Couper(it.name, P.CarteNom, droite - S(30)), P.CarteNom, S(28), S(18), IVOIRE, a)
            local maxp = tonumber(it.data.max) or 0
            local n = team.NumPlayers(it.data.team)
            H.Texte(H.Argent(it.data.salary or 0) .. " / paie", P.CarteMeta, S(16), ph - S(16) - L.CarteMeta, GRIS, a)
            H.Texte(maxp > 0 and (n .. " / " .. maxp) or (n .. " en poste"), P.CarteMeta, pw - (etoile and S(44) or S(16)), ph - S(16) - L.CarteMeta, GRIS, a, 2)
        end
        b.DoClick = function()
            hook.Run("LPHud_FicheMetier", it)
            if st.choix and st.choix.id == it.id then return end
            st.choix = it
            preparer()
        end
        return b
    end

    col = colonne(zone, l, "Choisis ton métier", function(q) return D.Jobs(LocalPlayer(), q) end, carte, S(104), 2, avecFavoris)
    -- choix initial : le métier gardé, sinon l'actuel, sinon le premier
    local garde, actuel
    for _, it in ipairs(col.liste or {}) do
        if st.choix and it.id == st.choix.id then garde = it end
        if it.current then actuel = it end
    end
    if not garde and not actuel then
        for _, s in ipairs(D.Jobs(LocalPlayer(), "")) do
            for _, it in ipairs(s.items) do it.sec = s if it.current then actuel = it end end
        end
    end
    if F4.metierGuide then
        for _, sec in ipairs(D.Jobs(LocalPlayer(), "")) do
            for _, it in ipairs(sec.items) do
                if it.name == F4.metierGuide then it.sec = sec garde = it end
            end
        end
        F4.metierGuide = nil
    end
    st.choix = garde or actuel or (col.liste and col.liste[1])
    if st.choix then preparer() else cta:SetVisible(false) tenue:SetVisible(false) end
    bande(zone, l)
end

---------------------------------------------------------------- pages Entités / Armement
local function pageObjets(zone, l, armes)
    local mp = panneauModele(zone)
    mp:SetPos(l.modX, l.modY + S(40))
    mp:SetSize(l.modW, l.modH - S(80))
    local hero = {}

    local function libelleAchat()
        local it = st.objet
        if not it then return "", false end
        if st.achete and st.achete.id == it.id and RealTime() - st.achete.t < 1.4 then return "Acheté", false end
        if it.disabled then return it.reason or "Indisponible", false end
        if st.confirme and st.confirme.id == it.id and RealTime() - st.confirme.t < 3 then return "Confirmer l'achat", true end
        return "Acheter · " .. it.line1, true
    end
    local cta = Bouton(zone, true, function() return (libelleAchat()) end, "bag")
    cta.Think = function(self) self.inactif = not select(2, libelleAchat()) end
    cta.DoClick = function()
        local it = st.objet
        if not it then return end
        if it.disabled then H.Notifier(it.name .. " : " .. (it.reason or "indisponible"), 1) return end
        if not D.CanAfford(LocalPlayer(), it.price or 0) then H.Notifier("Fonds insuffisants : " .. it.name .. " coûte " .. it.line1 .. ".", 1) return end
        if st.confirme and st.confirme.id == it.id and RealTime() - st.confirme.t < 3 then
            it.action()
            st.confirme = nil
            st.achete = { id = it.id, t = RealTime() }
        else
            st.confirme = { id = it.id, t = RealTime() }
        end
    end

    local function preparer()
        local it = st.objet
        hero.t0 = RealTime()
        if not it then cta:SetVisible(false) mp:Afficher(nil) return end
        hero.cPrec = hero.c or it.sec.color
        hero.c = it.sec.color
        cta:SetVisible(true)
        mp.PreDrawModel = apercuPersonnalise(it) or function() return true end
        mp:Afficher(it.model, true)
        hero.nomP, hero.nom = nomHero(it.name, l.texteW)
        hero.stats = { { "Prix", it.line1 } }
        if it.line2 and it.line2 ~= "" then
            local l2 = it.line2
            if string.sub(l2, 1, 4) == "max " then hero.stats[#hero.stats + 1] = { "Maximum", string.sub(l2, 5) }
            else hero.stats[#hero.stats + 1] = { "Vente", l2 } end
        end
        local bloc = L.Cat + S(14) + hauteurNom(hero.nomP, hero.nom) + S(18) + L.StatL + S(4) + L.StatV + S(30) + S(54)
        hero.y = max(l.haut + S(20), floor(l.haut + (l.bandeY - l.haut - bloc) / 2))
        cta:SetPos(l.texteX, hero.y + bloc - S(54))
        cta:SetSize(max(S(240), largeurBouton("Confirmer l'achat", true, "bag")), S(54))
        animerEntree(cta, 0.2, S(14))
        mp:SetPos(l.modX, l.modY + S(40))
        animerEntree(mp, 0, S(10), S(40), 0.55, true)
    end

    zone.Paint = function(_, w, h)
        local it = st.objet
        motGeant(zone, MAJ(cfg.F4.Pages[st.page] or ""), l.colX - S(24), l.bandeY, F4.t0Page)
        if not it then
            local y = l.haut + S(110)
            H.Texte(cfg.F4.Pages[st.page] or "", P.Hero, l.texteX - S(2), y, IVOIRE, 255 * prog(F4.t0Page, 0.05, 0.5))
            local sous = (cfg.F4.SousTitres or {})[st.page] or ""
            for _, ligne in ipairs(H.Lignes(sous, P.Desc, l.texteW)) do
                y = y + S(8) H.Texte(ligne, P.Desc, l.texteX, y + H.Hauteur(P.Hero), GRIS) y = y + L.Desc
            end
            return
        end
        local c = it.sec.color
        local function k(i) return prog(hero.t0, 0.05 * i, 0.5) end
        Halo(l.modX + l.modW / 2, l.modY + l.modH * 0.5, min(l.modW, l.modH) * 0.55, H.Melange(hero.cPrec or c, c, prog(hero.t0, 0, 0.7)), prog(F4.t0Page, 0.05, 0.8))
        local y = hero.y
        local k1, k2 = k(0), k(1)
        H.Rond(l.texteX + S(4), y + L.Cat / 2 + (1 - k1) * S(18), S(4), c, 255 * k1)
        H.Texte(MAJ(it.sec.title or ""), P.Cat, l.texteX + S(18), y + (1 - k1) * S(18), M(c, IVOIRE, 0.45), 255 * k1)
        y = y + L.Cat + S(14)
        for _, li in ipairs(hero.nom) do H.Texte(li, hero.nomP, l.texteX - S(2), y + (1 - k2) * S(22), IVOIRE, 255 * k2) y = y + H.Hauteur(hero.nomP) end
        y = y + S(18)
        local sx = l.texteX
        for i, s in ipairs(hero.stats) do
            local ks = k(1 + i)
            H.Texte(s[1], P.StatL, sx, y + (1 - ks) * S(16), DOUX, 255 * ks)
            local vw = H.Texte(s[2], P.StatV, sx, y + L.StatL + S(4) + (1 - ks) * S(16), IVOIRE, 255 * ks)
            sx = sx + max(vw, H.Largeur(s[1], P.StatL)) + S(30)
        end
        if it.disabled and it.reason then H.Texte(it.reason, P.Desc, l.texteX, y + L.StatL + S(4) + L.StatV + S(8), C.Faim) end
    end

    local function carte(parent, it, x, y, w, h)
        local b = boutonVide(parent)
        b:SetPos(x, y)
        b:SetSize(w, h)
        local ic = h - S(24)
        if isstring(it.model) and it.model ~= "" then
            local dessin = apercuPersonnalise(it)
            local mi = dessin and panneauModele(b) or vgui.Create("ModelImage", b)
            mi:SetSize(ic, ic)
            mi:SetPos(S(12), S(12))
            if dessin then
                mi.PreDrawModel = dessin
                mi:SetModel(it.model)
                mi:SetLookAt(vector_origin)
                mi:SetCamPos(Vector(36, 24, 24))
            else
                mi:SetModel(it.model)
            end
            mi:SetMouseInputEnabled(false)
            b.icone = mi
        end
        b.Paint = function(self, pw, ph)
            local choisi = st.objet and st.objet.id == it.id
            local c = it.sec.color
            local hv = survolLisse(self, self:IsHovered() and not choisi)
            self.ch = Lerp(min(1, FrameTime() * 10), self.ch or 0, choisi and 1 or 0)
            local orVif = M(OR, IVOIRE, q(0.18 + 0.18 * math.sin(RealTime() * 2.4)))
            H.BoiteBord(0, 0, pw, ph, S(16), M(M(CARTE, IVOIRE, q(0.045 * hv)), M(CARTE, c, 0.22), q(self.ch)), M(M(BORD, OR, q(0.5 * hv)), orVif, q(self.ch)))
            Apercu(S(12), S(12), ic, ic, S(12), c, 60)
            if IsValid(self.icone) then self.icone:SetAlpha(it.disabled and 110 or 255) end
            local tx = S(12) + ic + S(14)
            local a = it.disabled and 120 or 255
            H.Texte(H.Couper(it.name, P.CarteNom, pw - tx - S(14)), P.CarteNom, tx, S(18), IVOIRE, a)
            H.Texte(it.line1, P.CarteMeta, tx, ph - S(16) - L.CarteMeta, choisi and OR or GRIS, a)
            if it.line2 and it.line2 ~= "" then H.Texte(it.line2, P.CarteMeta, pw - S(16), ph - S(16) - L.CarteMeta, DOUX, a, 2) end
        end
        b.DoClick = function()
            if st.objet and st.objet.id == it.id then return end
            st.objet = it
            st.confirme = nil
            preparer()
        end
        return b
    end

    local fn = armes and function(q) return D.Weapons(LocalPlayer(), q) end or function(q) return D.Entities(LocalPlayer(), q) end
    local col = colonne(zone, l, armes and "Armurerie" or "Équipement", fn, carte, S(92), 2)
    local garde
    for _, it in ipairs(col.liste or {}) do if st.objet and it.id == st.objet.id then garde = it end end
    st.objet = garde or (col.liste and col.liste[1]) or nil
    preparer()
    bande(zone, l)
end

---------------------------------------------------------------- page Profil
local function pageProfil(zone, l)
    local ply = LocalPlayer()
    local mp = panneauModele(zone)
    mp:SetPos(l.modX, l.modY)
    mp:SetSize(l.modW, l.modH)
    mp:Afficher(ply:GetModel())

    local metierBtn = Bouton(zone, true, "Changer de métier", "arrow")
    metierBtn.DoClick = function() F4.Page("jobs") end
    local regles = Bouton(zone, false, "Règlement")
    regles.DoClick = function() allerA("rules") end

    local nom = ply:Nick()
    local nomP = H.Largeur(nom, P.Hero) <= l.texteW and P.Hero or P.Hero2
    local bloc = L.Cat + S(14) + H.Hauteur(nomP) + S(10) + L.Desc + S(24) + L.StatL + S(4) + L.StatV + S(30) + S(54)
    local y0 = max(l.haut + S(20), floor(l.haut + (l.bandeY - l.haut - bloc) / 2))
    local w1 = largeurBouton("Changer de métier", true, "arrow")
    metierBtn:SetPos(l.texteX, y0 + bloc - S(54))
    metierBtn:SetSize(w1, S(54))
    regles:SetPos(l.texteX + w1 + S(12), y0 + bloc - S(54))
    regles:SetSize(largeurBouton("Règlement", false), S(54))
    animerEntree(metierBtn, 0.26, S(14))
    animerEntree(regles, 0.32, S(14))
    animerEntree(mp, 0, 0, S(46), 0.55, true)
    local t0 = F4.t0Page
    local function k(i) return prog(t0, 0.05 * i, 0.5) end

    zone.Paint = function(_, w, h)
        local col = team.GetColor(ply:Team())
        local c = { col.r, col.g, col.b }
        Halo(l.modX + l.modW / 2, l.modY + l.modH * 0.55, min(l.modW, l.modH) * 0.62, c, prog(t0, 0.05, 0.8))
        motGeant(zone, MAJ(salutation()), l.colX - S(24), l.bandeY, t0)
        local y = y0
        local k1, k2, k3 = k(0), k(1), k(2)
        H.Texte(MAJ(salutation()) .. ",", P.Cat, l.texteX, y + (1 - k1) * S(18), OR, 255 * k1)
        y = y + L.Cat + S(14)
        H.Texte(H.Couper(nom, nomP, l.texteW), nomP, l.texteX - S(2), y + (1 - k2) * S(22), IVOIRE, 255 * k2)
        y = y + H.Hauteur(nomP) + S(10)
        H.Rond(l.texteX + S(4), y + L.Desc / 2 + (1 - k3) * S(16), S(4), c, 255 * k3)
        H.Texte(tostring(H.DV(ply, "job", team.GetName(ply:Team()))), P.Desc, l.texteX + S(18), y + (1 - k3) * S(16), GRIS, 255 * k3)
        y = y + L.Desc + S(24)
        local vip = ply.GetNW2Bool and ply:GetNW2Bool("LP_VIP", false)
        local sx = l.texteX
        for i, s in ipairs({ { "Salaire", H.Argent(tonumber(H.DV(ply, "salary", 0)) or 0) }, { "Temps de jeu", H.Duree(H.TempsJeu(ply)) }, { "Statut", vip and "VIP" or "Standard" } }) do
            local ks = k(2 + i)
            H.Texte(s[1], P.StatL, sx, y + (1 - ks) * S(16), DOUX, 255 * ks)
            local vw = H.Texte(s[2], P.StatV, sx, y + L.StatL + S(4) + (1 - ks) * S(16), (s[2] == "VIP") and OR or IVOIRE, 255 * ks)
            sx = sx + max(vw, H.Largeur(s[1], P.StatL)) + S(30)
        end
    end

    -- colonne : quatre tuiles + accroche
    local col = vgui.Create("DPanel", zone)
    col:SetPos(l.colX, l.colY)
    col:SetSize(l.colW, l.colH)
    local gap = S(12)
    local tw, th = (l.colW - gap) / 2, S(108)
    local grp = (cfg.F4.Groupes or {})[ply:GetUserGroup()] or ply:GetUserGroup()
    local tuiles = {
        { "En poche", "wallet", function() return H.Argent(D.Money(ply)) end },
        { "À la banque", "card", function()
            if F4.banque == nil then return "…" elseif F4.banque == false then return "—" end
            return H.Argent(F4.banque) end },
        { "Métier", "job", function() return tostring(H.DV(ply, "job", team.GetName(ply:Team()))) end },
        { "Grade", "star", function() return grp end },
    }
    local Acc = cfg.F4.Accroche or {}
    local lignes = H.Lignes(Acc.texte or "", P.Desc, l.colW * 0.6, 3)
    animerEntree(col, 0.1, 0, S(26), 0.5)
    col.Paint = function(self, w, h)
        H.Texte("Ton personnage", P.Titre, 0, (S(42) - L.Titre) / 2, IVOIRE)
        local y = S(42) + S(14)
        for i, t in ipairs(tuiles) do
            local kt = prog(t0, 0.18 + 0.06 * i, 0.45)
            surface.SetAlphaMultiplier(kt)
            local x = ((i - 1) % 2) * (tw + gap)
            local ty = y + floor((i - 1) / 2) * (th + gap) + (1 - kt) * S(14)
            H.BoiteBord(x, ty, tw, th, S(16), CARTE, BORD)
            H.Texte(t[1], P.Petit, x + S(18), ty + S(18), DOUX)
            H.Icone(t[2], x + tw - S(26), ty + S(18) + L.Petit / 2, S(15), OR)
            H.Texte(H.Couper(t[3](), P.StatV, tw - S(36)), P.StatV, x + S(18), ty + th - S(18) - L.StatV, IVOIRE)
        end
        surface.SetAlphaMultiplier(1)
        y = y + 2 * th + gap + S(16)
        local ah = h - y
        if ah > S(90) then
            local ka = prog(t0, 0.5, 0.6)
            surface.SetAlphaMultiplier(ka)
            H.BoiteBord(0, y, w, ah, S(16), M(CARTE, OR, 0.08), M(BORD, OR, 0.4))
            Reflet(1, y + 1, w - 2, ah - 2, S(15), OR, 18)
            -- l'emblème, en grand, avec son halo, l'or qui scintille et le reflet
            local eh = min(ah - S(30), S(220))
            local ew = eh * EMB_W / EMB_H
            dessinerLogo(self, w - S(34) - ew, y + (ah - eh) / 2, eh, 120 * ka, RealTime() + 2, 90, false)
            surface.SetAlphaMultiplier(ka)
            local ty = y + S(20)
            H.Texte(Acc.tag or "", P.Mini, S(22), ty, OR)
            ty = ty + L.Mini + S(8)
            H.Texte(H.Couper(Acc.titre or "", P.Titre, w - S(44)), P.Titre, S(22), ty, IVOIRE)
            ty = ty + L.Titre + S(8)
            for _, li in ipairs(lignes) do
                if ty + L.Desc > y + ah - S(14) then break end
                H.Texte(li, P.Desc, S(22), ty, GRIS) ty = ty + L.Desc + S(4)
            end
            surface.SetAlphaMultiplier(1)
        end
    end
    bande(zone, l)
end

---------------------------------------------------------------- boutique Prometheus
local function statutBoutique(ply)
    local niveau = ply:GetNW2Int("LP_VIP_Niveau", 0)
    if niveau == 0 and ply:GetNW2Bool("LP_VIP", false) then niveau = 1 end
    local grade = cfg.Chat.GradesVIP[niveau]
    return grade and grade[1] or "Standard"
end

local function pageBoutique(zone, l)
    local ply = LocalPlayer()
    local api = Prometheus and Prometheus.Menu
    local marge, espace = S(32), S(28)
    local largeur = l.W - 2 * marge
    local gauche = min(S(540), floor(largeur * 0.34))
    local droite = largeur - gauche - espace
    local hauteur = l.bandeY - l.haut - S(22)
    local carte = vgui.Create("DPanel", zone)
    carte:SetPos(marge, l.haut)
    carte:SetSize(gauche, hauteur)
    local pad = S(24)
    local actionH = S(48)
    local yVIP = hauteur - pad - actionH
    local ySite = yVIP - S(12) - actionH
    local conseil = H.Lignes("Ton VIP ne s’affiche pas ? Vérifie tes achats pour réactiver le niveau le plus élevé encore valide.", P.Desc, gauche - 2 * pad, 3)
    carte.Paint = function(self, w, h)
        H.BoiteBord(0, 0, w, h, S(18), CARTE, BORD)
        local haut = min(S(265), floor(h * 0.44))
        H.BoiteBord(0, 0, w, haut, S(18), M(CARTE, OR, 0.09), M(BORD, OR, 0.46))
        Reflet(1, 1, w - 2, haut - 2, S(17), OR, 22)
        local eh = min(haut - S(40), w * 0.36)
        local ew = eh * EMB_W / EMB_H
        dessinerLogo(self, w - pad - ew, (haut - eh) / 2, eh, 160, RealTime() + 2, 80, false)
        H.Texte("LIBERTY PARIS", P.Cat, pad, pad, OR)
        H.Texte("Boutique", P.Hero2, pad, pad + L.Cat + S(6), IVOIRE)
        H.Texte("Ton statut", P.Petit, pad, haut - pad - L.Petit - L.StatV - S(5), GRIS)
        H.Texte(statutBoutique(ply), P.StatV, pad, haut - pad - L.StatV, IVOIRE)
        local y = haut + pad
        H.Texte(H.Couper(ply:Nick(), P.Titre, w - 2 * pad), P.Titre, pad, y, IVOIRE)
        y = y + L.Titre + S(10)
        for _, ligne in ipairs(conseil) do
            if y + L.Desc > ySite - S(10) then break end
            H.Texte(ligne, P.Desc, pad, y, GRIS)
            y = y + L.Desc + S(5)
        end
    end
    local offres = Bouton(carte, true, "Voir les offres", "arrow")
    offres:SetPos(pad, ySite)
    offres:SetSize(gauche - 2 * pad, actionH)
    offres.DoClick = function()
        local lien = (Prometheus and Prometheus.WebsiteUrl) or url("BoutiqueURL")
        if lien then ouvrirURL(lien) else H.Notifier("Boutique indisponible.", 1) end
    end
    local vip = Bouton(carte, false, "Récupérer mon VIP")
    vip:SetPos(pad, yVIP)
    vip:SetSize(gauche - 2 * pad, actionH)
    vip.DoClick = function()
        if not api then H.Notifier("Boutique indisponible.", 1) return end
        F4.Fermer()
        RunConsoleCommand("say", "!vip")
    end

    local x = marge + gauche + espace
    if api and isfunction(api.MountF4) then
        api.MountF4(zone, x, l.haut, droite, hauteur)
    else
        local achats = Bouton(zone, false, api and "Ouvrir mes achats" or "Historique indisponible")
        achats:SetPos(x, l.haut + floor((hauteur - actionH) / 2))
        achats:SetSize(droite, actionH)
        achats.inactif = not api
        achats.DoClick = function()
            if not api then return end
            F4.Fermer()
            RunConsoleCommand("say", "!achats")
        end
    end
    bande(zone, l)
end

---------------------------------------------------------------- règlement en ligne
local function pageReglement(zone, l)
    local adresse = url("ReglementURL")
    if not adresse then
        H.Notifier("L’adresse du règlement n’est pas configurée.", 1)
        return
    end

    local marge, bas = S(28), l.Ht - S(56)
    local site = vgui.Create("DHTML", zone)
    F4.siteReglement = site
    site:SetPos(marge, l.haut)
    site:SetSize(l.W - 2 * marge, bas - l.haut - S(12))
    site:SetAllowLua(false)
    site.OnDocumentReady = function(self, lien)
        if self ~= F4.siteReglement then return end
        if H.ReglementJS and lien and lien:match("^[^?#]+") == adresse then
            self:QueueJavascript(H.ReglementJS)
        end
    end

    local function commande(texte, x, action)
        local b = Bouton(zone, false, texte)
        b:SetPos(x, bas)
        b:SetSize(largeurBouton(texte, false), S(36))
        b.DoClick = action
    end
    local lien = "Voir sur le site"
    commande("Recharger", marge, function() site:OpenURL(adresse) end)
    commande(lien, l.W - marge - largeurBouton(lien, false), function() ouvrirURL(adresse) end)
    site:OpenURL(adresse)
end

construirePage = function()
    local zone = F4.zone
    if not IsValid(zone) then return end
    local sortieReglement = libererReglement()
    zone:Clear()
    if sortieReglement and IsValid(F4.fond) then
        F4.fond:SetMouseInputEnabled(true)
        F4.fond:SetKeyboardInputEnabled(true)
        F4.fond:RequestFocus()
    end
    zone.Paint = nil
    F4.t0Page = RealTime()
    local l = dispo()
    if st.page == "jobs" then pageMetiers(zone, l)
    elseif st.page == "entities" then pageObjets(zone, l, false)
    elseif st.page == "weapons" then pageObjets(zone, l, true)
    elseif st.page == "profile" then pageProfil(zone, l)
    elseif st.page == "shop" then pageBoutique(zone, l)
    elseif st.page == "rules" then pageReglement(zone, l) end
end

---------------------------------------------------------------- branchement DarkRP
local function installer()
    if not DarkRP then return end
    DarkRP.openF4Menu   = function() F4.Ouvrir() end
    DarkRP.closeF4Menu  = function() F4.Fermer() end
    DarkRP.toggleF4Menu = function() F4.Basculer() end
end
installer()
hook.Add("InitPostEntity", "LPHud.F4", installer)
hook.Add("DarkRPFinishedLoading", "LPHud.F4", installer)
concommand.Add("lp_hud_f4", function() F4.Basculer() end)
-- rejouer l'intro du logo (tests)
concommand.Add("lp_hud_intro", function()
    F4.introVue = false
    if F4.EstOuvert() then F4.Fermer() end
    local avant = cfg.F4.Intro
    if avant == false then cfg.F4.Intro = "session" end
    F4.Ouvrir()
    cfg.F4.Intro = avant
end)

---------------------------------------------------------------- préchauffage des modèles des métiers
-- Un modèle affiché pour la première fois peut apparaître quelques instants sans ses textures (le jeu les
-- charge à ce moment-là). Après la connexion, chaque modèle de métier est dessiné une fois, hors écran, dans
-- une petite texture (un toutes les 0,2 s) : ses textures sont prêtes quand on ouvre le F4.
local attente, rtPrechauffe, prochain = nil, nil, 0
local function prechauffer()
    local vus, liste = {}, {}
    for _, job in ipairs(RPExtraTeams or {}) do
        local mdls = istable(job.model) and job.model or { job.model }
        for _, m in ipairs(mdls) do
            if isstring(m) and m ~= "" and not vus[m] then vus[m] = true liste[#liste + 1] = m end
        end
    end
    attente = liste
end
hook.Add("InitPostEntity", "LPHud.F4Prechauffe", function()
    prochain = RealTime() + 10
end)
hook.Add("PostRender", "LPHud.F4Prechauffe", function()
    if prochain == 0 then return end
    -- Ne pas ajouter de chargement de modèles pendant le choix et l'apparition en ville.
    local maintenant = RealTime()
    if LPPerso and (IsValid(LPPerso.Ecran) or (LPPerso.Intro and LPPerso.Intro.actif)) then
        prochain = maintenant + 8
        return
    end
    if maintenant < prochain then return end
    if RealFrameTime() > 0.04 then
        prochain = maintenant + 1
        return
    end
    if not attente then prechauffer() end
    prochain = maintenant + 0.2
    local m = table.remove(attente)
    if not m then attente = nil hook.Remove("PostRender", "LPHud.F4Prechauffe") return end
    rtPrechauffe = rtPrechauffe or GetRenderTarget("LPHud_Prechauffe", 128, 128)
    local ent = ClientsideModel(m, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then return end
    ent:SetNoDraw(true)
    render.PushRenderTarget(rtPrechauffe)
    cam.Start3D(Vector(90, 0, 40), Angle(10, 180, 0), 50, 0, 0, 128, 128)
    ent:DrawModel()
    cam.End3D()
    render.PopRenderTarget()
    ent:Remove()
end)


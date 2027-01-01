-- oink.industries
-- lua source: addons/lp_magasin/lua/lp_magasin/cl_boutique.lua
--[[-------------------------------------------------------------------------
    lp_magasin : fenêtre de la boutique (client) — même direction artistique que le F4 (bleu nuit, ivoire, or)
    Rubriques en haut, articles à gauche, aperçu 3D + achat à droite ; paiement liquide / carte.
    Rien n'est décidé ici : le serveur revérifie l'article, le prix, la distance et le paiement (LPMagasin.Acheter).
    Fermeture : Échap, croix, trop loin du vendeur, braquage.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local M = LPMagasin
local cfg = M.Config
local C = H.Config.Couleurs
local S = H.S

local MARINE  = C.Marine or { 11, 20, 40 }
local CARTE   = C.MarineCarte or { 19, 30, 54 }
local BORD    = C.MarineBord or { 34, 48, 77 }
local IVOIRE  = C.Ivoire or { 243, 239, 227 }
local OR      = C.Or or { 198, 163, 94 }
local GRIS    = C.TexteMarine or { 155, 164, 185 }
local DOUX    = C.DouxMarine or { 155, 164, 185 }
local VERT    = C.Vert or { 70, 190, 110 }
local ROUGE   = C.Rouge or { 229, 72, 77 }

local P, LH = {}, {}
local function polices()
    P.Titre = H.Police("LPMagTitre", 800, 22)
    P.Sous  = H.Police("LPMagSous", 600, 13)
    P.Gras  = H.Police("LPMagGras", 700, 15)
    P.Texte = H.Police("LPMagTexte", 500, 13)
    P.Petit = H.Police("LPMagPetit", 600, 12)
    P.Label = H.Police("LPMagLabel", 800, 11)
    P.Prix  = H.Police("LPMagPrix", 800, 28)
    P.Bouton = H.Police("LPMagBouton", 800, 15)
    for k, v in pairs(P) do LH[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPMagasin.Polices", polices)

local fenetre
local etat = { rubrique = cfg.Rubriques[1].id, choix = nil, carte = false, message = nil, messageOk = true, messageT = 0 }

-- 1.0.2 : weapons.Get (et non GetStored) pour hériter du modèle de l'arme de base (armes TFA) ; présence du fichier testée
-- avec file.Exists, car util.IsValidModel répond « non » côté client tant que le modèle n'a pas encore été chargé (→ carton)
local CARTON = "models/props_junk/cardboard_box004a.mdl"
local function modeleArticle(a)
    local w = weapons.Get(a.classe)
    local essais = { a.modele or false, w and w.WorldModel or false, w and w.WM or false }   -- pas de trou (ipairs s'arrêterait)
    for i = 1, #essais do
        local m = essais[i]
        if isstring(m) and m ~= "" and file.Exists(m, "GAME") then return m end
    end
    return CARTON
end

local function articles(rubrique)
    local l = {}
    for i = 1, #cfg.Catalogue do
        local a = M.Article(i)
        if a and a.rubrique == rubrique then l[#l + 1] = a end
    end
    return l
end

local function fermer()
    if IsValid(fenetre) then fenetre:Remove() end
    fenetre = nil
end
M.FermerBoutique = fermer

-- bouton plat dessiné à la main
local function bouton(parent, dessin, clic)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Paint = function(s, w, h) dessin(s, w, h, s:IsHovered()) end
    b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") clic() end
    return b
end

local construireListe   -- déclarée plus bas

local function selectionner(a)
    etat.choix = a
    -- 1.0.3 : un ticket à gratter n'a pas de modèle 3D : le ticket est dessiné en miniature (lp_grattage)
    if IsValid(fenetre) and IsValid(fenetre.Apercu) then fenetre.Apercu:SetVisible(not a.ticket) end
    if a.ticket then return end
    if IsValid(fenetre) and IsValid(fenetre.Apercu) then
        fenetre.Apercu:SetModel(modeleArticle(a))
        local e = fenetre.Apercu:GetEntity()
        if IsValid(e) then
            -- 1.0.2 : l'objet tourne autour de son centre (l'origine d'un modèle d'arme est souvent à la poignée, d'où un
            -- objet qui sortait du cadre) ; caméra reculée selon sa taille
            local mi, ma = e:GetRenderBounds()
            local taille = math.max(8, (ma - mi):Length())
            fenetre.Apercu.Centre = (mi + ma) / 2
            fenetre.Apercu:SetLookAt(Vector(0, 0, 0))
            -- 1.0.4 : recul calculé pour que l'objet entier (sa sphère englobante, quelle que soit sa rotation) tienne dans le
            -- cadre. Le FOV est horizontal ; le cadre est large et bas : c'est l'angle vertical qui limite.
            local fov = 38
            local w, h = math.max(1, fenetre.Apercu:GetWide()), math.max(1, fenetre.Apercu:GetTall())
            local demiH = math.atan(math.tan(math.rad(fov / 2)) * math.min(1, h / w))
            local distance = (taille / 2) / math.sin(demiH) * 1.08
            fenetre.Apercu:SetCamPos(Vector(0.95, 0.6, 0.35):GetNormalized() * distance)
            fenetre.Apercu:SetFOV(fov)
        end
    end
end

function M.OuvrirBoutique(pnj, nom)
    fermer()
    etat.message, etat.choix = nil, nil
    local W, Hh = S(780), S(480)
    local pad = S(22)
    local p = vgui.Create("EditablePanel")
    fenetre = p
    p:SetSize(W, Hh)
    p:Center()
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.Ouvert = RealTime()
    p.Pnj = pnj

    function p:Think()
        if not IsValid(pnj) or not LocalPlayer():Alive() or M.EnBraquage(pnj)
            or LocalPlayer():GetPos():DistToSqr(pnj:GetPos()) > (cfg.Distance + 80) ^ 2 or input.IsKeyDown(KEY_ESCAPE) then
            fermer()
            if input.IsKeyDown(KEY_ESCAPE) then gui.HideGameUI() end
        end
    end

    function p:Paint(w, h)
        local a = math.Clamp((RealTime() - self.Ouvert) / 0.18, 0, 1)
        self:SetAlpha(255 * a)
        H.BoiteBord(0, 0, w, h, S(16), MARINE, BORD, 250)
        H.Texte(nom, P.Titre, pad, S(18), IVOIRE, 255)
        H.Texte(cfg.Sous, P.Sous, pad, S(18) + LH.Titre, GRIS, 255)
        local liquide = LocalPlayer().getDarkRPVar and (LocalPlayer():getDarkRPVar("money") or 0) or 0
        local t = "Liquide  " .. H.Argent(liquide)
        local tw = H.Largeur(t, P.Petit) + S(24)
        H.BoiteBord(w - pad - S(36) - tw, S(22), tw, S(28), S(14), CARTE, BORD, 255)
        H.Texte(t, P.Petit, w - pad - S(36) - tw / 2, S(22) + (S(28) - LH.Petit) / 2, GRIS, 255, TEXT_ALIGN_CENTER)
    end

    -- croix
    local x = bouton(p, function(s, w, h, survol)
        H.Rond(w / 2, h / 2, w / 2, survol and CARTE or MARINE, 255)
        H.Icone("cross", w / 2, h / 2, S(14), survol and IVOIRE or GRIS, 255)
    end, fermer)
    x:SetSize(S(28), S(28))
    x:SetPos(W - pad - S(28), S(22))

    -- rubriques
    local xr = pad
    for _, r in ipairs(cfg.Rubriques) do
        local tw = H.Largeur(r.nom, P.Petit) + S(28)
        local b = bouton(p, function(s, w, h, survol)
            local actif = etat.rubrique == r.id
            H.Boite(0, 0, w, h, h / 2, actif and IVOIRE or (survol and BORD or CARTE), 255)
            H.Texte(r.nom, P.Petit, w / 2, (h - LH.Petit) / 2, actif and MARINE or GRIS, 255, TEXT_ALIGN_CENTER)
        end, function()
            etat.rubrique = r.id
            construireListe()
        end)
        b:SetPos(xr, S(74))
        b:SetSize(tw, S(28))
        xr = xr + tw + S(8)
    end

    -- liste
    local yL, wL = S(116), S(410)
    local liste = vgui.Create("DScrollPanel", p)
    liste:SetPos(pad, yL)
    liste:SetSize(wL, Hh - yL - pad)
    local vbar = liste:GetVBar()
    vbar:SetWide(S(4))
    vbar.Paint = function() end
    vbar.btnUp.Paint, vbar.btnDown.Paint = function() end, function() end
    vbar.btnGrip.Paint = H.Poignee
    p.Liste = liste

    construireListe = function()
        liste:Clear()
        local l = articles(etat.rubrique)
        local premier
        for _, a in ipairs(l) do
            premier = premier or a
            local ligne = bouton(liste, function(s, w, h, survol)
                local actif = etat.choix and etat.choix.i == a.i
                H.BoiteBord(0, 0, w - S(8), h, S(12), (actif or survol) and CARTE or MARINE, actif and OR or BORD, 255)
                H.Texte(H.Couper(a.nom, P.Gras, w - S(130)), P.Gras, S(16), S(9), IVOIRE, 255)
                H.Texte(H.Couper(a.desc, P.Petit, w - S(130)), P.Petit, S(16), S(9) + LH.Gras + S(1), DOUX, 255)
                H.Texte(H.Argent(a.prix), P.Gras, w - S(24), (h - LH.Gras) / 2, OR, 255, TEXT_ALIGN_RIGHT)
            end, function() selectionner(a) end)
            ligne:Dock(TOP)
            ligne:DockMargin(0, 0, 0, S(8))
            ligne:SetTall(S(54))
        end
        if premier and (not etat.choix or etat.choix.rubrique ~= etat.rubrique) then selectionner(premier) end
    end

    -- aperçu + achat
    local xA = pad + wL + S(16)
    local wA = W - xA - pad
    local zone = vgui.Create("DPanel", p)
    zone:SetPos(xA, yL)
    zone:SetSize(wA, Hh - yL - pad)
    local hAp = S(150)
    function zone:Paint(w, h)
        H.BoiteBord(0, 0, w, h, S(14), CARTE, BORD, 255)
        local a = etat.choix
        if not a then return end
        if a.ticket and LPGrattage and LPGrattage.Apercu then LPGrattage.Apercu(a.ticket, S(8), S(8), w - S(16), hAp) end
        local y = hAp + S(14)
        H.Texte(H.Couper(a.nom, P.Gras, w - S(32)), P.Gras, S(16), y, IVOIRE, 255)
        y = y + LH.Gras + S(2)
        for _, l in ipairs(H.Lignes(a.desc, P.Texte, w - S(32), 2)) do
            H.Texte(l, P.Texte, S(16), y, GRIS, 255)
            y = y + LH.Texte
        end
        H.Texte(H.Argent(a.prix), P.Prix, S(16), h - S(132), OR, 255)
        if etat.message and RealTime() - etat.messageT < 5 then
            H.Texte(H.Couper(etat.message, P.Petit, w - S(32)), P.Petit, w / 2, h - S(22), etat.messageOk and VERT or ROUGE, 255, TEXT_ALIGN_CENTER)
        end
    end

    local ap = vgui.Create("DModelPanel", zone)
    ap:SetPos(S(8), S(8))
    ap:SetSize(wA - S(16), hAp)
    ap:SetMouseInputEnabled(false)
    function ap:LayoutEntity(e)
        local ang = Angle(0, RealTime() * 30 % 360, 0)
        e:SetAngles(ang)
        local c = Vector(self.Centre or vector_origin)
        c:Rotate(ang)
        e:SetPos(-c)                 -- centre du modèle sur l'origine, là où regarde la caméra
    end
    p.Apercu = ap

    -- liquide / carte
    local yP = Hh - yL - pad - S(92)
    local demi = (wA - S(32) - S(8)) / 2
    for i, mode in ipairs({ { false, "Liquide" }, { true, "Carte" } }) do
        local b = bouton(zone, function(s, w, h, survol)
            local actif = etat.carte == mode[1]
            H.BoiteBord(0, 0, w, h, h / 2, actif and BORD or MARINE, actif and OR or BORD, 255)
            H.Texte(mode[2], P.Petit, w / 2, (h - LH.Petit) / 2, actif and IVOIRE or DOUX, 255, TEXT_ALIGN_CENTER)
        end, function() etat.carte = mode[1] end)
        b:SetPos(S(16) + (i - 1) * (demi + S(8)), yP)
        b:SetSize(demi, S(28))
        if mode[1] and not cfg.Carte then b:SetVisible(false) end
    end

    local acheter = bouton(zone, function(s, w, h, survol)
        H.Boite(0, 0, w, h, S(12), survol and { 255, 255, 255 } or IVOIRE, 255)
        H.Texte("Acheter", P.Bouton, w / 2, (h - LH.Bouton) / 2, MARINE, 255, TEXT_ALIGN_CENTER)
    end, function()
        if not etat.choix then return end
        net.Start("LPMagasin.Acheter")
        net.WriteUInt(etat.choix.i, 8)
        net.WriteBool(etat.carte)
        net.SendToServer()
    end)
    acheter:SetPos(S(16), yP + S(36))
    acheter:SetSize(wA - S(32), S(40))

    construireListe()
end

net.Receive("LPMagasin.Ouvrir", function()
    local pnj = net.ReadEntity()
    local nom = net.ReadString()
    if IsValid(pnj) then M.OuvrirBoutique(pnj, nom) end
end)

net.Receive("LPMagasin.Resultat", function()
    local ok = net.ReadBool()
    local texte = net.ReadString()
    etat.message, etat.messageOk, etat.messageT = texte, ok, RealTime()
    surface.PlaySound(ok and "buttons/button14.wav" or "buttons/button10.wav")
    if not IsValid(fenetre) and H.Notifier then H.Notifier(texte, ok and 0 or 1, 4) end
end)


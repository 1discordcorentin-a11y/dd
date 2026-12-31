-- oink.industries
-- lua source: addons/lp_armurier/lua/lp_armurier/cl_boutique.lua
--[[-------------------------------------------------------------------------
    lp_armurier : fenêtre du vendeur d'armes (client) — direction artistique Liberty Paris (bleu nuit, ivoire, or)
    En-tête : marché noir, secteur, temps avant départ, état du marché, liquide du joueur.
    Rubriques ; liste à gauche (prix, tendance par rapport au prix habituel, stock) ; à droite aperçu 3D, caractéristiques,
    prix, achat. Rien n'est décidé ici : le serveur revérifie tout (LPArm.Acheter).
---------------------------------------------------------------------------]]
local A = LPArm
local cfg = A.Config
local H = LPHud
if not H then return end
local S = H.S
local C = H.Config.Couleurs

local MARINE  = C.Marine or { 11, 20, 40 }
local CARTE   = C.MarineCarte or { 19, 30, 54 }
local BORD    = C.MarineBord or { 34, 48, 77 }
local IVOIRE  = C.Ivoire or { 243, 239, 227 }
local OR      = C.Or or { 198, 163, 94 }
local GRIS    = C.TexteMarine or { 155, 164, 185 }
local DOUX    = C.DouxMarine or { 138, 147, 168 }
local VERT    = C.Vert or { 70, 190, 110 }
local ROUGE   = C.Rouge or { 229, 72, 77 }

local P, LH = {}, {}
local function polices()
    P.Label  = H.Police("LPArmLabel", 800, 11)
    P.Titre  = H.Police("LPArmTitre", 800, 22)
    P.Sous   = H.Police("LPArmSous", 600, 13)
    P.Gras   = H.Police("LPArmGras", 700, 15)
    P.Texte  = H.Police("LPArmTexte", 500, 13)
    P.Petit  = H.Police("LPArmPetit", 600, 12)
    P.Prix   = H.Police("LPArmPrix", 800, 30)
    P.Bouton = H.Police("LPArmBouton", 800, 15)
    for k, v in pairs(P) do LH[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPArm.Boutique", polices)

local fenetre
local donnees = { lignes = {}, parIndex = {} }
local etat = { rubrique = cfg.Rubriques[1].id, choix = nil, message = nil, messageOk = true, messageT = 0 }

local function mmss(s)
    s = math.max(0, math.floor(s))
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end
local function liquide()
    local p = LocalPlayer()
    return p.getDarkRPVar and (tonumber(p:getDarkRPVar("money")) or 0) or 0
end
local function tendance(l) return l.base > 0 and math.Round((l.prix / l.base - 1) * 100) or 0 end
local function couleurTendance(t) if t >= 3 then return ROUGE elseif t <= -3 then return VERT end return GRIS end
local function texteTendance(t) if t >= 1 then return "+" .. t .. " %" elseif t <= -1 then return "−" .. (-t) .. " %" end return "=" end

local function marche(eco)
    if eco >= 1.3 then return "Marché en surchauffe", ROUGE
    elseif eco >= 1.08 then return "Marché tendu", OR
    elseif eco <= 0.92 then return "Marché calme", VERT end
    return "Marché stable", GRIS
end

-- caractéristiques d'une arme (valeurs modifiées par lp_armes sur le client aussi)
local function stats(classe)
    local w = weapons.Get(classe)
    if not w then return nil end
    local p = istable(w.Primary) and w.Primary or {}
    local pt = istable(w.Primary_TFA) and w.Primary_TFA or {}
    -- 1.0.13 : les dégâts de lp_armes (sh_config) font foi, même si l'arme n'a pas encore été mise à jour chez le client
    -- 1.1.0 : armes FA:S (dégâts SWEP.Damage, plombs SWEP.Shots, cadence 60 / SWEP.FireDelay)
    local voulu, plombsVoulus
    if LPArmes and LPArmes.Valeur then voulu, plombsVoulus = LPArmes.Valeur(classe) end
    if w.IsFAS2Weapon then
        local delai = tonumber(w.FireDelay) or 0
        return {
            degats = voulu or tonumber(w.Damage) or 0,
            plombs = plombsVoulus or tonumber(w.Shots) or 1,
            cadence = delai > 0 and math.Round(60 / delai) or 0,
            chargeur = tonumber(p.ClipSize) or 0,
        }
    end
    local degats = voulu or tonumber(p.Damage) or tonumber(pt.Damage) or 0
    local plombs = tonumber(p.NumShots) or tonumber(pt.NumShots) or 1
    return {
        degats = degats, plombs = plombs,
        cadence = tonumber(p.RPM) or tonumber(pt.RPM) or 0,
        chargeur = tonumber(p.ClipSize) or tonumber(pt.ClipSize) or 0,
    }
end

local function modele(l)
    if l.arme then
        local w = weapons.GetStored(l.cle)
        -- 1.0.2 : util.IsValidModel répond faux côté client tant que le modèle n'a pas été chargé (→ boîte affichée) :
        -- on vérifie seulement que le fichier existe
        local m = w and w.WorldModel
        if isstring(m) and m ~= "" and file.Exists(m, "GAME") then return m end
    elseif l.objet then
        local d = A.ObjetConfig(l.cle)
        if d and isstring(d[4]) and file.Exists(d[4], "GAME") then return d[4] end
        return "models/props_c17/SuitCase001a.mdl"
    elseif l.gilet then
        local m = LPInv and LPInv.Config and LPInv.Config.Gilets and LPInv.Config.Gilets.Modele
        if isstring(m) and file.Exists(m, "GAME") then return m end
        return "models/props_c17/SuitCase001a.mdl"
    end
    return "models/Items/BoxSRounds.mdl"
end

local function lire()
    local d = { lignes = {}, parIndex = {} }
    d.pnj = net.ReadEntity()
    d.fin = net.ReadFloat()
    d.zone = net.ReadString()
    d.eco = net.ReadFloat()
    for _ = 1, net.ReadUInt(8) do
        local l = {}
        l.i = net.ReadUInt(8)
        local typ = net.ReadUInt(2)
        l.arme, l.gilet, l.objet = typ == 1, typ == 3, typ == 2
        l.cle = net.ReadString()
        l.nom = net.ReadString()
        l.rubrique = net.ReadString()
        l.prix = net.ReadUInt(24)
        l.base = net.ReadUInt(24)
        l.stock = net.ReadInt(8)
        l.quantite = net.ReadUInt(10)
        l.compatibles = net.ReadString()
        l.stats = l.arme and stats(l.cle) or nil
        d.lignes[#d.lignes + 1] = l
        d.parIndex[l.i] = l
    end
    return d
end

local function fermer()
    if IsValid(fenetre) then fenetre:Remove() end
    fenetre = nil
end
A.FermerBoutique = fermer

local function bouton(parent, dessin, clic)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Paint = function(s, w, h) dessin(s, w, h, s:IsHovered()) end
    b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") clic() end
    return b
end

local function choix() return etat.choix and donnees.parIndex[etat.choix] end

local function selectionner(l)
    etat.choix = l.i
    if not (IsValid(fenetre) and IsValid(fenetre.Apercu)) then return end
    local ap = fenetre.Apercu
    ap:SetModel(modele(l))
    -- 1.0.5 : teinte du gilet (gris / noir / olive, comme au sol)
    local col = color_white
    local gi = l.gilet and LPInv and LPInv.GiletParEntite and LPInv.GiletParEntite[l.cle]
    local gt = gi and LPInv.Gilets[gi]
    if gt and gt.couleur then col = Color(gt.couleur[1], gt.couleur[2], gt.couleur[3]) end
    ap:SetColor(col)
    local e = ap:GetEntity()
    if IsValid(e) then
        -- 1.0.2 : cadrage complet de l'arme vue de profil (distance calculée pour que tout le modèle tienne)
        local mi, ma = e:GetRenderBounds()
        local centre = (mi + ma) / 2
        local taille = math.max(6, (ma - mi):Length())
        local fov = 30
        local dist = (taille / 2) / math.tan(math.rad(fov / 2)) * 1.15
        local dir = l.gilet and Vector(1, 0.45, 0.2) or Vector(0.15, 1, 0.22)   -- gilet : vu de trois quarts face
        dir:Normalize()
        ap:SetFOV(fov)
        ap:SetLookAt(centre)
        ap:SetCamPos(centre + dir * dist)
        ap.Centre = centre
    end
end

local construireListe

function A.OuvrirBoutique()
    fermer()
    etat.message = nil
    local pnj = donnees.pnj
    local W, Hh = S(900), S(600)
    local pad = S(24)
    local p = vgui.Create("EditablePanel")
    fenetre = p
    p:SetSize(W, Hh)
    p:Center()
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.Ouvert = RealTime()

    function p:Think()
        local fini = not IsValid(pnj) or not A.Actif() or not LocalPlayer():Alive()
            or LocalPlayer():GetPos():DistToSqr(pnj:GetPos()) > (cfg.Distance + 80) ^ 2
        if fini or input.IsKeyDown(KEY_ESCAPE) then
            fermer()
            if input.IsKeyDown(KEY_ESCAPE) then gui.HideGameUI() end
        end
    end

    function p:Paint(w, h)
        local a = math.Clamp((RealTime() - self.Ouvert) / 0.18, 0, 1)
        self:SetAlpha(255 * a)
        H.BoiteBord(0, 0, w, h, S(18), MARINE, BORD, 250)
        -- liseré or en haut
        H.Boite(pad, 0, S(56), S(3), S(1), OR, 255)
        -- titre
        H.Texte("MARCHÉ NOIR", P.Label, pad, S(20), OR, 255)
        H.Texte(cfg.Nom, P.Titre, pad, S(20) + LH.Label + S(2), IVOIRE, 255)
        local reste = donnees.fin - CurTime()
        local sous = (cfg.AnnoncerZone and ("Secteur : " .. donnees.zone .. "   ·   ") or "") .. "part dans " .. mmss(reste) .. "   ·   liquide uniquement"
        H.Texte(sous, P.Sous, pad, S(20) + LH.Label + S(2) + LH.Titre + S(2), reste <= cfg.RappelDepart and ROUGE or GRIS, 255)
        -- pastilles à droite : marché + liquide
        local xD = w - pad - S(30) - S(10)
        local tL = "Liquide  " .. H.Argent(liquide())
        local wL = H.Largeur(tL, P.Petit) + S(26)
        xD = xD - wL
        H.BoiteBord(xD, S(24), wL, S(30), S(15), CARTE, BORD, 255)
        H.Texte(tL, P.Petit, xD + wL / 2, S(24) + (S(30) - LH.Petit) / 2, IVOIRE, 255, TEXT_ALIGN_CENTER)
        local tM, cM = marche(donnees.eco)
        local pc = math.Round((donnees.eco - 1) * 100)
        tM = tM .. (pc ~= 0 and ("  " .. (pc > 0 and "+" or "−") .. math.abs(pc) .. " %") or "")
        local wM = H.Largeur(tM, P.Petit) + S(26) + S(12)
        xD = xD - S(8) - wM
        H.BoiteBord(xD, S(24), wM, S(30), S(15), CARTE, BORD, 255)
        H.Rond(xD + S(15), S(24) + S(15), S(4), cM, 255)
        H.Texte(tM, P.Petit, xD + S(27), S(24) + (S(30) - LH.Petit) / 2, cM, 255)
    end

    local x = bouton(p, function(s, w, h, survol)
        H.Rond(w / 2, h / 2, w / 2, survol and CARTE or MARINE, 255)
        H.Icone("cross", w / 2, h / 2, S(14), survol and IVOIRE or GRIS, 255)
    end, fermer)
    x:SetSize(S(30), S(30))
    x:SetPos(W - pad - S(30), S(24))

    -- rubriques (seulement celles qui ont des articles)
    local yR = S(96)
    local xr = pad
    for _, r in ipairs(cfg.Rubriques) do
        local n = 0
        for _, l in ipairs(donnees.lignes) do if l.rubrique == r.id then n = n + 1 end end
        if n > 0 then
            local tw = H.Largeur(r.nom, P.Petit) + S(30)
            local b = bouton(p, function(s, w, h, survol)
                local actif = etat.rubrique == r.id
                H.Boite(0, 0, w, h, h / 2, actif and IVOIRE or (survol and BORD or CARTE), 255)
                H.Texte(r.nom, P.Petit, w / 2, (h - LH.Petit) / 2, actif and MARINE or GRIS, 255, TEXT_ALIGN_CENTER)
            end, function()
                etat.rubrique = r.id
                construireListe(true)
            end)
            b:SetPos(xr, yR)
            b:SetSize(tw, S(30))
            xr = xr + tw + S(8)
        end
    end

    -- liste
    local yL, wL = yR + S(46), S(456)
    local liste = vgui.Create("DScrollPanel", p)
    liste:SetPos(pad, yL)
    liste:SetSize(wL, Hh - yL - pad)
    local vbar = liste:GetVBar()
    vbar:SetWide(S(4))
    vbar.Paint = function() end
    vbar.btnUp.Paint, vbar.btnDown.Paint = function() end, function() end
    vbar.btnGrip.Paint = function(s, w, h) H.Boite(0, 0, w, h, w / 2, BORD, 255) end

    construireListe = function(changementRubrique)
        liste:Clear()
        local premier
        for _, l0 in ipairs(donnees.lignes) do
            if l0.rubrique == etat.rubrique then
                local i = l0.i
                premier = premier or l0
                local ligne = bouton(liste, function(s, w, h, survol)
                    local l = donnees.parIndex[i]
                    if not l then return end
                    local actif = etat.choix == i
                    local epuise = l.stock == 0
                    H.BoiteBord(0, 0, w - S(8), h, S(12), (actif or survol) and CARTE or MARINE, actif and OR or BORD, 255)
                    local wTexte = w - S(150)
                    H.Texte(H.Couper(l.nom, P.Gras, wTexte), P.Gras, S(16), S(11), epuise and DOUX or IVOIRE, 255)
                    local sous
                    if l.arme then
                        local st = l.stats
                        if cfg.Descriptions and cfg.Descriptions[l.cle] then
                            sous = "Outil  ·  " .. A.NomRubrique(l.rubrique)
                        else
                            sous = (st and st.degats > 0) and ("Dégâts " .. st.degats .. (st.plombs > 1 and (" × " .. st.plombs) or "")
                                .. (st.chargeur > 0 and ("  ·  " .. st.chargeur .. " coups") or "")) or A.NomRubrique(l.rubrique)
                        end
                    elseif l.objet then
                        sous = "Matériel de braquage  ·  posé à tes pieds"
                    elseif l.gilet then
                        sous = "Protection " .. l.quantite .. " de kevlar  ·  posé à tes pieds"
                    else
                        sous = "× " .. l.quantite .. "  ·  " .. l.compatibles
                    end
                    H.Texte(H.Couper(sous, P.Petit, wTexte), P.Petit, S(16), S(11) + LH.Gras + S(3), DOUX, 255)
                    -- prix + tendance
                    local xP = w - S(24)
                    H.Texte(H.Argent(l.prix), P.Gras, xP, S(11), epuise and DOUX or OR, 255, TEXT_ALIGN_RIGHT)
                    if epuise then
                        H.Texte("Épuisé", P.Petit, xP, S(11) + LH.Gras + S(3), ROUGE, 255, TEXT_ALIGN_RIGHT)
                    else
                        local t = tendance(l)
                        local tt = texteTendance(t)
                        if l.stock >= 0 then tt = tt .. "  ·  " .. l.stock .. " en stock" end
                        H.Texte(tt, P.Petit, xP, S(11) + LH.Gras + S(3), couleurTendance(t), 255, TEXT_ALIGN_RIGHT)
                    end
                end, function() selectionner(donnees.parIndex[i] or l0) end)
                ligne:Dock(TOP)
                ligne:DockMargin(0, 0, 0, S(8))
                ligne:SetTall(S(60))
            end
        end
        local c = choix()
        if premier and (changementRubrique or not c or c.rubrique ~= etat.rubrique) then selectionner(premier) end
    end

    -- fiche
    local xA = pad + wL + S(16)
    local wA = W - xA - pad
    local zone = vgui.Create("DPanel", p)
    zone:SetPos(xA, yL)
    zone:SetSize(wA, Hh - yL - pad)
    local hAp = S(120)
    local yAchat = zone:GetTall() - S(16) - S(44)

    function zone:Paint(w, h)
        H.BoiteBord(0, 0, w, h, S(14), CARTE, BORD, 255)
        local l = choix()
        if not l then return end
        local y = hAp + S(12)
        H.Texte(H.Couper(l.nom, P.Gras, w - S(32)), P.Gras, S(16), y, IVOIRE, 255)
        H.Texte(A.NomRubrique(l.rubrique), P.Petit, w - S(16), y + (LH.Gras - LH.Petit) / 2, DOUX, 255, TEXT_ALIGN_RIGHT)
        y = y + LH.Gras + S(12)
        local desc = l.arme and cfg.Descriptions and cfg.Descriptions[l.cle]
        if desc then
            -- 1.0.11 : outil (pas une arme de combat) : description à la place des barres
            for _, t in ipairs(H.Lignes(desc, P.Petit, w - S(32), 5)) do
                H.Texte(t, P.Petit, S(16), y, GRIS, 255)
                y = y + LH.Petit + S(2)
            end
        elseif l.arme and l.stats then
            local st = l.stats
            local barres = {
                { "Dégâts", st.degats * st.plombs, 70, tostring(st.degats) .. (st.plombs > 1 and (" × " .. st.plombs) or "") },
                { "Cadence", st.cadence, 1100, st.cadence > 0 and (st.cadence .. " cps/min") or "—" },
                { "Chargeur", st.chargeur, 60, st.chargeur > 0 and (st.chargeur .. " coups") or "—" },
            }
            for _, b in ipairs(barres) do
                H.Texte(b[1], P.Petit, S(16), y, GRIS, 255)
                H.Texte(b[4], P.Petit, w - S(16), y, IVOIRE, 255, TEXT_ALIGN_RIGHT)
                y = y + LH.Petit + S(5)
                H.Boite(S(16), y, w - S(32), S(5), S(2), BORD, 255)
                local f = math.Clamp(b[2] / b[3], 0, 1)
                if f > 0 then H.Boite(S(16), y, math.max(S(5), (w - S(32)) * f), S(5), S(2), OR, 255) end
                y = y + S(5) + S(10)
            end
        elseif l.objet then
            local d = A.ObjetConfig(l.cle)
            local txt = (d and d[5] or "") .. " Posé à tes pieds après l'achat : E dessus pour le prendre."
            for _, t in ipairs(H.Lignes(txt, P.Petit, w - S(32), 4)) do
                H.Texte(t, P.Petit, S(16), y, GRIS, 255)
                y = y + LH.Petit + S(2)
            end
        elseif l.gilet then
            H.Texte("Kevlar", P.Petit, S(16), y, GRIS, 255)
            H.Texte(l.quantite .. " / 100", P.Petit, w - S(16), y, IVOIRE, 255, TEXT_ALIGN_RIGHT)
            y = y + LH.Petit + S(5)
            H.Boite(S(16), y, w - S(32), S(5), S(2), BORD, 255)
            H.Boite(S(16), y, math.max(S(5), (w - S(32)) * math.Clamp(l.quantite / 100, 0, 1)), S(5), S(2), OR, 255)
            y = y + S(5) + S(14)
            for _, t in ipairs(H.Lignes("Posé à tes pieds après l'achat : E pour l'enfiler, ou clic gauche avec ton sac à dos pour le ranger.", P.Petit, w - S(32), 3)) do
                H.Texte(t, P.Petit, S(16), y, GRIS, 255)
                y = y + LH.Petit + S(2)
            end
        else
            H.Texte("Boîte de " .. l.quantite .. " munitions", P.Texte, S(16), y, IVOIRE, 255)
            y = y + LH.Texte + S(4)
            for _, t in ipairs(H.Lignes("Pour : " .. l.compatibles, P.Petit, w - S(32), 3)) do
                H.Texte(t, P.Petit, S(16), y, GRIS, 255)
                y = y + LH.Petit + S(2)
            end
        end
        -- prix
        local yP = yAchat - S(26) - LH.Prix - LH.Petit - S(4)
        H.Texte(H.Argent(l.prix), P.Prix, S(16), yP, OR, 255)
        local t = tendance(l)
        local info = "Prix habituel " .. H.Argent(l.base)
        if t ~= 0 then info = info .. "  ·  " .. texteTendance(t) end
        H.Texte(info, P.Petit, S(16), yP + LH.Prix + S(2), couleurTendance(t) == GRIS and DOUX or couleurTendance(t), 255)
        -- stock (points)
        if l.stock >= 0 then
            local n = math.max(0, l.stock)
            local xS = w - S(16)
            if n == 0 then
                H.Texte("Épuisé", P.Petit, xS, yP + (LH.Prix - LH.Petit) / 2, ROUGE, 255, TEXT_ALIGN_RIGHT)
            else
                H.Texte(n .. " en stock", P.Petit, xS, yP + (LH.Prix - LH.Petit) / 2 - S(8), GRIS, 255, TEXT_ALIGN_RIGHT)
                for k = 1, math.min(n, 6) do
                    H.Rond(xS - S(4) - (k - 1) * S(12), yP + (LH.Prix - LH.Petit) / 2 + LH.Petit + S(2), S(4), OR, 255)
                end
            end
        end
        -- message du serveur
        if etat.message and RealTime() - etat.messageT < 5 then
            H.Texte(H.Couper(etat.message, P.Petit, w - S(32)), P.Petit, w / 2, yAchat - S(8) - LH.Petit,
                etat.messageOk and VERT or ROUGE, 255, TEXT_ALIGN_CENTER)
        end
    end

    local ap = vgui.Create("DModelPanel", zone)
    ap:SetPos(S(8), S(8))
    ap:SetSize(wA - S(16), hAp)
    ap:SetMouseInputEnabled(false)
    function ap:LayoutEntity(e)
        -- balancement lent autour du profil (une arme vue de face ou de dos ne se lit pas)
        local lacet = math.sin(RealTime() * 0.8) * 35
        e:SetAngles(Angle(0, lacet, 0))
        if self.Centre then
            local c = Vector(self.Centre.x, self.Centre.y, self.Centre.z)
            c:Rotate(Angle(0, lacet, 0))
            e:SetPos(self.Centre - c)
        end
    end
    p.Apercu = ap

    local acheter = bouton(zone, function(s, w, h, survol)
        local l = choix()
        local possible = l and l.stock ~= 0 and liquide() >= l.prix
        local texte = not l and "Acheter" or (l.stock == 0 and "Épuisé")
            or (liquide() < l.prix and "Pas assez de liquide") or ("Acheter  ·  " .. H.Argent(l.prix))
        if possible then
            H.Boite(0, 0, w, h, S(12), survol and { 255, 255, 255 } or IVOIRE, 255)
            H.Texte(texte, P.Bouton, w / 2, (h - LH.Bouton) / 2, MARINE, 255, TEXT_ALIGN_CENTER)
        else
            H.BoiteBord(0, 0, w, h, S(12), MARINE, BORD, 255)
            H.Texte(texte, P.Bouton, w / 2, (h - LH.Bouton) / 2, DOUX, 255, TEXT_ALIGN_CENTER)
        end
    end, function()
        local l = choix()
        if not l then return end
        net.Start("LPArm.Acheter")
        net.WriteUInt(l.i, 8)
        net.SendToServer()
    end)
    acheter:SetPos(S(16), yAchat)
    acheter:SetSize(wA - S(32), S(44))

    -- rubrique de départ : celle de l'article choisi, sinon la première non vide
    local ok = false
    for _, l in ipairs(donnees.lignes) do if l.rubrique == etat.rubrique then ok = true break end end
    if not ok and donnees.lignes[1] then etat.rubrique = donnees.lignes[1].rubrique end
    construireListe(true)
end

net.Receive("LPArm.Ouvrir", function()
    donnees = lire()
    if IsValid(donnees.pnj) then A.OuvrirBoutique() end
end)

net.Receive("LPArm.Maj", function()
    local d = lire()
    if not IsValid(fenetre) then return end
    donnees = d             -- les lignes de la liste relisent donnees.parIndex à chaque image
end)

net.Receive("LPArm.Resultat", function()
    local ok = net.ReadBool()
    local texte = net.ReadString()
    etat.message, etat.messageOk, etat.messageT = texte, ok, RealTime()
    surface.PlaySound(ok and "buttons/button14.wav" or "buttons/button10.wav")
    if not IsValid(fenetre) and H.Notifier then H.Notifier(texte, ok and 0 or 1, 4) end
end)


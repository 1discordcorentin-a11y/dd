-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/cl_annonces.lua
local A, M, H = LPMod.Annonces, LPMod.Panneau, LPHud
local orLogo = Color(198, 163, 94)

net.Receive("LPMod.AnnonceStaff", function()
    local texte = net.ReadString()
    A.Active = { texte = texte, debut = RealTime() }
    chat.AddText(orLogo, "[Annonce staff] ", color_white, texte)
end)

if not H then return end
local S, C = H.S, H.Config.Couleurs
local titre = H.Police("AnnonceStaffTitre", 800, 14)
local marque = H.Police("AnnonceStaffMarque", 600, 13)
local message = H.Police("AnnonceStaffMessage", 600, 18)
local idHUD = "lp_mod_annonce_staff"

-- Garder les mots entiers autant que possible, y compris les adresses très longues.
local function lignesMessage(texte, largeur)
    local lignes, ligne = {}, ""
    for mot in texte:gmatch("%S+") do
        local suite = ligne == "" and mot or ligne .. " " .. mot
        if H.Largeur(suite, message) <= largeur then
            ligne = suite
        else
            if ligne ~= "" then lignes[#lignes + 1] = ligne end
            ligne = ""
            if H.Largeur(mot, message) <= largeur then
                ligne = mot
            else
                for _, point in utf8.codes(mot) do
                    local c = utf8.char(point)
                    if ligne ~= "" and H.Largeur(ligne .. c, message) > largeur then
                        lignes[#lignes + 1] = ligne
                        ligne = ""
                    end
                    ligne = ligne .. c
                end
            end
        end
    end
    if ligne ~= "" then lignes[#lignes + 1] = ligne end
    return lignes
end

local function miseEnPage(texte, w)
    local largeur = w - S(104)
    local lignes = lignesMessage(texte, largeur)
    local pas = H.Hauteur(message) + S(4)
    return {
        lignes = lignes, pas = pas, h = S(70) + #lignes * pas, w = w,
        titre = H.Couper("ANNONCE STAFF", titre, largeur),
        marque = H.Couper("Liberty Paris Roleplay", marque, largeur),
    }
end

local function carte(x, y, plan, alpha, restant)
    local w, h = plan.w, plan.h
    H.BoiteBord(x, y, w, h, S(16), C.Marine, C.MarineBord, alpha)
    H.Boite(x + S(16), y + S(16), S(54), S(54), S(12), C.MarineCarte, alpha)
    local logo = H.MatLogo and H.MatLogo("embleme")
    if logo and not logo:IsError() then
        local lw, lh = logo:Width(), logo:Height()
        local echelle = S(44) / math.max(lw, lh, 1)
        surface.SetMaterial(logo)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.DrawTexturedRect(x + S(43) - lw * echelle / 2, y + S(43) - lh * echelle / 2, lw * echelle, lh * echelle)
    else
        H.Icone("bell", x + S(43), y + S(43), S(22), C.Or, alpha)
    end
    local gauche = x + S(84)
    H.Texte(plan.titre, titre, gauche, y + S(15), C.Or, alpha)
    H.Texte(plan.marque, marque, gauche, y + S(35), C.TexteMarine, alpha)
    for i, ligne in ipairs(plan.lignes) do
        H.Texte(ligne, message, gauche, y + S(56) + (i - 1) * plan.pas, C.Ivoire, alpha)
    end
    local rail = w - S(36)
    H.Boite(x + S(18), y + h - S(8), rail, S(2), S(1), C.MarineBord, alpha)
    if restant > 0 then H.Boite(x + S(18), y + h - S(8), rail * restant, S(2), S(1), C.Or, alpha) end
end

hook.Add("LPHud_Echelle", idHUD, function()
    if A.Active then A.Active.plan = nil end
end)

hook.Add("HUDPaint", idHUD, function()
    local annonce = A.Active
    if not annonce then return end
    local t = RealTime() - annonce.debut
    if t >= A.Duree then
        A.Active = nil
        H.HautY(idHUD, 0, 15)
        return
    end
    local w = math.min(S(640), ScrW() - S(32))
    if not annonce.plan or annonce.plan.w ~= w then annonce.plan = miseEnPage(annonce.texte, w) end
    local y = H.HautY(idHUD, annonce.plan.h, 15)
    local alpha = math.floor(255 * math.Clamp(math.min(t / 0.18, (A.Duree - t) / 0.28), 0, 1))
    carte(math.floor((ScrW() - w) / 2), y, annonce.plan, alpha, 1 - t / A.Duree)
end)

if not M then return end
local brouillon, envoi, prochainEssai = "", nil, 0
local saisieActive

net.Receive("LPMod.AnnonceResultat", function()
    local ok, info = net.ReadBool(), net.ReadString()
    if ok and envoi and envoi.brouillon == brouillon then
        brouillon = ""
        if IsValid(saisieActive) then
            saisieActive:SetText("")
            saisieActive:OnValueChange("")
        end
    end
    envoi, prochainEssai = nil, RealTime() + 1
    H.Notifier(info, ok and 4 or 1, 4)
end)

local function construire(zone)
    local P = M.P
    local w = math.min(S(640), zone:GetWide() - S(56))
    local scroll = vgui.Create("DScrollPanel", zone)
    scroll:Dock(FILL)
    scroll:DockMargin(S(22), S(22), zone:GetWide() - w - S(34), S(22))
    M.Defilement(scroll)
    local contenu = scroll:GetCanvas()
    local function libelle(texte, police, couleur)
        local label = vgui.Create("DLabel", contenu)
        label:Dock(TOP)
        label:SetTall(H.Hauteur(police) + S(5))
        label:SetFont(police)
        label:SetTextColor(Color(unpack(couleur)))
        label:SetText(texte)
        return label
    end

    libelle("Message à tous les joueurs connectés", P.Nom, C.Texte)

    local champ = vgui.Create("DPanel", contenu)
    champ:Dock(TOP)
    champ:DockMargin(0, S(8), 0, S(4))
    champ:DockPadding(S(12), S(10), S(12), S(10))
    champ:SetTall(S(92))
    local saisie = vgui.Create("DTextEntry", champ)
    local couleurTexte = Color(unpack(C.Texte))
    local couleurSelection = Color(unpack(C.ActifBord))
    saisieActive = saisie
    saisie:Dock(FILL)
    saisie:SetDrawLanguageID(false)
    saisie:SetMultiline(true)
    saisie:SetUpdateOnType(true)
    saisie:SetFont(P.Texte)
    saisie:SetValue(brouillon)
    champ.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(10), C.Champ, saisie:HasFocus() and C.Or or C.Bord)
    end
    saisie.Paint = function(self)
        self:DrawTextEntryText(couleurTexte, couleurSelection, orLogo)
    end

    local compteur = libelle("", P.Petit, C.TexteGris)
    local apercuTitre = libelle("Aperçu du bandeau en jeu", P.Nom, C.Texte)
    apercuTitre:DockMargin(0, S(20), 0, S(6))
    local apercu = vgui.Create("DPanel", contenu)
    apercu:Dock(TOP)
    local plan, texte
    apercu.Paint = function() carte(0, 0, plan, 255, 1) end

    local pied = vgui.Create("DPanel", contenu)
    pied:Dock(TOP)
    pied:DockMargin(0, S(16), 0, 0)
    pied:SetTall(S(40))
    pied:SetPaintBackground(false)
    local diffuser = M.Bouton(pied)
    diffuser:SetSize(S(172), S(40))
    diffuser.Paint = function(self, bw, bh)
        local actif = self:IsEnabled()
        local fond = actif and (self:IsHovered() and C.Ivoire or C.Or) or C.Champ
        H.Boite(0, 0, bw, bh, S(10), fond)
        H.Texte(envoi and "Diffusion…" or "Diffuser à tous", P.Bouton, bw / 2, (bh - M.L.Bouton) / 2,
            actif and C.Marine or C.TexteGris, 255, 1)
    end
    diffuser.Think = function(self)
        self:SetEnabled(texte ~= nil and envoi == nil and RealTime() >= prochainEssai)
    end
    diffuser.DoClick = function()
        if not texte or envoi or RealTime() < prochainEssai then return end
        local demande = { brouillon = brouillon }
        envoi = demande
        net.Start("LPMod.AnnoncePublier")
        net.WriteString(texte)
        net.SendToServer()
        timer.Simple(5, function()
            if envoi == demande then
                envoi = nil
                H.Notifier("Réponse du serveur indisponible.", 1, 4)
            end
        end)
    end

    local function maj()
        brouillon = saisie:GetValue()
        local erreur, n
        texte, erreur, n = A.Valider(brouillon)
        local compte = n and (n .. " / " .. A.MaxCaracteres) or (A.MaxCaracteres .. " caractères maximum")
        compteur:SetText(brouillon ~= "" and not texte and (erreur .. "  " .. compte) or compte)
        plan = miseEnPage(texte or "Le message du staff s’affichera ici.", w)
        apercu:SetTall(plan.h)
    end
    saisie.OnValueChange = maj
    maj()
end

M.PagesExtra = M.PagesExtra or {}
local page = { id = "annonce_staff", titre = "Annonce staff", icone = "bell", acces = LPMod.Acces.annonces, construire = construire }
for i, ancienne in ipairs(M.PagesExtra) do
    if ancienne.id == page.id then M.PagesExtra[i] = page return end
end
table.insert(M.PagesExtra, page)


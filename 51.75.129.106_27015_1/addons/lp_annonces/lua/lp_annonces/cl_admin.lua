-- oink.industries
-- lua source: addons/lp_annonces/lua/lp_annonces/cl_admin.lua
local A = LPAnnonces
local fenetre
local function demander()
    net.Start("LPAnnonces.Config")
    net.SendToServer()
end
hook.Add("InitPostEntity", "LPAnnonces.Config", demander)
net.Receive("LPAnnonces.Config", function()
    A.Config = util.JSONToTable(net.ReadString()) or A.Config
end)

local blanc, gris = Color(243, 239, 227), Color(155, 164, 185)
local orLogo, fond = Color(198, 163, 94), Color(11, 20, 40)
local carte, bord = Color(19,30,54), Color(34,48,77)
local function ouvrir()
    if not LocalPlayer():IsSuperAdmin() then
        notification.AddLegacy("Accès réservé aux superadmins.", NOTIFY_ERROR, 4)
        return
    end
    if IsValid(fenetre) then fenetre:MakePopup() return end
    local f = vgui.Create("DFrame")
    fenetre = f
    f:SetTitle("")
    f:SetSize(math.min(620, ScrW() - 24), math.min(540, ScrH() - 24))
    f:Center()
    f:MakePopup()
    f.Paint = function(_, w, h)
        draw.RoundedBox(14, 0, 0, w, h, fond)
        draw.SimpleText("Annonces de police", "DermaLarge", 22, 8, blanc)
    end
    local zone = vgui.Create("DScrollPanel", f)
    if LPHud and LPHud.StyliserListe then LPHud.StyliserListe(zone) end
    zone:SetPos(20, 52)
    zone:SetSize(f:GetWide() - 40, f:GetTall() - 62)
    local largeur = zone:GetWide() - 18
    local demi = math.floor((largeur - 14) / 2)
    local function champ(classe, x, y, w, h)
        local p = vgui.Create(classe, zone:GetCanvas())
        p:SetPos(x, y)
        p:SetSize(w, h or 30)
        if classe == "DTextEntry" then
            p:SetTextColor(blanc)
            p.Paint = function(self, l, haut)
                draw.RoundedBox(7, 0, 0, l, haut, self:HasFocus() and orLogo or bord)
                draw.RoundedBox(6, 1, 1, l - 2, haut - 2, carte)
                self:DrawTextEntryText(blanc, bord, orLogo)
            end
        end
        return p
    end
    local function label(s, x, y, w)
        local l = champ("DLabel", x, y, w or largeur, 20)
        l:SetTextColor(gris)
        l:SetText(s)
        return l
    end
    local function choix(options, x, y, w)
        local p = champ("DComboBox", x, y, w)
        for id, texte in SortedPairs(options) do p:AddChoice(texte, id) end
        return p
    end
    local function cocher(s, x, y)
        local p = champ("DCheckBoxLabel", x, y, demi, 26)
        p:SetText(s)
        p:SetTextColor(blanc)
        return p
    end
    local function bouton(s, x, w, principal)
        local b = champ("DButton", x, 424, w, 38)
        b:SetText(s)
        b:SetTextColor(principal and fond or blanc)
        b:SetFont("DermaDefaultBold")
        b.Paint = function(self, l, h)
            draw.RoundedBox(8, 0, 0, l, h, principal and orLogo or Color(38, 55, 83))
            if self:IsHovered() then draw.RoundedBox(8, 0, 0, l, h, Color(255,255,255,20)) end
        end
        return b
    end

    local evenement = champ("DComboBox", 0, 0, demi)
    evenement:SetSortItems(false)
    for _, k in ipairs(A.Ordre) do evenement:AddChoice(A.Types[k].titre, k) end
    local actif = cocher("Diffuser cette annonce", demi + 14, 3)
    label("Destinataires", 0, 40, demi)
    local public = choix(A.Publics, 0, 62, demi)
    local badge = cocher("Afficher la durée de peine en pastille", demi + 14, 64)
    label("Titre", 0, 101)
    local titre = champ("DTextEntry", 0, 122, largeur)
    label("Message principal", 0, 158)
    local message = champ("DTextEntry", 0, 179, largeur)
    label("Détail facultatif", 0, 215)
    local detail = champ("DTextEntry", 0, 236, largeur)
    label("{nom}   •   {motif} pour les recherches et mandats   •   {duree} ou {secondes} pour la peine", 0, 271)
    local tiers = math.floor((largeur - 24) / 3)
    label("Couleur", 0, 301, tiers)
    label("Icône", tiers + 12, 301, tiers)
    label("Affichage en secondes", 2 * tiers + 24, 301, tiers)
    local couleur = choix(A.Couleurs, 0, 323, tiers)
    local icone = choix(A.Icones, tiers + 12, 323, tiers)
    local duree = champ("DNumberWang", 2 * tiers + 24, 323, tiers)
    duree:SetMinMax(2, 30)
    duree:SetDecimals(0)
    local console = cocher("Copier dans la console des destinataires", 0, 359)
    local info = label("Enregistrez avant de changer d’annonce. L’aperçu reste privé.", 0, 391)
    local cle
    local function charger(k, c)
        cle = k
        actif:SetChecked(c.actif)
        badge:SetChecked(c.badge)
        console:SetChecked(c.console)
        titre:SetText(c.titre)
        message:SetText(c.message)
        detail:SetText(c.detail)
        duree:SetValue(c.duree)
        for p, valeur in pairs({ [public] = c.public, [couleur] = c.couleur, [icone] = c.icone }) do
            for i = 1, #p.Choices do
                if p:GetOptionData(i) == valeur then p:ChooseOptionID(i) break end
            end
        end
    end
    evenement.OnSelect = function(_, _, _, k) charger(k, A.Config[k]) end
    evenement:ChooseOptionID(1)
    local function lire()
        local c, erreur = A.Valider({
            actif = actif:GetChecked(), badge = badge:GetChecked(), console = console:GetChecked(),
            duree = tonumber(duree:GetValue()),
            titre = titre:GetValue(), message = message:GetValue(), detail = detail:GetValue(),
            public = public:GetOptionData(public:GetSelectedID()),
            couleur = couleur:GetOptionData(couleur:GetSelectedID()),
            icone = icone:GetOptionData(icone:GetSelectedID()),
        })
        info:SetText(erreur or "L’aperçu est local, même si la diffusion est désactivée.")
        return c
    end
    local function envoyer(k, c)
        net.Start("LPAnnonces.Sauver")
        net.WriteString(k)
        net.WriteBool(c == nil)
        if c then net.WriteString(util.TableToJSON(c)) end
        net.SendToServer()
    end
    bouton("Réinitialiser", 0, tiers).DoClick = function()
        local k = cle
        local ouvrirDialogue = LPHud and LPHud.Confirmer or Derma_Query
        ouvrirDialogue("Rétablir les réglages de « " .. A.Types[k].titre .. " » sur le serveur ?",
            "Annonces de police", "Rétablir", function()
                envoyer(k)
                if IsValid(f) and cle == k then charger(k, A.Defauts[k]) end
            end, "Annuler")
    end
    bouton("Aperçu local", tiers + 12, tiers).DoClick = function()
        local c = lire()
        if not c then return end
        A.Apercu(cle, c)
        f:SetVisible(false)
        timer.Simple(math.min(c.duree, 4), function()
            if IsValid(f) then f:SetVisible(true) f:MakePopup() end
        end)
    end
    bouton("Enregistrer", 2 * tiers + 24, tiers, true).DoClick = function()
        local c = lire()
        if c then envoyer(cle, c) end
    end
end
concommand.Add("lp_annonces_config", ouvrir)


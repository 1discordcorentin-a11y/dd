-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/cl_remboursements.lua
--[[-------------------------------------------------------------------------
    lp_moderation : remboursements (client)
    - Fenêtre « Rembourser » : montant, armes (liste du serveur, recherche),
      motif ; affiche la valeur et la limite du grade (au-delà : demande de
      validation). Ouverte depuis la fiche staff (F6), le TAB et les cartes de tickets.
    - Page « Remboursements » du panneau : historique, demandes en attente,
      Valider / Refuser pour les responsables.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local cfg = LPMod.Config
local A   = LPMod.Acces
local C   = H.Config.Couleurs
local S   = H.S
local T   = LPMod.Tickets
local M   = LPMod.Panneau
local floor, max, min = math.floor, math.max, math.min

local R = LPMod.Remb or {}
LPMod.Remb = R

local P, L = {}, {}
local function polices()
    P.Titre = LPMod.Police("RbTitre", 800, 18)
    P.Nom   = LPMod.Police("RbNom", 700, 13)
    P.Texte = LPMod.Police("RbTexte", 600, 12)
    P.Petit = LPMod.Police("RbPetit", 600, 11)
    P.Badge = LPMod.Police("RbBadge", 700, 10)
    P.Bouton= LPMod.Police("RbBouton", 700, 12)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPMod.Remb", polices)

local function moi() return LocalPlayer() end
local function bouton(parent) local b = vgui.Create("DButton", parent) b:SetText("") b:SetCursor("hand") return b end

---------------------------------------------------------------- fenêtre « Rembourser »
function R.Ouvrir(cible, ticket)
    if not IsValid(cible) then return end
    if not LPMod.Peut(moi(), A.rembourser) then H.Notifier("Tu n'as pas accès aux remboursements.", 1) return end
    if cible == moi() then H.Notifier("Tu ne peux pas te rembourser toi-même.", 1) return end
    local w, h = S(560), S(600)
    local voile, f = T.Fenetre(w, h)
    local armes = LPMod.ArmesRemboursables()
    local choix = {}                    -- classes choisies (ordre d'ajout)
    local maxi = LPMod.RembMax(moi())
    local Rc = cfg.Remboursement
    local montantChamp

    local function montant() return math.Clamp(math.floor(tonumber(montantChamp and montantChamp.saisie:GetValue() or "") or 0), 0, Rc.ArgentMax or 1000000) end
    local function valeur()
        local v = montant()
        for _, c in ipairs(choix) do v = v + ((armes[c] and armes[c].prix) or 0) end
        return v
    end

    local pad = S(24)
    f.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(16), C.F4Fond, C.F4Bord)
        H.Texte("Rembourser · " .. H.Couper(IsValid(cible) and cible:Nick() or "?", P.Titre, pw - S(220)), P.Titre, pad, S(22), C.Texte)
        H.Texte(ticket and ticket > 0 and ("Lié au ticket #" .. ticket) or "Remboursement hors ticket", P.Texte, pad, S(22) + L.Titre + S(6), C.TexteGris)
        H.Texte("Montant (€)", P.Petit, pad, S(78), C.TexteGris)
        H.Texte("Armes (" .. #choix .. "/" .. (Rc.MaxArmes or 5) .. ")", P.Petit, pad, S(150), C.TexteGris)
        -- valeur et limite
        local v = valeur()
        local depasse = maxi and v > maxi
        local yb = ph - S(22) - S(40) - S(16) - L.Nom - S(4) - L.Petit
        H.Texte("Valeur totale : " .. H.Argent(v), P.Nom, pad, yb, C.Texte)
        H.Texte(maxi and ("Ta limite : " .. H.Argent(maxi) .. (depasse and " · au-delà, un responsable devra valider" or "")) or "Pas de limite pour ton grade",
            P.Petit, pad, yb + L.Nom + S(4), depasse and C.Faim or C.TexteDoux)
    end

    -- montant
    montantChamp = T.ZoneTexte(f, S(200), S(38), "0", nil, false)
    montantChamp:SetPos(pad, S(78) + L.Petit + S(6))
    montantChamp.saisie:SetNumeric(true)

    -- armes choisies (puces) + recherche + liste
    local puces = vgui.Create("DPanel", f)
    puces:SetPos(pad, S(150) + L.Petit + S(6)) puces:SetSize(w - pad * 2, S(30))
    puces.Paint = function(_, pw, ph)
        if #choix == 0 then H.Texte("Aucune arme choisie : clique dans la liste.", P.Texte, 0, (ph - L.Texte) / 2, C.TexteDoux) end
    end
    local function majPuces()
        puces:Clear()
        local x = 0
        for i, c in ipairs(choix) do
            local nom = (armes[c] and armes[c].nom) or c
            local bw = H.Largeur(nom, P.Bouton) + S(34)
            local b = bouton(puces)
            b:SetPos(x, S(2)) b:SetSize(bw, S(26))
            b.Paint = function(self, pw, ph)
                H.Boite(0, 0, pw, ph, ph / 2, self:IsHovered() and { 90, 40, 48 } or C.Actif)
                H.Texte(nom, P.Bouton, S(12), (ph - L.Bouton) / 2, C.Texte)
                H.Icone("cross", pw - S(14), ph / 2, S(10), C.TexteGris)
            end
            b.DoClick = function() table.remove(choix, i) majPuces() end
            x = x + bw + S(6)
        end
    end
    local yRech = S(150) + L.Petit + S(6) + S(36)
    local rech = T.ZoneTexte(f, w - pad * 2, S(34), "Rechercher une arme…", nil, false)
    rech:SetPos(pad, yRech)
    local liste = vgui.Create("DScrollPanel", f)
    local yListe = yRech + S(42)
    local hListe = h - yListe - S(22) - S(40) - S(16) - L.Nom - S(4) - L.Petit - S(16) - S(46) - S(10)
    liste:SetPos(pad, yListe) liste:SetSize(w - pad * 2, hListe)
    M.Defilement(liste)
    local function remplir()
        liste:Clear()
        local q = string.lower(rech.saisie:GetValue() or "")
        local tri = {}
        for c, a in pairs(armes) do
            if q == "" or string.find(string.lower(a.nom), q, 1, true) or string.find(string.lower(c), q, 1, true) then tri[#tri + 1] = { c, a } end
        end
        table.sort(tri, function(x, y) return x[2].nom < y[2].nom end)
        for i, e in ipairs(tri) do
            local b = bouton(liste)
            b:SetPos(0, (i - 1) * S(32)) b:SetSize(w - pad * 2 - S(14), S(30))
            b.Paint = function(self, pw, ph)
                H.Boite(0, 0, pw, ph, S(8), self:IsHovered() and C.Survol or C.Carte)
                H.Texte(H.Couper(e[2].nom, P.Texte, pw * 0.6), P.Texte, S(12), (ph - L.Texte) / 2, C.Texte)
                H.Texte(H.Argent(e[2].prix), P.Petit, pw - S(12), (ph - L.Petit) / 2, C.TexteGris, 255, 2)
            end
            b.DoClick = function()
                if #choix >= (Rc.MaxArmes or 5) then H.Notifier("Maximum " .. (Rc.MaxArmes or 5) .. " armes par remboursement.", 1) return end
                choix[#choix + 1] = e[1]
                majPuces()
            end
        end
        if #tri == 0 then
            local v = vgui.Create("DPanel", liste) v:SetSize(w - pad * 2 - S(14), S(40))
            v.Paint = function(_, pw) H.Texte("Aucune arme remboursable trouvée.", P.Texte, pw / 2, S(12), C.TexteDoux, 255, 1) end
        end
    end
    rech.saisie.OnValueChange = remplir
    remplir()

    -- motif
    local motif = T.ZoneTexte(f, w - pad * 2, S(40), "Motif (obligatoire) : ex. mort à cause d'un bug, perte de son stuff…", nil, false)
    motif:SetPos(pad, yListe + hListe + S(10))

    -- boutons
    local bw = (w - pad * 2 - S(10)) / 2
    local an = T.PetitBouton(f, "Annuler", nil, nil, function() voile:Remove() end)
    an:SetSize(bw, S(40)) an:SetPos(pad, h - S(22) - S(40))
    local ok = bouton(f)
    ok:SetSize(bw, S(40)) ok:SetPos(pad + bw + S(10), h - S(22) - S(40))
    ok.Paint = function(self, pw, ph)
        local depasse = maxi and valeur() > maxi
        local c = depasse and C.Faim or C.Vert
        if self:IsHovered() then c = { min(255, c[1] + 18), min(255, c[2] + 18), min(255, c[3] + 18) } end
        H.Boite(0, 0, pw, ph, ph / 2, c)
        H.Texte(depasse and "Demander la validation" or "Rembourser", P.Bouton, pw / 2, (ph - L.Bouton) / 2, C.BoutonTexte, 255, 1)
    end
    ok.DoClick = function()
        if not IsValid(cible) then H.Notifier("Le joueur n'est plus connecté.", 1) return end
        local m = montant()
        local mo = string.Trim(motif.saisie:GetValue() or "")
        if m == 0 and #choix == 0 then H.Notifier("Indique un montant ou choisis des armes.", 1) return end
        if #mo < 5 then H.Notifier("Le motif est obligatoire.", 1) return end
        net.Start("LPMod.Rembourser")
            net.WriteEntity(cible)
            net.WriteUInt(m, 32)
            net.WriteUInt(#choix, 3)
            for _, c in ipairs(choix) do net.WriteString(c) end
            net.WriteString(mo)
            net.WriteUInt(ticket or 0, 32)
        net.SendToServer()
        voile:Remove()
        timer.Simple(0.6, function() if R.Demander then R.Demander() end end)
    end
end

---------------------------------------------------------------- TAB
hook.Add("LPHud_TabOptions", "LPMod.Remb", function(cible, opts)
    if not IsValid(cible) or cible == moi() or not LPMod.Peut(moi(), A.rembourser) then return end
    opts[#opts + 1] = { staff = true, "Rembourser", "money", function()
        if H.Tab and H.Tab.Fermer then H.Tab.Fermer() end
        R.Ouvrir(cible)
    end }
end)

---------------------------------------------------------------- page « Remboursements »
R.lignes = R.lignes or nil
function R.Demander() net.Start("LPMod.RembListe") net.SendToServer() end
function R.EnAttente()
    if not R.lignes or not LPMod.Peut(moi(), A.valider) then return 0 end
    local n = 0
    for _, l in ipairs(R.lignes) do if l.statut == "attente" and l.staffSid ~= moi():SteamID64() then n = n + 1 end end
    return n
end

local STATUTS = { fait = { "Versé", { 70, 190, 110 } }, attente = { "À valider", { 224, 162, 74 } }, refuse = { "Refusé", { 229, 72, 77 } } }

local function decision(id, valider)
    if valider then
        net.Start("LPMod.RembDecision") net.WriteUInt(id, 32) net.WriteBool(true) net.WriteString("") net.SendToServer()
        timer.Simple(0.6, R.Demander)
        return
    end
    local voile, f = T.Fenetre(S(420), S(190))
    f.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(14), C.F4Fond, C.F4Bord)
        H.Texte("Refuser le remboursement #" .. id, P.Nom, S(20), S(18), C.Texte)
        H.Texte("Raison (envoyée au staff qui l'a demandé)", P.Petit, S(20), S(18) + L.Nom + S(6), C.TexteGris)
    end
    local zt = T.ZoneTexte(f, S(380), S(40), "Ex. : preuve insuffisante, déjà remboursé…", nil, false)
    zt:SetPos(S(20), S(18) + L.Nom + S(6) + L.Petit + S(8))
    zt.saisie:RequestFocus()
    local an = T.PetitBouton(f, "Annuler", nil, nil, function() voile:Remove() end)
    an:SetSize(S(185), S(38)) an:SetPos(S(20), S(190) - S(18) - S(38))
    local ok = T.PetitBouton(f, "Refuser", "cross", C.Rouge, function()
        net.Start("LPMod.RembDecision") net.WriteUInt(id, 32) net.WriteBool(false) net.WriteString(zt.saisie:GetValue() or "") net.SendToServer()
        voile:Remove()
        timer.Simple(0.6, R.Demander)
    end)
    ok:SetSize(S(185), S(38)) ok:SetPos(S(20) + S(195), S(190) - S(18) - S(38))
end

local function page(zone)
    local zw, zh = zone:GetSize()
    local pad = S(26)
    local act = T.PetitBouton(zone, "Actualiser", "back", nil, function() R.lignes = nil R.remplir() R.Demander() end)
    act:SetPos(zw - pad - act:GetWide(), S(16))
    zone.Paint = function()
        H.Texte("Remboursements : argent et armes, sans give. Au-delà de la limite du grade, un responsable valide.", P.Texte, pad, S(16) + (S(32) - L.Texte) / 2, C.TexteGris)
    end
    local liste = vgui.Create("DScrollPanel", zone)
    liste:SetPos(pad, S(16) + S(32) + S(14)) liste:SetSize(zw - pad * 2, zh - (S(16) + S(32) + S(14)) - S(14))
    M.Defilement(liste)
    local lw = liste:GetWide() - S(16)
    function R.remplir()
        if not IsValid(liste) then return end
        liste:Clear()
        if not R.lignes then
            local v = vgui.Create("DPanel", liste) v:SetSize(lw, S(60))
            v.Paint = function(_, pw) H.Texte("Chargement…", P.Texte, pw / 2, S(22), C.TexteGris, 255, 1) end
            return
        end
        if #R.lignes == 0 then
            local v = vgui.Create("DPanel", liste) v:SetSize(lw, S(60))
            v.Paint = function(_, pw) H.Texte("Aucun remboursement pour l'instant.", P.Texte, pw / 2, S(22), C.TexteGris, 255, 1) end
            return
        end
        local y = 0
        local valideur = LPMod.Peut(moi(), A.valider)
        for _, l in ipairs(R.lignes) do
            local st = STATUTS[l.statut] or { l.statut, C.TexteGris }
            local r = vgui.Create("DPanel", liste)
            r:SetPos(0, y) r:SetSize(lw, S(64))
            local tx = S(14) + H.Largeur("#" .. l.id, P.Nom) + S(8)
            local nom = H.Couper(l.joueur, P.Nom, lw * 0.35)
            local prefixe = os.date("%d/%m %H:%M", l.t) .. "  ·  par "
            local sx = tx + H.Largeur(nom, P.Nom) + S(10)
            local sy = S(10) + (L.Nom - L.Petit) / 2
            M.LienJoueur(r, tx, S(10), H.Largeur(nom, P.Nom), L.Nom, l.joueurSid, l.joueur)
            local staffX = sx + H.Largeur(prefixe, P.Petit)
            local limite = lw - S(30) - H.Largeur(st[1], P.Badge)
            M.LienJoueur(r, staffX, sy, math.min(limite - staffX, H.Largeur(l.staff, P.Petit)), L.Petit, l.staffSid, l.staff)
            r.Paint = function(_, pw, ph)
                H.Boite(0, 0, pw, ph, S(10), l.statut == "attente" and C.Actif or C.Carte)
                H.Texte("#" .. l.id, P.Nom, S(14), S(10), C.TexteGris)
                H.Texte(nom, P.Nom, tx, S(10), C.Texte)
                H.Texte(prefixe .. l.staff .. (l.decision ~= "" and ("  ·  décision : " .. l.decision) or ""),
                    P.Petit, sx, sy, C.TexteDoux)
                H.Texte(H.Couper(l.desc .. "  —  " .. l.motif, P.Texte, pw - S(300)), P.Texte, S(14), S(10) + L.Nom + S(8), C.TexteGris)
                local sw = H.Largeur(st[1], P.Badge) + S(16)
                H.Boite(pw - S(14) - sw, S(10), sw, S(20), S(10), st[2])
                H.Texte(st[1], P.Badge, pw - S(14) - sw / 2, S(10) + (S(20) - L.Badge) / 2, { 255, 255, 255 }, 255, 1)
            end
            if l.statut == "attente" and valideur and l.staffSid ~= moi():SteamID64() then
                local v = T.PetitBouton(r, "Valider", "check", { 46, 120, 78 }, function() decision(l.id, true) end)
                local n = T.PetitBouton(r, "Refuser", "cross", { 120, 46, 54 }, function() decision(l.id, false) end)
                n:SetPos(lw - S(14) - n:GetWide(), S(64) - S(8) - S(32))
                v:SetPos(lw - S(14) - n:GetWide() - S(6) - v:GetWide(), S(64) - S(8) - S(32))
            end
            y = y + S(70)
        end
    end
    R.remplir()
    R.Demander()
end

net.Receive("LPMod.RembListe", function()
    local l = {}
    for i = 1, net.ReadUInt(7) do
        l[i] = { id = net.ReadUInt(32), t = net.ReadUInt(32), staffSid = net.ReadString(), staff = net.ReadString(), joueurSid = net.ReadString(), joueur = net.ReadString(),
            desc = net.ReadString(), valeur = net.ReadDouble(), motif = net.ReadString(), statut = net.ReadString(), decision = net.ReadString() }
    end
    R.lignes = l
    if R.remplir then R.remplir() end
end)

-- les responsables reçoivent la liste à la connexion (compteur « à valider »)
timer.Create("LPMod.RembAuto", 60, 0, function()
    if IsValid(moi()) and LPMod.Peut(moi(), A.valider) then R.Demander() end
end)
hook.Add("InitPostEntity", "LPMod.Remb", function() timer.Simple(10, function() if LPMod.Peut(moi(), A.valider) then R.Demander() end end) end)

M.PagesExtra = M.PagesExtra or {}
local def = { id = "remboursements", titre = "Remboursements", icone = "money", acces = A.rembourser, construire = page, badge = R.EnAttente }
local present = false
for i, p in ipairs(M.PagesExtra) do if p.id == def.id then M.PagesExtra[i] = def present = true end end
if not present then M.PagesExtra[#M.PagesExtra + 1] = def end


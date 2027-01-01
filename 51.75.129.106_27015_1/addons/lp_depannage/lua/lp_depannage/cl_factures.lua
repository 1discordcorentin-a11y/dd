-- oink.industries
-- lua source: addons/lp_depannage/lua/lp_depannage/cl_factures.lua
--[[-------------------------------------------------------------------------
    lp_depannage : factures (client)
    - D.OuvrirFacture() : fenêtre du dépanneur (clic droit avec la caisse à outils) — client proche, montant, motif.
    - « LPDep_Demande » : fenêtre du client — montant, motif, temps restant, Refuser / Payer.
    Interface : kit de lp_economie (LPBanque.UI : bleu nuit, Manrope) ; secours Derma si absent.
    Le client n'envoie que son choix : le serveur revérifie tout (sv_factures.lua).
---------------------------------------------------------------------------]]
local D = LPDep
local cfg = D.Config
local F = cfg.Facture

local function UI() local B = LPBanque and LPBanque.UI if B and B.Pret and B.Pret() then return B end end

local function prochesJoueurs()
    local moi = LocalPlayer()
    local l = {}
    for _, p in ipairs(player.GetAll()) do
        if p ~= moi and p:Alive() and not p:IsBot() then
            local d = p:GetPos():Distance(moi:GetPos())
            if d <= F.Distance then l[#l + 1] = { ply = p, d = d } end
        end
    end
    table.sort(l, function(a, b) return a.d < b.d end)
    return l
end

---------------------------------------------------------------- fenêtre du dépanneur
function D.OuvrirFacture()
    if IsValid(D.FenetreFacture) then return end
    local B = UI()
    local liste = prochesJoueurs()
    if #liste == 0 then
        notification.AddLegacy("Aucun client à proximité.", NOTIFY_ERROR, 3)
        surface.PlaySound("buttons/button10.wav")
        return
    end
    -- client présélectionné : celui qu'on vise, sinon le plus proche
    local vise = LocalPlayer():GetEyeTrace().Entity
    local choix = liste[1].ply
    for _, e in ipairs(liste) do if e.ply == vise then choix = vise end end

    if not B then   -- secours
        local ouvrirDialogue = LPHud and LPHud.DemanderTexte or Derma_StringRequest
        ouvrirDialogue("Facture", "Montant (€) pour " .. D.Nom(choix), "", function(t)
            local m = math.floor(tonumber(t) or 0)
            if m < F.Min or m > F.Max then return end
            net.Start("LPDep_Facture") net.WriteEntity(choix) net.WriteUInt(m, 16) net.WriteString(F.Motifs[1]) net.SendToServer()
        end)
        return
    end
    local S, C, P, LH, H = B.S, B.C, B.P, B.LH, LPHud
    local W = S(460)
    -- hauteur exacte avant l'ouverture (la fenêtre est centrée à l'ouverture) : lignes de puces de motif
    local lignes, xl = 1, S(24)
    for _, m in ipairs(F.Motifs) do
        local wb = H.Largeur(m, P.Petit) + S(22)
        if xl + wb > W - S(24) then lignes, xl = lignes + 1, S(24) end
        xl = xl + wb + S(6)
    end
    local Hh = S(100) + S(44) * math.min(#liste, 4) + S(6) + S(30) * (lignes - 1) + S(38) + S(42) + S(24)
    local voile, f = B.Ouvrir(W, Hh, { garder = function() return IsValid(LocalPlayer()) and LocalPlayer():Alive() and D.EstDepanneur(LocalPlayer()) end })
    D.FenetreFacture = voile
    local motif = F.Motifs[1]
    f.Paint = function(self, w, h)
        H.Boite(0, 0, w, h, S(18), C.Fond, 250)
        H.Texte("Facture", P.Titre, S(24), S(20), C.Texte)
        H.Texte("Le client accepte ou refuse ; paiement par carte, sinon en liquide.", P.Petit, S(24), S(20) + LH.Titre + S(2), C.Gris)
        H.Texte("CLIENT", P.Label, S(24), S(84), C.Doux)
    end
    -- clients
    local y = S(100)
    for i, e in ipairs(liste) do
        if i > 4 then break end
        local b = vgui.Create("DButton", f)
        b:SetText("")
        b:SetPos(S(24), y)
        b:SetSize(W - S(48), S(38))
        b.survol = 0
        b.Paint = function(self, w, h)
            self.survol = B.Approche(self.survol, self:IsHovered() and 1 or 0, 14)
            local sel = choix == e.ply
            H.Boite(0, 0, w, h, S(10), sel and C.Actif or H.Melange(C.Carte, C.Actif, self.survol * 0.5))
            if sel then H.Boite(S(4), S(10), S(4), h - 2 * S(10), S(2), C.Ambre) end
            H.Texte(IsValid(e.ply) and D.Nom(e.ply) or "?", P.Gras, S(16), (h - LH.Gras) / 2, C.Texte)
            H.Texte(math.floor(e.d / 52.5 + 0.5) .. " m", P.Petit, w - S(14), (h - LH.Petit) / 2, C.Gris, 255, 2)
        end
        b.DoClick = function() choix = e.ply surface.PlaySound("ui/buttonclickrelease.wav") end
        y = y + S(44)
    end
    -- motif (puces) + montant
    y = y + S(6)
    local x = S(24)
    for _, m in ipairs(F.Motifs) do
        local wb = H.Largeur(m, P.Petit) + S(22)
        if x + wb > W - S(24) then x = S(24) y = y + S(30) end
        local b = vgui.Create("DButton", f)
        b:SetText("")
        b:SetPos(x, y)
        b:SetSize(wb, S(26))
        b.Paint = function(self, w, h)
            local sel = motif == m
            H.Boite(0, 0, w, h, h / 2, sel and C.Ambre or C.Champ)
            H.Texte(m, P.Petit, w / 2, (h - LH.Petit) / 2, sel and { 30, 22, 10 } or C.Gris, 255, 1)
        end
        b.DoClick = function() motif = m end
        x = x + wb + S(6)
    end
    y = y + S(38)
    local champ = B.Champ(f, string.format("Montant en € (%d à %d)", F.Min, F.Max))
    champ:SetPos(S(24), y)
    champ:SetSize(W - S(48) - S(150), S(42))
    champ:SetNumeric(true)
    local envoyer = B.Bouton(f, "Envoyer", "primaire", function()
        local m = math.floor(tonumber(champ:GetValue()) or 0)
        if m < F.Min or m > F.Max then
            surface.PlaySound("buttons/button10.wav")
            return notification.AddLegacy(string.format("Montant entre %d et %d €.", F.Min, F.Max), NOTIFY_ERROR, 3)
        end
        if not IsValid(choix) then return voile:Fermer() end
        net.Start("LPDep_Facture") net.WriteEntity(choix) net.WriteUInt(m, 16) net.WriteString(motif) net.SendToServer()
        voile:Fermer()
    end)
    envoyer:SetPos(W - S(24) - S(140), y)
    envoyer:SetSize(S(140), S(42))
    champ:RequestFocus()
end

---------------------------------------------------------------- fenêtre du client
net.Receive("LPDep_Demande", function()
    local id, de, montant, motif, duree = net.ReadUInt(32), net.ReadEntity(), net.ReadUInt(16), net.ReadString(), net.ReadUInt(16)
    local fin = RealTime() + duree
    local nom = IsValid(de) and D.Nom(de) or "Dépanneur"
    local function repondre(ok)
        net.Start("LPDep_Reponse") net.WriteUInt(id, 32) net.WriteBool(ok) net.SendToServer()
    end
    surface.PlaySound("buttons/button17.wav")
    if IsValid(D.FenetreDemande) then D.FenetreDemande:Remove() end
    local B = UI()
    if not B then
        local ouvrirDialogue = LPHud and LPHud.Confirmer or Derma_Query
        ouvrirDialogue(string.format("%s te présente une facture de %d € (%s).", nom, montant, motif), "Facture",
            "Payer", function() repondre(true) end, "Refuser", function() repondre(false) end)
        return
    end
    local S, C, P, LH, H = B.S, B.C, B.P, B.LH, LPHud
    local W, Hh = S(420), S(250)
    local repondu = false
    local voile, f = B.Ouvrir(W, Hh, {
        garder = function() return RealTime() < fin end,
        fermer = function() if not repondu then repondu = true repondre(false) end end,
    })
    D.FenetreDemande = voile
    f.Paint = function(self, w, h)
        H.Boite(0, 0, w, h, S(18), C.Fond, 250)
        H.Boite(S(24), S(4), w - 2 * S(24), S(4), S(2), C.Ambre)
        H.Texte("FACTURE · DÉPANNAGE", P.Label, S(24), S(22), C.Ambre)
        H.Texte(nom, P.Moyen, S(24), S(22) + LH.Label + S(6), C.Texte)
        H.Texte(motif, P.Texte, S(24), S(22) + LH.Label + S(6) + LH.Moyen + S(2), C.Gris)
        H.Texte(B.Argent(montant), P.Grand, S(24), S(108), C.Texte)
        local reste = math.max(0, fin - RealTime())
        H.Texte(string.format("Expire dans %d s", math.ceil(reste)), P.Petit, w - S(24), S(122), C.Doux, 255, 2)
        H.Boite(S(24), S(160), (w - S(48)) * reste / duree, S(3), 1, C.Ambre, 160)
    end
    local refuser = B.Bouton(f, "Refuser", "fantome", function() repondu = true repondre(false) voile:Fermer() end)
    refuser:SetPos(S(24), Hh - S(24) - S(42))
    refuser:SetSize((W - S(60)) / 2, S(42))
    local payer = B.Bouton(f, "Payer " .. B.Argent(montant), "succes", function() repondu = true repondre(true) voile:Fermer() end)
    payer:SetPos(S(36) + (W - S(60)) / 2, Hh - S(24) - S(42))
    payer:SetSize((W - S(60)) / 2, S(42))
end)


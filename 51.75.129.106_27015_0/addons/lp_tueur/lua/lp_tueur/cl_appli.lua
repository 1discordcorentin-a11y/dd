-- oink.industries
-- lua source: addons/lp_tueur/lua/lp_tueur/cl_appli.lua
--[[-------------------------------------------------------------------------
    lp_tueur : appli « Contrats » du téléphone (CLIENT) — boîte à outils de lp_telephone 1.7.0 (LPTel.UI)
    Écrans :
      contrats            client : ses commandes (statut, annuler) ; tueur à gages : son contrat + contrats disponibles
      contrats_commander  nom de la cible, raison, prix → commande (argent bloqué)
    Alertes (net LPTueur.Evt) : bandeau du téléphone ou notification ; repère = itinéraire GPS du téléphone (LPTel.AllerA).
    Le serveur vérifie tout : l'interface ne fait que proposer.
---------------------------------------------------------------------------]]
local cfg = LPTueur.Config
local OP, S = LPTueur.OP, LPTueur.S
local EVT = { ALERTE = 1, REPERE = 2, MAJ = 3 }

LPTueur.E = LPTueur.E or nil
LPTueur.Badge = LPTueur.Badge or 0

local function notifier(texte, erreur)
    if LPTel and LPTel.UI and LPTel.UI.Ouvert() then return LPTel.UI.Bandeau(texte, erreur and "erreur" or nil) end
    if LPHud and LPHud.Notifier then LPHud.Notifier(texte, erreur and 1 or 0, 7) else notification.AddLegacy(texte, erreur and 1 or 0, 7) end
end

net.Receive("LPTueur.Evt", function()
    local typ = net.ReadUInt(3)
    if typ == EVT.ALERTE then
        local texte, erreur = net.ReadString(), net.ReadBool()
        notifier(texte, erreur)
        surface.PlaySound(erreur and "buttons/button10.wav" or "buttons/button14.wav")
        if not (LPTel and LPTel.UI and LPTel.UI.Ouvert()) then LPTueur.Badge = (LPTueur.Badge or 0) + 1 end
        hook.Run("LPTueur_Maj")
    elseif typ == EVT.REPERE then
        local nom, pos = net.ReadString(), net.ReadVector()
        LPTueur.Repere = { nom = nom, pos = pos }
        if LPTel and LPTel.AllerA then LPTel.AllerA("Dernière position : " .. nom, pos, "autre") end
    elseif typ == EVT.MAJ then
        hook.Run("LPTueur_Maj")
    end
end)

local function installer()
    if not (LPTel and LPTel.UI and LPTel.UI.Ecrans and LPTel.Action and LPTel.UI.LigneG) then return false end
    local UI = LPTel.UI
    local E = UI.Ecrans
    local U, C, F = UI.U, UI.C, UI.F
    local Melange = UI.Melange
    local floor = math.floor
    local FOND = { 120, 22, 30 }        -- rouge sombre

    ---------------------------------------------------------------- données
    local function courant()
        local c = UI.Courant()
        return UI.Ouvert() and IsValid(c) and string.sub(c.nom or "", 1, 8) == "contrats" and c or nil
    end
    local enCharge = false
    local function recharger()
        if enCharge then return end
        enCharge = true
        LPTel.Action(OP.ETAT, nil, function(ok, _, d)
            enCharge = false
            if ok then LPTueur.E = d end
            local c = courant()
            if c and c.def.Remplir then c.def.Remplir(c) end
        end)
    end
    hook.Add("LPTueur_Maj", "LPTueur.Appli", function() if courant() then recharger() end end)
    local function action(op, ecrire, apres)
        LPTel.Action(op, ecrire, function(ok, message)
            if message and message ~= "" then UI.Bandeau(message, not ok and "erreur" or nil) end
            if apres then apres(ok) end
            recharger()
        end)
    end

    ---------------------------------------------------------------- éléments (style groupé iOS)
    local function liste(p, y) return UI.Defiler(p, U(16), y, p:GetWide() - U(32), p:GetTall() - y - U(30)) end
    local function section(l, texte) return UI.Section(l, texte, (l.n or 0) == 0) end
    local function vide(l, titre, texte)
        UI.Ligne(l, U(76), function(self, lw, lh)
            UI.TexteV(titre, F.Nom, lw / 2, lh / 2 - (texte and U(10) or 0), C.Texte, 255, 1)
            if texte then UI.TexteV(texte, F.Petit, lw / 2, lh / 2 + U(12), C.Gris, 255, 1) end
        end)
    end
    local function boutonDans(ligne, texte, style, fn, icone, place)
        local b = UI.Bouton(ligne, texte, style, fn, icone)
        local avant = ligne.PerformLayout
        ligne.PerformLayout = function(self, lw, lh)
            if avant then avant(self, lw, lh) end
            local x, y, w, h = place(lw, lh)
            b:SetPos(x, y) b:SetSize(w, h)
        end
        return b
    end
    local function confirmer(self, texte)
        if self.confirme and RealTime() - self.confirme < 4 then return true end
        self.confirme = RealTime()
        UI.Bandeau(texte, "erreur")
        return false
    end
    local COULEURS = { ouvert = C.Ambre, accepte = C.Bleu, rempli = C.Vert, annule = C.Gris, expire = C.Gris }

    ---------------------------------------------------------------- accueil
    E.contrats = {
        Construire = function(p)
            LPTueur.Badge = 0
            local e = LPTueur.E
            local boutons = nil
            if not (e and e.tueur) then
                boutons = { { icone = "plus", nom = "Commander un contrat", fn = function() UI.Aller("contrats_commander") end } }
            end
            local y = UI.Entete(p, nil, "Contrats", boutons)
            p.liste = liste(p, y)
            if e then E.contrats.Remplir(p) else vide(p.liste, "Chargement…") end
            recharger()
        end,
        Remplir = function(p)
            local l = p.liste
            if not IsValid(l) then return end
            l:Clear() l.n = 0
            local e = LPTueur.E
            if not e then return vide(l, "Chargement…") end
            if e.tueur then
                -- tueur à gages : son contrat en cours
                local m = e.mien
                if m then
                    section(l, "Contrat en cours")
                    local carte = UI.Ligne(l, U(196), function(self, lw, lh)
                        UI.DegradeArrondi(0, U(4), lw, lh - U(8), U(18), Melange(FOND, C.Ecran, 0.05), Melange(FOND, C.Ecran, 0.6))
                        UI.TexteV("CIBLE", F.Micro, U(18), U(26), C.Blanc, 170)
                        UI.TexteV(UI.Couper(m.cible, F.Moyen, lw - U(36)), F.Moyen, U(18), U(50), C.Blanc)
                        local lignes = UI.Lignes("« " .. m.raison .. " »", F.Petit, lw - U(36), 2)
                        local ty = U(70)
                        for _, li in ipairs(lignes) do UI.Texte(li, F.Petit, U(18), ty, C.Blanc, 200) ty = ty + UI.Haut(F.Petit) end
                        UI.TexteV(LPTueur.Argent(m.prix), F.TexteG, U(18), U(118), C.Blanc)
                        local reste = m.reste - (RealTime() - (p.t0 or RealTime()))
                        UI.TexteV("reste " .. LPTueur.Duree(reste), F.Petit, lw - U(18), U(118), C.Blanc, 190, 2)
                    end)
                    carte:SetMouseInputEnabled(true)
                    p.t0 = RealTime()
                    if m.pos then
                        boutonDans(carte, "Itinéraire", "clair", function()
                            if LPTel.AllerA then LPTel.AllerA("Dernière position : " .. m.cible, Vector(m.pos[1], m.pos[2], m.pos[3]), "autre") end
                        end, "nav", function(lw, lh) return U(14), lh - U(54), (lw - U(38)) / 2, U(38) end)
                    end
                    boutonDans(carte, "Abandonner", "neutre", function(self)
                        if not confirmer(self, "Touche encore : le client sera remboursé.") then return end
                        action(OP.ABANDONNER, function() net.WriteUInt(m.id, 32) end)
                    end, "x", function(lw, lh)
                        if not m.pos then return U(14), lh - U(54), lw - U(28), U(38) end
                        return U(24) + (lw - U(38)) / 2, lh - U(54), (lw - U(38)) / 2, U(38)
                    end)
                    UI.Pied(l, "Payé quand tu tues la cible toi-même. Position donnée une seule fois, à l'acceptation : à toi de la pister.")
                end
                section(l, "Contrats disponibles")
                if #e.dispo == 0 then vide(l, "Aucun contrat", "Tu seras prévenu à chaque nouvelle commande") end
                for _, d in ipairs(e.dispo) do
                    local lignes = UI.Lignes("« " .. d.raison .. " »", F.Petit, l:GetWide() - U(32), 3)
                    local hTexte = #lignes * UI.Haut(F.Petit)
                    local ligne = UI.LigneG(l, U(70) + hTexte + (m and 0 or U(48)), function(self, lw, lh)
                        UI.TexteV(UI.Couper(d.cible, F.Nom, lw - U(150)), F.Nom, U(16), U(24), C.Texte)
                        UI.TexteV(LPTueur.Argent(d.prix), F.PetitG, lw - U(16), U(24), C.Vert, 255, 2)
                        local ty = U(40)
                        for _, li in ipairs(lignes) do UI.Texte(li, F.Petit, U(16), ty, C.Gris) ty = ty + UI.Haut(F.Petit) end
                        UI.Texte("expire dans " .. LPTueur.Duree(d.reste), F.Petit, U(16), ty + U(4), C.Doux)
                    end, nil, U(16))
                    if not m then
                        boutonDans(ligne, "Accepter", "primaire", function(self)
                            if not confirmer(self, "Touche encore pour accepter ce contrat.") then return end
                            action(OP.ACCEPTER, function() net.WriteUInt(d.id, 32) end)
                        end, "check", function(lw, lh) return U(14), lh - U(46), lw - U(28), U(36) end)
                    end
                end
                UI.Pied(l, "Le client reste anonyme. Une seule mission à la fois ; " .. LPTueur.Duree(cfg.DelaiExecution) .. " pour la remplir.")
                return
            end
            -- client
            local ln = UI.LigneG(l, U(52), function(self, lw, lh)
                UI.Brillant(U(14), lh / 2 - U(15), U(30), U(30), U(8), FOND)
                UI.Ico("plus", U(29), lh / 2, 16, C.Blanc)
                UI.TexteV("Commander un contrat", F.Nom, U(58), lh / 2, C.Texte)
                UI.Chevron(lw - U(18), lh / 2)
            end, function() UI.Aller("contrats_commander") end, U(58))
            section(l, "Mes commandes")
            if #e.commandes == 0 then vide(l, "Aucune commande") end
            for _, c in ipairs(e.commandes) do
                local ouvert = c.statut == S.OUVERT
                local ligne = UI.LigneG(l, ouvert and U(104) or U(58), function(self, lw, lh)
                    UI.TexteV(UI.Couper(c.cible, F.Nom, lw - U(140)), F.Nom, U(16), U(20), C.Texte)
                    UI.TexteV(LPTueur.Argent(c.prix), F.Texte, lw - U(16), U(20), C.Gris, 255, 2)
                    UI.TexteV(LPTueur.LIBELLES[c.statut] or c.statut, F.Petit, U(16), U(40), COULEURS[c.statut] or C.Gris)
                end, nil, U(16))
                if ouvert then
                    boutonDans(ligne, "Annuler", "neutre", function(self)
                        if not confirmer(self, "Touche encore pour annuler (remboursé).") then return end
                        action(OP.ANNULER, function() net.WriteUInt(c.id, 32) end)
                    end, "x", function(lw, lh) return U(14), lh - U(46), lw - U(28), U(36) end)
                end
            end
            UI.Pied(l, "Payé en liquide à la commande, versé au tueur seulement si la cible meurt de sa main. Remboursé si personne "
                .. "ne prend le contrat en " .. LPTueur.Duree(cfg.DelaiAcceptation) .. " ou s'il n'est pas rempli en " .. LPTueur.Duree(cfg.DelaiExecution) .. ".")
        end,
    }

    ---------------------------------------------------------------- commander
    E.contrats_commander = {
        Construire = function(p)
            local w = p:GetWide()
            local y = UI.Entete(p, "Contrats", "Commander")
            local cible = UI.Champ(p, "Prénom et nom de la cible", 60)
            cible:SetPos(U(16), y) cible:SetSize(w - U(32), U(44))
            local raison = UI.Champ(p, "Raison (" .. cfg.RaisonMin .. " caractères minimum)", cfg.RaisonMax)
            raison:SetPos(U(16), y + U(54)) raison:SetSize(w - U(32), U(44))
            local prix = UI.Champ(p, "Prix en € (" .. LPTueur.Argent(cfg.PrixMin) .. " minimum)", 7)
            prix:SetNumeric(true)
            prix:SetPos(U(16), y + U(108)) prix:SetSize(w - U(32), U(44))
            local function montant() return math.floor(tonumber(prix:GetText()) or 0) end
            local b = UI.Bouton(p, function() local n = montant() return n > 0 and ("Commander · " .. LPTueur.Argent(n)) or "Commander" end, "danger", function(self)
                local n = montant()
                if string.Trim(cible:GetText()) == "" then return UI.Bandeau("Écris le nom de la cible.", "erreur") end
                if n < cfg.PrixMin then return UI.Bandeau("Prix minimum : " .. LPTueur.Argent(cfg.PrixMin) .. ".", "erreur") end
                if not confirmer(self, "Touche encore : " .. LPTueur.Argent(n) .. " seront retirés de ton liquide.") then return end
                self.actif = false
                LPTel.Action(OP.COMMANDER, function()
                    net.WriteString(cible:GetText()) net.WriteString(raison:GetText()) net.WriteUInt(n, 32)
                end, function(ok, message)
                    if IsValid(self) then self.actif = true end
                    if message ~= "" then UI.Bandeau(message, not ok and "erreur" or nil) end
                    if ok and IsValid(p) then UI.Retour() end
                end)
            end, "send")
            b:SetPos(U(16), y + U(168)) b:SetSize(w - U(32), U(50))
            local info = vgui.Create("DPanel", p)
            info:SetPos(U(16), y + U(230)) info:SetSize(w - U(32), U(120))
            info:SetMouseInputEnabled(false)
            info.Paint = function(self, iw)
                local lignes = UI.Lignes("L'argent est bloqué tout de suite et versé au tueur seulement s'il tue lui-même la cible. "
                    .. "Remboursé sinon. Le tueur ne sait pas qui a commandé. La cible doit être en ville.", F.Petit, iw, 5)
                local ty = 0
                for _, li in ipairs(lignes) do UI.Texte(li, F.Petit, 0, ty, C.Gris) ty = ty + UI.Haut(F.Petit) end
            end
        end,
    }

    ---------------------------------------------------------------- icône sur l'accueil
    if LPTel.AjouterAppli then
        LPTel.AjouterAppli("contrats", { nom = "Contrats", ecran = "contrats", icone = "lock", fond = FOND,
            badge = function() return LPTueur.Badge or 0 end })
    end
    return true
end

hook.Add("Initialize", "LPTueur.Appli", function()
    if not installer() then
        timer.Simple(3, function() if not installer() then print("[LP:tueur] téléphone 1.7.0 introuvable : appli Contrats inactive") end end)
    end
end)
if GAMEMODE and LPTel and LPTel.UI then installer() end


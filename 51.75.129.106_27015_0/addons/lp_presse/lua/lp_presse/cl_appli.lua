-- oink.industries
-- lua source: addons/lp_presse/lua/lp_presse/cl_appli.lua
--[[-------------------------------------------------------------------------
    lp_presse : client — appli « Liberty Info » du téléphone (lp_telephone 1.6.1 et plus : LPTel.AjouterAppli)
    Écrans : lpinfo (directs + articles) · lpinfo_article (lecture) · lpinfo_direct (regarder un direct)
    Sans lp_telephone : rien ici, la fenêtre !presse fait tout.
---------------------------------------------------------------------------]]
local P = LPPresse
local cfg = P.Config

local function brancher()
    local T = LPTel
    if not (T and T.UI and T.UI.Ecrans and T.AjouterAppli) then return false end
    local UI = T.UI
    local E, U, C, F = UI.Ecrans, UI.U, UI.C, UI.F
    if E.lpinfo then return true end
    local ROUGE = { 229, 40, 58 }

    T.AjouterAppli("lpinfo", { nom = cfg.Media, ecran = "lpinfo", icone = "camera", fond = ROUGE,
        badge = function() return #P.DirectsEnCours() end })

    -- accueil de l'appli
    E.lpinfo = {
        Construire = function(p)
            local w, h = p:GetWide(), p:GetTall()
            local boutons = {}
            if P.EstJournaliste(LocalPlayer()) then
                boutons[1] = { icone = "pencil", nom = "Rédaction", fond = ROUGE, fn = function() UI.Fermer() P.OuvrirRedaction("ecrire") end }
            end
            local y = UI.Entete(p, nil, cfg.Media, boutons)
            p.liste = UI.Defiler(p, U(10), y, w - U(20), h - y - U(30))
            E.lpinfo.Remplir(p)
            P.DemanderListe()
            hook.Add("LPPresse_Liste", p, function() E.lpinfo.Remplir(p) end)
            p.nbDirects = #P.DirectsEnCours()
            p.Think = function(self)
                local n = #P.DirectsEnCours()
                if n ~= self.nbDirects then self.nbDirects = n E.lpinfo.Remplir(self) end
            end
        end,
        Remplir = function(p)
            local l = p.liste
            l:Clear()
            l.n = 0
            local directs = P.DirectsEnCours()
            if #directs > 0 then
                UI.Section(l, "En direct", true)
                for _, j in ipairs(directs) do
                    UI.LigneG(l, U(64), function(self, lw, lh)
                        if not IsValid(j) then return end
                        local pulse = 0.55 + 0.45 * math.sin(RealTime() * 4)
                        UI.Boite(U(16), lh / 2 - U(6), U(12), U(12), U(6), ROUGE, 255 * pulse)
                        UI.TexteV(UI.Couper(j:GetNW2String("lpp_titre", ""), F.Nom, lw - U(80)), F.Nom, U(40), lh / 2 - U(9), C.Texte)
                        local n = j:GetNW2Int("lpp_spect", 0)
                        UI.TexteV("EN DIRECT · " .. P.Duree(CurTime() - j:GetNW2Float("lpp_debut", CurTime())) .. " · " .. n .. " spectateur" .. (n > 1 and "s" or ""),
                            F.Petit, U(40), lh / 2 + U(11), ROUGE)
                        UI.Chevron(lw - U(20), lh / 2)
                    end, function()
                        if j == LocalPlayer() then return UI.Bandeau("C'est ton direct.") end
                        UI.Aller("lpinfo_direct", { j = j })
                    end, U(40))
                end
            end
            UI.Section(l, "À la une", #directs == 0)
            if #P.Liste == 0 then
                UI.Pied(l, "Aucun article pour le moment.")
                return
            end
            for _, a in ipairs(P.Liste) do
                local c = cfg.Categories[a.cat] or cfg.Categories[1]
                local lignes = UI.Lignes(a.titre, F.Nom, l:GetWide() - U(40), 3)
                UI.LigneG(l, U(46) + #lignes * UI.Haut(F.Nom), function(self, lw, lh)
                    UI.TexteV(c.nom:upper(), F.Badge, U(16), U(18), c.couleur)
                    local y = U(30)
                    for _, li in ipairs(lignes) do UI.Texte(li, F.Nom, U(16), y, C.Texte) y = y + UI.Haut(F.Nom) end
                    UI.TexteV(a.auteur .. " · " .. P.Quand(a.publie), F.Petit, U(16), lh - U(14), C.Gris)
                end, function() UI.Aller("lpinfo_article", { a = a }) end)
            end
        end,
    }

    -- lecture d'un article
    E.lpinfo_article = {
        Construire = function(p, params)
            local a = params.a
            local w, h = p:GetWide(), p:GetTall()
            local y = UI.Entete(p, cfg.Media, nil)
            local d = UI.Defiler(p, U(14), y, w - U(28), h - y - U(30))
            local z = vgui.Create("DPanel")
            z:Dock(TOP)
            z:SetTall(h)
            z.Paint = function(self, zw)
                local corps = P.Corps[a.id]
                local cle = (corps and corps.texte or "") .. zw
                if self.cle ~= cle then
                    self.cle = cle
                    self.t = UI.Lignes(a.titre, F.Moyen, zw - U(8), 4)
                    self.c = a.chapo ~= "" and UI.Lignes(a.chapo, F.TexteG, zw - U(8), 8) or {}
                    self.b = corps and UI.Lignes(corps.texte, F.Texte, zw - U(8), 400) or {}
                end
                local c = cfg.Categories[a.cat] or cfg.Categories[1]
                UI.Texte(c.nom:upper(), F.Badge, U(2), U(2), c.couleur)
                local yy = U(20)
                for _, l in ipairs(self.t) do UI.Texte(l, F.Moyen, U(2), yy, C.Texte) yy = yy + UI.Haut(F.Moyen) + U(2) end
                UI.Texte("Par " .. a.auteur .. " · " .. P.Quand(a.publie), F.Petit, U(2), yy + U(4), C.Gris)
                yy = yy + U(30)
                for _, l in ipairs(self.c) do UI.Texte(l, F.TexteG, U(2), yy, C.Texte) yy = yy + UI.Haut(F.TexteG) end
                if #self.c > 0 then yy = yy + U(12) end
                if not corps then UI.Texte("Chargement…", F.Texte, U(2), yy, C.Gris) return end
                for _, l in ipairs(self.b) do UI.Texte(l, F.Texte, U(2), yy, { 214, 218, 226 }) yy = yy + UI.Haut(F.Texte) end
                yy = yy + U(16)
                if IsValid(self.retirer) then self.retirer:SetVisible(corps.retirer == true) self.retirer:SetPos(0, yy) yy = yy + U(50) end
                if self:GetTall() ~= yy + U(20) then self:SetTall(yy + U(20)) end
            end
            z.retirer = UI.Bouton(z, "Retirer l'article", "danger", function(b)
                if not b.confirme then b.confirme = true return UI.Bandeau("Clique encore pour retirer l'article.", "erreur") end
                P.Action(P.OP.RETIRER, function() net.WriteUInt(a.id, 32) end)
                UI.Retour()
            end, "trash")
            z.retirer:SetSize(U(200), U(38))
            z.retirer:SetVisible(false)
            d:AddItem(z)
            if not P.Corps[a.id] then P.Lire(a.id) end
        end,
    }

    -- regarder un direct
    E.lpinfo_direct = {
        Fond = function(self, w, h) UI.Boite(0, 0, w, h, 0, { 0, 0, 0 }) end,
        Construire = function(p, params)
            local j = params.j
            local w, h = p:GetWide(), p:GetTall()
            local y = UI.Entete(p, cfg.Media, nil)
            P.Regarder(j)
            local ih = math.floor((w - U(12)) * 9 / 16)
            local img = vgui.Create("DPanel", p)
            img:SetPos(U(6), y + U(10))
            img:SetSize(w - U(12), ih)
            img.Paint = function(self, iw, ihh)
                local jj = P.JRegarde()
                if not jj then
                    UI.Boite(0, 0, iw, ihh, U(10), { 11, 20, 40 })
                    UI.TexteV(IsValid(j) and j:GetNW2Bool("lpp_direct", false) and "Connexion au direct…" or "Direct terminé", F.TexteG, iw / 2, ihh / 2, C.Gris, 255, 1)
                    return
                end
                P.Besoin()
                P.DessinerDirect(0, 0, iw, ihh, jj, ihh / 360)
            end
            local info = vgui.Create("DPanel", p)
            info:SetPos(U(16), y + U(20) + ih)
            info:SetSize(w - U(32), U(70))
            info.Paint = function(self, iw)
                if not IsValid(j) then return end
                UI.TexteV(UI.Couper(j:GetNW2String("lpp_titre", ""), F.Moyen, iw), F.Moyen, 0, U(14), C.Texte)
                UI.TexteV("Tu entends le reporter et les voix autour de la caméra.", F.Petit, 0, U(42), C.Gris)
            end
            local plein = UI.Bouton(p, "Plein écran", "primaire", function()
                p.versPlein = true
                UI.Fermer()
                P.PleinEcran()
            end, "image")
            plein:SetPos(U(16), y + U(100) + ih)
            plein:SetSize(w - U(32), U(46))
            local quitter = UI.Bouton(p, "Quitter le direct", "danger", function() UI.Retour() end, "x")
            quitter:SetPos(U(16), y + U(156) + ih)
            quitter:SetSize(w - U(32), U(46))
            p.OnRemove = function(self) if not self.versPlein then P.ArreterDeRegarder() end end
        end,
    }
    return true
end

hook.Add("Initialize", "LPPresse.Appli", function() timer.Simple(1, function() if not brancher() then timer.Simple(5, brancher) end end) end)
timer.Simple(3, brancher)       -- rechargement à chaud


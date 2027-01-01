-- oink.industries
-- lua source: addons/lp_telephone/lua/lp_telephone/cl_ecrans.lua
--[[-------------------------------------------------------------------------
    lp_telephone : écrans (CLIENT) — v1.1
    verrouillage · accueil · messages · conversation · nouveau · contacts · contact · reglages · code · banque
    Chaque écran : { Construire(p, params), Fond?, Think?, MiseAJour?, Message?, Barre?, Pret? }
---------------------------------------------------------------------------]]
local cfg = LPTel.Config
local OP, REG = LPTel.OP, LPTel.REG
local UI = LPTel.UI
local E = UI.Ecrans
local U, C, F = UI.U, UI.C, UI.F
local floor, min, max, sin = math.floor, math.min, math.max, math.sin
local Sortie, Ressort, Melange = UI.Sortie, UI.Ressort, UI.Melange

local function tel() return LPTel.Actuel() end

-- répertoire du téléphone actif (chargé une fois, tenu à jour par les réponses)
local function chargerContacts(rappel, forcer)
    local t = tel()
    if not t then return end
    if LPTel.ContactsCache[t.id] and not forcer then return rappel(LPTel.ContactsCache[t.id]) end
    LPTel.Action(OP.CONTACTS, nil, function(ok, _, liste)
        if ok then LPTel.ContactsCache[t.id] = liste end
        rappel(LPTel.ContactsCache[t.id] or {})
    end)
end

-- texte d'état centré (chargement, liste vide)
local function etatVide(p, y, icone, titre, texte)
    local l = vgui.Create("DPanel", p)
    l:SetPos(0, y)
    l:SetSize(p:GetWide(), U(170))
    l:SetMouseInputEnabled(false)
    l.titre, l.texte, l.icone = titre, texte, icone
    l.t0 = RealTime()
    l.Paint = function(self, w, h)
        if (self.titre or "") == "" then return end
        local e = Sortie((RealTime() - self.t0) / 0.5)
        if self.icone then
            UI.Boite(w / 2 - U(36), U(10) + U(10) * (1 - e), U(72), U(72), U(36), C.Carte, 255 * e)
            UI.Ico(self.icone, w / 2, U(46) + U(10) * (1 - e), 32, C.Gris, 255 * e)
        end
        UI.TexteV(self.titre, F.Moyen, w / 2, U(110), C.Texte, 255 * e, 1)
        if self.texte then UI.TexteV(self.texte, F.Petit, w / 2, U(134), C.Gris, 255 * e, 1) end
    end
    return l
end

-- coin couleur d'appli (icône carrée arrondie)
local function iconeApp(x, y, d, a, alpha) UI.IconeApp(x, y, d, a, alpha, true) end

---------------------------------------------------------------- applications
local APPS = {
    telephone = { nom = "Téléphone", ecran = "telephone", icone = "phone", fond = { 40, 200, 80 }, badge = "manques" },
    messages = { nom = "Messages", ecran = "messages", icone = "message", fond = { 20, 140, 255 }, badge = "nonLus" },
    contacts = { nom = "Contacts", ecran = "contacts", icone = "user", fond = { 142, 142, 147 } },
    banque = { nom = "Banque", ecran = "banque", icone = "bank", fond = { 16, 168, 112 } },
    reglages = { nom = "Réglages", ecran = "reglages", icone = "settings", fond = { 110, 110, 116 } },
    urgences = { nom = "Urgences", ecran = "urgences", icone = "siren", fond = { 235, 55, 60 },
        badge = function() return LPTel.BadgeUrgences and LPTel.BadgeUrgences() or 0 end }, -- signalements à prendre (intervenants)
    annonces = { nom = "Annonces", ecran = "annonces", icone = "megaphone", fond = { 255, 150, 10 },
        badge = function() return LPTel.AnnoncesNouvelles or 0 end },
    gps = { nom = "GPS", ecran = "gps", icone = "nav", fond = { 30, 170, 205 } },
}
local DOCK = { "telephone", "messages", "contacts", "reglages" }
local GRILLE = { "urgences", "annonces", "gps", "banque" }
E.APPS = APPS
E.GRILLE = GRILLE

-- 1.6.1 : applis d'autres addons (ex. « Réseau » de lp_organisations), ajoutées à la grille de l'accueil.
--   LPTel.AjouterAppli("reseau", { nom = "Réseau", ecran = "reseau", icone = "users", fond = { r, g, b }, badge = fonction ou clé })
-- L'écran (UI.Ecrans[ecran]) est défini par l'addon. Ajout idempotent (rechargement à chaud).
function LPTel.AjouterAppli(cle, def)
    if not isstring(cle) or not istable(def) or not def.ecran then return end
    APPS[cle] = def
    if not table.HasValue(GRILLE, cle) then GRILLE[#GRILLE + 1] = cle end
end

---------------------------------------------------------------- verrouillage
E.verrouillage = {
    Fond = function(self, w, h)
        local e = Sortie((RealTime() - self.t0) / 0.6)
        UI.Fond(self, w, h, (tel() or {}).fond, 1.08 - 0.08 * e, true)
        if self.pave then UI.Boite(0, 0, w, h, 0, C.Noir, 120 * Sortie((RealTime() - self.pave) / 0.3)) end
    end,
    Construire = function(p)
        local t = tel()
        if not t then return end
        local w = p:GetWide()
        p.code, p.secousse = "", 0

        p.PaintOver = function(self, pw, ph)
            local tt = tel()
            if not tt then return end
            local depart = self.deverrou and Sortie((RealTime() - self.deverrou) / 0.35) or 0
            local dy = -U(160) * depart
            local a = 255 * (1 - depart)
            local pave = self.pave and Sortie((RealTime() - self.pave) / 0.3) or 0
            local ah = a * (1 - pave)
            -- cadenas, date et heure
            UI.IcoGras(self.deverrou and "unlock" or "lock", pw / 2, U(76) + dy, 17, C.Texte, ah)
            local date = UI.DateLongue()
            UI.TexteV(string.upper(string.sub(date, 1, 1)) .. string.sub(date, 2), F.Date, pw / 2, U(120) + dy, C.Texte, ah * 0.9, 1)
            local heure = os.date("%H:%M")
            UI.TexteV(heure, F.Heure, pw / 2 + U(1), U(190) + dy + U(2), C.Noir, ah * 0.18, 1)
            UI.TexteV(heure, F.Heure, pw / 2, U(190) + dy, C.Texte, ah, 1)
            -- notifications (cartes de verre, style iOS)
            local function notif(y, app, titre, texte, couleurTexte)
                UI.Verre(self, U(12), y, pw - U(24), U(76), U(22), { 19, 30, 54 }, 120 * (1 - pave) * (1 - depart), 8)
                UI.IconeApp(U(26), y + U(19), U(38), app, ah, true)
                UI.TexteV(titre, F.Nom, U(76), y + U(26), C.Texte, ah)
                UI.TexteV("maintenant", F.Petit, pw - U(28), y + U(26), C.Blanc, ah * 0.6, 2)
                UI.TexteV(texte, F.Texte, U(76), y + U(50), couleurTexte or C.Texte, ah * 0.9)
            end
            local ny = U(296) + dy
            if (tt.nonLus or 0) > 0 and pave < 1 then
                local txt = tt.verrouille and (tt.nonLus == 1 and "1 nouveau message" or (tt.nonLus .. " nouveaux messages"))
                    or (tt.nonLus == 1 and "1 message non lu" or (tt.nonLus .. " messages non lus"))
                notif(ny, APPS.messages, "Messages", txt)
                ny = ny + U(86)
            end
            if (tt.manques or 0) > 0 and pave < 1 then
                notif(ny, APPS.telephone, "Téléphone", tt.manques == 1 and "1 appel manqué" or (tt.manques .. " appels manqués"), { 255, 140, 135 })
            end
            -- invitation
            if not self.pave then
                local onde = 0.55 + 0.45 * sin(RealTime() * 3)
                UI.Ico("up", pw / 2, ph - U(62) + dy + U(3) * sin(RealTime() * 3), 16, C.Texte, a * onde)
                UI.TexteV("Clique sur la barre pour déverrouiller", F.Petit, pw / 2, ph - U(40) + dy, C.Texte, a * (0.5 + 0.5 * onde), 1)
            else
                UI.TexteV(tt.bloque > 0 and ("Bloqué, réessaie dans " .. tt.bloque .. " s") or "Saisis le code", F.Moyen, pw / 2, U(150), C.Texte, 255 * pave, 1)
                UI.Points(pw / 2, U(190), 4, #self.code, self.secousse, C.Texte)
            end
        end

        -- plusieurs téléphones sur soi : changer
        if #LPTel.Etat.tels > 1 then
            local b = vgui.Create("DButton", p)
            b:SetText("")
            b:SetSize(U(240), U(30))
            b:SetPos(w / 2 - U(120), U(250))
            b.Paint = function(self, bw, bh)
                if p.pave or p.deverrou then return end
                local tt = tel()
                UI.Boite(0, 0, bw, bh, bh / 2, C.Noir, self:IsHovered() and 140 or 90)
                local nom = tt and (tt.proprio and "Mon téléphone" or ("Téléphone de " .. (tt.proprioNom ~= "" and tt.proprioNom or "?"))) or ""
                UI.Ico("swap", U(18), bh / 2, 14, C.BleuC)
                UI.TexteV(UI.Couper(nom, F.PetitG, bw - U(44)), F.PetitG, bw / 2 + U(8), bh / 2, C.Texte, 255, 1)
            end
            b.DoClick = function() UI.Son("Toucher") E.reglages.Suivant() end
        end
        -- clic n'importe où : comme la barre
        p.OnMousePressed = function(self) E.verrouillage.Barre(self) end
    end,
    Think = function(self)
        self.secousse = max(0, (self.secousse or 0) - FrameTime() * 2.2)
        if self.deverrou and RealTime() - self.deverrou > 0.3 and not self.fini then
            self.fini = true
            UI.Remplacer("accueil")
        end
    end,
    Barre = function(p)
        local t = tel()
        if not t or p.deverrou then return end
        if not t.verrouille then
            p.deverrou = RealTime()
            UI.Son("Deverrou")
            return
        end
        if p.pave then return end
        p.pave = RealTime()
        UI.Son("Toucher")
        UI.Pave(p, p:GetWide() / 2, U(250), function(c)
            if #p.code >= 4 then return end
            p.code = p.code .. c
            if #p.code < 4 then return end
            local code = p.code
            LPTel.Action(OP.DEVERROUILLER, function() net.WriteString(code) end, function(ok, message)
                if not IsValid(p) then return end
                if ok then
                    p.deverrou = RealTime()
                    UI.Son("Deverrou")
                else
                    p.code, p.secousse = "", 1
                    UI.Vibrer(0.4)
                    if message ~= "" then UI.Bandeau(message, "erreur") end
                end
            end)
        end, function() p.code = string.sub(p.code, 1, -2) end)
        local annuler = vgui.Create("DButton", p)
        annuler:SetText("")
        annuler:SetSize(U(110), U(36))
        annuler:SetPos(p:GetWide() - U(130), p:GetTall() - U(84))
        annuler.Paint = function(self, bw, bh) UI.TexteV("Annuler", F.Lien, bw / 2, bh / 2, self:IsHovered() and C.Texte or { 220, 226, 238 }, 255, 1) end
        annuler.DoClick = function() UI.Remplacer("verrouillage") end
    end,
    MiseAJour = function(p)
        local t = tel()
        if t and not t.verrouille and not p.deverrou then
            p.deverrou = RealTime()
        end
    end,
    StatutSombre = false,
}

---------------------------------------------------------------- accueil
local banqueCache = { solde = nil, maj = 0 }
local function rafraichirBanque(rappel, nouvelleTentative)
    local cache = banqueCache
    LPTel.Action(OP.BANQUE, nil, function(ok, message, d)
        if cache ~= banqueCache then return end
        if not ok and message == "" then
            if rappel and not nouvelleTentative then
                timer.Simple(1.05, function()
                    local vue = UI.Courant()
                    if cache == banqueCache and IsValid(vue) and vue.nom == "banque" then E.banque.Charger(vue, true) end
                end)
            end
            return
        end
        if ok and d.compte then banqueCache.solde, banqueCache.titulaire = d.solde, d.titulaire end
        banqueCache.d = ok and d or banqueCache.d
        banqueCache.maj = RealTime()
        if rappel then rappel(ok, d) end
    end)
end
hook.Add("LPTel_Etat", "LPTel.BanqueCache", function()
    local t = tel()
    if t and banqueCache.telId ~= t.id then banqueCache = { telId = t.id, maj = 0 } end
end)

E.accueil = {
    Fond = function(self, w, h)
        local e = Sortie((RealTime() - self.t0) / 0.55)
        local tr = UI.transition
        local z = 1.1 - 0.1 * e
        if tr and tr.mode == "app" then z = 1 + 0.12 * tr.e end
        if tr and tr.mode == "fermerApp" then z = 1.12 - 0.12 * tr.e end
        UI.Fond(self, w, h, (tel() or {}).fond, z, true)
    end,
    -- 1.7.0 : accueil façon iOS — 2 widgets, numéro, grille 4 colonnes alignée sur le dock, dock en verre
    Construire = function(p)
        local w, h = p:GetWide(), p:GetTall()
        p.zones = {}
        local marge = U(24)
        local gw = floor((w - marge * 2 - U(18)) / 2)
        p.zones[1] = { x = marge, y = U(66), w = gw, h = gw, ecran = "banque" }
        p.zones[2] = { x = w - marge - gw, y = U(66), w = gw, h = gw, ecran = "messages" }
        local d = U(62)
        local pas = (w - marge * 2 - d) / 3
        local function colX(c) return marge + pas * c end
        -- dock (mêmes colonnes que la grille, comme sur iPhone)
        local dockH = U(92)
        local dockY = h - U(12) - dockH
        p.dockY, p.dockH = dockY, dockH
        for i, cle in ipairs(DOCK) do
            p.zones[#p.zones + 1] = { x = colX(i - 1), y = dockY + (dockH - d) / 2, w = d, h = d, ecran = APPS[cle].ecran, app = APPS[cle], rang = i }
        end
        -- grille
        local gy0 = U(66) + gw + U(52)
        p.ligneNumero = U(66) + gw + U(24)
        for i, cle in ipairs(GRILLE) do
            local col, lig = (i - 1) % 4, floor((i - 1) / 4)
            p.zones[#p.zones + 1] = { x = colX(col), y = gy0 + lig * U(100), w = d, h = d, ecran = APPS[cle].ecran, app = APPS[cle],
                rang = #DOCK + i, grille = true }
        end
        local function zoneSous()
            local mx, my = p:CursorPos()
            for _, z in ipairs(p.zones) do
                if mx >= z.x and mx <= z.x + z.w and my >= z.y and my <= z.y + z.h then return z end
            end
        end
        p.OnMousePressed = function(self) self.appui = zoneSous() end
        p.OnMouseReleased = function(self)
            local z = zoneSous()
            if z and z == self.appui and not UI.transition then UI.OuvrirApp(z.ecran, { z.x, z.y, z.w, z.h }) end
            self.appui = nil
        end
        if not p.entrainement and RealTime() - (banqueCache.maj or 0) > 8 then rafraichirBanque() end

        local function puce(x, y, app, a)
            UI.Brillant(x, y, U(24), U(24), U(6), app.fond, a)
            UI.IcoGras(app.icone, x + U(12), y + U(12), 13, C.Blanc, a)
        end
        p.PaintOver = function(self, pw, ph)
            local t = self.entrainement or tel()
            if not t then return end
            local tr = UI.transition
            local zoom = 1
            if tr and tr.mode == "app" then zoom = 1 + 0.1 * tr.e end
            if tr and tr.mode == "fermerApp" then zoom = 1.1 - 0.1 * tr.e end
            local base = RealTime() - self.t0
            UI.Echelle(self, pw / 2, ph / 2, zoom, function()
                -- widgets
                for i = 1, 2 do
                    local z = self.zones[i]
                    local e = Sortie((base - 0.06 * i) / 0.5)
                    local s = self.appui == z and 0.96 or 1
                    local y = z.y + U(20) * (1 - e)
                    UI.Echelle(self, z.x + z.w / 2, y + z.h / 2, s, function()
                        UI.Verre(self, z.x, y, z.w, z.h, U(22), { 19, 30, 54 }, 115 * e, 8)
                        local a = 255 * e
                        local bas = y + z.h - U(16)
                        if i == 1 then
                            puce(z.x + U(14), y + U(14), APPS.banque, a)
                            UI.TexteV("LP Banque", F.Widget, z.x + U(46), y + U(26), C.Texte, a * 0.9)
                            local solde = banqueCache.solde
                            local txt = solde and UI.Argent(UI.Compteur(self, "soldeAff", solde)) or "—"
                            UI.TexteV("Solde", F.Petit, z.x + U(16), bas - U(52), C.Blanc, a * 0.6)
                            UI.TexteV(UI.Couper(txt, F.Montant, z.w - U(30)), F.Montant, z.x + U(16), bas - U(28), C.Texte, a)
                            local lp = LocalPlayer()
                            local liquide = UI.Argent(lp.getDarkRPVar and lp:getDarkRPVar("money") or 0)
                            UI.TexteV(UI.Couper("Liquide " .. liquide, F.PetitG, z.w - U(30)), F.PetitG, z.x + U(16), bas - U(4), C.Vert, a)
                        else
                            puce(z.x + U(14), y + U(14), APPS.messages, a)
                            UI.TexteV("Messages", F.Widget, z.x + U(46), y + U(26), C.Texte, a * 0.9)
                            local nl = t.nonLus or 0
                            if nl > 0 then
                                UI.TexteV(tostring(nl), F.Enorme, z.x + U(14), bas - U(32), C.Texte, a)
                                UI.TexteV(nl == 1 and "message non lu" or "messages non lus", F.PetitG, z.x + U(16), bas - U(4), C.BleuC, a)
                            else
                                UI.IcoGras("check", z.x + U(28), bas - U(36), 20, C.Blanc, a * 0.5)
                                UI.TexteV("Tout est lu", F.Nom, z.x + U(16), bas - U(4), C.Blanc, a * 0.7)
                            end
                        end
                    end)
                end
                -- numéro (petit, sous les widgets)
                local e3 = Sortie((base - 0.18) / 0.5)
                local num = (t.proprio and "" or ("Téléphone de " .. (t.proprioNom ~= "" and t.proprioNom or "?") .. " · ")) .. LPTel.Formater(t.numero)
                if self.entrainement then
                    num = (t.exemple and "Exemple  ·  " or "Mon numéro  ·  ") .. num
                    local l = UI.Larg(num, F.TexteG) + U(32)
                    UI.Boite((pw-l)/2, self.ligneNumero-U(16), l, U(32), U(16), {12,20,36}, 185)
                    UI.TexteV(num, F.TexteG, pw/2, self.ligneNumero, C.Blanc, 255, 1)
                else
                    UI.TexteV(num, F.PetitG, pw / 2, self.ligneNumero, C.Blanc, 175 * e3, 1)
                end
                -- dock
                local ed = Sortie((base - 0.08) / 0.5)
                local dy = self.dockY + U(24) * (1 - ed)
                UI.Verre(self, U(12), dy, pw - U(24), self.dockH, U(32), { 34, 34, 42 }, 110 * ed, 10)
                for i = 3, #self.zones do
                    local z = self.zones[i]
                    local ei = Ressort((base - 0.1 - z.rang * 0.04) / 0.5)
                    if ei > 0 then
                        local survol = self:IsHovered() and (function()
                            local mx, my = self:CursorPos()
                            return mx >= z.x and mx <= z.x + z.w and my >= z.y and my <= z.y + z.h
                        end)()
                        local s = ei * ((self.appui == z) and 0.92 or 1)
                        local zy = z.y + (z.grille and 0 or U(24) * (1 - ed))
                        UI.Echelle(self, z.x + z.w / 2, zy + z.h / 2, s, function()
                            UI.IconeApp(z.x, zy, z.w, z.app, 255)
                            if survol and self.appui ~= z then UI.Boite(z.x, zy, z.w, z.h, z.w * 0.235, C.Blanc, 18) end
                            if self.appui == z then UI.Boite(z.x, zy, z.w, z.h, z.w * 0.235, C.Noir, 70) end
                            if z.grille then
                                UI.TexteV(z.app.nom, F.Icone, z.x + z.w / 2 + 1, zy + z.h + U(15) + 1, C.Noir, 90, 1)
                                UI.TexteV(z.app.nom, F.Icone, z.x + z.w / 2, zy + z.h + U(15), C.Texte, 255, 1)
                            end
                            local nb = 0
                            if isfunction(z.app.badge) then nb = z.app.badge(t) or 0 elseif z.app.badge then nb = tonumber(t[z.app.badge]) or 0 end
                            if nb > 0 then
                                local s2 = nb > 99 and "99+" or tostring(nb)
                                local bw = max(U(24), UI.Larg(s2, F.Badge) + U(14))
                                UI.Boite(z.x + z.w - bw * 0.62, zy - U(8), bw, U(24), U(12), C.Rouge)
                                UI.TexteV(s2, F.Badge, z.x + z.w - bw * 0.62 + bw / 2, zy + U(4), C.Texte, 255, 1)
                            end
                        end)
                    end
                end
            end)
        end
    end,
    Think = function(self)
        if RealTime() - (banqueCache.maj or 0) > 10 and not UI.transition then rafraichirBanque() end
    end,
}

---------------------------------------------------------------- messages (conversations)
E.messages = {
    Construire = function(p)
        local w, h = p:GetWide(), p:GetTall()
        local y = UI.Entete(p, nil, "Messages", { { icone = "pencil", nom = "Nouveau message", fn = function() UI.Aller("nouveau") end } })
        local rech = UI.Champ(p, "Rechercher", 40)
        rech:SetPos(U(18), y)
        rech:SetSize(w - U(36), U(40))
        rech.OnValueChange = function() E.messages.Remplir(p) end
        p.rech = rech
        local liste = UI.Defiler(p, U(10), y + U(52), w - U(20), h - y - U(52) - U(34))
        p.liste = liste
        p.vide = etatVide(p, y + U(110), nil, "Chargement…")
        E.messages.Charger(p)
    end,
    Charger = function(p)
        chargerContacts(function()
            LPTel.Action(OP.CONVERSATIONS, nil, function(ok, message, convs)
                if not IsValid(p) then return end
                p.convs = ok and convs or {}
                if not ok then p.vide.titre, p.vide.texte = "Impossible de charger", message end
                E.messages.Remplir(p)
            end)
        end)
    end,
    Remplir = function(p)
        if not p.convs then return end
        local filtre = string.lower(string.Trim(p.rech:GetText()))
        p.liste:Clear()
        p.liste.n = 0
        local n = 0
        for _, c in ipairs(p.convs) do
            local nom = LPTel.NomPour(c.numero)
            if filtre == "" or string.find(string.lower(nom .. " " .. c.texte .. " " .. c.numero), filtre, 1, true) then
                n = n + 1
                local apercu = (c.moi and "Vous : " or "") .. LPTel.Apercu(c.texte)
                UI.Ligne(p.liste, U(76), function(self, lw, lh)
                    local nl = c.nonLus > 0
                    if nl then UI.Boite(U(4), lh / 2 - U(5), U(10), U(10), U(5), C.Bleu) end
                    UI.Avatar(U(46), lh / 2, U(50), nom, c.numero)
                    local x = U(82)
                    local quand = UI.Quand(c.d)
                    local wq = UI.Larg(quand, F.Petit)
                    UI.TexteV(UI.Couper(nom, F.Nom, lw - x - wq - U(34)), F.Nom, x, lh / 2 - U(12), C.Texte)
                    UI.TexteV(quand, F.Petit, lw - U(26), lh / 2 - U(12), nl and C.Bleu or C.Gris, 255, 2)
                    UI.Ico("right", lw - U(14), lh / 2 - U(12), 14, C.Doux)
                    UI.TexteV(UI.Couper(apercu, nl and F.TexteG or F.Texte, lw - x - U(20)), nl and F.TexteG or F.Texte, x, lh / 2 + U(11), nl and C.Texte or C.Gris)
                    UI.Boite(x, lh - 1, lw - x, 1, 0, C.Ligne)
                end, function() UI.Aller("conversation", { numero = c.numero }) end)
            end
        end
        p.vide.icone = "message"
        p.vide.titre = n == 0 and (filtre ~= "" and "Aucun résultat" or "Aucune conversation") or ""
        p.vide.texte = n == 0 and filtre == "" and "Touche le crayon pour écrire" or nil
    end,
    Message = function(p) E.messages.Charger(p) end,
}

---------------------------------------------------------------- nouveau message
E.nouveau = {
    Construire = function(p)
        local w, h = p:GetWide(), p:GetTall()
        local y = UI.Entete(p, "Messages", "Nouveau")
        local champ
        local function ouvrir(txt)
            local num = LPTel.Normaliser(txt)
            if not num then return UI.Bandeau("Numéro invalide : 10 chiffres.", "erreur") end
            UI.Aller("conversation", { numero = num })
        end
        champ = UI.Champ(p, "À : 06 12 34 56 78", 20, ouvrir)
        champ:SetPos(U(18), y)
        champ:SetSize(w - U(36) - U(54), U(46))
        local ok = UI.Rond(p, "right", C.Bleu, function() ouvrir(champ:GetText()) end, "Écrire", 46)
        ok:SetPos(w - U(18) - U(46), y)
        local titre = vgui.Create("DPanel", p)
        titre:SetPos(U(26), y + U(62))
        titre:SetSize(w - U(52), U(20))
        titre.Paint = function(self, tw, th) UI.TexteV("CONTACTS", F.Micro, 0, th / 2, C.Gris) end
        local liste = UI.Defiler(p, U(10), y + U(88), w - U(20), h - y - U(88) - U(34))
        local vide = etatVide(p, y + U(120), nil, "")
        chargerContacts(function(contacts)
            if not IsValid(liste) then return end
            for _, c in ipairs(contacts) do
                UI.Ligne(liste, U(60), function(self, lw, lh)
                    UI.Avatar(U(36), lh / 2, U(42), c.nom, c.numero)
                    UI.TexteV(UI.Couper(c.nom, F.Nom, lw - U(80)), F.Nom, U(68), lh / 2 - U(9), C.Texte)
                    UI.TexteV(LPTel.Formater(c.numero), F.Petit, U(68), lh / 2 + U(11), C.Gris)
                end, function() UI.Aller("conversation", { numero = c.numero }) end)
            end
            if #contacts == 0 then vide.icone, vide.titre, vide.texte = "user", "Répertoire vide", "Tape un numéro ci-dessus" end
        end)
    end,
}

---------------------------------------------------------------- conversation
local function separateurPour(prec, m)
    if not prec or (m.d - prec.d) > 1800 then
        local q = UI.Quand(m.d)
        if string.find(q, ":", 1, true) then return "Aujourd'hui " .. q end
        return q .. " " .. os.date("%H:%M", m.d)
    end
end

local function bulle(p, m, suivant)
    -- position partagée : bulle spéciale (cl_ville.lua), cliquable pour lancer le GPS
    if E.BullePosition and LPTel.LirePosition(m.texte) then return E.BullePosition(p, m, suivant) end
    local liste = p.liste
    local lw = liste:GetWide() - U(10)
    local maxW = floor(lw * 0.74)
    local lignes = UI.Lignes(m.texte, F.Texte, maxW - U(30), 60)
    local lh = UI.Haut(F.Texte)
    local larg = 0
    for _, l in ipairs(lignes) do larg = max(larg, UI.Larg(l, F.Texte)) end
    local bw, bh = larg + U(30), #lignes * lh + U(20)
    local sep = m.separateur
    local groupe = suivant and suivant.moi == m.moi and not suivant.separateur
    local pan = vgui.Create("DPanel")
    pan:SetTall(bh + (sep and U(34) or 0) + (groupe and U(3) or U(9)))
    pan:Dock(TOP)
    pan.t0 = RealTime()
    pan.nouveau = m.nouveau
    pan.OnMousePressed = function(self, bouton)
        if bouton ~= MOUSE_RIGHT then return end
        local x, y = self:CursorPos()
        local gauche = m.moi and (self:GetWide() - bw - U(6)) or U(6)
        local haut = sep and U(34) or 0
        if x < gauche or x > gauche + bw or y < haut or y > haut + bh then return end
        SetClipboardText(m.texte)
        UI.Bandeau("Message copié")
    end
    pan.Paint = function(self, w)
        local e = self.nouveau and Ressort((RealTime() - self.t0) / 0.45) or Sortie((RealTime() - self.t0) / 0.3)
        local y0 = 0
        if sep then
            UI.TexteV(sep, F.Micro, w / 2, U(16), C.Doux, 255, 1)
            y0 = U(34)
        end
        local x = m.moi and (w - bw - U(6)) or U(6)
        local ox, oy = m.moi and (x + bw) or x, y0 + bh
        UI.Echelle(self, ox, oy, 0.6 + 0.4 * e, function()
            if m.moi then UI.Brillant(x, y0, bw, bh, U(19), Melange(C.Bleu, C.BleuF, 0.3), 255 * min(1, e))
            else UI.Boite(x, y0, bw, bh, U(19), C.BulleAutre, 255 * min(1, e)) end
            if not groupe then
                local c = m.moi and Melange(C.Bleu, C.BleuF, 0.3) or C.BulleAutre
                if m.moi then UI.Boite(x + bw - U(16), y0 + bh - U(16), U(16), U(16), U(5), c, 255 * min(1, e))
                else UI.Boite(x, y0 + bh - U(16), U(16), U(16), U(5), c, 255 * min(1, e)) end
            end
            local ty = y0 + U(10)
            for _, l in ipairs(lignes) do UI.Texte(l, F.Texte, x + U(15), ty, C.Texte, 255 * min(1, e)) ty = ty + lh end
        end)
    end
    liste:AddItem(pan)
    return pan
end

local function enBas(liste, instant)
    timer.Simple(0, function()
        if not IsValid(liste) then return end
        liste:InvalidateLayout(true)
        local vb = liste:GetVBar()
        if instant then vb:SetScroll(liste:GetCanvas():GetTall()) else vb:AnimateTo(liste:GetCanvas():GetTall(), 0.3, 0, 0.3) end
    end)
end

E.conversation = {
    Construire = function(p, params)
        local w, h = p:GetWide(), p:GetTall()
        local numero = params.numero
        p.numero = numero
        p.fil = {}
        local nom, connu = LPTel.NomPour(numero)
        local haut = U(118)
        local bas = U(30) + U(48)
        local liste = UI.Defiler(p, U(8), haut, w - U(16), h - haut - bas - U(8))
        p.liste = liste
        -- barre du haut (verre) par-dessus la liste
        local ent = vgui.Create("DPanel", p)
        ent:SetPos(0, 0)
        ent:SetSize(w, haut)
        ent.Paint = function(self, ew, eh)
            UI.Verre(self, -U(10), -U(10), ew + U(20), eh + U(10), 0, { 19, 30, 54 }, 200, 8)
            UI.Boite(0, eh - 1, ew, 1, 0, C.Ligne)
            UI.Avatar(ew / 2, U(70), U(42), nom, numero)
            UI.TexteV(UI.Couper(nom, F.PetitG, ew - U(140)), F.PetitG, ew / 2, U(102), C.Texte, 255, 1)
        end
        local ret = vgui.Create("DButton", ent)
        ret:SetText("")
        ret:SetPos(U(6), U(52))
        ret:SetSize(U(44), U(40))
        ret.Paint = function(self, bw, bh) UI.Ico("left", bw / 2, bh / 2, 28, self:IsHovered() and C.Texte or C.BleuC) end
        ret.DoClick = function() UI.Retour() end
        local fiche = vgui.Create("DButton", ent)
        fiche:SetText("")
        fiche:SetPos(w / 2 - U(80), U(46))
        fiche:SetSize(U(160), U(68))
        fiche.Paint = function() end
        fiche.DoClick = function()
            if connu then
                for _, c in ipairs(LPTel.ContactsCache[LPTel.Etat.actif] or {}) do
                    if c.numero == numero then return UI.Aller("contact", { id = c.id, nom = c.nom, numero = c.numero }) end
                end
            end
            UI.Aller("contact", { numero = numero })
        end
        local app = UI.Rond(ent, "phone", { 27, 41, 66 }, function() UI.Composer(numero) end, "Appeler", 38, { 110, 220, 150 })
        app:SetPos(w - U(56), U(52))
        if not connu then
            local add = UI.Rond(ent, "userplus", { 27, 41, 66 }, function() UI.Aller("contact", { numero = numero }) end, "Ajouter aux contacts", 38)
            add:SetPos(w - U(102), U(52))
        end

        -- saisie (verre)
        local barreSaisie = vgui.Create("DPanel", p)
        barreSaisie:SetPos(0, h - bas - U(8))
        barreSaisie:SetSize(w, bas + U(8))
        barreSaisie.Paint = function(self, bw, bh) UI.Verre(self, -U(10), 0, bw + U(20), bh + U(10), 0, { 19, 30, 54 }, 200, 8) end
        local champ
        local function envoyer()
            local txt = string.Trim(champ:GetText())
            if txt == "" then return end
            champ:SetText("")
            LPTel.Action(OP.ENVOYER, function() net.WriteString(numero) net.WriteString(txt) end, function(ok, message, d)
                if not IsValid(p) then return end
                if not ok then
                    if champ:GetText() == "" then champ:SetText(txt) end
                    if message ~= "" then UI.Bandeau(message, "erreur") end
                    return
                end
                UI.Son("Envoi")
                local m = d.message
                m.nouveau = true
                m.separateur = separateurPour(p.fil[#p.fil], m)
                p.fil[#p.fil + 1] = m
                bulle(p, m)
                p.vide.titre = ""
                enBas(liste)
            end)
        end
        champ = UI.Champ(barreSaisie, "Message", cfg.MaxMessage, envoyer)
        champ:SetPos(U(14) + U(48), U(10))
        champ:SetSize(w - U(28) - U(52) - U(48), U(42))
        -- envoyer ma position (le serveur prend la vraie position du joueur)
        local pos = UI.Rond(barreSaisie, "map", { 27, 41, 66 }, function()
            LPTel.Action(OP.POSITION, function() net.WriteString(numero) end, function(ok, message, d)
                if not IsValid(p) then return end
                if not ok then if message ~= "" then UI.Bandeau(message, "erreur") end return end
                UI.Son("Envoi")
                local m = d.message
                m.nouveau = true
                m.separateur = separateurPour(p.fil[#p.fil], m)
                p.fil[#p.fil + 1] = m
                bulle(p, m)
                p.vide.titre = ""
                enBas(liste)
            end)
        end, "Envoyer ma position", 42, C.BleuC)
        pos:SetPos(U(14), U(10))
        local env = UI.Rond(barreSaisie, "send", function() return string.Trim(champ:GetText()) ~= "" and C.Bleu or { 58, 58, 62 } end, envoyer, "Envoyer", 42)
        env:SetPos(w - U(14) - U(42), U(10))

        p.vide = etatVide(p, U(220), nil, "Chargement…")
        E.conversation.Charger(p, 0)
    end,
    Charger = function(p, avant)
        chargerContacts(function()
            LPTel.Action(OP.CONVERSATION, function() net.WriteString(p.numero) net.WriteUInt(avant, 32) end, function(ok, message, d)
                if not IsValid(p) then return end
                if not ok then p.vide.titre, p.vide.texte = "Impossible de charger", message return end
                local fil = d.fil or {}
                if avant > 0 then
                    for i = #fil, 1, -1 do table.insert(p.fil, 1, fil[i]) end
                else
                    p.fil = fil
                end
                p.vide.icone = "message"
                p.vide.titre = #p.fil == 0 and "Nouvelle conversation" or ""
                p.vide.texte = #p.fil == 0 and "Écris le premier message" or nil
                p.liste:Clear()
                if d.plus then
                    UI.Ligne(p.liste, U(36), function(self, lw, lh)
                        UI.TexteV("Messages plus anciens", F.Lien, lw / 2, lh / 2, C.BleuC, 255, 1)
                    end, function() E.conversation.Charger(p, p.fil[1] and p.fil[1].id or 0) end)
                end
                local prec
                for i, m in ipairs(p.fil) do
                    m.separateur = separateurPour(prec, m)
                    prec = m
                end
                for i, m in ipairs(p.fil) do bulle(p, m, p.fil[i + 1]) end
                if avant == 0 then enBas(p.liste, true) end
            end)
        end)
    end,
    Message = function(p, telId, de)
        if telId ~= LPTel.Etat.actif or de ~= p.numero then return false end
        UI.Son("Toucher")
        E.conversation.Charger(p, 0) -- recharge le fil et marque comme lu
        return true
    end,
}

---------------------------------------------------------------- contacts
E.contacts = {
    Construire = function(p)
        local w, h = p:GetWide(), p:GetTall()
        local y = UI.Entete(p, nil, "Contacts", {
            { icone = "send", nom = "Donner mon numéro à la personne en face", fn = function()
                LPTel.Action(OP.PARTAGER, nil, function(ok, message) if message ~= "" then UI.Bandeau(message, not ok and "erreur" or nil) end end)
            end },
            { icone = "plus", nom = "Ajouter un contact", fn = function() UI.Aller("contact", {}) end } })
        local rech = UI.Champ(p, "Rechercher", 40)
        rech:SetPos(U(18), y)
        rech:SetSize(w - U(36), U(40))
        rech.OnValueChange = function() E.contacts.Remplir(p) end
        p.rech = rech
        local liste = UI.Defiler(p, U(10), y + U(52), w - U(20), h - y - U(52) - U(34))
        p.liste = liste
        p.vide = etatVide(p, y + U(200), nil, "Chargement…")
        chargerContacts(function(contacts)
            if not IsValid(p) then return end
            p.contacts = contacts
            E.contacts.Remplir(p)
        end)
    end,
    Remplir = function(p)
        if not p.contacts then return end
        local filtre = string.lower(string.Trim(p.rech:GetText()))
        p.liste:Clear()
        p.liste.n = 0
        -- ma fiche
        if filtre == "" then
            local fiche = UI.Ligne(p.liste, U(84), function(self, lw, lh)
                local t = tel()
                UI.Avatar(U(42), lh / 2, U(58), t and t.proprio and LocalPlayer():Nick() or (t and t.proprioNom) or "", t and t.numero)
                UI.TexteV(t and (t.proprio and "Mon numéro" or ("Téléphone de " .. (t.proprioNom ~= "" and t.proprioNom or "?"))) or "", F.Petit, U(84), lh / 2 - U(12), C.Gris)
                UI.TexteV(t and LPTel.Formater(t.numero) or "", F.Moyen, U(84), lh / 2 + U(10), C.Texte)
                UI.Boite(U(12), lh - 1, lw - U(24), 1, 0, C.Ligne)
            end)
            local actuel = tel()
            UI.CopieNumero(fiche, actuel and actuel.numero)
        end
        if filtre == "" then
            for _, r in ipairs(LPTel.NumerosRecus or {}) do
                local recu = UI.Ligne(p.liste, U(58), function(self, lw, lh)
                    UI.Boite(U(14), U(6), lw - U(28), lh - U(12), U(14), { 22, 44, 36 })
                    UI.Ico("send", U(36), lh / 2, 16, C.Vert)
                    UI.TexteV("Numéro reçu", F.PetitG, U(56), lh / 2 - U(9), C.Vert)
                    UI.TexteV(LPTel.Formater(r.numero), F.Nom, U(56), lh / 2 + U(10), C.Texte)
                    UI.TexteV("Enregistrer", F.Lien, lw - U(30), lh / 2, C.BleuC, 255, 2)
                end, function() UI.Aller("contact", { numero = r.numero }) end)
                UI.CopieNumero(recu, r.numero)
            end
        end
        local lettre, n = nil, 0
        for _, c in ipairs(p.contacts) do
            if filtre == "" or string.find(string.lower(c.nom .. " " .. c.numero), filtre, 1, true) then
                n = n + 1
                local l = UI.Initiales(c.nom):sub(1, 1)
                if l == "" then l = "#" end
                if l ~= lettre and filtre == "" then
                    lettre = l
                    local en = vgui.Create("DPanel")
                    en:SetTall(U(30))
                    en:Dock(TOP)
                    en.Paint = function(self, ew, eh) UI.TexteV(l, F.PetitG, U(14), eh / 2 + U(4), C.Gris) end
                    p.liste:AddItem(en)
                end
                local ligne = UI.Ligne(p.liste, U(58), function(self, lw, lh)
                    UI.Avatar(U(34), lh / 2, U(40), c.nom, c.numero)
                    UI.TexteV(UI.Couper(c.nom, F.Nom, lw - U(170)), F.Nom, U(66), lh / 2 - U(9), C.Texte)
                    UI.TexteV(LPTel.Formater(c.numero), F.Petit, U(66), lh / 2 + U(11), C.Gris)
                end, function() UI.Aller("contact", { id = c.id, nom = c.nom, numero = c.numero }) end)
                UI.CopieNumero(ligne, c.numero)
                local m = UI.Rond(ligne, "message", { 27, 41, 66 }, function() UI.Aller("conversation", { numero = c.numero }) end, "Écrire", 36, C.BleuC)
                local ap = UI.Rond(ligne, "phone", { 27, 41, 66 }, function() UI.Composer(c.numero) end, "Appeler", 36, { 110, 220, 150 })
                ligne.PerformLayout = function(self, lw, lh)
                    m:SetPos(lw - U(46), lh / 2 - U(18))
                    ap:SetPos(lw - U(90), lh / 2 - U(18))
                end
            end
        end
        p.vide.icone = "user"
        p.vide.titre = n == 0 and (filtre ~= "" and "Aucun résultat" or "Aucun contact") or ""
        p.vide.texte = n == 0 and filtre == "" and "Ajoute un contact avec +" or nil
    end,
}

---------------------------------------------------------------- fiche contact
E.contact = {
    Construire = function(p, params)
        local w, h = p:GetWide(), p:GetTall()
        local id = params.id or 0
        UI.Entete(p, "Retour", nil)
        local nomActuel = params.nom or ""
        local entete = vgui.Create("DPanel", p)
        entete:SetPos(0, U(96))
        entete:SetSize(w, U(150))
        entete:SetMouseInputEnabled(false)
        entete.t0 = RealTime()
        local champNom
        entete.Paint = function(self, ew, eh)
            local e = Ressort((RealTime() - self.t0) / 0.5)
            local nom = IsValid(champNom) and champNom:GetText() or nomActuel
            UI.Echelle(self, ew / 2, U(48), 0.7 + 0.3 * e, function()
                UI.Avatar(ew / 2, U(48), U(96), nom ~= "" and nom or "?", params.numero or nom)
            end)
            UI.TexteV(nom ~= "" and nom or (id > 0 and "" or "Nouveau contact"), F.Moyen, ew / 2, U(118), C.Texte, 255, 1)
        end
        local carte = vgui.Create("DPanel", p)
        carte:SetPos(U(18), U(256))
        carte:SetSize(w - U(36), U(132))
        local marge = U(16)
        carte.Paint = function(self, cw, chh)
            UI.Boite(0, 0, cw, chh, U(18), C.Carte)
            UI.Boite(marge, chh / 2, cw - marge, 1, 0, C.Ligne)
            UI.TexteV("Nom", F.Petit, marge, U(18), C.Gris)
            UI.TexteV("Numéro", F.Petit, marge, chh / 2 + U(18), C.Gris)
        end
        local encre, selection = Color(245, 246, 249), Color(62, 130, 255)
        local function champContact(y, aide, limite, valeur)
            local champ = UI.Champ(carte, aide, limite)
            -- DrawTextEntryText laisse trois pixels avant le premier caractère.
            local retrait = 3
            champ:SetTextInset(0, 0)
            champ:SetPos(marge - retrait, y)
            champ:SetSize(carte:GetWide() - 2 * (marge - retrait), U(36))
            champ:SetText(valeur)
            champ.Paint = function(self, cw, chh)
                self:DrawTextEntryText(encre, selection, encre)
                if self:GetText() == "" then UI.TexteV(aide, F.Texte, retrait, chh / 2, C.Doux) end
            end
            return champ
        end
        champNom = champContact(U(26), "Prénom Nom ou surnom", cfg.MaxNom, nomActuel)
        local champNum = champContact(carte:GetTall() / 2 + U(26), "06 12 34 56 78", 20,
            params.numero and LPTel.Formater(params.numero) or "")

        local function sauver()
            LPTel.Action(OP.CONTACT_SAUVER, function()
                net.WriteUInt(id, 32) net.WriteString(champNom:GetText()) net.WriteString(champNum:GetText())
            end, function(ok, message, liste)
                if ok then
                    local t = tel()
                    if t then LPTel.ContactsCache[t.id] = liste end
                    local num = LPTel.Normaliser(champNum:GetText())
                    for i = #(LPTel.NumerosRecus or {}), 1, -1 do if LPTel.NumerosRecus[i].numero == num then table.remove(LPTel.NumerosRecus, i) end end
                    if IsValid(p) then UI.Retour() end
                    UI.Bandeau(message ~= "" and message or "Contact enregistré.")
                elseif message ~= "" then
                    UI.Bandeau(message, "erreur")
                end
            end)
        end
        local y = U(404)
        local b = UI.Bouton(p, "Enregistrer", "primaire", sauver, "check")
        b:SetPos(U(18), y)
        b:SetSize(w - U(36), U(50))
        if id > 0 or params.numero then
            local demi = floor((w - U(36) - U(10)) / 2)
            local app = UI.Bouton(p, "Appeler", "succes", function() UI.Composer(LPTel.Normaliser(champNum:GetText()) or params.numero) end, "phone")
            app:SetPos(U(18), y + U(62))
            app:SetSize(demi, U(50))
            local ecr = UI.Bouton(p, "Écrire", "neutre", function() UI.Aller("conversation", { numero = LPTel.Normaliser(champNum:GetText()) or params.numero }) end, "message")
            ecr:SetPos(U(18) + demi + U(10), y + U(62))
            ecr:SetSize(demi, U(50))
        end
        if id > 0 then
            local sup = UI.Bouton(p, function(self) return "Supprimer le contact" end, "danger", function(self)
                if not self.confirme then self.confirme = true return UI.Bandeau("Clique encore pour supprimer ce contact.", "erreur") end
                LPTel.Action(OP.CONTACT_SUPPRIMER, function() net.WriteUInt(id, 32) end, function(ok, message, liste)
                    if ok then
                        local t = tel()
                        if t then LPTel.ContactsCache[t.id] = liste end
                        if IsValid(p) then UI.Retour() end
                    end
                    if message ~= "" then UI.Bandeau(message, ok and nil or "erreur") end
                end)
            end, "trash")
            sup:SetPos(U(18), y + U(124))
            sup:SetSize(w - U(36), U(50))
        end
    end,
}

---------------------------------------------------------------- réglages
local function changerReglage(cle, valeur)
    LPTel.Action(OP.REGLAGE, function() net.WriteUInt(cle, 4) net.WriteUInt(valeur, 8) end)
end

E.reglages = {
    Suivant = function()
        local tels = LPTel.Etat.tels
        if #tels < 2 then return end
        local i = 1
        for k, t in ipairs(tels) do if t.id == LPTel.Etat.actif then i = k break end end
        local suivant = tels[(i % #tels) + 1]
        LPTel.Action(OP.ACTIF, function() net.WriteUInt(suivant.id, 32) end)
    end,
    Construire = function(p)
        local w, h = p:GetWide(), p:GetTall()
        local t = tel()
        if not t then return end
        local y = UI.Entete(p, nil, "Réglages")
        local s = UI.Defiler(p, U(16), y - U(6), w - U(32), h - y - U(28))
        local rang = 0
        local function bloc(hauteur, peindre, marge)
            rang = rang + 1
            local b = vgui.Create("DPanel")
            b:SetTall(hauteur)
            b:Dock(TOP)
            b:DockMargin(0, 0, 0, marge or U(14))
            b.t0 = RealTime() + rang * 0.04
            b.Paint = function(self, bw, bh)
                local e = Sortie((RealTime() - self.t0) / 0.4)
                surface.SetAlphaMultiplier(e)
                if peindre then peindre(self, bw, bh) else UI.Boite(0, 0, bw, bh, U(12), C.Carte) end
                surface.SetAlphaMultiplier(1)
            end
            s:AddItem(b)
            return b
        end
        local function titre(texte)
            bloc(U(26), function(self, bw, bh) UI.TexteV(texte, F.Section, U(16), bh / 2 + U(2), C.Gris) end, U(4))
        end
        local function ligneIcone(parent, i, total, icone, couleur, texte, aide)
            local l = vgui.Create("DPanel", parent)
            l:SetPos(0, (i - 1) * U(58))
            l:SetSize(w - U(32), U(58))
            l.Paint = function(self, lw, lh)
                UI.Brillant(U(14), lh / 2 - U(15), U(30), U(30), U(8), couleur)
                UI.IcoGras(icone, U(29), lh / 2, 16, C.Blanc)
                if aide then
                    UI.TexteV(texte, F.TexteG, U(56), lh / 2 - U(9), C.Texte)
                    UI.TexteV(aide, F.Petit, U(56), lh / 2 + U(11), C.Gris)
                else
                    UI.TexteV(texte, F.TexteG, U(56), lh / 2, C.Texte)
                end
                if i < total then UI.Boite(U(56), lh - 1, lw - U(56), 1, 0, C.Ligne) end
            end
            return l
        end

        -- profil
        bloc(U(84), function(self, bw, bh)
            local tt = tel()
            if not tt then return end
            UI.Boite(0, 0, bw, bh, U(12), C.Carte)
            UI.Avatar(U(44), bh / 2, U(56), tt.proprio and LocalPlayer():Nick() or tt.proprioNom, tt.numero)
            UI.TexteV(tt.proprio and "Mon téléphone" or ("Téléphone de " .. (tt.proprioNom ~= "" and tt.proprioNom or "?")), F.Nom, U(84), bh / 2 - U(11), C.Texte)
            UI.TexteV(LPTel.Formater(tt.numero) .. "  ·  " .. cfg.Operateur, F.Petit, U(84), bh / 2 + U(11), C.Gris)
            local coque = (cfg.Coques[(tt.skin or 0) + 1] or cfg.Coques[1]).couleur
            UI.Boite(bw - U(40), bh / 2 - U(12), U(24), U(24), U(12), coque)
        end)

        -- sons et notifications
        titre("SONS ET NOTIFICATIONS")
        local inters = {
            { REG.SILENCIEUX, "Mode silencieux", "Personne n'entend la sonnerie", "belloff", C.Rose, t.s == 1 },
            { REG.VIBREUR, "Vibreur", "Fait vibrer les notifications", "vibrate", C.Ambre, t.v == 1 },
            { REG.NE_PAS_DERANGER, "Ne pas déranger", "Les appels ne sonnent pas", "moon", C.Indigo, t.d == 1 },
            { nil, "Sons des touches", "Pour toi seulement", "volume", C.Rouge, UI.SonsActifs() },
        }
        local bi = bloc(U(58) * (#inters + 1))
        for i, it in ipairs(inters) do
            local l = ligneIcone(bi, i, #inters + 1, it[4], it[5], it[2], it[3])
            local sw = UI.Interrupteur(l, it[6], function(v)
                if it[1] then changerReglage(it[1], v and 1 or 0) else UI.ActiverSons(v) end
            end)
            sw:SetPos(w - U(32) - U(66), U(13))
        end
        local ls = ligneIcone(bi, #inters + 1, #inters + 1, "bell", C.Or, "Sonnerie")
        local bsSonnerie = vgui.Create("DButton", ls)
        bsSonnerie:SetText("")
        bsSonnerie:Dock(FILL)
        bsSonnerie.Paint = function(_, bw, bh)
            local tt = tel()
            if not tt then return end
            UI.TexteV(UI.Couper(LPTel.NomSonnerie(tt), F.Texte, bw - U(166)), F.Texte, bw - U(36), bh / 2, C.Gris, 255, 2)
            UI.Chevron(bw - U(18), bh / 2)
        end
        bsSonnerie.DoClick = function() UI.Aller("sonneries") end

        -- 1.7.1 : touche pour sortir / ranger le téléphone, au choix du joueur
        titre("TÉLÉPHONE")
        local bt = bloc(U(58))
        local lt = ligneIcone(bt, 1, 1, "clavier", C.Indigo, "Touche du téléphone", "Pour le sortir et le ranger")
        local etatT = { message = nil, ok = true, t = 0 }
        local bT = vgui.Create("DButton", lt)
        bT:SetText("")
        bT:SetCursor("hand")
        local bw = U(150)
        bT:SetSize(bw, U(34))
        bT:SetPos(w - U(32) - U(16) - bw, U(12))
        bT.Paint = function(self, pw, ph)
            local s = UI.Pression(self)
            UI.Echelle(self, pw / 2, ph / 2, s, function()
                local enCours = LPTel.ChoixToucheEnCours and LPTel.ChoixToucheEnCours()
                local fond = enCours and C.Bleu or C.CarteClaire
                UI.Boite(0, 0, pw, ph, ph / 2, fond, enCours and (170 + 85 * math.sin(RealTime() * 6)) or 255)
                local txt = enCours and "Appuie…" or LPTel.NomTouche()
                UI.TexteV(UI.Couper(txt, F.TexteG, pw - U(16)), F.TexteG, pw / 2, ph / 2, C.Texte, 255, 1)
            end)
        end
        bT.DoClick = function()
            UI.Son("Toucher")
            if LPTel.ChoixToucheEnCours() then LPTel.AnnulerChoixTouche() return end
            LPTel.ChoisirTouche(function(ok, info)
                etatT.ok, etatT.t = ok, RealTime()
                if ok then etatT.message = "Enregistrée : " .. LPTel.NomLisible(info)
                elseif info then etatT.message = info
                else etatT.message = "Annulé." end
                UI.Son(ok and "Envoi" or "Toucher")
            end)
            etatT.ok, etatT.message, etatT.t = true, "Appuie sur la touche voulue (Échap : annuler)", RealTime()
        end
        local aideT = bloc(U(22), function(self, aw, ah)
            local msg = etatT.message
            if msg and (LPTel.ChoixToucheEnCours() or RealTime() - etatT.t < 6) then
                UI.TexteV(UI.Couper(msg, F.Petit, aw - U(32)), F.Petit, U(16), ah / 2, etatT.ok and C.Gris or C.Rouge)
            else
                UI.TexteV("Gardée pour tes prochaines connexions.", F.Petit, U(16), ah / 2, C.Gris)
            end
        end, U(10))
        aideT.OnRemove = function() if LPTel.AnnulerChoixTouche then LPTel.AnnulerChoixTouche() end end

        -- fond d'écran
        titre("FOND D'ÉCRAN")
        local bf = bloc(U(156), function() end)
        local tw = floor((w - U(32) - U(30)) / 4)
        for i, f in ipairs(cfg.Fonds) do
            local b = vgui.Create("DButton", bf)
            b:SetText("")
            b:SetSize(tw, U(150))
            b:SetPos((i - 1) * (tw + U(10)), 0)
            b:SetTooltip(f.nom)
            b.Paint = function(self, bw, bh)
                local tt = tel()
                local choisi = tt and tt.fond == i - 1
                self.sel = UI.Lerp(math.min(1, FrameTime() * 12), self.sel or 0, choisi and 1 or 0)
                local s = UI.Pression(self)
                UI.Echelle(self, bw / 2, (bh - U(22)) / 2, s, function()
                    UI.Boite(0, 0, bw, bh - U(22), U(14), Melange(C.CarteClaire, C.Bleu, self.sel))
                    UI.FondMiniature(self, i - 1, U(3), U(3), bw - U(6), bh - U(28))
                    if self.sel > 0.05 then
                        UI.Boite(bw / 2 - U(11), bh - U(22) - U(30), U(22), U(22), U(11), C.Bleu, 255 * self.sel)
                        UI.Ico("check", bw / 2, bh - U(22) - U(19), 12, C.Texte, 255 * self.sel)
                    end
                end)
                UI.TexteV(UI.Couper(f.nom, F.Petit, bw), F.Petit, bw / 2, bh - U(9), C.Gris, 255, 1)
            end
            b.DoClick = function() UI.Son("Toucher") changerReglage(REG.FOND, i - 1) end
        end

        -- coque
        titre("COQUE · VISIBLE EN MAIN PAR LES AUTRES")
        local bc = bloc(U(58), function(self, bw, bh) UI.Boite(0, 0, bw, bh, U(12), C.Carte) end)
        local pas = floor((w - U(32) - U(24)) / #cfg.Coques)
        for i, c in ipairs(cfg.Coques) do
            local b = vgui.Create("DButton", bc)
            b:SetText("")
            b:SetSize(U(38), U(38))
            b:SetPos(U(12) + (i - 1) * pas + (pas - U(38)) / 2, U(10))
            b:SetTooltip(c.nom)
            b.Paint = function(self, bw, bh)
                local tt = tel()
                local choisi = tt and tt.skin == i - 1
                self.sel = UI.Lerp(math.min(1, FrameTime() * 12), self.sel or 0, choisi and 1 or 0)
                UI.Echelle(self, bw / 2, bh / 2, UI.Pression(self) * (1 + 0.06 * self.sel), function()
                    if self.sel > 0.02 then UI.Boite(0, 0, bw, bh, bh / 2, C.Texte, 255 * self.sel) end
                    UI.Boite(U(3), U(3), bw - U(6), bh - U(6), (bh - U(6)) / 2, C.Carte)
                    UI.Boite(U(5), U(5), bw - U(10), bh - U(10), (bh - U(10)) / 2, c.couleur)
                end)
            end
            b.DoClick = function() UI.Son("Toucher") changerReglage(REG.COQUE, i - 1) end
        end

        -- sécurité
        titre("SÉCURITÉ")
        local bs = bloc(U(58))
        local lc = ligneIcone(bs, 1, 1, "lock", C.Vert, "Code de verrouillage")
        local code = vgui.Create("DButton", lc)
        code:SetText("")
        code:Dock(FILL)
        code.Paint = function(self, bw, bh)
            local tt = tel()
            local actif = tt and tt.proprio
            local etat = tt and (tt.aCode and "Activé" or "Désactivé") or ""
            if not actif then etat = "Propriétaire seulement" end
            UI.TexteV(etat, F.Texte, bw - U(36), bh / 2, C.Gris, 255, 2)
            if actif then UI.Chevron(bw - U(18), bh / 2) end
        end
        code.DoClick = function()
            local tt = tel()
            if tt and tt.proprio then UI.Aller("code") end
        end

        -- actions
        titre("TÉLÉPHONE")
        local function action(texte, style, icone, fn)
            local b = UI.Bouton(nil, texte, style, fn, icone)
            b:SetTall(U(50))
            b:Dock(TOP)
            b:DockMargin(0, 0, 0, U(10))
            s:AddItem(b)
        end
        if #LPTel.Etat.tels > 1 then action("Changer de téléphone", "neutre", "swap", E.reglages.Suivant) end
        if t.aCode then
            action("Verrouiller maintenant", "neutre", "lock", function()
                LPTel.Action(OP.VERROUILLER)
                UI.Son("Verrou")
                UI.Remplacer("verrouillage")
            end)
        end
        action("Poser le téléphone au sol", "danger", "down", function(self)
            if not self.confirme then self.confirme = true return UI.Bandeau("Clique encore : le téléphone sera posé devant toi.", "erreur") end
            LPTel.Action(OP.POSER, nil, function(ok, message)
                if ok then UI.Fermer(true) end
                if message ~= "" then LPTel.Info(message) end
            end)
        end)
    end,
}

---------------------------------------------------------------- code de verrouillage (propriétaire)
E.code = {
    Construire = function(p)
        local w = p:GetWide()
        local t = tel()
        UI.Entete(p, "Réglages", nil)
        p.etape, p.saisie, p.premier, p.secousse = 1, "", nil, 0
        p.PaintOver = function(self, pw)
            UI.Brillant(pw / 2 - U(26), U(108), U(52), U(52), U(15), { 52, 170, 110 })
            UI.Ico("lock", pw / 2, U(134), 26, C.Texte)
            local titre = self.etape == 1 and "Nouveau code" or "Confirme le code"
            UI.TexteV(titre, F.Moyen, pw / 2, U(190), C.Texte, 255, 1)
            UI.TexteV("4 chiffres, à ne donner à personne", F.Petit, pw / 2, U(214), C.Gris, 255, 1)
            UI.Points(pw / 2, U(250), 4, #self.saisie, self.secousse)
        end
        UI.Pave(p, w / 2, U(290), function(c)
            if #p.saisie >= 4 then return end
            p.saisie = p.saisie .. c
            if #p.saisie < 4 then return end
            if p.etape == 1 then
                p.premier, p.saisie, p.etape = p.saisie, "", 2
                return
            end
            if p.saisie ~= p.premier then
                p.saisie, p.etape, p.premier, p.secousse = "", 1, nil, 1
                UI.Vibrer(0.4)
                return UI.Bandeau("Les deux codes ne correspondent pas.", "erreur")
            end
            local nouveau = p.saisie
            LPTel.Action(OP.CODE, function() net.WriteString(nouveau) end, function(ok, message)
                if message ~= "" then UI.Bandeau(message, ok and nil or "erreur") end
                if ok and IsValid(p) then UI.Retour() end
            end)
        end, function() p.saisie = string.sub(p.saisie, 1, -2) end)
        if t and t.aCode then
            local b = UI.Bouton(p, "Retirer le code", "danger", function(self)
                if not self.confirme then self.confirme = true return UI.Bandeau("Clique encore : sans code, qui le ramasse voit tout.", "erreur") end
                LPTel.Action(OP.CODE, function() net.WriteString("") end, function(ok, message)
                    if message ~= "" then UI.Bandeau(message, ok and nil or "erreur") end
                    if ok and IsValid(p) then UI.Retour() end
                end)
            end, "unlock")
            b:SetPos(U(50), p:GetTall() - U(90))
            b:SetSize(w - U(100), U(46))
        end
    end,
    Think = function(self) self.secousse = max(0, (self.secousse or 0) - FrameTime() * 2.2) end,
}

---------------------------------------------------------------- banque (Blue's ATM, en direct)
local VERT_BANQUE = { 16, 168, 112 }
E.banque = {
    Fond = function(self, w, h)
        UI.Boite(0, 0, w, h, 0, C.Ecran)
        UI.Voile(0, 0, w, h * 0.55, Melange(VERT_BANQUE, C.Ecran, 0.35), 150)
    end,
    Construire = function(p)
        local w, h = p:GetWide(), p:GetTall()
        local y = UI.Entete(p, nil, "Banque", { { icone = "refresh", nom = "Actualiser", fn = function() E.banque.Charger(p) end } })
        p.d = banqueCache.d
        -- carte bancaire
        local carte = vgui.Create("DPanel", p)
        carte:SetPos(U(18), y - U(4))
        carte:SetSize(w - U(36), U(206))
        carte.t0 = RealTime()
        carte.Paint = function(self, cw, chh)
            local e = Ressort((RealTime() - self.t0) / 0.6)
            local d = p.d
            UI.Echelle(self, cw / 2, chh / 2, 0.85 + 0.15 * e, function()
                UI.Ombre(U(6), U(10), cw - U(12), chh - U(10), U(22), 0.8, U(8))
                UI.Boite(0, 0, cw, chh, U(22), Melange(VERT_BANQUE, C.Noir, 0.35))
                UI.Boite(0, 0, cw, chh * 0.7, U(22), Melange(VERT_BANQUE, C.Blanc, 0.08), 160)
                -- reflet qui passe
                local t = (RealTime() * 0.25) % 1.6
                local rx = -cw * 0.6 + cw * 1.8 * (t / 1.6)
                UI.Boite(rx, 0, U(60), chh, U(22), C.Blanc, 14)
                UI.Boite(rx + U(70), 0, U(18), chh, U(9), C.Blanc, 10)
                -- logo et puce
                UI.TexteV("LP", F.Titre, U(22), U(34), C.Texte)
                UI.TexteV("BANQUE", F.Micro, U(22) + UI.Larg("LP", F.Titre) + U(6), U(38), { 200, 240, 230 })
                UI.Brillant(cw - U(64), U(20), U(44), U(32), U(7), { 214, 180, 96 })
                UI.Boite(cw - U(64), U(35), U(44), U(2), 0, { 160, 128, 60 })
                UI.Boite(cw - U(43), U(20), U(2), U(32), 0, { 160, 128, 60 })
                UI.TexteV("SOLDE DISPONIBLE", F.Micro, U(22), U(92), { 200, 240, 230 })
                local txt = "—"
                if d and d.compte then txt = UI.Argent(UI.Compteur(p, "soldeAff", d.solde, 6)) elseif d then txt = "Aucun compte" end
                UI.TexteV(UI.Couper(txt, F.Enorme, cw - U(40)), F.Enorme, U(22), U(124), C.Texte)
                UI.TexteV(d and d.titulaire ~= "" and string.upper(d.titulaire) or "", F.PetitG, U(22), chh - U(26), { 220, 245, 238 })
                UI.TexteV(d and d.numero or "", F.PetitG, cw - U(22), chh - U(26), { 220, 245, 238 }, 255, 2)
            end)
        end
        local virement = UI.Bouton(p, "Faire un virement", "succes", function()
            UI.Aller("virement")
        end, "up")
        virement:SetPos(U(18), y + U(216))
        virement:SetSize(w - U(36), U(48))
        virement:SetVisible(tel() ~= nil and tel().proprio)
        local decalage = virement:IsVisible() and U(64) or 0
        local titre = vgui.Create("DPanel", p)
        titre:SetPos(U(26), y + U(218) + decalage)
        titre:SetSize(w - U(52), U(24))
        titre.Paint = function(self, tw, th)
            UI.TexteV("DERNIÈRES OPÉRATIONS", F.Section, U(-10), th / 2, C.Gris)
            local d = p.d
            UI.TexteV(d and d.compte and "en direct" or "", F.Micro, tw, th / 2, VERT_BANQUE, 160 + 95 * sin(RealTime() * 3), 2)
        end
        p.liste = UI.Defiler(p, U(16), y + U(246) + decalage, w - U(32), h - y - U(246) - decalage - U(34))
        p.vide = etatVide(p, y + U(270) + decalage, nil, "")
        E.banque.Remplir(p)
        E.banque.Charger(p)
    end,
    Charger = function(p, nouvelleTentative)
        rafraichirBanque(function(ok, d)
            if not IsValid(p) then return end
            if not ok then p.vide.titre, p.vide.texte = "Banque indisponible", nil return end
            local avant = p.d and p.d.ops and #p.d.ops or -1
            local premier = p.d and p.d.ops and p.d.ops[1]
            p.d = d
            local n = d.ops and #d.ops or 0
            local change = n ~= avant or (d.ops and d.ops[1] and premier and (d.ops[1].m ~= premier.m or d.ops[1].motif ~= premier.motif))
            if change or not p.rempli then E.banque.Remplir(p) end
        end, nouvelleTentative)
    end,
    Remplir = function(p)
        p.rempli = true
        p.liste:Clear()
        p.liste.n = 0
        local d = p.d
        local ops = d and d.ops or {}
        for _, o in ipairs(ops) do
            local positif = o.m >= 0
            UI.LigneG(p.liste, U(58), function(self, lw, lh)
                local c = positif and C.Vert or C.Rouge
                UI.Boite(U(14), lh / 2 - U(15), U(30), U(30), U(15), c, 45)
                UI.IcoGras(positif and "down" or "up", U(29), lh / 2, 15, c)
                UI.TexteV(UI.Couper(o.motif ~= "" and o.motif or (positif and "Crédit" or "Débit"), F.TexteG, lw - U(170)), F.TexteG, U(56), lh / 2, C.Texte)
                UI.TexteV((positif and "+" or "") .. UI.Argent(o.m), F.Nom, lw - U(16), lh / 2, positif and C.Vert or C.Texte, 255, 2)
            end, nil, U(56))
        end
        if d and d.compte and #ops == 0 then p.vide.icone, p.vide.titre, p.vide.texte = "wallet", "Aucune opération", "Dépose de l'argent à un distributeur"
        elseif d and not d.compte then p.vide.icone, p.vide.titre, p.vide.texte = "bank", "Pas de compte", "Passe à un distributeur"
        else p.vide.titre = "" end
    end,
    Think = function(self)
        if RealTime() - (self.dernier or 0) > 6 then
            self.dernier = RealTime()
            if RealTime() - self.t0 > 1 then E.banque.Charger(self) end
        end
    end,
    Banque = function(p) E.banque.Charger(p) end,
}

E.virement = {
    Fond = E.banque.Fond,
    Construire = function(p)
        local y = UI.Entete(p, "Banque", function() return p.recap and "Vérification" or "Virement" end)
        local w = p:GetWide() - U(40)
        local function placer(b, haut, hauteur)
            b:SetPos(0, U(haut))
            b:SetSize(w, U(hauteur))
            return b
        end
        local function panneau()
            local b = vgui.Create("DPanel", p)
            b:SetPos(U(20), y)
            b:SetSize(w, p:GetTall() - y - U(36))
            return b
        end
        local saisie, verification = panneau(), panneau()
        verification:SetVisible(false)
        local recherche = placer(UI.Champ(saisie, "Nom ou numéro de compte", 64), 38, 46)
        local liste = UI.Defiler(saisie, 0, U(96), w, U(225))
        local montant = placer(UI.Champ(saisie, "Montant en euros", 10), 438, 52)
        local choix, vide, comptes
        local function filtrer()
            liste:Clear()
            liste.n = 0
            liste:GetVBar():SetScroll(0)
            local motif = string.lower(string.Trim(recherche:GetText()))
            for _, c in ipairs(comptes or {}) do
                if string.find(c.recherche, motif, 1, true) then
                    UI.LigneG(liste, U(54), function(self, lw, lh)
                        UI.Avatar(U(26), lh / 2, U(34), c.nom, c.cle)
                        UI.TexteV(UI.Couper(c.nom, F.TexteG, lw - U(152)), F.TexteG, U(54), lh / 2, C.Texte)
                        UI.TexteV("Compte #" .. c.cle, F.PetitG, lw - U(14), lh / 2, choix and choix.cle == c.cle and C.Vert or C.Gris, 255, 2)
                    end, function()
                        choix = c
                        recherche:KillFocus()
                    end, U(54))
                end
            end
            vide = liste.n == 0
        end
        recherche.OnChange = function() choix = nil filtrer() end
        local function charger()
            LPTel.Action(OP.BENEFICIAIRES, nil, function(ok, message, d)
                if not IsValid(p) then return end
                if not ok then
                    vide = true
                    return UI.Bandeau(message ~= "" and message or "Réessaie dans un instant.", "erreur")
                end
                comptes = d
                for _, c in ipairs(comptes) do
                    c.recherche = string.lower(c.nom .. " #" .. c.cle)
                end
                if choix then
                    local ancien = choix
                    choix = nil
                    for _, c in ipairs(comptes) do
                        if c.cle == ancien.cle and c.session == ancien.session then choix = c break end
                    end
                end
                filtrer()
            end)
        end
        charger()
        local function identite(c)
            local compte = "  ·  Compte #" .. c.cle
            return UI.Couper(c.nom, F.TexteG, w - U(36) - UI.Larg(compte, F.TexteG)) .. compte
        end
        saisie.Paint = function()
            UI.TexteV("Bénéficiaire", F.Nom, 0, U(16), C.Texte)
            UI.TexteV("Contacts en ligne", F.Petit, w, U(16), C.Vert, 255, 2)
            if vide or not comptes then UI.TexteV(comptes and "Aucun contact trouvé" or (vide and "Liste indisponible" or "Chargement…"), F.Texte, w / 2, U(202), C.Gris, 255, 1) end
            UI.Boite(0, U(334), w, U(52), U(14), choix and C.Vert or C.Carte, choix and 38 or 255)
            UI.TexteV(choix and identite(choix) or "Choisis un contact dans la liste", F.TexteG, U(16), U(360), choix and C.Vert or C.Gris)
            UI.TexteV("Montant", F.Nom, 0, U(416), C.Texte)
            if banqueCache.solde then UI.TexteV("Disponible  " .. UI.Argent(banqueCache.solde), F.Petit, w, U(416), C.Gris, 255, 2) end
            UI.TexteV("Le virement sera immédiat après confirmation.", F.Petit, w / 2, U(520), C.Gris, 255, 1)
        end
        local function afficher(recap)
            p.recap = recap
            saisie:SetVisible(not recap)
            verification:SetVisible(recap ~= nil)
        end
        placer(UI.Bouton(saisie, "Vérifier le virement", "succes", function(self)
            if not choix then return UI.Bandeau("Choisis un bénéficiaire.", "erreur") end
            local texte = string.Trim(montant:GetText())
            local somme = tonumber(texte)
            if not string.match(texte, "^%d+$") or not somme or somme < 1 or somme > 4294967295 then
                return UI.Bandeau("Saisis un montant entier en euros.", "erreur")
            end
            local destinataire = choix
            montant:KillFocus()
            recherche:KillFocus()
            self.actif = false
            LPTel.Action(OP.PREPARER_VIREMENT, function()
                net.WriteString(destinataire.cle)
                net.WriteUInt(somme, 32)
                net.WriteUInt(destinataire.session, 32)
            end, function(ok, message, d)
                if not IsValid(p) or p ~= UI.Courant() then return end
                self.actif = true
                if not ok then
                    charger()
                    return UI.Bandeau(message ~= "" and message or "Patiente un instant.", "erreur")
                end
                d.nom, d.montant = identite(destinataire), somme
                afficher(d)
            end)
        end), 552, 52)
        verification.Paint = function()
            local d = p.recap
            if not d then return end
            UI.Boite(0, U(18), w, U(260), U(22), C.Carte)
            UI.TexteV("Tu envoies", F.Texte, w / 2, U(58), C.Gris, 255, 1)
            UI.TexteV(UI.Argent(d.montant), F.Titre, w / 2, U(102), C.Vert, 255, 1)
            UI.TexteV(d.nom, F.TexteG, w / 2, U(154), C.Texte, 255, 1)
            UI.Boite(U(18), U(194), w - U(36), 1, 0, C.Ligne)
            UI.TexteV("Solde après virement", F.Petit, U(18), U(232), C.Gris)
            UI.TexteV(UI.Argent(d.reste), F.TexteG, w - U(18), U(232), C.Texte, 255, 2)
            UI.TexteV("Ce virement est immédiat et définitif.", F.Petit, w / 2, U(310), C.Gris, 255, 1)
        end
        local modifier = placer(UI.Bouton(verification, "Modifier", "neutre", function() afficher(nil) end), 412, 48)
        placer(UI.Bouton(verification, function()
            return p.envoi and "Envoi en cours…" or "Confirmer le virement"
        end, "succes", function(self)
            local d = p.recap
            if not d or p.envoi then return end
            p.envoi, self.actif, modifier.actif = true, false, false
            LPTel.Action(OP.VIRER, function() net.WriteUInt(d.ticket, 16) end, function(ok, message)
                if ok then
                    if IsValid(p) and p == UI.Courant() then UI.Retour() end
                    UI.Bandeau("Virement de " .. UI.Argent(d.montant) .. " effectué.")
                else
                    if IsValid(p) then
                        p.envoi, self.actif, modifier.actif = false, true, true
                        afficher(nil)
                        charger()
                    end
                    UI.Bandeau(message, "erreur")
                end
            end)
        end), 346, 52)
    end,
}

hook.Add("LPTel_Banque", "LPTel.Ecrans", function()
    local c = UI.Courant()
    if IsValid(c) and c.def and c.def.Banque then c.def.Banque(c) end
    if IsValid(c) and (c.nom == "accueil" or (c.nom == "virement" and not c.envoi)) then rafraichirBanque() end
end)


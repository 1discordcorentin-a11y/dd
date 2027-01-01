-- oink.industries
-- lua source: addons/lp_telephone/lua/lp_telephone/cl_appels.lua
--[[-------------------------------------------------------------------------
    lp_telephone : écrans d'appel (CLIENT) — v1.2
      appel      appel entrant / sortant / en cours / terminé (un seul écran qui suit LPTel.Appel)
      telephone  appli Téléphone : Récents et Clavier
    UI.Composer(numero) lance un appel depuis n'importe quel écran.
---------------------------------------------------------------------------]]
local OP, AP, OPT = LPTel.OP, LPTel.APPEL, LPTel.OPTION
local UI = LPTel.UI
local E = UI.Ecrans
local H = LPHud
local U, C, F = UI.U, UI.C, UI.F
local floor, min, max, sin, abs = math.floor, math.min, math.max, math.sin, math.abs
local Sortie, Ressort, Melange = UI.Sortie, UI.Ressort, UI.Melange

local VERT = { 48, 199, 89 }
local ROUGE = { 255, 59, 48 }

---------------------------------------------------------------- lancer un appel
local function composerAvecPrefixe(numero, masque)
    return masque and LPTel.PrefixeMasque .. numero or numero
end

function UI.Composer(numero)
    local num, masque = LPTel.LireComposition(numero)
    if not num then return UI.Bandeau("Numéro invalide.", "erreur") end
    if LPTel.Appel then return UI.MontrerAppel() end
    local tel = LPTel.Actuel()
    if tel and num == tel.numero then return UI.Bandeau("C'est ton propre numéro.", "erreur") end
    local nom, connu = LPTel.NomPour(num)
    UI.compose = { numero = num, masque = masque, nom = nom, connu = connu, t = RealTime() }
    LPTel.AppelFin = nil
    UI.MontrerAppel()
    LPTel.Appeler(composerAvecPrefixe(num, masque), function(ok, message, d)
        local c = UI.compose
        UI.compose = nil
        if ok and not (d and d.fin) then return end
        LPTel.AppelFin = { texte = ok and d.fin or (message ~= "" and message or "Appel impossible"), t = RealTime(),
            numero = num, masque = masque, nom = c and c.nom or nom, connu = connu, occupe = ok and d.occupe, rappel = true }
        if ok and d.occupe then LPTel.Son("Occupe") end
        UI.Rafraichir()
    end)
end

-- état affiché par l'écran d'appel : "entrant", "sortant", "actif", "compose", "fin" (+ données) ou nil
local function etatAppel(p)
    local a = LPTel.Appel
    if a then
        if a.etat == AP.ENTRANT then return "entrant", a end
        if a.etat == AP.SORTANT then return "sortant", a end
        return "actif", a
    end
    if UI.compose then return "compose", UI.compose end
    local f = LPTel.AppelFin
    if f and (f.t >= p.t0 - 0.5 or RealTime() - f.t < 2) then return "fin", f end
end

---------------------------------------------------------------- composants de l'écran d'appel
-- bouton rond de commande (Muet, Écrire, Haut-parleur) : allume() dit s'il est enfoncé
local function commande(p, icone, texte, fn, allume)
    local b = vgui.Create("DButton", p)
    b:SetText("")
    b:SetSize(U(88), U(106))
    b.v, b.actif = 0, true
    b.Paint = function(self, w, h)
        local d = U(72)
        self.v = H.Lisser(self.v, (allume and allume()) and 1 or 0, 14)
        local a = self.actif and 255 or 90
        UI.Echelle(self, w / 2, d / 2, UI.Pression(self), function()
            UI.Boite(w / 2 - d / 2, 0, d, d, d / 2, Melange({ 255, 255, 255 }, C.Blanc, self.v), 26 + 229 * self.v)
            if self:IsHovered() and self.actif then UI.Boite(w / 2 - d / 2, 0, d, d, d / 2, C.Blanc, 14) end
            UI.Ico(isfunction(icone) and icone() or icone, w / 2, d / 2, 30, Melange(C.Texte, { 11, 20, 40 }, self.v), a)
        end)
        UI.TexteV(texte, F.PetitG, w / 2, d + U(18), C.Texte, a, 1)
    end
    b.DoClick = function(self) if self.actif then UI.Son("Toucher") fn(self) end end
    return b
end

-- gros bouton coloré (Raccrocher, Accepter, Refuser) ; tourne = angle de l'icône (fonction possible)
local function gros(p, couleur, icone, tourne, texte, fn)
    local b = vgui.Create("DButton", p)
    b:SetText("")
    b:SetSize(U(84), texte and U(108) or U(84))
    b.Paint = function(self, w, h)
        local d = U(76)
        local s = UI.Pression(self) * (self:IsHovered() and 1.05 or 1)
        UI.Echelle(self, w / 2, d / 2 + U(4), s, function()
            UI.Ombre(w / 2 - d / 2, U(4), d, d, d / 2, 0.5, U(4))
            UI.Brillant(w / 2 - d / 2, U(4), d, d, d / 2, couleur)
            UI.IcoTourne(self, icone, w / 2, d / 2 + U(4), 32, C.Blanc, 255, isfunction(tourne) and tourne() or tourne)
        end)
        if texte then UI.TexteV(texte, F.PetitG, w / 2, d + U(24), C.Texte, 255, 1) end
    end
    b.DoClick = function() UI.Son("Toucher") fn() end
    return b
end

local function toucheVocale()
    local k = input.LookupBinding("+voicerecord")
    return k and string.upper(k) or nil
end

local function positionAppel(accepte)
    local a = LPTel.Appel
    if not a or a.etat ~= AP.ACTIF or a.positionEnvoi then return end
    local reponse = accepte ~= nil
    if reponse and (a.positionExpire or 0) <= CurTime() then return end
    if not reponse and (not a.prochainePosition or a.prochainePosition > CurTime()) then return end
    a.positionEnvoi = true
    LPTel.Action(OP.APPEL_POSITION, function()
        net.WriteUInt(a.id, 32)
        net.WriteBool(reponse)
        if reponse then
            net.WriteDouble(a.positionExpire)
            net.WriteBool(accepte)
        end
    end, function(ok, message, d)
        if LPTel.Appel ~= a then return end
        a.positionEnvoi = nil
        if d and d.prochaine then a.prochainePosition = d.prochaine end
        if ok and reponse then a.positionExpire = nil end
        if message and message ~= "" then LPTel.Info(message) end
    end)
end

---------------------------------------------------------------- écran d'appel
E.appel = {
    SansBarre = false,
    Fond = function(self, w, h)
        local tel = LPTel.Actuel()
        UI.Fond(self, w, h, tel and tel.fond or 0, 1.2, false)
        local etat = etatAppel(self)
        local teinte = (etat == "entrant") and { 14, 40, 30 } or ((etat == "fin") and { 34, 18, 24 } or { 11, 20, 40 })
        self.teinte = self.teinte and Melange(self.teinte, teinte, min(1, FrameTime() * 4)) or teinte
        UI.Boite(0, 0, w, h, 0, { 6, 8, 12 }, 205)
        UI.Voile(0, 0, w, h * 0.7, self.teinte, 200)
    end,
    Construire = function(p)
        local w, h = p:GetWide(), p:GetTall()
        p.PaintOver = function(self, pw, ph)
            local etat, a = etatAppel(self)
            if not etat then return end
            local t = RealTime()
            local e = Sortie((t - self.t0) / 0.5)
            -- en-tête
            local libelle = ({ entrant = "Appel mobile", sortant = "Appel en cours…", compose = "Appel en cours…", actif = "LP Mobile", fin = "" })[etat]
            if a.masque and a.numero ~= "" and etat ~= "fin" then libelle = "Ton numéro est masqué" end
            UI.TexteV(libelle, F.PetitG, pw / 2, U(112), C.Gris, 255 * e, 1)
            UI.TexteV(UI.Couper(a.nom or "", F.Titre, pw - U(40)), F.Titre, pw / 2, U(150) + U(10) * (1 - e), C.Texte, 255 * e, 1)
            if a.connu then UI.TexteV(LPTel.Formater(a.numero), F.Texte, pw / 2, U(184), C.Gris, 255 * e, 1) end
            -- avatar et ondes
            local cy = U(320)
            local sonne = etat == "entrant" or etat == "sortant" or etat == "compose"
            if sonne then
                for i = 0, 2 do
                    local o = ((t * 0.55) + i / 3) % 1
                    local r = U(62) + U(40) * Sortie(o)
                    UI.Boite(pw / 2 - r, cy - r, r * 2, r * 2, r, C.Blanc, 22 * (1 - o))
                end
            elseif etat == "actif" then
                -- halo qui respire doucement
                local r = U(70) + U(4) * sin(t * 2)
                UI.Boite(pw / 2 - r, cy - r, r * 2, r * 2, r, C.Blanc, 14)
            end
            UI.Echelle(self, pw / 2, cy, 0.7 + 0.3 * Ressort((t - self.t0) / 0.6), function()
                UI.Avatar(pw / 2, cy, U(124), a.connu and a.nom or "", a.numero, etat == "fin" and 150 or 255)
            end)
            -- statut
            local statut, cs = "", C.Gris
            if etat == "actif" then statut, cs = LPTel.FormatDuree(LPTel.DureeAppel()), C.Vert
            elseif etat == "sortant" then statut = "Sonnerie…"
            elseif etat == "compose" then statut = "Appel…"
            elseif etat == "entrant" then statut = "vous appelle"
            elseif etat == "fin" then statut, cs = (a.texte ~= "" and a.texte) or "Appel terminé", a.occupe and { 255, 150, 160 } or C.Texte end
            UI.TexteV(statut, F.Moyen, pw / 2, U(440), cs, 255, 1)
            -- aide
            local info = ""
            if etat == "actif" then
                if (a.positionExpire or 0) > CurTime() then
                    info = "Partager ta position actuelle ? (" .. math.ceil(a.positionExpire - CurTime()) .. " s)"
                elseif a.hp then info = "Haut-parleur : les personnes proches entendent ton correspondant"
                elseif a.muet then info = "Ton micro est coupé pour l'appel"
                else
                    local k = toucheVocale()
                    info = k and ("Parle avec ta touche de chat vocal (" .. k .. ")") or "Parle avec ta touche de chat vocal"
                end
            elseif etat == "entrant" and LPTel.Actuel() and LPTel.Actuel().verrouille then
                info = "Tu peux répondre sans déverrouiller"
            end
            if info ~= "" then UI.TexteV(UI.Couper(info, F.Petit, pw - U(40)), F.Petit, pw / 2, U(466), C.Gris, 255, 1) end
        end

        -- commandes pendant l'appel
        p.muet = commande(p, function() return (LPTel.Appel and LPTel.Appel.muet) and "micoff" or "mic" end, "Muet", function()
            local a = LPTel.Appel
            if not a or a.etat ~= AP.ACTIF then return end
            a.muet = not a.muet
            LPTel.OptionAppel(OPT.MUET, a.muet)
        end, function() return LPTel.Appel and LPTel.Appel.muet end)
        p.ecrire = commande(p, "message", "Écrire", function()
            local a = LPTel.Appel
            local tel = LPTel.Actuel()
            if not a or not tel or tel.verrouille then return UI.Bandeau("Déverrouille d'abord le téléphone.", "erreur") end
            if a.masque then return end
            UI.avantAppel = nil
            UI.Aller("conversation", { numero = a.numero })
        end)
        p.hp = commande(p, "volume", "Haut-parleur", function()
            local a = LPTel.Appel
            if not a or a.etat ~= AP.ACTIF then return end
            a.hp = not a.hp
            LPTel.OptionAppel(OPT.HAUT_PARLEUR, a.hp)
        end, function() return LPTel.Appel and LPTel.Appel.hp end)
        local cw = U(88)
        local ecart = (w - U(60) - cw * 3) / 2
        for i, b in ipairs({ p.muet, p.ecrire, p.hp }) do b:SetPos(U(30) + (i - 1) * (cw + ecart), U(510)) end

        p.position = UI.Bouton(p, function()
            local a = LPTel.Appel
            local reste = math.ceil((a and a.prochainePosition or 0) - CurTime())
            return reste > 0 and ("Nouvelle demande dans " .. reste .. " s") or "Demander la position"
        end, "teinte", function() positionAppel() end, "map")
        p.position:SetSize(U(300), U(46))
        p.position:SetPos(w / 2 - U(150), U(636))
        p.refusGPS = UI.Bouton(p, "Refuser", "danger", function() positionAppel(false) end)
        p.partageGPS = UI.Bouton(p, "Partager", "succes", function() positionAppel(true) end, "map")
        for i, b in ipairs({ p.refusGPS, p.partageGPS }) do
            b:SetSize(U(144), U(46))
            b:SetPos(w / 2 - U(150) + (i - 1) * U(156), U(636))
        end

        p.raccrocher = gros(p, ROUGE, "phone", 135, nil, function()
            UI.compose = nil
            LPTel.Raccrocher()
            if not LPTel.Appel then UI.FinAppel() end
        end)
        p.raccrocher:SetPos(w / 2 - U(42), h - U(54) - U(84))

        -- appel entrant
        p.refuser = gros(p, ROUGE, "phone", 135, "Refuser", function() LPTel.Raccrocher() end)
        p.refuser:SetPos(U(46), h - U(48) - U(108))
        p.accepter = gros(p, VERT, "phone", function()
            local c = (RealTime() * 1.6) % 1 -- le combiné tremble comme une sonnerie
            return c < 0.4 and sin(c * 40) * 12 * (1 - c / 0.4) or 0
        end, "Accepter", function()
            LPTel.Decrocher(function(ok, message)
                if not ok and message ~= "" then UI.Bandeau(message, "erreur") end
            end)
        end)
        p.accepter:SetPos(w - U(46) - U(84), h - U(48) - U(108))
        p.message = UI.Bouton(p, "Répondre par message", "neutre", function()
            local a = LPTel.Appel
            if not a or a.numero == "" then return end
            local numero = a.numero
            LPTel.Raccrocher()
            UI.avantAppel = { nom = "conversation", params = { numero = numero } }
        end, "message")
        p.message:SetSize(U(240), U(40))
        p.message:SetPos(w / 2 - U(120), h - U(216))

        -- appel terminé : rappeler / fermer
        p.rappeler = UI.Bouton(p, "Rappeler", "succes", function()
            local f = LPTel.AppelFin
            if f and f.numero and f.numero ~= "" then UI.Composer(composerAvecPrefixe(f.numero, f.masque)) end
        end, "phone")
        p.rappeler:SetSize(U(150), U(48))
        p.rappeler:SetPos(w / 2 - U(160), h - U(140))
        p.fermer = UI.Bouton(p, "Fermer", "neutre", function() p.retenu = false UI.FinAppel() end)
        p.fermer:SetSize(U(150), U(48))
        p.fermer:SetPos(w / 2 + U(10), h - U(140))
        E.appel.Boutons(p)
    end,
    Boutons = function(p)
        local etat, a = etatAppel(p)
        local enLigne = etat == "actif" or etat == "sortant" or etat == "compose"
        p.muet:SetVisible(enLigne)
        p.ecrire:SetVisible(enLigne and not a.masque and not LPTel.ServiceParNumero(a.numero))
        p.hp:SetVisible(enLigne)
        p.muet.actif, p.hp.actif = etat == "actif", etat == "actif"
        local tel = LPTel.Actuel()
        p.ecrire.actif = tel ~= nil and not tel.verrouille
        local demande = etat == "actif" and a.prochainePosition ~= nil
        local reponse = etat == "actif" and (a.positionExpire or 0) > CurTime()
        p.position:SetVisible(demande)
        p.position.actif = demande and not a.positionEnvoi and a.prochainePosition <= CurTime()
        p.refusGPS:SetVisible(reponse)
        p.partageGPS:SetVisible(reponse)
        p.refusGPS.actif = reponse and not a.positionEnvoi
        p.partageGPS.actif = p.refusGPS.actif
        p.raccrocher:SetVisible(enLigne)
        p.refuser:SetVisible(etat == "entrant")
        p.accepter:SetVisible(etat == "entrant")
        p.message:SetVisible(etat == "entrant" and a.numero ~= "" and tel ~= nil and not tel.verrouille)
        local fin = etat == "fin"
        p.rappeler:SetVisible(fin and a and a.numero ~= nil and a.numero ~= "" and (a.rappel or a.occupe or false))
        p.fermer:SetVisible(fin and a and (a.rappel or a.occupe or false))
        if fin and p.fermer:IsVisible() then p.retenu = true end
        if fin and not p.rappeler:IsVisible() then
            p.fermer:SetPos(p:GetWide() / 2 - U(75), p:GetTall() - U(140))
        end
    end,
    Think = function(p)
        E.appel.Boutons(p)
        local etat, a = etatAppel(p)
        if not etat then
            if not p.fini then p.fini = true UI.FinAppel() end
            return
        end
        -- l'écran « terminé » se ferme seul (plus tard si on peut rappeler)
        if etat == "fin" and not p.fini and RealTime() - a.t > (p.retenu and 6 or 1.8) then
            p.fini = true
            UI.FinAppel()
        end
    end,
    MiseAJour = function(p) E.appel.Boutons(p) end,
    -- barre d'accueil : l'appel continue, on revient à l'accueil (ou au verrouillage)
    Barre = function(p)
        local tel = LPTel.Actuel()
        UI.avantAppel = nil
        if tel and tel.verrouille then return UI.Remplacer("verrouillage") end
        UI.Accueil()
    end,
}

---------------------------------------------------------------- appli Téléphone (Récents, Clavier)
local STATUT = { REPONDU = 1, MANQUE = 2, REFUSE = 3 }

local function chargerContacts(rappel)
    local t = LPTel.Actuel()
    if not t then return end
    if LPTel.ContactsCache[t.id] then return rappel(LPTel.ContactsCache[t.id]) end
    LPTel.Action(OP.CONTACTS, nil, function(ok, _, liste)
        if ok then LPTel.ContactsCache[t.id] = liste end
        rappel(LPTel.ContactsCache[t.id] or {})
    end)
end

E.telephone = {
    Construire = function(p, params)
        local w, h = p:GetWide(), p:GetTall()
        local tel = LPTel.Actuel()
        p.onglet = params.onglet or (((tel and tel.manques or 0) > 0 or not params.clavier) and 1 or 2)
        local y = UI.Entete(p, nil, function() return p.onglet == 1 and "Récents" or "Clavier" end)
        -- sélecteur Récents / Clavier
        local seg = vgui.Create("DPanel", p)
        seg:SetPos(U(18), y - U(8))
        seg:SetSize(w - U(36), U(40))
        seg.x0 = p.onglet - 1
        seg.Paint = function(self, sw, sh)
            self.x0 = H.Lisser(self.x0, p.onglet - 1, 14)
            UI.Boite(0, 0, sw, sh, U(10), C.Carte)
            local bw = (sw - U(8)) / 2
            UI.Boite(U(4) + bw * self.x0, U(4), bw, sh - U(8), U(8), { 155, 164, 185 })
            UI.TexteV("Récents", F.Bouton, U(4) + bw / 2, sh / 2, p.onglet == 1 and C.Texte or C.Gris, 255, 1)
            UI.TexteV("Clavier", F.Bouton, U(4) + bw * 1.5, sh / 2, p.onglet == 2 and C.Texte or C.Gris, 255, 1)
        end
        for i = 1, 2 do
            local b = vgui.Create("DButton", seg)
            b:SetText("")
            b:SetPos(U(4) + (i - 1) * ((seg:GetWide() - U(8)) / 2), 0)
            b:SetSize((seg:GetWide() - U(8)) / 2, seg:GetTall())
            b.Paint = function() end
            b.DoClick = function()
                if p.onglet == i then return end
                UI.Son("Toucher")
                p.onglet = i
                p.params.onglet = i
                E.telephone.Onglet(p)
            end
        end
        local cy = y + U(44)
        local ch = h - cy - U(30)

        -- Récents
        local rec = vgui.Create("DPanel", p)
        rec:SetPos(0, cy)
        rec:SetSize(w, ch)
        rec.Paint = function() end
        p.liste = UI.Defiler(rec, U(10), 0, w - U(20), ch)
        p.vide = vgui.Create("DPanel", rec)
        p.vide:SetPos(0, U(120))
        p.vide:SetSize(w, U(120))
        p.vide:SetMouseInputEnabled(false)
        p.vide.titre = "Chargement…"
        p.vide.Paint = function(self, vw)
            if self.titre == "" then return end
            UI.TexteV(self.titre, F.Moyen, vw / 2, U(30), C.Texte, 255, 1)
            if self.texte then UI.TexteV(self.texte, F.Petit, vw / 2, U(56), C.Gris, 255, 1) end
        end
        p.rec = rec

        -- Clavier
        local cla = vgui.Create("DPanel", p)
        cla:SetPos(0, cy)
        cla:SetSize(w, ch)
        local prefixe = LPTel.PrefixeMasque
        local champ = UI.Champ(cla, "Ctrl+V pour coller")
        cla.champ = champ
        champ:SetPos(U(20), U(10))
        champ:SetSize(w - U(40), U(44))
        champ:SetFont(F.Moyen)
        local composition = ""
        local peindreChamp = champ.Paint
        champ.Paint = function(self, cw, ch)
            if self:HasFocus() then return peindreChamp(self, cw, ch) end
            local saisie = composition
            if saisie == "" then
                UI.TexteV("Saisir ou coller un numéro", F.Texte, cw / 2, ch / 2, C.Gris, 255, 1)
                return
            end
            local num = LPTel.LireComposition(saisie)
            local txt = num and #saisie == 10 and LPTel.Formater(num) or saisie
            UI.TexteV(txt, #saisie > 10 and F.Moyen or F.Grand, cw / 2, ch / 2, C.Texte, 255, 1)
        end
        -- Refuser un collage invalide en entier pour éviter de composer un numéro tronqué.
        local function modifier(texte)
            local n = texte:gsub("[%s%.%-%(%)]", "")
            local corps = n:sub(1, #prefixe) == prefixe and n:sub(#prefixe + 1) or n
            local international = corps:sub(1, 1) == "+"
            if #corps > (international and 12 or 10) or not corps:match("^%+?[%d*#]*$") then
                n = composition
            end
            composition = n
            -- VGUI peut interpréter un # initial comme une clé de traduction.
            -- L’espace de protection reste dans le champ, jamais dans le numéro.
            local affichage = n:sub(1, 1) == "#" and (" " .. n) or n
            if champ:GetText() ~= affichage then
                champ:SetText(affichage)
                champ:SetCaretPos(#affichage)
            end
        end
        champ.OnChange = function(self) modifier(self:GetText()) end
        cla.Paint = function(self, cw)
            local saisie = composition
            local num, masque = LPTel.LireComposition(saisie)
            if num then
                local nom, connu = LPTel.NomPour(num)
                if connu then UI.TexteV(UI.Couper(nom, F.Petit, cw - U(40)), F.Petit, cw / 2, U(66), C.BleuC, 255, 1) end
            elseif masque or saisie == "" then
                UI.TexteV(masque and "Appel masqué" or "#31# avant le numéro pour appeler en masqué", F.Petit, cw / 2, U(66), C.Gris, 255, 1)
            end
        end
        UI.Pave(cla, w / 2, U(86), function(c)
            local n = composition
            local debut = string.sub(n, 1, #prefixe) == prefixe and #prefixe or 0
            if c == "+" and #n ~= debut then c = "0" end
            modifier(n .. c)
        end, nil, true)
        local appeler = gros(cla, VERT, "phone", 0, nil, function()
            if composition ~= "" then UI.Composer(composition) end
        end)
        local yAppel = U(86) + U(4 * 76 + 3 * 14) + U(14)
        appeler:SetPos(w / 2 - U(42), yAppel)
        local effacer = UI.Rond(cla, "delete", C.Carte, function(self)
            modifier(self.appui and RealTime() - self.appui >= 0.5 and "" or composition:sub(1, -2))
        end, "Effacer · Maintenir pour tout effacer", 48)
        effacer:SetPos(w / 2 + U(74), yAppel + U(18))
        effacer.OnDepressed = function(self) self.appui = RealTime() end
        effacer.Think = function(self) self.actif = composition ~= "" end
        local ajouter = vgui.Create("DButton", cla)
        ajouter:SetText("")
        ajouter:SetSize(U(150), U(30))
        ajouter:SetPos(w / 2 - U(75), U(54))
        ajouter.Paint = function(self, bw, bh)
            local n = LPTel.LireComposition(composition)
            local connu = n and select(2, LPTel.NomPour(n))
            self:SetMouseInputEnabled(n ~= nil and not connu)
            if n and not connu then UI.TexteV("Ajouter le numéro", F.Lien, bw / 2, bh / 2, self:IsHovered() and C.Texte or C.BleuC, 255, 1) end
        end
        ajouter.DoClick = function()
            local n = LPTel.LireComposition(composition)
            if n then UI.Aller("contact", { numero = n }) end
        end
        p.cla = cla

        E.telephone.Onglet(p)
        chargerContacts(function()
            if not IsValid(p) then return end
            E.telephone.Charger(p)
        end)
    end,
    Onglet = function(p)
        if p.onglet ~= 2 and p.cla.champ:HasFocus() then p.cla.champ:KillFocus() end
        p.rec:SetVisible(p.onglet == 1)
        p.cla:SetVisible(p.onglet == 2)
    end,
    Charger = function(p)
        LPTel.Action(OP.APPELS, nil, function(ok, message, liste)
            if not IsValid(p) then return end
            if not ok then p.vide.titre, p.vide.texte = "Impossible de charger", message return end
            p.appels = liste
            E.telephone.Remplir(p)
        end)
    end,
    Remplir = function(p)
        p.liste:Clear()
        p.liste.n = 0
        for _, c in ipairs(p.appels or {}) do
            local nom, connu = LPTel.NomPour(c.numero)
            local manque = not c.sortant and c.statut ~= STATUT.REPONDU
            local sous
            if c.sortant then sous = c.statut == STATUT.REPONDU and ("Sortant · " .. LPTel.FormatDuree(c.duree)) or "Sortant · sans réponse"
            else sous = manque and (c.statut == STATUT.REFUSE and "Refusé" or "Manqué") or ("Entrant · " .. LPTel.FormatDuree(c.duree)) end
            local rappeler
            if c.numero ~= "" then
                rappeler = function() UI.Composer(composerAvecPrefixe(c.numero, c.masque)) end
                if c.masque then sous = c.statut == STATUT.REPONDU and ("Masqué · " .. LPTel.FormatDuree(c.duree)) or "Masqué · sans réponse" end
            end
            local ligne = UI.Ligne(p.liste, U(64), function(self, lw, lh)
                UI.Avatar(U(36), lh / 2, U(42), connu and nom or "", c.numero)
                UI.TexteV(UI.Couper(nom, F.Nom, lw - U(170)), F.Nom, U(68), lh / 2 - U(10), manque and { 255, 110, 120 } or C.Texte)
                UI.Ico(c.sortant and "sortant" or (manque and "manque" or "entrant"), U(76), lh / 2 + U(11), 13, manque and { 255, 110, 120 } or C.Gris)
                UI.TexteV(sous, F.Petit, U(88), lh / 2 + U(11), C.Gris)
                UI.TexteV(UI.Quand(c.d), F.Petit, lw - U(54), lh / 2, C.Gris, 255, 2)
                UI.Boite(U(68), lh - 1, lw - U(68), 1, 0, C.Ligne)
            end, rappeler)
            if rappeler then UI.CopieNumero(ligne, c.numero) end
            if rappeler and not LPTel.ServiceParNumero(c.numero) then
                local info = UI.Rond(ligne, "info", { 27, 41, 66 }, function()
                    if connu then
                        for _, ct in ipairs(LPTel.ContactsCache[LPTel.Etat.actif] or {}) do
                            if ct.numero == c.numero then return UI.Aller("contact", { id = ct.id, nom = ct.nom, numero = ct.numero }) end
                        end
                    end
                    UI.Aller("contact", { numero = c.numero })
                end, "Fiche", 32, C.BleuC)
                ligne.PerformLayout = function(self, lw, lh) info:SetPos(lw - U(42), lh / 2 - U(16)) end
            end
        end
        local vide = #(p.appels or {}) == 0
        p.vide.titre = vide and "Aucun appel" or ""
        p.vide.texte = vide and "Compose un numéro dans le clavier" or nil
    end,
}

hook.Add("LPTel_Appel", "LPTel.Recents", function(etat)
    if etat ~= AP.FIN then return end
    timer.Simple(0.4, function()
        local c = UI.Courant()
        if IsValid(c) and c.nom == "telephone" then E.telephone.Charger(c) end
    end)
end)


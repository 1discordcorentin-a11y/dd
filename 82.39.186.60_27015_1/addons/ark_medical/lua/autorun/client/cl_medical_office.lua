-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_office.lua
﻿-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  ARK_MEDICAL — bureau de direction de l'hôpital (client)
--  Direction : ÉQUIPE (caisse, paie de dimanche, grades, primes, embauche) et
--  SALAIRES (montant de chaque grade). Membre : MON SALAIRE. Pour tous : TARIFS
--  (prix par acte, multiplicateur, taxe), PHARMACIE, REGISTRE (comptabilité).
--
--  Entièrement bâti sur ARK_UI : aucune couleur, aucune marge, aucune police
--  décidée ici — tout vient de la charte. Voir addons/ark_ui.
-- ============================================================================

if SERVER then return end

ARK_MEDICAL_OFFICE = ARK_MEDICAL_OFFICE or {}

-- ark_medical se charge AVANT ark_ui (ordre alphabétique) : à froid, la globale
-- n'existe pas encore ici. On ne la capture donc qu'au premier usage, c'est-à-dire
-- à l'ouverture du bureau — bien après le chargement complet. En rechargement à
-- chaud (DEV) le fichier était réinclus après ark_ui et masquait le problème.
local UI, S

local function Charte()
    if not UI then
        UI = ARK_UI
        S  = UI and UI.S
    end
    return UI
end
local CUR = ARK_MEDICAL.Config.billing.currency_label

local GLACE = Color(143, 208, 255)   -- cyan glacé de la charte : il informe, l'or agit
local JOURS = { "dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi" }
local MOIS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }

local function Nombre(n) return (string.gsub(string.Comma(math.floor(tonumber(n) or 0)), ",", " ")) end
local function Ryos(n) return Nombre(n) .. " " .. CUR end

-- Un montant qui tient dans une tuile : au-delà du million, « 3,45 M ».
local function Montant(n)
    n = math.floor(tonumber(n) or 0)
    if math.abs(n) >= 1000000 then
        return (string.format("%.2f M", n / 1000000):gsub("%.", ","))
    end
    return Ryos(n)
end

local function Maj(s) return (string.gsub(string.gsub(string.upper(s), "é", "É"), "û", "Û")) end

local function Jour(t)
    local j = os.date("*t", t)
    return JOURS[j.wday] .. " " .. j.day .. " " .. MOIS[j.month], j.hour .. " h" .. (j.min > 0 and string.format(" %02d", j.min) or "")
end

--- Pourquoi un membre ne touchera rien dimanche, en deux ou trois mots.
local SANS_PAIE = {
    soins = "pas encore", compte = "autre perso payé", nouveau = "dimanche suivant", sans = "sans salaire",
    mort = "mort", village = "autre village", exclu = "non payé",
}

-- Motifs d'une prime : le mot du bouton, puis ce qui s'écrit au registre.
local MOTIFS = { { "GARDE", "Garde assurée" }, { "FORMATION", "Formation donnée" }, { "URGENCE", "Urgence" }, { "SOINS", "Soins de la semaine" } }

local function SendAction(action, data)
    net.Start("ARK_MED_Office_Action")
    net.WriteString(action)
    net.WriteString(util.TableToJSON(data or {}) or "{}")
    net.SendToServer()
end

-- icônes de la pharmacie : résolues une fois, gardées (une case visible en
-- permanence ne doit pas recréer son matériau à chaque image)
local matCache = {}

local function IconePharma(stem)
    if not stem or stem == "" then return nil end
    local m = matCache[stem]
    if not m or m:IsError() then
        m = Material("slayn/arkaia/arkaia_pharmacie/" .. stem .. ".png", "smooth mips noclamp")
        matCache[stem] = m
    end
    return (not m:IsError()) and m or nil
end

function ARK_MEDICAL_OFFICE.Close()
    if IsValid(ARK_MEDICAL_OFFICE.Panel) then
        ARK_MEDICAL_OFFICE.Panel:Remove()
    end
end

function ARK_MEDICAL_OFFICE.Open(data)
    if not Charte() then return end
    ARK_MEDICAL_OFFICE.Close()

    local role = data.chief and "Directeur" or data.tout and (data.rang or 0) > 0 and "Co-gérant" or "Consultation"
    for _, m in ipairs(not data.tout and data.staff or {}) do
        if m.cid == data.moi then role = (ARK_MEDICAL.GradeParId[m.grade] or {}).nom or role end
    end

    local f = UI.Frame{
        title = "DIRECTION DE L'HÔPITAL",
        sub = (data.faction or "?") .. "  ·  " .. role,
        w = 1080, h = 720, accent = GLACE,
    }
    ARK_MEDICAL_OFFICE.Panel = f
    f.Data = data
    f.Tab = 1

    local page = vgui.Create("EditablePanel", f.Body)
    f.Page = page

    local Onglets   -- { nom, fonction }, selon le rang ; rempli plus bas

    -- Une tuile : ce que c'est, le chiffre, une précision courte.
    local function Tuiles(liste)
        local strip = vgui.Create("EditablePanel", page)
        strip:Dock(TOP)
        strip:SetTall(S(88))
        strip:DockMargin(0, 0, 0, S(UI.SP.md))
        local ecart = S(UI.SP.md)
        local large = math.floor((f.Body:GetWide() - ecart * (#liste - 1)) / #liste)
        for i, t in ipairs(liste) do
            local c = UI.Card(strip, { h = 88 })
            c:Dock(LEFT)
            c:SetWide(large)
            if i < #liste then c:DockMargin(0, 0, ecart, 0) end
            c.PaintInner = function(_, w, h)
                draw.SimpleText(t.nom, UI.F("Small"), S(18), S(8), GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                draw.SimpleText(t.lire and t.lire() or t.valeur, UI.F("Num"), S(18), S(42), t.col or UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(t.sous or "", UI.F("Small"), S(18), h - S(7), t.colSous or UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            end
        end
    end

    --- Part réellement versée si la paie tombait maintenant (1 = tout).
    local function Part(d)
        local solde, acquis = d.caisse and d.caisse.solde, d.paie and d.paie.acquis or 0
        if not solde or acquis <= solde or acquis <= 0 then return 1 end
        return math.max(0, solde) / acquis
    end

    local function EcrireNom(m, x, y, col)
        if not m.prenom then
            m.prenom, m.famille = string.match(m.nom or m.name or "?", "^(%S+)%s+(.+)$")
            m.prenom = m.prenom or m.nom or m.name or "?"
            m.famille = m.famille and " " .. Maj(m.famille)
        end
        local w = draw.SimpleText(m.prenom, UI.F("Body"), x, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if m.famille then draw.SimpleText(m.famille, UI.F("BodyB"), x + w, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end

    local function Titre(parent, texte, h)
        local t = vgui.Create("DPanel", parent)
        t:Dock(TOP)
        t:SetTall(S(h or 30))
        t.Paint = function(_, _, th)
            draw.SimpleText(texte, UI.F("Small"), 0, th * 0.5, GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        return t
    end

    --- Bouton d'action plein, à plat : le style « primary » de la charte porte une lueur.
    local function Agir(parent, texte, h, fn)
        return UI.Button(parent, texte, { h = h, choisi = function() return true end, onClick = fn })
    end

    --- Les boutons d'un dialogue, à plat : le premier ferme, le second (s'il existe) agit puis ferme.
    local function Choix(dlg, fermer, agir, fn)
        local n, ecart = agir and 2 or 1, S(10)
        local bw = (dlg.Bar:GetWide() - ecart * (n - 1)) / n
        local a = UI.Button(dlg.Bar, fermer, { h = 46, onClick = function() dlg:Cancel() end })
        a:SetWide(bw)
        if not agir then return end
        local b = Agir(dlg.Bar, agir, 46, function() fn() dlg:Cancel() end)
        b:SetPos(bw + ecart, 0)
        b:SetWide(bw)
    end

    --- Le petit menu des grades, sous le grade cliqué : un clic choisit, un clic à côté ferme.
    local function MenuGrades(bouton, m)
        local grades = ARK_MEDICAL.Grades
        local n = math.min((f.Data.rang or 0) - 1, #grades - 1)
        if n < 1 then return end
        local fond = vgui.Create("EditablePanel")
        fond:SetSize(ScrW(), ScrH())
        fond:MakePopup()
        fond:SetKeyboardInputEnabled(false)
        fond.OnMousePressed = fond.Remove
        UI.PrendreEchap(fond, fond.Remove)
        f.Menu = fond

        local ligne, bord = S(40), S(6)
        local x, y = bouton:LocalToScreen(0, bouton:GetTall() + S(4))
        local w, h = S(420), ligne * n + bord * 2
        local boite = vgui.Create("DPanel", fond)
        boite:SetSize(w, h)
        boite:SetPos(math.min(x, ScrW() - w - S(8)), math.min(y, ScrH() - h - S(8)))
        boite.Paint = function(_, bw, bh) UI.Panel(0, 0, bw, bh, UI.SURFACE_2, UI.R.md, UI.BORDER_2) end
        for i = n, 1, -1 do
            local g = grades[i]
            local montant = Ryos((f.Data.paie and f.Data.paie.montants or {})[g.id] or g.base)
            local b = vgui.Create("DButton", boite)
            b:SetText("")
            b:SetPos(bord, bord + (n - i) * ligne)
            b:SetSize(w - bord * 2, ligne)
            b.Paint = function(self, bw, bh)
                local actuel = g.id == m.grade
                if self:IsHovered() then UI.Draw(S(UI.R.sm), 0, 0, bw, bh, UI.SURFACE_3) end
                draw.SimpleText(g.nom, UI.F("Body"), S(12), bh * 0.5, actuel and UI.GOLD or UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(montant, UI.F("Small"), bw - S(12), bh * 0.5, UI.MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                surface.PlaySound("ui/buttonclickrelease.wav")
                if g.id ~= m.grade then SendAction("grade", { cid = m.cid, grade = g.id }) end
                fond:Remove()
            end
        end
    end

    --- Montant et motif sont déjà posés : PRIME puis DONNER suffit.
    local function OuvrirPrime(m, reste)
        local pas = f.Data.paie.pas
        local montant, motif = math.min(5000, reste), MOTIFS[1][2]
        local champ
        local dlg = UI.Dialog{
            title = "PRIME", w = 560, extraH = 180,
            text = (m.nom or "?") .. "  ·  " .. Ryos(reste) .. " possibles cette semaine",
        }
        Choix(dlg, "ANNULER", "DONNER", function()
            local libre = string.Trim(champ:GetValue() or "")
            SendAction("prime", { cid = m.cid, montant = montant, motif = libre ~= "" and libre or motif })
        end)
        local x, y, w = dlg.PadX, dlg.ExtraY, dlg:GetWide() - dlg.PadX * 2
        local curseur = UI.Slider(dlg, "Montant", { min = pas, max = math.max(reste, pas), pas = pas, format = Ryos,
            get = function() return montant end, set = function(v) montant = v end })
        curseur:SetPos(x, y)
        curseur:SetWide(w)
        local bw = math.floor((w - S(8) * 3) / 4)
        for i, v in ipairs(MOTIFS) do
            local b = UI.Button(dlg, v[1], { h = 40, choisi = function() return motif == v[2] and champ:GetValue() == "" end,
                onClick = function() motif = v[2] champ:SetValue("") end })
            b:SetPos(x + (i - 1) * (bw + S(8)), y + S(72))
            b:SetWide(bw)
        end
        champ = UI.Input(dlg, "", { host = dlg, h = 42 })
        champ:SetPos(x, y + S(126))
        champ:SetWide(w)
        champ.PaintOver = function(self, _, h)
            if self:GetValue() == "" and not self:HasFocus() then
                draw.SimpleText("Autre motif", UI.F("Body"), S(6), h * 0.5, UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        champ.AllowInput = function(self) return #self:GetValue() >= 38 end
    end

    --- Recherche d'un personnage du village, puis le grade d'entrée : l'embauche part au clic.
    local function OuvrirEmbauche()
        local dlg = UI.Dialog{ title = "EMBAUCHER", w = 640, extraH = 430 }
        Choix(dlg, "FERMER")
        local x, y, w = dlg.PadX, dlg.ExtraY, dlg:GetWide() - dlg.PadX * 2
        local champ = UI.Input(dlg, "", { host = dlg, h = 44 })
        champ:SetPos(x, y)
        champ:SetWide(w)
        champ:SetUpdateOnType(true)
        champ.PaintOver = function(self, _, h)
            if self:GetValue() == "" then
                draw.SimpleText("Nom du personnage", UI.F("Body"), S(6), h * 0.5, UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        local liste = UI.Scroll(dlg)
        liste:SetPos(x, y + S(56))
        liste:SetSize(w, S(374))

        local function Demander()
            net.Start("ARK_MED_Office_Search")
            net.WriteString(string.sub(IsValid(champ) and champ:GetValue() or "", 1, 32))
            net.SendToServer()
        end
        -- une requête 0,35 s après la DERNIÈRE frappe, pas une par touche
        champ.OnValueChange = function() timer.Create("ARK_MEDOF_Search", 0.35, 1, function() if IsValid(dlg) then Demander() end end) end

        function f:FillCandidates(rows)
            if not IsValid(liste) then return end
            liste:Clear()
            if #rows == 0 then UI.Empty(liste, "Personne à ce nom"):SetTall(S(120)) return end
            for _, c in ipairs(rows) do
                local r = UI.Row(liste, { h = 54 })
                r.PaintInner = function(_, _, h)
                    EcrireNom(c, S(16), h * 0.5 - S(9), UI.TEXT)
                    draw.SimpleText((c.grade or "") .. (c.on and "  ·  en ligne" or ""), UI.F("Small"), S(16), h * 0.5 + S(12),
                        c.on and UI.SUCCESS or UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                for _, v in ipairs({ { "MÉDECIN", "medecin", 124 }, { "STAGIAIRE", "stagiaire", 136 } }) do
                    local function Embaucher()
                        SendAction("hire", { cid = c.cid, grade = v[2] })
                        timer.Simple(0.8, function() if IsValid(dlg) then Demander() end end)
                    end
                    local b = v[2] == "medecin" and Agir(r, v[1], 38, Embaucher) or UI.Button(r, v[1], { h = 38, onClick = Embaucher })
                    b:Dock(RIGHT)
                    b:SetWide(S(v[3]))
                    b:DockMargin(0, S(8), S(8), S(8))
                end
            end
        end
        Demander()
    end

    -- ------------------------------------------------------------------
    -- ÉQUIPE : la caisse, la paie de dimanche, et chacun avec son grade,
    -- son activité et son salaire
    -- ------------------------------------------------------------------
    local function BuildEquipe(d)
        local p, caisse = d.paie, d.caisse or {}
        if not p then
            Tuiles({ { nom = "EN CAISSE", valeur = caisse.solde and Montant(caisse.solde) or "?" } })
            UI.Empty(page, "PAIE INDISPONIBLE")
            return
        end
        local part, sem = Part(d), p.semaine or {}
        local jour, heure = Jour(p.echeance)
        local primes = p.primes or { donnees = 0, semaine = 0, membre = 0, par = {} }
        Tuiles({
            { nom = "EN CAISSE", valeur = caisse.solde and Montant(caisse.solde) or "?" },
            { nom = "PAIE " .. Maj(jour) .. " · " .. Maj(heure), valeur = Montant(math.Round(p.acquis * part)), col = part < 1 and UI.DANGER,
              sous = part < 1 and string.format("caisse insuffisante : %d %%", math.floor(part * 100)) or Nombre(p.prevu) .. " si tous y ont droit",
              colSous = part < 1 and UI.DANGER },
            { nom = "SOINS DE LA SEMAINE", valeur = Montant(sem.soins or 0) },
            { nom = "SORTIES DE LA SEMAINE", valeur = Montant(math.abs((sem.pharmacie or 0) + math.min(sem.main or 0, 0)) + primes.donnees),
              sous = string.format("pharmacie %s · primes %s", Nombre(math.abs(sem.pharmacie or 0)), Nombre(primes.donnees)) },
        })

        local tete = vgui.Create("DPanel", page)
        tete:Dock(TOP)
        tete:SetTall(S(38))
        tete:DockMargin(0, -S(4), 0, S(6))
        local gere = d.tout and (d.rang or 0) > 0
        tete.Paint = function(_, _, h)
            local y = h * 0.5
            draw.SimpleText("MEMBRE", UI.F("Small"), S(16), y, GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("GRADE", UI.F("Small"), S(276), y, GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("PATIENTS", UI.F("Small"), S(600), y, GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("DIMANCHE", UI.F("Small"), S(868), y, GLACE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        if gere then
            local b = Agir(tete, "EMBAUCHER", 38, OuvrirEmbauche)
            b:Dock(RIGHT)
            b:SetWide(S(144))
            b:DockMargin(0, 0, S(UI.SP.sm), 0)
        end

        local scroll = UI.Scroll(page)
        scroll:Dock(FILL)
        if #p.lignes == 0 then UI.Empty(scroll, "Personne dans l'équipe"):SetTall(S(300)) return end

        -- le grade ACTUEL et la place dans l'équipe ; la ligne de paie porte celui qui compte dimanche
        local actuel, lignes = {}, {}
        for _, m in ipairs(d.staff or {}) do actuel[m.cid] = m.grade end
        for i, l in ipairs(p.lignes) do
            lignes[i] = { cid = l.cid, nom = l.nom, grade = actuel[l.cid] or l.grade, paye = l.grade, patients = l.patients, du = l.du, etat = l.etat,
                la = actuel[l.cid] ~= nil }
        end
        local rangs = ARK_MEDICAL.GradeParId
        local function Rang(l) return (l.la and l.etat ~= "mort" and l.etat ~= "village") and rangs[l.grade] and rangs[l.grade].rang or 0 end
        table.sort(lignes, function(a, b)
            if Rang(a) ~= Rang(b) then return Rang(a) > Rang(b) end
            if a.patients ~= b.patients then return a.patients > b.patients end
            return a.nom < b.nom
        end)

        for _, l in ipairs(lignes) do
            local g = rangs[l.grade]
            local dessous = gere and l.la and l.cid ~= d.moi and g and g.rang < d.rang
            local absent = l.etat == "mort" or l.etat == "village" or not l.la
            local fait = l.patients >= p.patients_min
            local avance, compte = math.min(l.patients / p.patients_min, 1), fait and tostring(l.patients) or l.patients .. " / " .. p.patients_min
            local gain = l.etat == "ok" and Ryos(l.du * part) or SANS_PAIE[l.etat] or ""
            local nomGrade = l.la and (g and g.nom or "?") or "Parti"

            local r = UI.Row(scroll, { h = 42 })
            r:DockMargin(0, 0, S(UI.SP.sm), S(4))
            r.PaintInner = function(_, _, h)
                local y = h * 0.5
                EcrireNom(l, S(16), y, absent and UI.DIM or UI.TEXT)
                if not dessous then draw.SimpleText(nomGrade, UI.F("Small"), S(288), y, UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
                if not absent then
                    UI.Draw(S(UI.R.pill), S(600), y - S(3), S(70), S(6), UI.INPUT)
                    if avance > 0 then UI.Draw(S(UI.R.pill), S(600), y - S(3), S(70) * avance, S(6), fait and UI.SUCCESS or GLACE) end
                    draw.SimpleText(compte, UI.F("Small"), S(682), y, fait and UI.TEXT or UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                draw.SimpleText(gain, l.etat == "ok" and UI.F("Body") or UI.F("Small"), S(868), y, l.etat == "ok" and UI.TEXT or UI.DIM,
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            if not dessous then continue end

            local bg = vgui.Create("DButton", r)
            bg:SetText("")
            bg:SetPos(S(276), S(5))
            bg:SetSize(S(300), S(32))
            bg.Paint = function(self, w, h)
                UI.Draw(S(UI.R.sm), 0, 0, w, h, self:IsHovered() and UI.SURFACE_3 or UI.INPUT)
                UI.Out(S(UI.R.sm), 0, 0, w, h, self:IsHovered() and UI.GOLD or UI.BORDER, 1)
                draw.SimpleText(nomGrade, UI.F("Small"), S(12), h * 0.5, UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                surface.SetDrawColor(UI.MUTED)
                for i = 0, S(4) do surface.DrawRect(w - S(20) - i, h * 0.5 + S(2) - i, i * 2 + 1, 1) end
            end
            bg.DoClick = function() surface.PlaySound("ui/buttonclick.wav") MenuGrades(bg, l) end

            local croix = UI.Button(r, "✕", { h = 32, color = UI.DANGER, onClick = function()
                UI.Confirm{ title = "Renvoyer " .. l.nom, confirm = "RENVOYER", danger = true,
                    text = l.etat == "ok" and "Son salaire déjà gagné lui sera versé dimanche." or nil,
                    onConfirm = function() SendAction("fire", { cid = l.cid }) end }
            end })
            croix:SetPos(S(982), S(5))
            croix:SetWide(S(32))
            if absent or l.etat == "exclu" then continue end

            local reste = math.min(primes.membre - ((primes.par or {})[l.cid] or (primes.par or {})[tostring(l.cid)] or 0),
                primes.semaine - primes.donnees, caisse.solde or 0)
            reste = math.floor(reste / p.pas) * p.pas
            local bp = UI.Button(r, "PRIME", { h = 32, enabled = reste >= p.pas, onClick = function() OuvrirPrime(l, reste) end })
            bp:SetPos(S(890), S(5))
            bp:SetWide(S(82))
        end

        -- un clic redessine la liste : elle reste où on l'avait laissée
        local barre = scroll:GetVBar()
        scroll:InvalidateLayout(true)
        timer.Simple(0, function()
            if not IsValid(barre) then return end
            barre:SetScroll(f.Defile or 0)
            barre.Think = function(self) f.Defile = self:GetScroll() end
        end)
    end

    -- ------------------------------------------------------------------
    -- SALAIRES : le montant de chaque grade, sous le plafond du staff
    -- ------------------------------------------------------------------
    local function BuildSalaires(d)
        local p, caisse = d.paie, d.caisse or {}
        if not p then UI.Empty(page, "PAIE INDISPONIBLE") return end
        local montants, combien = table.Copy(p.montants), {}
        for _, l in ipairs(p.lignes) do
            if l.etat == "ok" or l.etat == "soins" then combien[l.grade] = (combien[l.grade] or 0) + 1 end
        end
        local total, texte
        local function Total()
            local n = 0
            for id, k in pairs(combien) do n = n + k * (montants[id] or 0) end
            if n ~= total then total, texte = n, Montant(n) end
            return texte
        end
        Tuiles({
            { nom = "SALAIRES PRÉVUS", lire = Total, sous = "si toute l'équipe y a droit" },
            { nom = "SOINS DE LA SEMAINE", valeur = Montant((p.semaine or {}).soins or 0) },
            { nom = "EN CAISSE", valeur = caisse.solde and Montant(caisse.solde) or "?" },
        })
        local jour, heure = Jour(p.gel)
        Titre(page, "COMPTE DIMANCHE SI CHANGÉ AVANT " .. Maj(jour) .. ", " .. Maj(heure), 34)

        local aEnvoyer = {}
        f.SalairesEnCours = function() return next(aEnvoyer) ~= nil or input.IsMouseDown(MOUSE_LEFT) end
        -- le curseur glisse : un seul envoi par grade, une demi-seconde après le dernier mouvement
        local function Envoyer()
            if not IsValid(f) then return end
            local id, n = next(aEnvoyer)
            if not id then return end
            aEnvoyer[id] = nil
            SendAction("salaire", { grade = id, montant = n })
            if next(aEnvoyer) then timer.Create("ARK_MEDOF_Salaire", 0.7, 1, Envoyer) end
        end

        local grille = vgui.Create("EditablePanel", page)
        grille:Dock(FILL)
        local ecart, haut = S(UI.SP.md), S(88)
        local large = math.floor((f.Body:GetWide() - ecart) * 0.5)
        local n = #ARK_MEDICAL.Grades
        for i, g in ipairs(ARK_MEDICAL.Grades) do
            local place = n - i
            local plafond = p.plafonds[g.id] or 0
            local c = UI.Card(grille, { h = 88 })
            c:SetPos((place % 2) * (large + ecart), math.floor(place / 2) * (haut + S(10)))
            c:SetSize(large, haut)
            local bas = (combien[g.id] or 0) .. " à payer  ·  plafond " .. Nombre(plafond)
            c.PaintInner = function(_, _, h) draw.SimpleText(bas, UI.F("Small"), S(18), h - S(6), UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM) end
            local cur = UI.Slider(c, g.nom, { min = 0, max = math.max(plafond, p.pas), pas = p.pas, format = Ryos,
                actif = function() return d.chief end, get = function() return montants[g.id] or 0 end,
                set = function(v)
                    montants[g.id], aEnvoyer[g.id] = v, v
                    timer.Create("ARK_MEDOF_Salaire", 0.5, 1, Envoyer)
                end })
            cur:SetPos(S(18), S(8))
            cur:SetWide(large - S(36))
        end
    end

    -- ------------------------------------------------------------------
    -- MON SALAIRE : un membre voit son grade, sa paie et ce qui lui manque
    -- ------------------------------------------------------------------
    local function BuildMien(d)
        local p, l = d.paie, d.paie and d.paie.lignes[1]
        if not l then UI.Empty(page, "PAIE INDISPONIBLE") return end
        local g = ARK_MEDICAL.GradeParId[l.grade] or ARK_MEDICAL.GradeParId.medecin
        local part, reste = Part(d), math.max(0, p.patients_min - l.patients)
        local jour, heure = Jour(p.echeance)
        local avance = math.min(l.patients / p.patients_min, 1)
        local montant = Ryos((l.du > 0 and l.du or p.montants[g.id] or 0) * part)
        local quand = Maj(jour) .. " · " .. Maj(heure)
        local compte = avance >= 1 and tostring(l.patients) or l.patients .. " / " .. p.patients_min
        local statut, col = SANS_PAIE[l.etat] or "", UI.MUTED
        if l.etat == "ok" then statut, col = part < 1 and string.format("Acquis, versé à %d %%", math.floor(part * 100)) or "Acquis", UI.SUCCESS
        elseif l.etat == "soins" then statut = "Encore " .. reste .. (reste > 1 and " patients" or " patient")
        elseif l.etat == "nouveau" then statut = "Premier salaire : " .. Jour(p.echeance + 7 * 86400)
        elseif l.etat == "compte" then statut = "Un autre de tes personnages est déjà payé"
        elseif l.etat == "sans" then statut = "Pas de salaire à ce grade" end

        local gauche = UI.Card(page)
        gauche:Dock(LEFT)
        gauche:SetWide(S(560))
        gauche:DockMargin(0, 0, S(UI.SP.md), 0)
        gauche.PaintInner = function(_, w, h)
            local x, tiers = S(30), math.floor(h / 3)       -- trois étages : grade, salaire, patients
            local y1, y2, y3 = tiers * 0.5, tiers * 1.5, tiers * 2.5
            draw.SimpleText("MON GRADE", UI.F("Small"), x, y1 - S(26), GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(g.nom, UI.F("Lead"), x, y1 + S(8), UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            UI.Sep(x, tiers, w - x * 2)
            draw.SimpleText(quand, UI.F("Small"), x, y2 - S(36), GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(montant, UI.F("NumBig"), x, y2 + S(8), l.etat == "ok" and UI.TEXT or UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            UI.Sep(x, tiers * 2, w - x * 2)
            draw.SimpleText("PATIENTS SOIGNÉS CETTE SEMAINE", UI.F("Small"), x, y3 - S(52), GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(compte, UI.F("Num"), x, y3 - S(18), UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(statut, UI.F("Body"), w - x, y3 - S(16), col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            UI.Draw(S(UI.R.pill), x, y3 + S(16), w - x * 2, S(12), UI.INPUT)
            if avance > 0 then UI.Draw(S(UI.R.pill), x, y3 + S(16), (w - x * 2) * avance, S(12), avance >= 1 and UI.SUCCESS or GLACE) end
        end

        local droite = UI.Card(page)
        droite:Dock(FILL)
        local noms, sommes = {}, {}
        for i, v in ipairs(ARK_MEDICAL.Grades) do noms[i], sommes[i] = v.nom, Ryos(p.montants[v.id] or 0) end
        droite.PaintInner = function(_, w, h)
            draw.SimpleText("GRADES", UI.F("Small"), S(22), S(20), GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            local ligne = math.floor((h - S(70)) / #noms)
            for i = 1, #noms do
                local y = S(56) + (#noms - i) * ligne
                local moi = i == g.rang
                if moi then UI.Draw(S(UI.R.md), S(10), y, w - S(20), ligne - S(4), UI.SURFACE_3) end
                draw.SimpleText(noms[i], UI.F(moi and "BodyB" or "Body"), S(22), y + ligne * 0.5 - S(2), moi and UI.TEXT or UI.MUTED,
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(sommes[i], UI.F(moi and "BodyB" or "Body"), w - S(22), y + ligne * 0.5 - S(2), moi and UI.TEXT or UI.MUTED,
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end

    -- ------------------------------------------------------------------
    -- TARIFS : multiplicateur, taxe, prix par acte
    -- ------------------------------------------------------------------
    local function BuildTarifs(d)
        local pol = table.Copy(d.policy or {})
        local o = ARK_MEDICAL.Config.office

        -- ligne de réglage réutilisable (multiplicateur, taxe)
        local function Setting(key, label, min, max, step, fmt, editable)
            local card = UI.Card(page, { h = 84, accent = editable and UI.GOLD or nil })
            card:Dock(TOP)
            card:DockMargin(0, 0, 0, S(UI.SP.sm))
            card.PaintInner = function(_, w, h)
                draw.SimpleText(label, UI.F("Body"), S(UI.SP.lg), h * 0.5,
                    UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            if not editable then return card end

            local plus = UI.Button(card, "+", { style = "ghost", h = 44 })
            plus:Dock(RIGHT)
            plus:SetWide(S(54))
            plus:DockMargin(0, S(20), S(UI.SP.lg), S(20))

            local val = vgui.Create("DPanel", card)
            val:Dock(RIGHT)
            val:SetWide(S(130))
            val.Paint = function(_, w, h)
                draw.SimpleText(fmt(pol[key] or min), UI.F("Num"), w * 0.5, h * 0.5,
                    UI.GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            local minus = UI.Button(card, "−", { style = "ghost", h = 44 })
            minus:Dock(RIGHT)
            minus:SetWide(S(54))
            minus:DockMargin(0, S(20), 0, S(20))

            plus.DoClick = function()
                pol[key] = math.Clamp(math.Round(((pol[key] or min) + step) * 100) / 100, min, max)
                surface.PlaySound("buttons/lightswitch2.wav")
            end
            minus.DoClick = function()
                pol[key] = math.Clamp(math.Round(((pol[key] or min) - step) * 100) / 100, min, max)
                surface.PlaySound("buttons/lightswitch2.wav")
            end
            return card
        end

        -- le multiplicateur est un TARIF : ouvert à tout le personnel
        Setting("pm", "MULTIPLICATEUR TARIFAIRE", o.price_mult_min, o.price_mult_max, 0.05,
            function(v) return string.format("x%.2f", v) end, true)
        -- la taxe touche à la repartition de l'argent : chef uniquement
        Setting("share", "PART VERSEE AU COFFRE DE L'HOPITAL",
            o.hospital_share_min, o.hospital_share_max, 0.05,
            function(v) return math.Round(v * 100) .. "%" end, d.chief)

        if d.chief then
            local tog = UI.Card(page, { h = 70 })
            tog:Dock(TOP)
            tog:DockMargin(0, 0, 0, S(UI.SP.sm))
            tog.PaintInner = function(_, w, h)
                draw.SimpleText("SOINS RESERVES AU PERSONNEL", UI.F("Body"), S(UI.SP.lg), h * 0.5,
                    UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            local sw = UI.Toggle(tog, pol.staff_only, function(v) pol.staff_only = v end)
            sw:Dock(RIGHT)
            sw:DockMargin(0, S(20), S(UI.SP.lg), S(20))
        end

        local apply = UI.Button(page, d.chief and "APPLIQUER LA POLITIQUE" or "APPLIQUER LES TARIFS",
            { style = "primary", h = 48 })
        apply:Dock(TOP)
        apply:DockMargin(0, 0, 0, S(UI.SP.md))
        apply.DoClick = function()
            surface.PlaySound("buttons/button14.wav")
            SendAction("policy", { pm = pol.pm, share = pol.share, staff_only = pol.staff_only })
        end

        local head = vgui.Create("DPanel", page)
        head:Dock(TOP)
        head:SetTall(S(26))
        head.Paint = function(_, w, h)
            draw.SimpleText("TARIF DES ACTES", UI.F("Small"), 0, h * 0.5,
                GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            UI.Sep(S(160), h * 0.5, w - S(160))
        end

        local scroll = UI.Scroll(page)
        scroll:Dock(FILL)

        local acts = {}
        for id, a in pairs(ARK_MEDICAL.Acts) do acts[#acts + 1] = { id = id, act = a } end
        table.sort(acts, function(a, b) return a.act.name < b.act.name end)

        local prices = (d.policy and d.policy.prices) or {}
        for _, e in ipairs(acts) do
            local override = prices[e.id]
            -- Le tarif saisi est borne a la facturation (BornerTarif, 0.25x a 3x le
            -- prix de base) : on affiche ce qui sera VRAIMENT facture, pas la saisie.
            local effectif = override and ARK_MEDICAL.BornerTarif(e.id, override)
            local borne = ""
            if effectif and tonumber(override) then
                if effectif < tonumber(override) then borne = "   (plafond)"
                elseif effectif > tonumber(override) then borne = "   (plancher)" end
            end
            local r = UI.Row(scroll, { h = 64 })
            r.PaintInner = function(_, w, h)
                draw.SimpleText(e.act.name, UI.F("Body"), S(UI.SP.lg), h * 0.5,
                    UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(override and (effectif .. " " .. CUR .. borne)
                        or (e.act.price .. " " .. CUR .. "   (defaut)"),
                    UI.F("Body"), w - S(250), h * 0.5,
                    override and UI.GOLD or UI.MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            local fix = UI.Button(r, "FIXER", { style = "ghost", h = 40 })
            fix:Dock(RIGHT)
            fix:SetWide(S(104))
            fix:DockMargin(S(UI.SP.sm), S(12), S(UI.SP.md), S(12))

            local price = UI.Input(r, tostring(override or e.act.price),
                { numeric = true, host = f, h = 40 })
            price:Dock(RIGHT)
            price:SetWide(S(110))
            price:DockMargin(0, S(12), 0, S(12))

            local function submit()
                SendAction("act_price", { act = e.id, price = tonumber(price:GetValue()) or 0 })
            end
            price.OnEnter = submit
            fix.DoClick = function()
                surface.PlaySound("buttons/button14.wav")
                submit()
            end
        end
    end

    -- ------------------------------------------------------------------
    -- PHARMACIE : la réserve du village, et de quoi la remplir
    --
    --  N'importe quel soignant commande, la caisse de l'hôpital paie, les
    --  soignants puisent ensuite dedans au chevet des patients — c'est
    --  l'autre bout de la chaîne, dans le dossier médical.
    -- ------------------------------------------------------------------
    local function BuildPharmacie(d)
        local cat = ARK_MEDICAL.Pharmacie and ARK_MEDICAL.Pharmacie.Catalogue
        if not cat or #cat == 0 then
            UI.Empty(page, "PHARMACIE INDISPONIBLE", "Le catalogue n'est pas charge.")
            return
        end

        local stock   = d.stock or {}
        local pm      = (d.policy and d.policy.pm) or 1
        local ph      = ARK_MEDICAL.Config.pharmacy or {}
        local parCart = math.max(1, ARK_MEDICAL.Pharmacie.Reglage("par_carton", 5))

        local head = vgui.Create("DPanel", page)
        head:Dock(TOP)
        head:SetTall(S(46))
        head:DockMargin(0, 0, 0, S(UI.SP.sm))
        head.Paint = function(_, w, h)
            -- Commander appartient a TOUT le personnel soignant : c'est du
            -- soin, pas de la direction. Ouvrir ce bureau exige deja d'etre
            -- employe de l'hopital.
            draw.SimpleText("COMMANDER — L'ARGENT SORT DE LA CAISSE DE L'HOPITAL",
                UI.F("Tiny"), 0, S(6), UI.GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText("Les cartons arrivent sur le quai de l'hopital : "
                .. "le personnel va les chercher a la main.",
                UI.F("Tiny"), 0, S(26), UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText("achat/carton  ·  revente a la boite  ·  sur le quai",
                UI.F("Tiny"), w, h * 0.5, UI.DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        local scroll = UI.Scroll(page)
        scroll:Dock(FILL)

        for _, m in ipairs(cat) do
            local q      = stock[m.id] or 0   -- boites qui attendent sur le quai
            local base   = ARK_MEDICAL.Pharmacie.Prix(m)
            local achat  = math.max(1, math.Round(base
                * ARK_MEDICAL.Pharmacie.Reglage("ratio_achat", 0.55))) * parCart
            local vente  = math.max(1, math.Round(base * pm))
            local r      = UI.Row(scroll, { h = 72, accent = m.ordonnance and UI.VIOLET or nil })
            r.Mat = IconePharma(m.icone)

            r.PaintInner = function(_, w, h)
                local x = S(UI.SP.lg)
                if r.Mat then
                    surface.SetDrawColor(255, 255, 255, 255)
                    surface.SetMaterial(r.Mat)
                    surface.DrawTexturedRect(x, (h - S(48)) * 0.5, S(48), S(48))
                end
                x = x + S(48) + S(UI.SP.md)

                draw.SimpleText(m.nom, UI.F("Body"), x, h * 0.5 - S(12),
                    UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if m.chef_seul then
                    draw.SimpleText("reserve au chef de l'hopital  ·  usage inscrit au dossier",
                        UI.F("Tiny"), x, h * 0.5 + S(14), UI.DANGER,
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                else
                    draw.SimpleText(m.ordonnance and "sur ordonnance" or "vente libre",
                        UI.F("Tiny"), x, h * 0.5 + S(14),
                        m.ordonnance and UI.VIOLET or UI.DIM,
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                local rx = w - S(300)
                draw.SimpleText(achat .. " " .. CUR, UI.F("Small"), rx - S(150), h * 0.5,
                    UI.MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText(vente .. " " .. CUR, UI.F("Small"), rx - S(60), h * 0.5,
                    UI.GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText("x" .. q, UI.F("Num"), rx, h * 0.5,
                    q > 0 and UI.SUCCESS or UI.DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            -- on commande des CARTONS (par_carton boites chacun), jamais des
            -- boites a l'unite ; ce qui est reserve au chef n'offre pas le
            -- bouton aux autres (le serveur refuse de toute facon)
            if not m.chef_seul or d.chief then
                for _, n in ipairs({ 3, 1 }) do
                    local b = UI.Button(r, n .. (n > 1 and " CARTONS" or " CARTON"),
                        { style = n == 1 and "primary" or "ghost", h = 40 })
                    b:Dock(RIGHT)
                    b:SetWide(S(118))
                    b:DockMargin(S(UI.SP.xs), S(16), n == 1 and S(UI.SP.md) or 0, S(16))
                    b.DoClick = function()
                        surface.PlaySound("buttons/button14.wav")
                        SendAction("pharma", { item = m.id, qty = n })
                    end
                end
            end
        end
    end

    -- ------------------------------------------------------------------
    -- REGISTRE : impayés + dernières écritures
    -- ------------------------------------------------------------------
    local function BuildRegistre(d)
        local scroll = UI.Scroll(page)
        scroll:Dock(FILL)

        if #(d.unpaid or {}) > 0 then
            local head = vgui.Create("DPanel", scroll)
            head:Dock(TOP)
            head:SetTall(S(28))
            head.Paint = function(_, w, h)
                draw.SimpleText("FACTURES IMPAYÉES", UI.F("Small"), 0, h * 0.5,
                    UI.DANGER, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            for _, u in ipairs(d.unpaid) do
                local r = UI.Row(scroll, { h = 52, accent = UI.DANGER })
                r.PaintInner = function(_, w, h)
                    draw.SimpleText(u.name, UI.F("Body"), S(UI.SP.lg), h * 0.5,
                        UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(u.total .. " " .. CUR, UI.F("Body"),
                        w - S(UI.SP.lg), h * 0.5, UI.DANGER,
                        TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end
        end

        -- Ce qui est entré dans le coffre de l'hôpital et ce qui en est sorti,
        -- par qui, et le solde après coup (grand livre des caisses).
        local caisse = d.caisse or {}
        local enTete = "MOUVEMENTS DE LA CAISSE"
            .. (caisse.solde and ("  ·  SOLDE " .. Ryos(caisse.solde)) or "")
        local headC = vgui.Create("DPanel", scroll)
        headC:Dock(TOP)
        headC:SetTall(S(34))
        headC.Paint = function(_, w, h)
            draw.SimpleText(enTete, UI.F("Small"), 0, h - S(14),
                GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        if #(caisse.mouvements or {}) == 0 then
            local vide = vgui.Create("DPanel", scroll)
            vide:Dock(TOP)
            vide:SetTall(S(44))
            vide.Paint = function(_, w, h)
                draw.SimpleText("Aucun mouvement inscrit pour l'instant.", UI.F("Small"),
                    w * 0.5, h * 0.5, UI.DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        for _, m in ipairs(caisse.mouvements or {}) do
            local delta = tonumber(m.delta) or 0
            local col = delta > 0 and UI.SUCCESS or (delta < 0 and UI.DANGER or UI.MUTED)
            local montant = delta == 0 and "—"
                or ((delta > 0 and "+" or "-") .. Ryos(math.abs(delta)))
            local quand = os.date("%d/%m %H:%M", tonumber(m.ts) or 0)
            local sous = m.auteur == "systeme" and quand or (m.auteur or "?") .. "  ·  " .. quand
            local solde = m.solde and ("solde " .. Nombre(m.solde)) or ""
            local motif = m.motif or "?"
            local r = UI.Row(scroll, { h = 62, accent = col })
            local largeur, coupe   -- le motif rogné, recalculé seulement si la ligne change de taille
            r.PaintInner = function(_, w, h)
                if largeur ~= w then
                    largeur = w
                    coupe = UI.Clip(motif, UI.F("Body"), w - S(UI.SP.lg) - S(210))
                end
                draw.SimpleText(coupe, UI.F("Body"), S(UI.SP.lg), h * 0.5 - S(10),
                    UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(sous, UI.F("Small"), S(UI.SP.lg), h * 0.5 + S(13),
                    UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(montant, UI.F("Body"), w - S(UI.SP.lg), h * 0.5 - S(10),
                    col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText(solde, UI.F("Small"), w - S(UI.SP.lg), h * 0.5 + S(13),
                    UI.DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end

        local head2 = vgui.Create("DPanel", scroll)
        head2:Dock(TOP)
        head2:SetTall(S(34))
        head2.Paint = function(_, w, h)
            draw.SimpleText("DERNIÈRES FACTURES", UI.F("Small"), 0, h - S(14),
                GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        if #(d.ledger or {}) == 0 then
            local none = vgui.Create("DPanel", scroll)
            none:Dock(TOP)
            none:SetTall(S(60))
            none.Paint = function(_, w, h)
                draw.SimpleText("Aucune écriture pour l'instant.", UI.F("Small"),
                    w * 0.5, h * 0.5, UI.DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            return
        end

        for _, l in ipairs(d.ledger) do
            local r = UI.Row(scroll, { h = 62, accent = UI.SUCCESS })
            r.PaintInner = function(_, w, h)
                draw.SimpleText(l.label or "?", UI.F("Body"), S(UI.SP.lg), h * 0.5 - S(10),
                    UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(string.format("%s  ·  %s  ·  %s",
                        l.patient or "?", l.medic or "?",
                        os.date("%d/%m %H:%M", tonumber(l.ts) or 0)),
                    UI.F("Small"), S(UI.SP.lg), h * 0.5 + S(13),
                    UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText((l.amount or 0) .. " " .. CUR, UI.F("Body"),
                    w - S(UI.SP.lg), h * 0.5, UI.GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end

    function f:Rebuild()
        page:Clear()
        local d = self.Data or {}
        self.SalairesEnCours = nil
        Onglets[self.Tab][2](d)
    end

    Onglets = data.tout and { { "ÉQUIPE", BuildEquipe }, { "SALAIRES", BuildSalaires } } or { { "MON SALAIRE", BuildMien } }
    table.Add(Onglets, { { "TARIFS", BuildTarifs }, { "PHARMACIE", BuildPharmacie }, { "REGISTRE", BuildRegistre } })
    local noms = {}
    for i, o in ipairs(Onglets) do noms[i] = o[1] end
    UI.Tabs(f.Body, noms, function(i)
        f.Tab = i
        f:Rebuild()
    end)
    page:Dock(FILL)

    f:Rebuild()
    return f
end

-- ----------------------------------------------------------------------------
-- Réseau
-- ----------------------------------------------------------------------------

net.Receive("ARK_MED_Office_Open", function()
    local data = util.JSONToTable(net.ReadString() or "")
    if not data then return end
    local p = ARK_MEDICAL_OFFICE.Panel
    if IsValid(p) and p.Data.tout == data.tout and p.Data.rang == data.rang then
        p.Data = data
        -- un curseur en train de glisser ne se redessine pas sous la souris
        if not (p.SalairesEnCours and p.SalairesEnCours()) then p:Rebuild() end
    else
        ARK_MEDICAL_OFFICE.Open(data)
    end
end)

net.Receive("ARK_MED_Office_Candidates", function()
    local data = util.JSONToTable(net.ReadString() or "")
    local p = ARK_MEDICAL_OFFICE.Panel
    if data and IsValid(p) and p.FillCandidates then
        p:FillCandidates(data.candidates or {})
    end
end)


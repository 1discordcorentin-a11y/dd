-- oink.industries
-- lua source: addons/lp_courses/lua/lp_courses/cl_appli.lua
--[[-------------------------------------------------------------------------
    lp_courses : appli « Courses » du téléphone (lp_telephone, LPTel.AjouterAppli) — client.
      courses          ta course, courses ouvertes, parcours (meilleurs temps)
      course_detail    infos, pilotes inscrits ; Rejoindre / Quitter / Lancer ; itinéraire vers le départ (GPS)
      course_creer     parcours, mise, nombre de pilotes
      course_temps     10 meilleurs temps d'un parcours
    lp_telephone se charge après lp_courses (ordre alphabétique) : l'appli est installée à Initialize.
    Rien n'est décidé ici : le serveur revérifie tout (argent, téléphone, places, distance, état de la course).
---------------------------------------------------------------------------]]
local R = LPCourses
local cfg = R.Config

R.Liste = R.Liste or { parcours = {}, courses = {}, t = 0 }
R.Temps = R.Temps or {}
local demandeT = 0

local function action(op, ecrire)
    net.Start("LPCourses.Action")
    net.WriteUInt(op, 4)
    if ecrire then ecrire() end
    net.SendToServer()
end
function R.DemanderListe(force)
    if not force and RealTime() - demandeT < 2.5 then return end
    demandeT = RealTime()
    action(1)
end

local function rafraichirSiOuvert()
    local UI = LPTel and LPTel.UI
    if not UI or not UI.Ouvert() then return end
    local c = UI.Courant()
    if IsValid(c) and isstring(c.nom) and string.sub(c.nom, 1, 6) == "course" then UI.Rafraichir() end
end

net.Receive("LPCourses.Liste", function()
    local l = { parcours = {}, courses = {}, t = RealTime() }
    for i = 1, net.ReadUInt(8) do
        l.parcours[i] = { id = net.ReadUInt(16), nom = net.ReadString(), n = net.ReadUInt(8), longueur = net.ReadFloat(),
                          depart = net.ReadVector(), occupe = net.ReadBool() }
    end
    for i = 1, net.ReadUInt(3) do
        local c = { id = net.ReadUInt(16), parcours = net.ReadUInt(16), mise = net.ReadUInt(32), places = net.ReadUInt(3),
                    etat = net.ReadUInt(3), createur = net.ReadString(), jeCree = net.ReadBool(), reste = net.ReadFloat(), pilotes = {} }
        for j = 1, net.ReadUInt(3) do c.pilotes[j] = { nom = net.ReadString(), moi = net.ReadBool() } if c.pilotes[j].moi then c.jySuis = true end end
        c.recu = RealTime()
        l.courses[i] = c
    end
    R.Liste = l
    rafraichirSiOuvert()
end)

net.Receive("LPCourses.Reponse", function()
    local ok, texte = net.ReadBool(), net.ReadString()
    local UI = LPTel and LPTel.UI
    if UI and UI.Ouvert() then
        UI.Bandeau(texte, not ok and "erreur" or nil)
        local c = UI.Courant()
        if ok and IsValid(c) and c.nom == "course_creer" then UI.Retour() end
    elseif LPTel and LPTel.Info then
        LPTel.Info(texte, ok and 0 or 1)
    end
end)

net.Receive("LPCourses.Records", function()
    local pid = net.ReadUInt(16)
    local l = {}
    for i = 1, net.ReadUInt(4) do l[i] = { nom = net.ReadString(), temps = net.ReadFloat(), vehicule = net.ReadString() } end
    R.Temps[pid] = l
    rafraichirSiOuvert()
end)

local function parcours(id) for _, p in ipairs(R.Liste.parcours) do if p.id == id then return p end end end
local function course(id) for _, c in ipairs(R.Liste.courses) do if c.id == id then return c end end end
local function maCourse() for _, c in ipairs(R.Liste.courses) do if c.jySuis then return c end end end
R.ParcoursN, R.CourseN, R.MaCourse = parcours, course, maCourse

local ETATS = { "Inscriptions", "Départ", "En course", "Terminée" }

---------------------------------------------------------------- écrans
local function installer()
    if not (LPTel and LPTel.UI and LPTel.UI.Ecrans and LPTel.AjouterAppli) then return false end
    local UI = LPTel.UI
    local E = UI.Ecrans
    local U, C = UI.U, UI.C
    local ROUGE_APP = { 235, 72, 52 }

    LPTel.AjouterAppli("courses", { nom = "Courses", ecran = "courses", icone = "horloge", fond = ROUGE_APP,
        badge = function()
            local n = 0
            for _, c in ipairs(R.Liste.courses) do if c.etat == 1 and not c.jySuis and #c.pilotes < c.places then n = n + 1 end end
            return n
        end })

    local function ligneCourse(liste, c)
        local pc = parcours(c.parcours)
        UI.LigneG(liste, U(66), function(self, w, h)
            UI.Brillant(U(12), h / 2 - U(19), U(38), U(38), U(11), c.jySuis and C.Vert or ROUGE_APP)
            UI.Ico("horloge", U(31), h / 2, 18, C.Blanc)
            UI.TexteV(UI.Couper(pc and pc.nom or "Parcours", UI.F.Nom, w - U(170)), UI.F.Nom, U(62), h / 2 - U(10), C.Texte)
            UI.TexteV(string.format("%s · %d/%d · %s", UI.Argent(c.mise), #c.pilotes, c.places, c.createur), UI.F.Petit, U(62), h / 2 + U(11), C.Gris)
            UI.TexteV(ETATS[c.etat] or "", UI.F.Petit, w - U(34), h / 2 - U(9), c.etat == 1 and C.Ambre or C.Vert, 255, 2)
            if pc then UI.TexteV(LPTel.DistanceTexte and LPTel.DistanceTexte(pc.depart) or "", UI.F.Petit, w - U(34), h / 2 + U(11), C.Doux, 255, 2) end
            UI.Chevron(w - U(18), h / 2)
        end, function() UI.Aller("course_detail", { id = c.id }) end, U(62))
    end

    E.courses = {
        Construire = function(p)
            local w, h = p:GetWide(), p:GetTall()
            local y = UI.Entete(p, nil, "Courses", { { icone = "plus", nom = "Créer une course", fn = function() UI.Aller("course_creer") end } })
            p.liste = UI.Defiler(p, U(14), y - U(10), w - U(28), h - y - U(20))
            E.courses.Remplir(p)
            R.DemanderListe(true)
        end,
        Think = function(p) R.DemanderListe() end,
        MiseAJour = function(p) E.courses.Remplir(p) end,
        Remplir = function(p)
            local l = p.liste
            l:Clear() l.n = 0
            local moi = maCourse()
            if moi then
                UI.Section(l, "Ta course", true)
                ligneCourse(l, moi)
            end
            UI.Section(l, "Courses ouvertes", not moi)
            local n = 0
            for _, c in ipairs(R.Liste.courses) do if c ~= moi then ligneCourse(l, c) n = n + 1 end end
            if n == 0 then
                UI.LigneG(l, U(58), function(self, w, h)
                    UI.TexteV("Aucune course pour l'instant", UI.F.Nom, w / 2, h / 2 - U(9), C.Texte, 255, 1)
                    UI.TexteV("Crée la tienne avec le bouton +", UI.F.Petit, w / 2, h / 2 + U(11), C.Gris, 255, 1)
                end)
            end
            UI.Section(l, "Parcours · meilleurs temps")
            if #R.Liste.parcours == 0 then
                UI.LigneG(l, U(50), function(self, w, h) UI.TexteV("Aucun parcours (posés par le staff)", UI.F.Petit, w / 2, h / 2, C.Gris, 255, 1) end)
            end
            for _, pc in ipairs(R.Liste.parcours) do
                UI.LigneG(l, U(54), function(self, w, h)
                    UI.TexteV(UI.Couper(pc.nom, UI.F.Nom, w - U(120)), UI.F.Nom, U(16), h / 2 - U(9), C.Texte)
                    UI.TexteV(R.Km(pc.longueur) .. " · " .. (pc.n - 1) .. " points", UI.F.Petit, U(16), h / 2 + U(11), C.Gris)
                    UI.Chevron(w - U(18), h / 2)
                end, function() UI.Aller("course_temps", { pid = pc.id }) end)
            end
            UI.Pied(l, string.format("Mise bloquée à l'inscription. Le 1er gagne %d %% du pot, le 2e %d %%. Course de rue = activité illégale : la police peut être prévenue.",
                math.floor(cfg.Parts[1] * 100), math.floor((cfg.Parts[2] or 0) * 100)))
            UI.Espace(l, U(20))
        end,
    }

    E.course_detail = {
        Construire = function(p, params)
            local w, h = p:GetWide(), p:GetTall()
            local c = course(params.id)
            local pc = c and parcours(c.parcours)
            local y = UI.Entete(p, "Courses", pc and pc.nom or "Course")
            if not c then
                local t = vgui.Create("DPanel", p)
                t:SetPos(0, y + U(40)) t:SetSize(w, U(60))
                t.Paint = function(_, tw) UI.TexteV("Cette course n'existe plus.", UI.F.Nom, tw / 2, U(20), C.Gris, 255, 1) end
                return
            end
            -- carte d'infos
            local info = vgui.Create("DPanel", p)
            info:SetPos(U(16), y - U(8)) info:SetSize(w - U(32), U(118))
            info.Paint = function(_, iw, ih)
                UI.Boite(0, 0, iw, ih, U(16), C.Carte)
                local function bloc(x, titre, valeur, coul)
                    UI.TexteV(string.upper(titre), UI.F.Micro, x, U(22), C.Gris)
                    UI.TexteV(valeur, UI.F.Moyen, x, U(46), coul or C.Texte)
                end
                bloc(U(16), "Mise", UI.Argent(c.mise))
                bloc(iw / 3 + U(6), "Pot", UI.Argent(c.mise * #c.pilotes), C.Ambre)
                bloc(iw * 2 / 3, "Pilotes", #c.pilotes .. " / " .. c.places)
                local reste = math.max(0, c.reste - (RealTime() - c.recu))
                local ligne = c.etat == 1 and string.format("Organisée par %s · lancement avant %d:%02d", c.createur, math.floor(reste / 60), reste % 60)
                    or ETATS[c.etat]
                UI.TexteV(UI.Couper(ligne, UI.F.Petit, iw - U(32)), UI.F.Petit, U(16), U(78), C.Gris)
                if pc then UI.TexteV(R.Km(pc.longueur) .. " · " .. (pc.n - 1) .. " points · départ " .. (LPTel.DistanceTexte and LPTel.DistanceTexte(pc.depart) or ""), UI.F.Petit, U(16), U(98), C.Doux) end
            end
            -- pilotes
            local hb = U(48)
            local nbBoutons = 1 + ((c.etat == 1) and 1 or 0) + ((c.etat == 1 and c.jeCree) and 1 or 0)
            local basListe = h - U(24) - nbBoutons * (hb + U(10))
            local liste = UI.Defiler(p, U(16), y + U(122), w - U(32), basListe - y - U(122))
            UI.Section(liste, "Pilotes inscrits", true)
            for _, pl in ipairs(c.pilotes) do
                UI.LigneG(liste, U(46), function(self, lw, lh)
                    UI.TexteV(pl.nom .. (pl.moi and "  (toi)" or ""), UI.F.Nom, U(16), lh / 2, pl.moi and C.Vert or C.Texte)
                end)
            end
            UI.Pied(liste, "Au lancement, chaque pilote doit être au volant d'un véhicule, sur la ligne de départ. Les absents sont remboursés et retirés.")
            -- boutons
            local by = basListe + U(6)
            local function bouton(texte, style, fn)
                local b = UI.Bouton(p, texte, style, fn)
                b:SetPos(U(16), by) b:SetSize(w - U(32), hb)
                by = by + hb + U(10)
                return b
            end
            if c.etat == 1 then
                if c.jeCree then
                    bouton("Lancer la course", "succes", function() action(5, function() net.WriteUInt(c.id, 16) end) end)
                    bouton("Annuler la course", "danger", function() action(4, function() net.WriteUInt(c.id, 16) end) end)
                elseif c.jySuis then
                    bouton("Quitter (mise rendue)", "danger", function() action(4, function() net.WriteUInt(c.id, 16) end) end)
                else
                    local b = bouton(#c.pilotes >= c.places and "Complet" or ("Rejoindre · " .. UI.Argent(c.mise)), "primaire", function()
                        action(3, function() net.WriteUInt(c.id, 16) end)
                    end)
                    b.actif = #c.pilotes < c.places and not maCourse()
                end
            end
            bouton("Itinéraire vers le départ", "neutre", function()
                if pc and LPTel.AllerA then LPTel.AllerA("Départ : " .. pc.nom, pc.depart, "autre") end
            end)
        end,
        Think = function(p) R.DemanderListe() end,
        MiseAJour = function(p)
            -- reconstruit l'écran avec les nouvelles données (inscrits, état)
            for _, enfant in ipairs(p:GetChildren()) do enfant:Remove() end
            E.course_detail.Construire(p, p.params)
        end,
    }

    E.course_creer = {
        Construire = function(p)
            local w, h = p:GetWide(), p:GetTall()
            local y = UI.Entete(p, "Courses", "Nouvelle course")
            p.choix = p.choix or nil
            p.places = p.places or cfg.Places.Defaut
            -- mise
            local champ = UI.Champ(p, "Mise par pilote (" .. cfg.Mise.Min .. " à " .. cfg.Mise.Max .. " €)", 6)
            champ:SetPos(U(16), y - U(6)) champ:SetSize(w - U(32), U(44))
            champ:SetText(tostring(p.mise or cfg.Mise.Defaut))
            champ.AllowInput = function(self, car) if not string.match(car, "^%d$") or #self:GetText() >= 6 then return true end end
            champ.OnValueChange = function(self, v) p.mise = tonumber(v) end
            p.mise = p.mise or cfg.Mise.Defaut
            -- pilotes
            local ligne = vgui.Create("DPanel", p)
            ligne:SetPos(U(16), y + U(48)) ligne:SetSize(w - U(32), U(50))
            ligne.Paint = function(_, lw, lh)
                UI.Boite(0, 0, lw, lh, U(12), C.Carte)
                UI.TexteV("Pilotes", UI.F.Nom, U(16), lh / 2, C.Texte)
                UI.TexteV(tostring(p.places), UI.F.Moyen, lw - U(78), lh / 2, C.Texte, 255, 1)
            end
            local moins = UI.Bouton(ligne, "−", "neutre", function() p.places = math.max(cfg.Places.Min, p.places - 1) end)
            moins:SetPos(ligne:GetWide() - U(132), U(8)) moins:SetSize(U(36), U(34))
            local plus = UI.Bouton(ligne, "+", "neutre", function() p.places = math.min(cfg.Places.Max, p.places + 1) end)
            plus:SetPos(ligne:GetWide() - U(44), U(8)) plus:SetSize(U(36), U(34))
            -- parcours
            local liste = UI.Defiler(p, U(16), y + U(104), w - U(32), h - y - U(104) - U(84))
            p.liste = liste
            E.course_creer.Remplir(p)
            local creer = UI.Bouton(p, function()
                local m = tonumber(p.mise) or 0
                return "Créer · mise " .. UI.Argent(m)
            end, "primaire", function()
                local m = math.floor(tonumber(p.mise) or 0)
                if not p.choix then return UI.Bandeau("Choisis un parcours.", "erreur") end
                if m < cfg.Mise.Min or m > cfg.Mise.Max then return UI.Bandeau("Mise entre " .. UI.Argent(cfg.Mise.Min) .. " et " .. UI.Argent(cfg.Mise.Max) .. ".", "erreur") end
                action(2, function() net.WriteUInt(p.choix, 16) net.WriteUInt(m, 32) net.WriteUInt(p.places, 3) end)
            end)
            creer:SetPos(U(16), h - U(72)) creer:SetSize(w - U(32), U(50))
            R.DemanderListe(true)
        end,
        MiseAJour = function(p) E.course_creer.Remplir(p) end,
        Remplir = function(p)
            local l = p.liste
            l:Clear() l.n = 0
            UI.Section(l, "Parcours", true)
            local n = 0
            for _, pc in ipairs(R.Liste.parcours) do
                n = n + 1
                UI.LigneG(l, U(54), function(self, w, h)
                    local libre = not pc.occupe
                    UI.TexteV(UI.Couper(pc.nom, UI.F.Nom, w - U(90)), UI.F.Nom, U(16), h / 2 - U(9), libre and C.Texte or C.Doux)
                    UI.TexteV(libre and (R.Km(pc.longueur) .. " · départ " .. (LPTel.DistanceTexte and LPTel.DistanceTexte(pc.depart) or "")) or "Course déjà prévue",
                        UI.F.Petit, U(16), h / 2 + U(11), C.Gris)
                    if p.choix == pc.id then UI.IcoGras("check", w - U(22), h / 2, 18, C.Bleu) end
                end, function() if not pc.occupe then p.choix = pc.id end end)
            end
            if n == 0 then UI.Pied(l, "Aucun parcours disponible : le staff doit en créer un (panneau F6, page Courses).") end
        end,
    }

    E.course_temps = {
        Construire = function(p, params)
            local w, h = p:GetWide(), p:GetTall()
            local pc = parcours(params.pid)
            local y = UI.Entete(p, "Courses", pc and pc.nom or "Parcours")
            p.liste = UI.Defiler(p, U(14), y - U(10), w - U(28), h - y - U(20))
            E.course_temps.Remplir(p)
            action(6, function() net.WriteUInt(params.pid, 16) end)
        end,
        MiseAJour = function(p) E.course_temps.Remplir(p) end,
        Remplir = function(p)
            local l = p.liste
            l:Clear() l.n = 0
            UI.Section(l, "Meilleurs temps", true)
            local t = R.Temps[p.params.pid]
            if not t then UI.Pied(l, "Chargement…") return end
            if #t == 0 then UI.Pied(l, "Aucun temps pour l'instant. À toi de jouer !") return end
            for i, x in ipairs(t) do
                UI.LigneG(l, U(54), function(self, w, h)
                    UI.TexteV(i .. ".", UI.F.Moyen, U(16), h / 2, i == 1 and C.Jaune or C.Gris)
                    UI.TexteV(UI.Couper(x.nom, UI.F.Nom, w - U(170)), UI.F.Nom, U(50), h / 2 - U(9), C.Texte)
                    UI.TexteV(x.vehicule, UI.F.Petit, U(50), h / 2 + U(11), C.Gris)
                    UI.TexteV(R.Chrono(x.temps), UI.F.Nom, w - U(16), h / 2, C.Texte, 255, 2)
                end)
            end
        end,
    }
    return true
end
if not installer() then hook.Add("Initialize", "LPCourses.Appli", function() if not installer() then timer.Simple(5, installer) end end) end


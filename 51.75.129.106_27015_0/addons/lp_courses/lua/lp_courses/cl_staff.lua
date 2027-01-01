-- oink.industries
-- lua source: addons/lp_courses/lua/lp_courses/cl_staff.lua
--[[-------------------------------------------------------------------------
    lp_courses : page « Courses » du panneau staff F6 (lp_moderation, M.PagesExtra) — accès ULX « lp_courses_gerer ».
    - Parcours : créer (nom), choisir, ajouter un point là où l'on se trouve (à pied ou en véhicule), retirer le dernier,
      renommer, aller au départ, supprimer (deux clics). Point 1 = départ, dernier point = arrivée.
    - « Voir dans le monde » : colonnes numérotées et tracé du parcours choisi (chez ce membre du staff seulement).
    - Courses en cours : annuler (mises rendues).
    lp_moderation se charge après lp_courses : la page est ajoutée à Initialize.
---------------------------------------------------------------------------]]
local R = LPCourses
local cfg = R.Config

local st = { parcours = {}, courses = {}, choix = nil, voir = true, confirmer = nil, confirmerT = 0, demande = 0 }
R.StaffEtat = st

local function envoyer(op, ecrire)
    net.Start("LPCourses.Staff")
    net.WriteUInt(op, 4)
    if ecrire then ecrire() end
    net.SendToServer()
end

net.Receive("LPCourses.StaffListe", function()
    local l = {}
    for i = 1, net.ReadUInt(6) do
        local pc = { id = net.ReadUInt(16), nom = net.ReadString(), points = {} }
        for j = 1, net.ReadUInt(8) do pc.points[j] = net.ReadVector() end
        pc.longueur = R.Longueur(pc.points)
        l[i] = pc
    end
    local cs = {}
    for i = 1, net.ReadUInt(3) do
        cs[i] = { id = net.ReadUInt(16), nom = net.ReadString(), etat = net.ReadUInt(3), pilotes = net.ReadUInt(3), mise = net.ReadUInt(32), createur = net.ReadString() }
    end
    st.parcours, st.courses = l, cs
    if st.choix and not st.parcoursPar(st.choix) then st.choix = nil end
    if not st.choix and l[1] then st.choix = l[1].id end
    if st.remplir then st.remplir() end
end)
function st.parcoursPar(id) for _, p in ipairs(st.parcours) do if p.id == id then return p end end end

---------------------------------------------------------------- aperçu dans le monde
local faisceau = Material("trails/laser")
hook.Add("PostDrawTranslucentRenderables", "LPCourses.Apercu", function(_, ciel)
    if ciel or not st.voir or not st.ouvertT or RealTime() - st.ouvertT > 600 then return end
    local pc = st.choix and st.parcoursPar(st.choix)
    if not pc then return end
    render.SetMaterial(faisceau)
    for i, v in ipairs(pc.points) do
        local c = i == 1 and cfg.Couleurs.Depart or (i == #pc.points and cfg.Couleurs.Arrivee or cfg.Couleurs.Point)
        render.DrawBeam(v, v + Vector(0, 0, 500), 30, 0, 1, Color(c[1], c[2], c[3], 200))
        if i > 1 then render.DrawBeam(pc.points[i - 1] + Vector(0, 0, 20), v + Vector(0, 0, 20), 12, 0, 1, Color(255, 255, 255, 120)) end
    end
end)
hook.Add("HUDPaint", "LPCourses.Apercu", function()
    if not st.voir or not st.ouvertT or RealTime() - st.ouvertT > 600 then return end
    local pc = st.choix and st.parcoursPar(st.choix)
    if not pc then return end
    for i, v in ipairs(pc.points) do
        local sc = (v + Vector(0, 0, 80)):ToScreen()
        if sc.visible then
            local t = i == 1 and "DÉPART" or (i == #pc.points and i > 1 and ("ARRIVÉE (" .. i .. ")") or tostring(i))
            draw.SimpleTextOutlined(t, "DermaDefaultBold", sc.x, sc.y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        end
    end
end)

---------------------------------------------------------------- page
local function page(zone)
    local H, M = LPHud, LPMod.Panneau
    local C, S = H.Config.Couleurs, H.S
    local P, L = {}, {}
    P.Titre  = LPMod.Police("LPCourSTitre", 700, 14)
    P.Texte  = LPMod.Police("LPCourSTexte", 500, 12)
    P.Petit  = LPMod.Police("LPCourSPetit", 600, 11)
    P.Bouton = LPMod.Police("LPCourSBouton", 700, 12)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
    local ROUGE = C.Rouge or { 229, 72, 77 }
    st.ouvertT = RealTime()

    local function bouton(parent, label, w, h, couleur, actif, fn)
        local b = vgui.Create("DButton", parent)
        b:SetText("") b:SetCursor("hand") b:SetSize(w, h)
        b.Paint = function(self, pw, ph)
            local on = actif and actif()
            H.Boite(0, 0, pw, ph, ph / 2, on and (couleur or C.Actif) or (self:IsHovered() and C.ActifBord or C.Champ))
            H.Texte(isfunction(label) and label() or label, P.Bouton, pw / 2, (ph - L.Bouton) / 2, (on and couleur == C.Bouton) and C.BoutonTexte or C.Texte, 255, 1)
        end
        b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") fn() end
        return b
    end
    local function deuxClics(cle) return st.confirmer == cle and RealTime() < st.confirmerT end
    local function armer(cle) st.confirmer, st.confirmerT = cle, RealTime() + 3 end

    local zw, zh = zone:GetSize()
    local pad = S(26)
    local gw = S(250)

    -- colonne de gauche : parcours
    local champ = M.ChampTexte and M.ChampTexte(zone, gw, S(34), "Nom du nouveau parcours…", nil)
    if champ then
        champ:SetPos(pad, S(16))
        champ.saisie:SetUpdateOnType(false)
    end
    local creer = bouton(zone, "Créer le parcours", gw, S(32), C.Bouton, function() return true end, function()
        local nom = champ and string.Trim(champ.saisie:GetValue() or "") or ""
        if nom == "" then return H.Notifier and H.Notifier("Donne un nom au parcours.", 1, 3) end
        envoyer(2, function() net.WriteString(nom) end)
        champ.saisie:SetText("")
    end)
    creer:SetPos(pad, S(56))
    local gauche = vgui.Create("DScrollPanel", zone)
    gauche:SetPos(pad, S(98)) gauche:SetSize(gw, zh - S(98) - S(16))
    if M.Defilement then M.Defilement(gauche) end

    -- partie droite : parcours choisi + courses
    local dx = pad + gw + S(20)
    local dw = zw - dx - pad
    local droite = vgui.Create("DPanel", zone)
    droite:SetPos(dx, S(16)) droite:SetSize(dw, zh - S(32))
    droite.Paint = nil

    function st.remplir()
        if not IsValid(gauche) or not IsValid(droite) then st.remplir = nil return end
        gauche:Clear()
        local yy = 0
        if #st.parcours == 0 then
            local v = gauche:Add("DPanel") v:SetSize(gw - S(10), S(50))
            v.Paint = function(_, w) H.Texte("Aucun parcours.", P.Texte, w / 2, S(16), C.TexteGris, 255, 1) end
        end
        for _, pc in ipairs(st.parcours) do
            local b = gauche:Add("DButton")
            b:SetText("") b:SetPos(0, yy) b:SetSize(gw - S(10), S(50))
            b.Paint = function(self, w, h)
                local actif = st.choix == pc.id
                H.Boite(0, 0, w, h, S(10), actif and C.Actif or (self:IsHovered() and C.Survol or C.Carte))
                H.Texte(H.Couper(pc.nom, P.Titre, w - S(24)), P.Titre, S(12), S(8), C.Texte)
                local ok = #pc.points >= cfg.PointsMin
                H.Texte(#pc.points .. " points · " .. R.Km(pc.longueur) .. (ok and "" or " · incomplet"), P.Petit, S(12), S(8) + L.Titre + S(3), ok and C.TexteGris or ROUGE)
            end
            b.DoClick = function() st.choix = pc.id st.remplir() end
            yy = yy + S(56)
        end

        droite:Clear()
        local pc = st.choix and st.parcoursPar(st.choix)
        local y = 0
        local carte = vgui.Create("DPanel", droite)
        carte:SetPos(0, y) carte:SetSize(dw, S(190))
        carte.Paint = function(_, w, h)
            H.Boite(0, 0, w, h, S(12), C.Carte)
            if not pc then return H.Texte("Crée ou choisis un parcours à gauche.", P.Texte, S(18), S(18), C.TexteGris) end
            H.Texte(pc.nom, P.Titre, S(18), S(14), C.Texte)
            H.Texte(string.format("%d points (départ, %d de passage, arrivée) · %s", #pc.points, math.max(0, #pc.points - 2), R.Km(pc.longueur)),
                P.Texte, S(18), S(14) + L.Titre + S(3), C.TexteGris)
            H.Texte("Place-toi (à pied ou en véhicule) là où doit être le point, puis « Ajouter un point ici ». Rayon d'un point : "
                .. math.floor(cfg.Rayon * 0.01905) .. " m.", P.Petit, S(18), S(14) + L.Titre + L.Texte + S(8), C.TexteDoux)
        end
        if pc then
            local bx, by = S(18), S(80)
            local function aj(label, w, coul, actif, fn)
                local b = bouton(carte, label, w, S(32), coul, actif, fn)
                b:SetPos(bx, by)
                bx = bx + w + S(8)
                if bx > dw - S(160) then bx, by = S(18), by + S(40) end
                return b
            end
            aj("Ajouter un point ici", S(170), C.Bouton, function() return true end, function() envoyer(3, function() net.WriteUInt(pc.id, 16) end) end)
            aj("Retirer le dernier", S(140), nil, nil, function() envoyer(4, function() net.WriteUInt(pc.id, 16) end) end)
            aj("Aller au départ", S(130), nil, nil, function() envoyer(8, function() net.WriteUInt(pc.id, 16) end) end)
            aj(function() return st.voir and "Aperçu : affiché" or "Aperçu : masqué" end, S(140), C.Actif, function() return st.voir end, function() st.voir = not st.voir end)
            aj("Renommer (champ de gauche)", S(200), nil, nil, function()
                local nom = champ and string.Trim(champ.saisie:GetValue() or "") or ""
                if nom == "" then return H.Notifier and H.Notifier("Écris le nouveau nom dans le champ de gauche.", 1, 3) end
                envoyer(6, function() net.WriteUInt(pc.id, 16) net.WriteString(nom) end)
                champ.saisie:SetText("")
            end)
            aj(function() return deuxClics("suppr" .. pc.id) and "Confirmer la suppression" or "Supprimer" end, S(170), ROUGE,
                function() return deuxClics("suppr" .. pc.id) end, function()
                    if deuxClics("suppr" .. pc.id) then st.confirmer = nil envoyer(5, function() net.WriteUInt(pc.id, 16) end) else armer("suppr" .. pc.id) end
                end)
        end
        y = y + S(206)

        local titre = vgui.Create("DPanel", droite)
        titre:SetPos(0, y) titre:SetSize(dw, S(24))
        titre.Paint = function() H.Texte("Courses en cours", P.Titre, 0, 0, C.Texte) end
        y = y + S(28)
        if #st.courses == 0 then
            local v = vgui.Create("DPanel", droite) v:SetPos(0, y) v:SetSize(dw, S(40))
            v.Paint = function() H.Texte("Aucune course.", P.Texte, 0, S(8), C.TexteGris) end
        end
        local ETATS = { "Inscriptions", "Départ", "En course", "Terminée" }
        for _, c in ipairs(st.courses) do
            local l = vgui.Create("DPanel", droite)
            l:SetPos(0, y) l:SetSize(dw, S(50))
            l.Paint = function(_, w, h)
                H.Boite(0, 0, w, h, S(10), C.Carte)
                H.Texte(c.nom .. "  ·  " .. (ETATS[c.etat] or "?"), P.Titre, S(14), S(8), C.Texte)
                H.Texte(string.format("Organisée par %s · %d pilote(s) · mise %s", c.createur, c.pilotes,
                    LPCore and LPCore.Argent and LPCore.Argent(c.mise) or c.mise), P.Petit, S(14), S(8) + L.Titre + S(3), C.TexteGris)
            end
            local an = bouton(l, function() return deuxClics("annul" .. c.id) and "Confirmer" or "Annuler (rembourser)" end, S(170), S(30), ROUGE,
                function() return deuxClics("annul" .. c.id) end, function()
                    if deuxClics("annul" .. c.id) then st.confirmer = nil envoyer(7, function() net.WriteUInt(c.id, 16) end) else armer("annul" .. c.id) end
                end)
            an:SetPos(dw - S(170) - S(10), S(10))
            y = y + S(56)
        end
    end
    st.remplir()
    zone.Think = function()
        if RealTime() >= st.demande then
            st.demande = RealTime() + 3
            envoyer(1)
        end
    end
end

local function enregistrer()
    local M = LPMod and LPMod.Panneau
    if not M or not LPHud then return false end
    M.PagesExtra = M.PagesExtra or {}
    local def = { id = "courses", titre = "Courses", icone = "timer", acces = "lp_courses_gerer", construire = page }
    for i, pe in ipairs(M.PagesExtra) do if pe.id == def.id then M.PagesExtra[i] = def return true end end
    M.PagesExtra[#M.PagesExtra + 1] = def
    return true
end
if not enregistrer() then hook.Add("Initialize", "LPCourses.PageStaff", function() if not enregistrer() then timer.Simple(5, enregistrer) end end) end


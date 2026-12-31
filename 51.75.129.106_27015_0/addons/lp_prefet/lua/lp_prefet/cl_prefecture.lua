-- oink.industries
-- lua source: addons/lp_prefet/lua/lp_prefet/cl_prefecture.lua
--[[-------------------------------------------------------------------------
    lp_prefet : tablette de la préfecture (client) — 1.2.0 (15/11/2026)
    Ouverture : menu C « Tablette de la préfecture » ou console « lp_prefecture » (préfet en poste seulement).
    Onglets : Police nationale (police, commissaires, RAID) · Sapeurs-pompiers · Whitelists.
    Fiche d'un agent : grade au choix, spécialités et chefs (police), branche médecin (pompiers), mise à pied.
    L'interface n'affiche que ce que le préfet peut faire ; le serveur revérifie tout (sv_prefecture.lua + addons).
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local P = LPPrefet
local C = H.Config.Couleurs
local S = H.S
local floor, min, max = math.floor, math.min, math.max
local OR = C.Faim
local BLEU = { 91, 141, 239 }
local ROUGE_POM = { 214, 76, 64 }

local POLICE, POMPIERS, WHITELIST = 1, 2, 3

local Pf, L = {}, {}
local function polices()
    Pf.Titre  = H.Police("PrefTitre", 800, 18)
    Pf.Sous   = H.Police("PrefSous", 700, 14)
    Pf.Nom    = H.Police("PrefNom", 700, 13)
    Pf.Texte  = H.Police("PrefTexte", 600, 12)
    Pf.Petit  = H.Police("PrefPetit", 600, 11)
    Pf.Bouton = H.Police("PrefBouton", 700, 12)
    for k, v in pairs(Pf) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPPrefet.Tablette", polices)

---------------------------------------------------------------- données
local donnees = {}          -- [corps] = { agents, maintenant, moi } | { absent = true }
local st = { page = POLICE, filtre = "tous", recherche = "", choisi = {} }
local fond, zone

net.Receive("LPPrefet.Donnees", function()
    local corps = net.ReadUInt(2)
    local n = net.ReadUInt(32)
    if n > 65536 then return end
    local brut = util.Decompress(net.ReadData(n) or "")
    local t = brut and util.JSONToTable(brut)
    if not t then return end
    donnees[corps] = t
    hook.Run("LPPrefet_Donnees", corps)
end)

local function demander(corps)
    net.Start("LPPrefet.Demande") net.WriteUInt(corps, 2) net.SendToServer()
end
local function agir(corps, agent, action, valeur)
    net.Start("LPPrefet.Action")
        net.WriteUInt(corps, 2)
        net.WriteUInt(agent, 32)
        net.WriteUInt(action, 3)
        net.WriteString(tostring(valeur or ""))
    net.SendToServer()
end

---------------------------------------------------------------- textes des fiches
local function gradesPolice(corps)
    local g = LPPolice and LPPolice.Config and LPPolice.Config.Grades
    return g and g[corps] or {}
end
local function gradesPompiers(branche)
    local g = LPPompiers and LPPompiers.Config and LPPompiers.Config.Grades
    return g and g[branche] or {}
end
local NOMS_CORPS = { police = "Police nationale", commissaire = "Commissaire", raid = "RAID" }

-- 1.3.1 (06/12) : médecin = spécialité (lp_pompiers ≥ 1.2.0), le grade est toujours celui de sapeur-pompier
local function estMedecin(a) return (a.med or 0) > 0 end
local function gradeTexte(corps, a)
    if corps == POLICE then
        if a.chefRaid then return "Chef du RAID" end
        local d = gradesPolice(a.corps)[a.grade]
        if d and LPPolice.NomGrade then return LPPolice.NomGrade(a.corps, a.grade) end    -- 1.2.3 : « Lieutenant · RAID » (lp_police ≥ 1.14.21)
        return d and d.nom or ("grade " .. tostring(a.grade))
    end
    local d = gradesPompiers("sp")[a.grade]
    return (d and d.nom or "?") .. (estMedecin(a) and " · Médecin" or "")
end
local function suspendu(corps, a)
    local m = donnees[corps] and donnees[corps].maintenant or os.time()
    return a.susp ~= nil and a.susp > m
end

---------------------------------------------------------------- composants
local function fermer() if IsValid(fond) then fond:Remove() end fond, zone = nil, nil end

local function bouton(parent, texte, actif, fn, danger, couleur)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Paint = function(self, w, h)
        local conf = self.confirmer and self.confirmer > CurTime()
        local on = actif and actif()
        local fondB = conf and { 64, 34, 42 } or (on and C.Actif or (self:IsHovered() and C.Survol or C.Champ))
        H.Boite(0, 0, w, h, S(8), fondB)
        if on then H.Boite(S(8), h - S(3), w - S(16), S(2), S(1), couleur or OR) end
        local t = conf and "Confirmer" or (isfunction(texte) and texte() or texte)
        H.Texte(H.Couper(t, Pf.Bouton, w - S(12)), Pf.Bouton, w / 2, (h - L.Bouton) / 2, (danger or conf) and C.Rouge or C.Texte, 255, 1)
    end
    b.DoClick = function(self)
        if danger and not (self.confirmer and self.confirmer > CurTime()) then self.confirmer = CurTime() + 3 return end
        self.confirmer = nil
        fn()
    end
    return b
end

-- rangée de boutons qui passe à la ligne ; renvoie la hauteur occupée
local function grille(parent, x, y, w, items, hb)
    hb = hb or S(30)
    local gx, gy = x, y
    for _, it in ipairs(items) do
        surface.SetFont(Pf.Bouton)
        local bw = max(S(70), (surface.GetTextSize(it.texte)) + S(26))
        if gx + bw > x + w and gx > x then gx, gy = x, gy + hb + S(6) end
        local b = bouton(parent, it.texte, it.actif, it.fn, it.danger, it.couleur)
        b:SetPos(gx, gy) b:SetSize(bw, hb)
        gx = gx + bw + S(6)
    end
    return (gy - y) + hb
end

local function titreSection(parent, texte, y, w)
    local t = vgui.Create("DPanel", parent)
    t:SetPos(0, y) t:SetSize(w, L.Petit + S(6))
    t.Paint = function(_, pw) H.Texte(string.upper(texte), Pf.Petit, 0, 0, C.TexteDoux) H.Rect(0, L.Petit + S(3), pw, 1, C.F4Ligne) end
    return L.Petit + S(12)
end

---------------------------------------------------------------- fiche (droite)
local construire
local function fiche(parent, corps, a, w)
    parent:Clear()
    local moi = donnees[corps] and donnees[corps].moi or 0
    local y = 0
    local entete = vgui.Create("DPanel", parent)
    entete:SetPos(0, 0) entete:SetSize(w, S(64))
    entete.Paint = function(_, pw)
        H.Texte(H.Couper(a.nom, Pf.Sous, pw), Pf.Sous, 0, 0, C.Texte)
        local sous = (a.mat or "") .. " · " .. gradeTexte(corps, a)
        if corps == POLICE then sous = sous .. " · " .. (NOMS_CORPS[a.corps] or a.corps) end
        H.Texte(H.Couper(sous, Pf.Texte, pw), Pf.Texte, 0, L.Sous + S(3), C.TexteGris)
        local etat, col = "Hors service", C.TexteDoux
        if suspendu(corps, a) then etat, col = "Mis à pied jusqu'au " .. os.date("%d/%m à %H:%M", a.susp), C.Rouge
        elseif a.enService then etat, col = "En service", C.Vert end
        H.Texte(etat, Pf.Petit, 0, L.Sous + S(3) + L.Texte + S(4), col)
    end
    y = S(70)
    if a.perso == moi then
        local p = vgui.Create("DPanel", parent)
        p:SetPos(0, y) p:SetSize(w, S(40))
        p.Paint = function() H.Texte("C'est ta propre fiche : tu ne peux pas la modifier.", Pf.Texte, 0, S(10), C.TexteDoux) end
        return
    end

    -- grade
    y = y + titreSection(parent, "Grade", y, w)
    local items = {}
    if corps == POLICE then
        for n, d in ipairs(gradesPolice(a.corps)) do
            items[#items + 1] = { texte = d.court or d.nom, actif = function() return a.grade == n end,
                fn = function() if a.grade ~= n then agir(POLICE, a.id, 7, n) end end, danger = a.grade ~= n, couleur = BLEU }
        end
    else
        for n, d in ipairs(gradesPompiers("sp")) do
            local actuel = a.grade == n
            items[#items + 1] = { texte = d.court or d.nom, actif = function() return actuel end,
                fn = function() if not actuel then agir(POMPIERS, a.id, 7, "sp:" .. n) end end, danger = not actuel, couleur = ROUGE_POM }
        end
    end
    y = y + grille(parent, 0, y, w, items) + S(16)

    -- spécialités et chefs (police) / spécialité médecin (pompiers)
    if corps == POLICE then
        local cfgP = LPPolice.Config
        local spes = LPPolice.LireSpes and LPPolice.LireSpes(a.spes) or {}
        local s, chefs = {}, {}
        for _, id in ipairs(cfgP.OrdreSpecialites or {}) do
            local d = cfgP.Specialites[id]
            if d and d.corps == a.corps then
                s[#s + 1] = { texte = d.nom, actif = function() return spes[id] == true end, fn = function() agir(POLICE, a.id, 3, id) end }
                if d.chef and spes[id] then
                    local estChef = a.chef == id
                    chefs[#chefs + 1] = { texte = estChef and ("Retirer chef " .. d.nom) or ("Nommer chef " .. d.nom),
                        actif = function() return estChef end, fn = function() agir(POLICE, a.id, 4, estChef and "" or id) end }
                end
            end
        end
        if #s > 0 then
            y = y + titreSection(parent, "Spécialités", y, w)
            y = y + grille(parent, 0, y, w, s) + S(10)
            if #chefs > 0 then y = y + grille(parent, 0, y, w, chefs) + S(6) end
            y = y + S(10)
        end
    else
        y = y + titreSection(parent, "Spécialité médecin", y, w)
        local med = estMedecin(a)
        y = y + grille(parent, 0, y, w, {
            { texte = med and "Retirer de la spécialité médecin" or "Nommer médecin (grade inchangé)", actif = function() return med end,
              fn = function() agir(POMPIERS, a.id, 3, med and "0" or "1") end, danger = true },
        }) + S(16)
    end

    -- discipline
    y = y + titreSection(parent, "Discipline", y, w)
    local durees = corps == POLICE and (LPPolice.DureesMiseAPied or { 1, 6, 24, 72 })
        or ((LPPompiers.Config and LPPompiers.Config.DureesMiseAPied) or { 1, 6, 24, 72 })
    local d = {}
    for _, h in ipairs(durees) do
        d[#d + 1] = { texte = "Mise à pied " .. (h % 24 == 0 and h >= 24 and ((h / 24) .. " j") or (h .. " h")), fn = function() agir(corps, a.id, 5, h) end, danger = true }
    end
    if suspendu(corps, a) then d[#d + 1] = { texte = "Lever la mise à pied", fn = function() agir(corps, a.id, 6, "") end } end
    y = y + grille(parent, 0, y, w, d) + S(12)
    local note = vgui.Create("DPanel", parent)
    note:SetPos(0, y) note:SetSize(w, L.Petit * 2 + S(6))
    note.Paint = function()
        H.Texte("Radier : retirer le joueur de la whitelist du métier (onglet Whitelists).", Pf.Petit, 0, 0, C.TexteDoux)
        H.Texte("Toutes les décisions sont journalisées.", Pf.Petit, 0, L.Petit + S(3), C.TexteDoux)
    end
end

---------------------------------------------------------------- page d'un corps
local function pageCorps(corps)
    local zw, zh = zone:GetSize()
    local pad = S(22)
    local titre = corps == POLICE and "Police nationale" or "Sapeurs-pompiers"
    zone.Paint = function()
        H.Texte(titre, Pf.Titre, pad, S(20), C.Texte)
        local dd = donnees[corps]
        local txt = not dd and "chargement…" or (dd.absent and "addon absent du serveur" or (#(dd.agents or {}) .. " fiche(s)"))
        H.Texte(txt, Pf.Petit, pad, S(20) + L.Titre + S(2), C.TexteDoux)
    end
    local y = S(20) + L.Titre + S(2) + L.Petit + S(14)
    local listeW = floor((zw - pad * 3) * 0.42)
    local ficheX = pad * 2 + listeW
    local ficheW = zw - ficheX - pad

    -- recherche
    local champ = vgui.Create("DTextEntry", zone)
    champ:SetPos(pad, y) champ:SetSize(listeW, S(34))
    champ:SetFont(Pf.Texte)
    champ:SetValue(st.recherche)
    champ:SetUpdateOnType(true)
    champ.Paint = function(self, w, h)
        H.Boite(0, 0, w, h, S(8), C.Champ)
        if self:GetValue() == "" and not self:HasFocus() then H.Texte("Rechercher (nom, matricule)…", Pf.Texte, S(10), (h - L.Texte) / 2, C.TexteDoux) end
        self:DrawTextEntryText(Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(OR[1], OR[2], OR[3]), Color(C.Texte[1], C.Texte[2], C.Texte[3]))
    end
    y = y + S(34) + S(8)

    -- filtres (police : corps)
    if corps == POLICE then
        local fw = floor((listeW - S(18)) / 4)
        for i, f in ipairs({ { "tous", "Tous" }, { "police", "Police" }, { "commissaire", "Commiss." }, { "raid", "RAID" } }) do
            local b = bouton(zone, f[2], function() return st.filtre == f[1] end, function() st.filtre = f[1] construire() end, nil, BLEU)
            b:SetPos(pad + (i - 1) * (fw + S(6)), y) b:SetSize(fw, S(28))
        end
        y = y + S(28) + S(8)
    end

    local scroll = vgui.Create("DScrollPanel", zone)
    scroll:SetPos(pad, y) scroll:SetSize(listeW, zh - y - pad)
    local vb = scroll:GetVBar() vb:SetWide(S(4)) vb:SetHideButtons(true)
    vb.Paint = function() end
    vb.btnGrip.Paint = H.Poignee

    local droite = vgui.Create("DScrollPanel", zone)
    droite:SetPos(ficheX, S(20)) droite:SetSize(ficheW, zh - S(20) - pad)
    local dvb = droite:GetVBar() dvb:SetWide(S(4)) dvb:SetHideButtons(true)
    dvb.Paint = function() end
    dvb.btnGrip.Paint = H.Poignee
    local contenu = vgui.Create("DPanel", droite)
    contenu:SetSize(ficheW - S(10), S(900))
    contenu.Paint = function() end

    local function afficherFiche()
        local dd = donnees[corps]
        local a
        for _, x in ipairs(dd and dd.agents or {}) do if x.id == st.choisi[corps] then a = x end end
        if not a then
            contenu:Clear()
            contenu.Paint = function(_, w) H.Texte("Choisis une fiche dans la liste.", Pf.Texte, w / 2, S(90), C.TexteGris, 255, 1) end
            return
        end
        contenu.Paint = function() end
        fiche(contenu, corps, a, ficheW - S(10))
    end

    local function remplir()
        scroll:Clear()
        local dd = donnees[corps]
        local q = string.lower(st.recherche or "")
        local n = 0
        for _, a in ipairs(dd and dd.agents or {}) do
            local ok = (corps ~= POLICE or st.filtre == "tous" or a.corps == st.filtre)
                and (q == "" or string.find(string.lower(a.nom), q, 1, true) or string.find(string.lower(a.mat or ""), q, 1, true))
            if ok then
                n = n + 1
                local r = vgui.Create("DButton", scroll)
                r:SetText("")
                r:Dock(TOP) r:DockMargin(0, 0, S(6), S(6)) r:SetTall(S(46))
                r.Paint = function(self, w, h)
                    local sel = st.choisi[corps] == a.id
                    H.Boite(0, 0, w, h, S(10), sel and C.Actif or (self:IsHovered() and C.Survol or C.Carte))
                    local col = suspendu(corps, a) and C.Rouge or (a.enService and C.Vert or C.TexteDoux)
                    H.Rond(S(14), h / 2, S(4), col)
                    H.Texte(H.Couper(a.nom, Pf.Nom, w - S(40)), Pf.Nom, S(28), S(7), C.Texte)
                    H.Texte(H.Couper((a.mat or "") .. " · " .. gradeTexte(corps, a), Pf.Petit, w - S(40)), Pf.Petit, S(28), S(7) + L.Nom + S(1), C.TexteDoux)
                end
                r.DoClick = function() st.choisi[corps] = a.id afficherFiche() end
            end
        end
        if n == 0 then
            local v = vgui.Create("DPanel", scroll)
            v:Dock(TOP) v:SetTall(S(60))
            v.Paint = function(_, w) H.Texte(dd and "Aucune fiche." or "Chargement…", Pf.Texte, w / 2, S(20), C.TexteGris, 255, 1) end
        end
        afficherFiche()
    end
    champ.OnValueChange = function(_, v) st.recherche = v or "" remplir() end
    zone.Remplir = remplir
    remplir()
end

local function pageWhitelist()
    local zw = zone:GetWide()
    local pad = S(22)
    zone.Paint = function()
        H.Texte("Whitelists", Pf.Titre, pad, S(20), C.Texte)
        H.Texte("Recruter ou radier : Police (commissaires), RAID, Chef du RAID, sapeurs-pompiers, Chef pompier.", Pf.Texte, pad, S(20) + L.Titre + S(8), C.TexteGris)
        H.Texte("Retirer un joueur d'une whitelist le renvoie immédiatement au métier de base.", Pf.Texte, pad, S(20) + L.Titre + S(8) + L.Texte + S(4), C.TexteGris)
        H.Texte("La whitelist des préfets reste gérée par le staff.", Pf.Petit, pad, S(20) + L.Titre + S(8) + L.Texte * 2 + S(12), C.TexteDoux)
    end
    local b = bouton(zone, "Ouvrir la gestion des whitelists", nil, function()
        fermer()
        if LPWL and LPWL.Ouvrir then LPWL.Ouvrir() else H.Notifier("lp_whitelist est absent du serveur.", 1) end
    end)
    b:SetPos(pad, S(20) + L.Titre + L.Texte * 2 + L.Petit + S(40)) b:SetSize(min(S(320), zw - pad * 2), S(38))
end

construire = function()
    if not IsValid(zone) then return end
    zone:Clear()
    zone.Remplir = nil
    if st.page == WHITELIST then pageWhitelist() else pageCorps(st.page) end
end

hook.Add("LPPrefet_Donnees", "LPPrefet.Fenetre", function(corps)
    if IsValid(zone) and st.page == corps and zone.Remplir then zone.Remplir() end
end)

---------------------------------------------------------------- fenêtre
function P.OuvrirTablette()
    if not P.EnPoste(LocalPlayer()) then return H.Notifier("Réservé au Préfet de Paris en poste.", 1, 3) end
    fermer()
    local W, Ht = min(S(1100), ScrW() - S(40)), min(S(680), ScrH() - S(40))
    fond = vgui.Create("EditablePanel")
    fond:SetSize(ScrW(), ScrH())
    fond:MakePopup()
    fond.Paint = function(_, w, h) surface.SetDrawColor(6, 7, 9, 160) surface.DrawRect(0, 0, w, h) end
    fond.OnMousePressed = fermer
    fond.OnKeyCodePressed = function(_, k) if k == KEY_ESCAPE then fermer() end end
    fond.Think = function()
        if gui.IsGameUIVisible() then gui.HideGameUI() fermer() return end
        if not P.EnPoste(LocalPlayer()) then fermer() end
    end
    local cadre = vgui.Create("EditablePanel", fond)
    cadre:SetSize(W, Ht)
    cadre:Center()
    local cote = S(220)
    cadre.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(16), C.F4Fond, C.F4Bord)
        H.Rect(cote, 0, 1, h, C.F4Ligne)
        H.Texte("Préfecture de police", Pf.Titre, S(22), S(20), C.Texte)
        H.Texte("Direction des services de sécurité", Pf.Petit, S(22), S(20) + L.Titre + S(2), C.TexteDoux)
        H.Rect(S(22), S(20) + L.Titre + L.Petit + S(10), S(40), S(2), OR)
    end
    local y = S(20) + L.Titre + L.Petit + S(26)
    for _, p in ipairs({ { POLICE, "Police nationale" }, { POMPIERS, "Sapeurs-pompiers" }, { WHITELIST, "Whitelists" } }) do
        local b = bouton(cadre, p[2], function() return st.page == p[1] end, function()
            st.page = p[1]
            if p[1] ~= WHITELIST then demander(p[1]) end
            construire()
        end)
        b:SetPos(S(14), y) b:SetSize(cote - S(28), S(38))
        y = y + S(44)
    end
    local f = bouton(cadre, "Fermer", nil, fermer)
    f:SetPos(S(14), Ht - S(14) - S(36)) f:SetSize(cote - S(28), S(36))
    zone = vgui.Create("EditablePanel", cadre)
    zone:SetPos(cote + 1, 0)
    zone:SetSize(W - cote - 1, Ht)
    if st.page ~= WHITELIST then demander(st.page) end
    construire()
end

concommand.Add("lp_prefecture", function() P.OuvrirTablette() end)

-- menu C : « Tablette de la préfecture » pour le préfet en poste
hook.Add("LPHud_MenuC", "LPPrefet.Tablette", function(items)
    if not P.EnPoste(LocalPlayer()) then return end
    table.insert(items, 1, {
        label = "Tablette de la préfecture", icone = "admin",
        fn = function() if H.MenuC and H.MenuC.Fermer then H.MenuC.Fermer() end P.OuvrirTablette() end,
    })
end)


-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/cl_panneau.lua
--[[-------------------------------------------------------------------------
    lp_moderation : panneau staff (client), style lp_hud
    Ouvrir : F6, « !staff » dans le chat, ou la commande lp_moderation.
    Pages : Joueurs (liste + fiche + actions) · Logs (filtres, recherche, pages).
    L'interface masque ce que le grade ne permet pas ; le serveur revérifie tout.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then
    ErrorNoHalt("[lp_moderation] lp_hud est requis pour le panneau staff.\n")
    return
end
local cfg = LPMod.Config
local A   = LPMod.Acces
local C   = H.Config.Couleurs
local S   = H.S
local floor, max, min = math.floor, math.max, math.min

local M = LPMod.Panneau or {}
LPMod.Panneau = M

-- polices du staff : tailles du thème × Config.Police (textes plus grands que le HUD)
function LPMod.Police(nom, poids, taille)
    return H.Police(nom, poids, math.Round(taille * (LPMod.Config.Police or 1.2)))
end

---------------------------------------------------------------- polices
local P, L = {}, {}
local function polices()
    P.Logo   = LPMod.Police("ModLogo", 800, 13)
    P.Titre  = LPMod.Police("ModTitre", 800, 20)
    P.Grand  = LPMod.Police("ModGrand", 800, 22)
    P.Nom    = LPMod.Police("ModNom", 700, 13)
    P.Texte  = LPMod.Police("ModTexte", 600, 12)
    P.Petit  = LPMod.Police("ModPetit", 600, 11)
    P.Section= LPMod.Police("ModSection", 700, 12)
    P.Badge  = LPMod.Police("ModBadge", 700, 10)
    P.Bouton = LPMod.Police("ModBouton", 700, 12)
    P.Log    = LPMod.Police("ModLog", 500, 12)
    P.LogGras= LPMod.Police("ModLogGras", 700, 12)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPMod.Panneau", function() polices() if IsValid(M.fond) then M.Fermer() end end)

local st = { page = "accueil", choisi = nil, fiche = nil, logs = nil, filtre = "", recherche = "", pageLogs = 0, recherchePlayers = "",
    joueurLogs = nil }     -- 1.7.1 : { sid = SteamID64, nom } → logs d'un seul joueur (acteur ou cible)

local function peut(acces) return LPMod.Peut(LocalPlayer(), acces) end
local function grade(ply)
    local g = ply:GetUserGroup()
    return (H.Config.F4.Groupes or {})[g] or g
end
local function bouton(parent)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetCursor("hand")
    return b
end
local function defilement(scroll)
    local vb = scroll:GetVBar()
    vb:SetWide(S(8))
    vb:SetHideButtons(true)
    vb.Paint = function() end
    vb.btnGrip.Paint = H.Poignee
end
local function champTexte(parent, w, h, indication, surChange)
    local champ = vgui.Create("DPanel", parent)
    champ:SetSize(w, h)
    local e = vgui.Create("DTextEntry", champ)
    e:SetPos(S(34), S(4))
    e:SetSize(w - S(46), h - S(8))
    e:SetFont(P.Texte)
    e:SetDrawLanguageID(false)
    e:SetUpdateOnType(true)
    local cT, cS = Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(49, 67, 97)
    e.Paint = function(self) self:DrawTextEntryText(cT, cS, cT) end
    e.OnValueChange = function(_, v) if surChange then surChange(v) end end
    champ.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, ph / 2, C.Champ, e:HasFocus() and C.Or or C.Bord)
        H.Icone("search", S(14) + S(6), ph / 2, S(13), C.TexteDoux)
        if e:GetValue() == "" and not e:HasFocus() then H.Texte(indication, P.Texte, S(34), (ph - L.Texte) / 2, C.TexteDoux) end
    end
    champ.OnMousePressed = function() e:RequestFocus() end
    champ.saisie = e
    return champ
end
local function dateCourte(t) return os.date("%d/%m %H:%M", t) end

local construire

-- aides partagées avec les autres pages (cl_tickets…)
M.P, M.L = P, L
M.Bouton, M.Defilement, M.ChampTexte, M.DateCourte = bouton, defilement, champTexte, dateCourte
function M.Page(id) st.page = id if IsValid(M.fond) then construire() else M.Ouvrir() end end
function M.PageActuelle() return st.page end
local function visibleStaff(p) return H.JoueurVisible(p) end

function M.JoueursVisibles()
    return H.JoueursVisibles()
end

function M.JoueurChoisi() return visibleStaff(st.choisi) and st.choisi or nil end
function M.SidChoisi()
    return st.absent and st.absent.sid or (visibleStaff(st.choisi) and st.choisi:SteamID64())
end

---------------------------------------------------------------- ouverture
function M.Fermer()
    if st.fiche then st.fiche.ips = nil end
    if IsValid(M.menuActif) then M.menuActif:Remove() end
    if IsValid(M.fond) then M.fond:Remove() end
    M.fond = nil
end


-- Les noms affichés ne servent jamais à retrouver le compte.
local function identite(sid, nom)
    if not isstring(sid) or #sid ~= 17 or not sid:match("^7656119%d+$") then return end
    return { sid = sid, nom = nom and nom ~= "" and nom or sid }
end

local function ouvrirFiche(j)
    local ply = player.GetBySteamID64(j.sid)
    if IsValid(ply) then return M.OuvrirSur(ply) end
    st.horsLigne, st.pageAbsents, st.recherchePlayers = true, 0, j.sid
    st.choisi, st.fiche, st.absent = nil, nil, { sid = j.sid, nom = j.nom }
    M.Page("joueurs")
    net.Start("LPMod.FicheAbsente") net.WriteString(j.sid) net.SendToServer()
end

function M.FicheSid(sid, nom)
    local j = identite(sid, nom)
    if j then ouvrirFiche(j) end
end

local function interactions(menu, j, autre)
    if not j or not autre or j.sid == autre.sid or not peut(A.logs) then return end
    menu:AddOption("Interactions avec " .. autre.nom, function()
        st.filtre, st.recherche = "", ""
        M.LogsDuJoueur(j.sid, j.nom, autre)
    end, "users")
end

local function optionsJoueur(menu, j)
    local sid, nom = j.sid, j.nom
    menu:AddOption("Fiche staff", function() ouvrirFiche(j) end, "card")
    menu:AddOption("Profil Steam", function() gui.OpenURL("https://steamcommunity.com/profiles/" .. sid) end, "user")
    menu:AddSpacer()
    if peut(A.logs) then
        menu:AddOption("Voir tous ses logs", function()
            st.filtre, st.recherche = "", ""
            M.LogsDuJoueur(sid, nom)
        end, "clock")
    end
    interactions(menu, j, j.autre)
    if M.Enquete and peut(A.logs) then menu:AddOption("Ouvrir une enquête", function() M.Enquete(sid, nom) end, "search") end
    if M.Bareme and peut(A.casier) then menu:AddOption("Consulter le barème", function() M.Bareme(sid, nom) end, "notes") end
    local tickets = LPMod.Tickets
    if tickets and peut(A.tickets) then
        for id, ticket in pairs(tickets.liste or {}) do
            if ticket.joueurSid == sid then
                menu:AddOption("Ticket #" .. id, function()
                    tickets.choisi = id
                    M.Page("tickets")
                end, "chat")
                break
            end
        end
    end
    local k = LPMod.Casier
    if k and peut(A.casier) then
        menu:AddOption("Casier administratif", function()
            k.vue = { sid = sid, nom = nom }
            M.Page("casiers")
        end, "file")
    end
    if #menu.lignes > 3 then menu:AddSpacer() end
    local function copie(label, valeur)
        menu:AddOption("Copier " .. label, function()
            SetClipboardText(valeur)
            H.Notifier("Copié dans le presse-papiers.", 4, 2)
        end, "copy")
    end
    copie("le nom", nom)
    copie("le SteamID", util.SteamIDFrom64(sid))
    copie("le SteamID64", sid)
end

-- Dessiné au-dessus du panneau, sans intercepter les clics ni le défilement.
local function apercu(fond, w, h)
    local b = vgui.GetHoveredPanel()
    if IsValid(M.menuActif) or not IsValid(b) or not b.lpIdentite then
        fond.survolJoueur = nil
        return
    end
    if fond.survolJoueur ~= b then
        fond.survolJoueur, fond.debutSurvol = b, RealTime()
        return
    end
    if RealTime() - fond.debutSurvol < 0.28 then return end
    local j = b.lpIdentite
    local actif = IsValid(player.GetBySteamID64(j.sid))
    local largeur, hauteur = S(272), S(98) + (actif and L.Petit + S(4) or 0)
    local mx, my = gui.MousePos()
    local x = math.Clamp(mx + S(16), S(10), w - largeur - S(10))
    local y = my + S(20)
    if y + hauteur > h - S(10) then y = max(S(10), my - hauteur - S(16)) end
    M.FondMenu(x, y, largeur, hauteur)
    M.EnteteJoueur(j, x+S(14), y+S(13), largeur-S(28), true)
    if actif then H.Texte(util.SteamIDFrom64(j.sid), P.Petit, x+S(62), y+S(52), C.TexteGris) end
    local bas = y+hauteur-S(36)
    H.Rect(x+S(14), bas, largeur-S(28), 1, C.F4Ligne)
    H.Icone("hand", x+S(23), bas+S(18), S(14), C.Armure)
    H.Texte(b.lpAide or "Cliquer pour voir les actions", P.Petit, x+S(40), bas+S(18)-L.Petit/2, C.Texte)
end

local function lierBouton(b, j, aide)
    if not j then return end
    b.lpIdentite, b.lpAide = j, aide
    b.DoRightClick = function()
        local menu = M.Menu(j.nom, "user", j)
        optionsJoueur(menu, j)
        menu:Open()
    end
    if not aide then b.DoClick = b.DoRightClick end
end

-- Les listes ayant déjà une action principale conservent leur clic gauche.
function M.LierLigneJoueur(b, sid, nom)
    lierBouton(b, identite(sid, nom), "Clic droit pour les actions du joueur")
end

function M.LienJoueur(parent, x, y, w, h, sid, nom, autre)
    local j = identite(sid, nom)
    if j then j.autre = autre end
    w = min(w, parent:GetWide() - x)
    if not j or w <= 0 then return end
    local b = bouton(parent)
    b:SetPos(x, y) b:SetSize(w, h)
    b.Paint = function(self, pw, ph)
        if self:IsHovered() then H.Rect(0, ph - 1, pw, 1, C.Armure) end
    end
    lierBouton(b, j)
    return b
end

function M.Ouvrir()
    if IsValid(M.fond) then return end
    if not peut(A.panel) then return end
    local W = min(S(1320), ScrW() - S(40))
    local Ht = min(S(780), ScrH() - S(40))
    local cote, entete = S(236), S(76)

    local fond = vgui.Create("EditablePanel")
    fond:SetSize(ScrW(), ScrH())
    fond:MakePopup()
    fond:SetAlpha(0)
    fond:AlphaTo(255, 0.12, 0)
    fond.Paint = function(_, w, h) surface.SetDrawColor(6, 7, 9, 170) surface.DrawRect(0, 0, w, h) end
    fond.PaintOver = apercu
    fond.OnMousePressed = function() M.Fermer() end
    local raccourci
    fond.Think = function()
        local actif = input.IsKeyDown(KEY_K) and (input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL))
        if actif and not raccourci and M.Rechercher and not IsValid(M.menuActif) then M.Rechercher() end
        raccourci = actif
        if input.IsKeyDown(KEY_ESCAPE) then
            if gui.IsGameUIVisible() then gui.HideGameUI() end
            if fond.echap then return end
            fond.echap = true
            if IsValid(M.menuActif) then M.menuActif.Retour()
            elseif IsValid(M.modale) then M.modale:Remove() else M.Fermer() end
        else
            fond.echap = false
        end
    end
    M.fond = fond
    if st.fiche and LocalPlayer():GetUserGroup() == "superadmin" then
        net.Start("LPMod.IP")
        net.WriteString(st.fiche.steamid64)
        net.WriteUInt(0, 16)
        net.SendToServer()
    end

    local cadre = vgui.Create("EditablePanel", fond)
    cadre:SetSize(W, Ht)
    cadre:Center()
    cadre.OnMousePressed = function() end
    cadre.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(16), C.F4Fond, C.F4Bord)
        H.Rect(cote, 0, 1, h, C.F4Ligne)
        H.Rect(cote, entete, w - cote, 1, C.F4Ligne)
        local lw = H.Texte("LIBERTY", P.Logo, S(24), S(22), C.Texte)
        H.Texte("PARIS", P.Logo, S(24) + lw + H.Largeur(" ", P.Logo), S(22), C.TexteDoux)
        local titre = st.page == "joueurs" and "Joueurs" or (st.page == "logs" and "Logs" or "")
        for _, pe in ipairs(M.PagesExtra or {}) do if pe.id == st.page then titre = pe.titre end end
        H.Texte(titre, P.Titre, cote + S(26), (entete - L.Titre) / 2, C.Texte)
    end
    M.cadre = cadre

    -- carte du membre du staff
    local moi = LocalPlayer()
    local carte = vgui.Create("DPanel", cadre)
    carte:SetPos(S(14), S(22) + L.Logo + S(22))
    carte:SetSize(cote - S(28), S(56))
    carte.Paint = function(_, w, h)
        H.Boite(0, 0, w, h, S(12), C.Carte)
        H.Texte(H.Couper(moi.SteamName and moi:SteamName() or moi:Nick(), P.Nom, w - S(24)), P.Nom, S(12), h / 2 - L.Nom - S(1), C.Texte)
        H.Texte(grade(moi) .. "  ·  Panneau staff", P.Petit, S(12), h / 2 + S(2), C.TexteGris)
    end

    -- navigation (pages de base + pages ajoutées par d'autres fichiers : M.PagesExtra)
    hook.Run("LPMod_PreparerPages")
    local nav = { { "joueurs", "Joueurs", "users", A.panel }, { "logs", "Logs", "file", A.logs } }
    for _, pe in ipairs(M.PagesExtra or {}) do nav[#nav + 1] = { pe.id, pe.titre, pe.icone, pe.acces, pe.badge } end
    local ny = S(22) + L.Logo + S(22) + S(56) + S(18)
    -- Garder le pied du menu accessible même avec toutes les pages optionnelles.
    local navigation = vgui.Create("DScrollPanel", cadre)
    navigation:SetPos(0, ny)
    navigation:SetSize(cote - 1, Ht - ny - S(68))
    defilement(navigation)
    local groupes = { "Accueil", "Modération", "Gestion du staff", "Gestion du serveur", "Direction" }
    local ordre = { accueil=1, recherche=2, joueurs=2, tickets=2, archives=2, logs=2, enquetes=2, casiers=2, remboursements=2, suivi=2,
        equipe=3, stats=3, alertes=3, plaintes=3, rapports=5, direction=5 }
    local function remplir()
        navigation:Clear()
        ny = 0
        for g, label in ipairs(groupes) do
            local visibles = {}
            for _, n in ipairs(nav) do
                if (ordre[n[1]] or 4) == g and peut(n[4]) then visibles[#visibles + 1] = n end
            end
            if g > 1 and #visibles > 0 then
                local titre = bouton(navigation)
                titre:SetPos(S(14), ny) titre:SetSize(cote - S(28), S(34))
                titre.Paint = function(self, w, h)
                    H.Texte(label, P.Section, S(10), (h - L.Section)/2, self:IsHovered() and C.Texte or C.TexteGris)
                    H.Icone(M.replis[g] and "right" or "chevronbas", w-S(15), h/2, S(12), C.TexteGris)
                end
                titre.DoClick = function() M.replis[g] = not M.replis[g] remplir() end
                ny = ny + S(34)
            end
            for _, n in ipairs(M.replis[g] and {} or visibles) do
                local b = bouton(navigation)
                b:SetPos(S(14), ny)
                b:SetSize(cote - S(28), S(38))
                b.Paint = function(self, w, h)
                    local actif = st.page == n[1]
                    if actif then H.Boite(0, 0, w, h, S(10), C.Actif) elseif self:IsHovered() then H.Boite(0, 0, w, h, S(10), C.Survol) end
                    local c = (actif or self:IsHovered()) and C.Texte or C.TexteGris
                    H.Icone(n[3], S(12) + S(8), h / 2, S(15), c)
                    H.Texte(n[2], P.Nom, S(12) + S(15) + S(11), (h - L.Nom) / 2, c)
                    local nb = n[5] and n[5]() or 0
                    if nb > 0 then
                        local t = tostring(nb)
                        local bw = math.max(S(20), H.Largeur(t, P.Badge) + S(12))
                        H.Boite(w - S(10) - bw, (h - S(20)) / 2, bw, S(20), S(10), C.Rouge)
                        H.Texte(t, P.Badge, w - S(10) - bw / 2, (h - L.Badge) / 2, { 255, 255, 255 }, 255, 1)
                    end
                end
                b.DoClick = function() st.page = n[1] construire() end
                ny = ny + S(40)
            end
        end
    end
    M.replis = M.replis or {}
    M.replis[ordre[st.page] or 4] = false
    remplir()
    local chercher = bouton(cadre)
    chercher:SetPos(W-S(306), (entete-S(34))/2) chercher:SetSize(S(226), S(34))
    chercher.Paint = function(self,w,h)
        H.Boite(0,0,w,h,h/2,self:IsHovered() and C.Actif or C.Champ)
        H.Texte("Rechercher…",P.Texte,S(14),(h-L.Texte)/2,C.TexteGris)
        H.Texte("Ctrl + K",P.Petit,w-S(14),(h-L.Petit)/2,C.TexteDoux,255,2)
    end
    chercher.DoClick = function() M.Rechercher() end
    local info = vgui.Create("DPanel", cadre)
    info:SetPos(S(14), Ht - S(22) - S(36))
    info:SetSize(cote - S(28), S(36))
    info.Paint = function(_, w, h)
        H.Texte((cfg.NomTouche or "F6") .. " ou !staff pour ouvrir", P.Petit, S(12), 0, C.TexteDoux)
        H.Texte("Toutes les actions sont enregistrées.", P.Petit, S(12), L.Petit + S(4), C.TexteDoux)
    end

    -- fermer
    local f = bouton(cadre)
    f:SetSize(S(36), S(36))
    f:SetPos(W - S(26) - S(36), (entete - S(36)) / 2)
    f.Paint = function(self, w, h)
        H.Boite(0, 0, w, h, h / 2, self:IsHovered() and C.Actif or C.Champ)
        H.Icone("cross", w / 2, h / 2, S(15), self:IsHovered() and C.Texte or C.TexteGris)
    end
    f.DoClick = M.Fermer

    local zone = vgui.Create("EditablePanel", cadre)
    zone:SetPos(cote + 1, entete + 1)
    zone:SetSize(W - cote - 1, Ht - entete - 1)
    M.zone = zone
    if st.page == "logs" and not peut(A.logs) then st.page = "joueurs" end
    construire()
end

---------------------------------------------------------------- modale : motif / durée
local function modale(def, cible, absent)
    if IsValid(M.modale) then M.modale:Remove() end
    local cadre = M.cadre
    local maxi = def.duree and LPMod.BanMax(LocalPlayer()) or nil
    local w, h = S(460), def.duree and S(380) or S(230)
    local voile, m
    if IsValid(cadre) then
        voile = vgui.Create("EditablePanel", cadre)
        voile:SetSize(cadre:GetSize())
        voile.Paint = function(_, pw, ph) H.Boite(0, 0, pw, ph, S(16), { 11, 20, 40 }, 200) end
        voile.OnMousePressed = function() voile:Remove() end
        m = vgui.Create("EditablePanel", voile)
        m:SetSize(w, h)
        m:Center()
        m.OnMousePressed = function() end
    else
        -- Depuis G, le formulaire dispose de son propre fond et du focus clavier.
        voile, m = LPMod.Tickets.Fenetre(w, h)
    end
    M.modale = voile

    if def.id == "tuto" then
        m:SetSize(S(490), S(260))
        m:Center()
        local nom = cible:Nick()
        m.Paint = function(_, pw, ph)
            H.BoiteBord(0, 0, pw, ph, S(14), C.F4Fond, C.ActifBord)
            H.Texte("Tutoriel des nouveaux arrivants", P.Titre, S(22), S(18), C.Texte)
            H.Texte(H.Couper(nom, P.Nom, pw - S(44)), P.Nom, S(22), S(54), C.Texte)
            H.Texte("Le joueur devra le refaire depuis le début.", P.Petit, S(22), S(80), C.TexteGris)
        end
        local function choix(y, label, mode)
            local b = bouton(m)
            b:SetPos(S(22), S(y))
            b:SetSize(m:GetWide() - S(44), S(40))
            b.Paint = function(self, pw, ph)
                local fond = self:IsHovered() and C.ActifBord or (mode and C.Actif or C.Champ)
                H.Boite(0, 0, pw, ph, S(10), fond)
                H.Texte(label, P.Bouton, pw / 2, (ph - L.Bouton) / 2, C.Texte, 255, 1)
            end
            b.DoClick = function()
                voile:Remove()
                if not mode then return end
                if not IsValid(cible) then H.Notifier("Ce joueur s’est déconnecté.", 1) return end
                M.Executer(def, cible, mode)
            end
        end
        choix(108, "Forcer maintenant", "maintenant")
        choix(156, "À la prochaine connexion", "reconnexion")
        choix(204, "Annuler")
        return
    end

    -- durées proposées, limitées au maximum du grade
    local presets = {}
    for _, d in ipairs(cfg.DureesBan) do
        if (d[2] == 0 and not maxi) or (d[2] > 0 and (not maxi or d[2] <= maxi)) then presets[#presets + 1] = d end
    end
    local minutes = def.duree and (presets[2] or presets[1] or { 0, 60 })[2] or 0
    local perso = nil                -- durée tapée à la main (minutes) ; nil = une durée proposée est choisie
    local UNITES = { { "Heures", 60 }, { "Jours", 1440 }, { "Semaines", 10080 } }
    local unite = 1440

    local yDuree = S(20) + L.Titre + S(14) + L.Petit + S(8) + S(40) + S(18)
    m.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(14), C.F4Fond, C.ActifBord)
        H.Texte(def.nom .. " · " .. H.Couper(absent and absent.nom or IsValid(cible) and cible:Nick() or "?", P.Titre, pw - S(160)), P.Titre, S(22), S(20), C.Texte)
        H.Texte("Motif (obligatoire, visible dans les logs et sur Discord)", P.Petit, S(22), S(20) + L.Titre + S(14), C.TexteGris)
        if def.duree then
            H.Texte("Durée", P.Petit, S(22), yDuree, C.TexteGris)
            H.Texte(maxi and ("Maximum pour ton grade : " .. LPMod.DureeTexte(maxi)) or "Aucune limite pour ton grade",
                P.Petit, pw - S(22), yDuree, maxi and C.Faim or C.TexteDoux, 255, 2)
            local choisi = perso or minutes
            H.Texte("Durée choisie : " .. LPMod.DureeTexte(choisi), P.Nom, S(22), h - S(22) - S(40) - S(14) - L.Nom, C.Texte)
        end
    end
    local champ = vgui.Create("DPanel", m)
    champ:SetPos(S(22), S(20) + L.Titre + S(14) + L.Petit + S(8))
    champ:SetSize(w - S(44), S(40))
    local e = vgui.Create("DTextEntry", champ)
    e:SetPos(S(12), S(5))
    e:SetSize(w - S(44) - S(24), S(30))
    e:SetFont(P.Texte)
    e:SetDrawLanguageID(false)
    local cT, cS = Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(49, 67, 97)
    e.Paint = function(self) self:DrawTextEntryText(cT, cS, cT) end
    champ.Paint = function(_, pw, ph) H.Boite(0, 0, pw, ph, S(10), C.Champ) end
    e:RequestFocus()

    if def.duree then
        -- durées proposées
        local x, y = S(22), yDuree + L.Petit + S(8)
        for _, d in ipairs(presets) do
            local bw = H.Largeur(d[1], P.Bouton) + S(22)
            if x + bw > w - S(22) then x, y = S(22), y + S(34) end
            local b = bouton(m)
            b:SetPos(x, y)
            b:SetSize(bw, S(28))
            b.Paint = function(self, pw, ph)
                local actif = not perso and minutes == d[2]
                H.Boite(0, 0, pw, ph, ph / 2, actif and C.Bouton or (self:IsHovered() and C.Actif or C.Champ))
                H.Texte(d[1], P.Bouton, pw / 2, (ph - L.Bouton) / 2, actif and C.BoutonTexte or C.Texte, 255, 1)
            end
            b.DoClick = function() minutes, perso = d[2], nil end
            x = x + bw + S(6)
        end
        -- durée libre : nombre + unité
        y = y + S(28) + S(12)
        local nb = vgui.Create("DPanel", m)
        nb:SetPos(S(22), y)
        nb:SetSize(S(110), S(30))
        local ne = vgui.Create("DTextEntry", nb)
        ne:SetPos(S(10), S(3))
        ne:SetSize(S(90), S(24))
        ne:SetFont(P.Texte)
        ne:SetNumeric(true)
        ne:SetDrawLanguageID(false)
        ne:SetUpdateOnType(true)
        ne.Paint = function(self) self:DrawTextEntryText(cT, cS, cT) end
        nb.Paint = function(_, pw, ph)
            H.BoiteBord(0, 0, pw, ph, ph / 2, C.Champ, ne:HasFocus() and C.Or or C.Bord)
            if ne:GetValue() == "" and not ne:HasFocus() then H.Texte("Autre…", P.Texte, S(12), (ph - L.Texte) / 2, C.TexteDoux) end
        end
        local function majPerso()
            local n = math.floor(tonumber(ne:GetValue()) or 0)
            perso = n > 0 and math.min(n * unite, 5256000) or nil
        end
        ne.OnValueChange = majPerso
        local ux = S(22) + S(110) + S(8)
        for _, u in ipairs(UNITES) do
            local bw = H.Largeur(u[1], P.Bouton) + S(20)
            local b = bouton(m)
            b:SetPos(ux, y + S(1))
            b:SetSize(bw, S(28))
            b.Paint = function(self, pw, ph)
                local actif = unite == u[2]
                H.Boite(0, 0, pw, ph, ph / 2, actif and C.ActifBord or (self:IsHovered() and C.Actif or C.Champ))
                H.Texte(u[1], P.Bouton, pw / 2, (ph - L.Bouton) / 2, C.Texte, 255, 1)
            end
            b.DoClick = function() unite = u[2] majPerso() end
            ux = ux + bw + S(6)
        end
    end

    local bw = (w - S(44) - S(10)) / 2
    local function btn(x, label, rouge, action)
        local b = bouton(m)
        b:SetPos(x, h - S(22) - S(40))
        b:SetSize(bw, S(40))
        b.Paint = function(self, pw, ph)
            local c = rouge and (self:IsHovered() and { 240, 90, 95 } or C.Rouge) or (self:IsHovered() and C.Actif or C.Champ)
            H.Boite(0, 0, pw, ph, ph / 2, c)
            H.Texte(label, P.Bouton, pw / 2, (ph - L.Bouton) / 2, C.Texte, 255, 1)
        end
        b.DoClick = action
    end
    btn(S(22), "Annuler", false, function() voile:Remove() end)
    btn(S(22) + bw + S(10), def.nom, true, function()
        if not absent and not IsValid(cible) then
            voile:Remove()
            H.Notifier("Ce joueur s’est déconnecté.", 1)
            return
        end
        local motif = string.Trim(e:GetValue() or "")
        if #motif < 3 then H.Notifier("Un motif est obligatoire.", 1) return end
        local duree = def.duree and (perso or minutes) or 0
        if def.duree and maxi and (duree == 0 or duree > maxi) then
            H.Notifier("Ton grade ne peut pas bannir plus de " .. LPMod.DureeTexte(maxi) .. ".", 1)
            return
        end
        if absent then
            net.Start("LPMod.BanAbsent")
                net.WriteString(absent.sid)
                net.WriteString(motif)
                net.WriteUInt(duree, 32)
            net.SendToServer()
        else
            M.Executer(def, cible, motif, duree)
        end
        voile:Remove()
    end)
end

-- ouvre le panneau directement sur la fiche d'un joueur (depuis le TAB)
function M.OuvrirSur(ply)
    if not visibleStaff(ply) then return end
    st.horsLigne, st.absent, st.fiche = false, nil, nil
    st.recherchePlayers = ""
    st.page = "joueurs"
    if IsValid(M.fond) then M.Fermer() end
    M.Ouvrir()
    if IsValid(M.fond) and M.demanderFiche then M.demanderFiche(ply) if M.reconstruireFiche then M.reconstruireFiche() end end
end

function M.Executer(def, cible, motif, minutes)
    if not IsValid(cible) then return end
    if def.id == "besoins" then return M.OuvrirBesoins(cible) end
    if def.id == "code_tel" and not motif then
        local question = "Retirer le code du téléphone actif de " .. cible:Nick() .. " ?"
        local function confirmer()
            if not IsValid(cible) then return H.Notifier("Joueur déconnecté.", 1) end
            M.Executer(def, cible, "confirmer")
        end
        return H.Confirmer(question, "Code du téléphone", "Retirer le code", confirmer, "Annuler")
    end
    if def.id == "changer_metier" and not motif then
        local menu = M.Menu("Métier · " .. cible:Nick(), "job")
        local staff = LPMod.MetierStaff()
        for id, job in SortedPairsByMemberValue(RPExtraTeams or {}, "name") do
            if id ~= staff and id ~= cible:Team() then
                menu:AddOption(job.name, function()
                    if not IsValid(cible) then return H.Notifier("Joueur déconnecté.", 1) end
                    H.Confirmer(cible:Nick() .. " → " .. job.name .. " ?", "Changer de métier", "Confirmer", function()
                        M.Executer(def, cible, tostring(id))
                    end, "Annuler")
                end, "job")
            end
        end
        return menu:Open()
    end
    net.Start("LPMod.Action")
        net.WriteString(def.id)
        net.WriteEntity(cible)
        net.WriteString(motif or "")
        net.WriteUInt(minutes or 0, 32)
    net.SendToServer()
    if def.id == "goto" or def.id == "spectate"
        or (def.id == "tuto" and cible == LocalPlayer() and motif == "maintenant") then
        M.Fermer()
    end
end

-- Maintenir G sur un joueur. Le HUD fournit déjà Aller vers, Ramener, Geler et Dégeler.
local function raccourci(id, ordre, nom, icone, acces, action)
    local function disponible(ply, cible)
        if ply == cible or not LPMod.Peut(ply, A.panel) then return false end
        if id == "avert" and cible:IsBot() then return false end
        return not acces or (LPMod.Peut(ply, acces) and LPMod.PeutCibler(ply, cible, acces))
    end
    H.Actions.Ajouter("staff_" .. id, {
        nom = "Staff · " .. nom, icone = icone, ordre = ordre, cible = "joueur",
        couleur = (id == "kick" or id == "ban") and { 229, 72, 77 } or nil,
        disponible = disponible,
        client = function(cible)
            -- Laisser le HUD fermer son menu avant de donner le focus au formulaire.
            timer.Simple(0, function()
                if not IsValid(cible) then H.Notifier("Ce joueur s’est déconnecté.", 1) return end
                if not disponible(LocalPlayer(), cible) then H.Notifier("Action indisponible.", 1) return end
                action(cible)
            end)
        end,
    })
end

local function actionRapide(id, ordre, nom)
    local def = LPMod.ActionsParId[id]
    raccourci(id, ordre, nom or def.nom, def.icone, def.acces, function(cible)
        if def.motif then modale(def, cible) else M.Executer(def, cible) end
    end)
end

-- Le corps visé par G est une entité médicale, pas le joueur lui-même.
local function victime(ent)
    if not IsValid(ent) or not ent.IsDeathRagdoll or not ent:IsDeathRagdoll() then return end
    local p = ent:GetOwner()
    if IsValid(p) and p:IsPlayer() then return p end
end

H.Actions.Ajouter("staff_revive", {
    nom = "Staff · Réanimer", icone = "health", ordre = 89,
    cible = function(ent) return victime(ent) ~= nil end,
    disponible = function(ply, ent)
        local p = victime(ent)
        return p ~= nil and LPMod.Peut(ply, A.panel) and LPMod.Peut(ply, A.revive)
            and LPMod.PeutCibler(ply, p, A.revive)
    end,
    client = function(ent)
        local p = victime(ent)
        if p then M.Executer(LPMod.ActionsParId.revive, p) end
    end,
})

actionRapide("changer_metier", 93)
actionRapide("besoins", 99)
actionRapide("retour", 94, "Retourner le joueur")
raccourci("fiche", 95, "Fiche du joueur", "admin", nil, M.OuvrirSur)
raccourci("avert", 96, "Avertir", "warning", A.avertir, function(cible)
    LPMod.Casier.Ajouter(cible:SteamID64(), cible:Nick(), "avert")
end)
actionRapide("kick", 97)
actionRapide("ban", 98)

---------------------------------------------------------------- page Joueurs
local function demanderFiche(ply)
    if not visibleStaff(ply) then return end
    st.choisi, st.fiche, st.absent = ply, nil, nil
    net.Start("LPMod.Fiche") net.WriteEntity(ply) net.SendToServer()
end
M.demanderFiche = demanderFiche

local function dateIP(t)
    local jour = os.date("%d/%m/%Y", t)
    if jour == os.date("%d/%m/%Y") then jour = "Aujourd’hui" end
    return jour .. " à " .. os.date("%H:%M:%S", t)
end

local function carteIP(parent, x, y, w, fi, absent)
    local d = fi.ips
    local function visible()
        return st.fiche == fi and fi.ips == d and LocalPlayer():GetUserGroup() == "superadmin"
    end
    local bloc = vgui.Create("DPanel", parent)
    bloc:SetPos(x, y)
    bloc.Think = function(self) if not visible() then self:SetVisible(false) end end
    local marge = S(16)
    local couleur = absent and C.TexteDoux or C.Vert
    local statut = absent and "Hors ligne" or "En ligne"
    local adresse = d.ip ~= "" and d.ip or "Indisponible"
    local date = d.debut > 0 and dateIP(d.debut)
    local info = date and ("Connexion  ·  " .. date) or "Aucune adresse publique enregistrée"
    if not date and d.ip ~= "" then info = "Heure de connexion inconnue" end
    if not d.disponible and not date and d.ip == "" then info = "Historique indisponible" end
    local police = H.Largeur(adresse, P.Titre) <= w - S(166) and P.Titre or P.Nom
    local empile = H.Largeur(adresse, police) > w - S(166)
    local haut = S(empile and 112 or 84)
    local historique = #d.lignes > 0 or d.page > 0 or (not d.disponible and d.ip ~= "")
    local ligneH = S(36)
    local hauteur = haut + (historique and S(44) + ligneH * #d.lignes or 0)
    bloc:SetSize(w, hauteur)
    bloc.Paint = function(_, pw, ph)
        if not visible() then return end
        H.BoiteBord(0, 0, pw, ph, S(12), C.Carte, C.F4Bord)
        local bx = pw - marge - S(102)
        H.Rond(bx + S(9), S(23), S(4), couleur)
        H.Texte(statut, P.Petit, bx + S(20), S(23) - L.Petit/2, couleur)
        local cy = haut - S(54)
        H.Texte(H.Couper(adresse, police, pw - S(empile and 32 or 166)), police, marge, cy - H.Hauteur(police)/2, C.Texte)
        H.Texte(H.Couper(info, P.Petit, pw - S(150)), P.Petit, marge, haut - S(24) - L.Petit/2, C.TexteDoux)
        if not historique then return end
        H.Rect(marge, haut, pw - 2*marge, 1, C.F4Ligne)
        local titre = d.disponible and "Connexions précédentes" or "Historique indisponible"
        H.Texte(titre, P.Nom, marge, haut + S(22) - L.Nom/2, C.Texte)
        if d.page > 0 or d.suite then
            H.Texte("Page " .. (d.page + 1), P.Petit, pw - marge - S(80), haut + S(22) - L.Petit/2, C.TexteDoux, 255, 2)
        end
    end

    local function copier(b, ip)
        b.DoClick = function(self)
            if not visible() then return end
            SetClipboardText(ip)
            self.copie = RealTime() + 1.5
        end
    end
    if d.ip ~= "" then
        local b = bouton(bloc)
        b:SetPos(w - marge - S(102), haut - S(42))
        b:SetSize(S(102), S(30))
        copier(b, d.ip)
        b.Paint = function(self, pw, ph)
            local ok = (self.copie or 0) > RealTime()
            local c = ok and C.Vert or C.Texte
            H.Boite(0, 0, pw, ph, S(8), self:IsHovered() and C.Actif or C.F4Ligne)
            H.Icone(ok and "check" or "copy", S(16), ph/2, S(13), c)
            H.Texte(ok and "Copiée" or "Copier l’IP", P.Petit, S(30), (ph-L.Petit)/2, c)
        end
    end

    for i, ligne in ipairs(d.lignes) do
        local b = bouton(bloc)
        b:SetPos(S(6), haut + S(40) + (i-1)*ligneH)
        b:SetSize(w - S(12), ligneH)
        local quand = dateIP(ligne.t)
        local dateW = H.Largeur(quand, P.Petit)
        copier(b, ligne.ip)
        b.Paint = function(self, pw, ph)
            if not visible() then return end
            local ok = (self.copie or 0) > RealTime()
            if self:IsHovered() then H.Boite(0, 0, pw, ph, S(7), C.Actif) end
            H.Texte(quand, P.Petit, S(10), (ph-L.Petit)/2, C.TexteDoux)
            local ip = H.Couper(ligne.ip, P.Texte, pw - dateW - S(62))
            H.Texte(ip, P.Texte, pw-S(34), (ph-L.Texte)/2, C.Texte, 255, 2)
            H.Icone(ok and "check" or "copy", pw-S(16), ph/2, S(13), ok and C.Vert or C.TexteGris)
        end
    end
    local function fleche(delta, active)
        local b = bouton(bloc)
        b:SetPos(w - marge - S(delta < 0 and 66 or 30), haut + S(7))
        b:SetSize(S(30), S(30))
        b:SetEnabled(active)
        b.Paint = function(self, pw, ph)
            if active and self:IsHovered() then H.Boite(0, 0, pw, ph, S(7), C.Actif) end
            H.Icone(delta < 0 and "left" or "right", pw/2, ph/2, S(14), C.Texte, active and 255 or 65)
        end
        b.DoClick = function()
            if not active or not visible() then return end
            net.Start("LPMod.IP")
            net.WriteString(fi.steamid64)
            net.WriteUInt(d.page + delta, 16)
            net.SendToServer()
        end
    end
    if d.page > 0 or d.suite then
        fleche(-1, d.page > 0)
        fleche(1, d.suite)
    end
    return y + hauteur + S(14)
end

local function construireFiche(zone, x, w, h)
    local f = vgui.Create("DScrollPanel", zone)
    f:SetPos(x, 0)
    f:SetSize(w, h)
    defilement(f)
    M.ficheScroll = f
    local p, absent = st.choisi, st.absent
    local pad = S(24)
    local cw = w - pad * 2 - S(10)
    if not absent and not visibleStaff(p) then
        local v = vgui.Create("DPanel", f)
        v:SetSize(w, S(200))
        v.Paint = function(_, pw) H.Texte("Choisis un joueur dans la liste.", P.Texte, pw / 2, S(90), C.TexteGris, 255, 1) end
        return
    end
    local fi = st.fiche

    -- Identité et raccourcis de la fiche. Seuls les contrôles sont interactifs.
    local y = S(20)
    local tete = vgui.Create("DPanel", f)
    tete:SetPos(pad, y)
    local sid, nom = M.SidChoisi(), absent and absent.nom or p:Nick()
    local joueur = identite(sid, nom)
    local tx, bord, ecart = S(88), S(16), S(8)
    local av = vgui.Create("AvatarImage", tete)
    av:SetSize(S(56), S(56))
    av:SetPos(bord, bord)
    if absent then av:SetSteamID(sid, 64) else av:SetPlayer(p, 64) end
    av:SetPaintedManually(true)
    av:SetMouseInputEnabled(false)

    local raccourcis, largeur = {}, 0
    local function ajouter(label, icone, fn)
        local bw = label and H.Largeur(label, P.Bouton) + S(44) or S(34)
        local b = bouton(tete)
        b:SetSize(bw, S(34))
        b.Paint = function(self, pw, ph)
            local survol = self:IsHovered()
            H.Boite(0, 0, pw, ph, S(10), survol and C.ActifBord or C.Actif)
            if icone then
                H.Icone(icone, S(18), ph/2, S(15), survol and C.Texte or C.Armure)
                H.Texte(label, P.Bouton, S(32), (ph-L.Bouton)/2, C.Texte)
            else
                for d = -1, 1 do H.Rond(pw/2+d*S(6), ph/2, S(1.5), C.Texte) end
            end
        end
        b.DoClick = fn
        if #raccourcis > 0 then largeur = largeur + ecart end
        largeur = largeur + bw
        raccourcis[#raccourcis+1] = b
    end
    local ban = LPMod.ActionsParId.ban
    local afficherCasier = LPMod.Casier and LPMod.Casier.Section and peut(A.casier)
    local actionBan
    if absent and fi and sid ~= LocalPlayer():SteamID64() then
        local version = fi.versionBan
        if version and version ~= "" then
            if peut("ulx unban") then
                actionBan = { nom = "Débannir", icone = "check", couleur = { 46, 120, 78 }, clic = function()
                    H.Confirmer("Lever le bannissement de " .. nom .. " (" .. fi.steamid .. ") ?",
                        "Débannir un joueur", "Débannir", function()
                            net.Start("LPMod.DebanAbsent")
                                net.WriteString(sid)
                                net.WriteString(version)
                            net.SendToServer()
                        end, "Annuler")
                end }
            end
        elseif peut(ban.acces) then
            actionBan = { nom = ban.nom, icone = ban.icone, couleur = { 158, 54, 60 },
                clic = function() modale(ban, nil, absent) end }
        end
        if actionBan and not afficherCasier then ajouter(actionBan.nom, actionBan.icone, actionBan.clic) end
    end
    if M.Enquete and peut(A.logs) then ajouter("Enquêter", "search", function() M.Enquete(sid, nom) end) end
    if M.Bareme and peut(A.casier) then ajouter("Barème", "notes", function() M.Bareme(sid, nom) end) end
    local function ouvrirActions()
        if not joueur then return end
        local menu = M.Menu(nom, "user", joueur)
        optionsJoueur(menu, joueur)
        menu:Open()
    end
    if joueur then
        ajouter(nil, nil, ouvrirActions)
        tete.OnMousePressed = function(_, touche) if touche == MOUSE_RIGHT then ouvrirActions() end end
    end

    local steam = absent and util.SteamIDFrom64(sid) or p:SteamID()
    local ids = { { "SteamID", steam } }
    if joueur then ids[2] = { "SteamID64", sid } end
    local ligneIds = 0
    for _, id in ipairs(ids) do
        id.largeur = H.Largeur(id[2], P.Petit) + S(22)
        ligneIds = ligneIds + id.largeur + ecart
    end
    local place = cw - tx - bord
    local dessous = largeur > 0 and place - largeur - bord < max(ligneIds, S(282))
    local texteW = place - (dessous and 0 or largeur + bord)
    local ix, iy = tx, S(45)
    for _, id in ipairs(ids) do
        if ix > tx and ix + id.largeur > tx + texteW then ix, iy = tx, iy + S(24) end
        local b = bouton(tete)
        b:SetPos(ix, iy)
        b:SetSize(min(id.largeur, texteW), S(24))
        b.Paint = function(self, pw, ph)
            local copie = self.copie and RealTime() < self.copie
            local couleur = copie and C.Vert or self:IsHovered() and C.Texte or C.TexteGris
            H.Texte(H.Couper(id[2], P.Petit, pw-S(20)), P.Petit, 0, (ph-L.Petit)/2, couleur)
            H.Icone(copie and "check" or "copy", pw-S(10), ph/2, S(13), couleur)
        end
        b.DoClick = function(self)
            SetClipboardText(id[2])
            self.copie = RealTime() + 1.5
            H.Notifier(id[1] .. " copié.", 4, 2)
        end
        ix = ix + id.largeur + ecart
    end
    local hauteur = max(S(88), iy + S(24) + bord)
    local ax, ay = dessous and bord or cw-bord-largeur, dessous and hauteur-S(4) or S(27)
    for _, b in ipairs(raccourcis) do
        if ax + b:GetWide() > cw-bord then ax, ay = bord, ay+S(42) end
        b:SetPos(ax, ay)
        ax = ax+b:GetWide()+ecart
    end
    if dessous then hauteur = ay+S(34)+bord end
    local infos = hauteur
    if not absent then hauteur = hauteur + S(62) end
    tete:SetSize(cw, hauteur)
    tete.Paint = function(_, pw, ph)
        if not absent and not IsValid(p) then return end
        H.BoiteBord(0, 0, pw, ph, S(14), C.Carte, C.F4Bord)
        H.Masque(bord, bord, S(56), S(56), S(28))
        av:PaintManual()
        H.FinMasque()
        local couleur = absent and C.TexteGris or C.Vert
        H.Rond(S(64), S(64), S(8), C.Carte)
        H.Rond(S(64), S(64), S(5), couleur)
        local statut = H.Couper(absent and "Hors ligne" or grade(p), P.Badge, min(S(112), texteW*0.36))
        local bw = H.Largeur(statut, P.Badge)+S(16)
        local cy = S(31)
        local nw = H.Texte(H.Couper(nom, P.Grand, texteW-bw-S(10)), P.Grand, tx, cy-L.Grand/2, C.Texte)
        local bx = tx+nw+S(10)
        H.Boite(bx, cy-S(10), bw, S(20), S(7), couleur, 28)
        H.Texte(statut, P.Badge, bx+bw/2, cy-L.Badge/2, couleur, 255, 1)
        if absent then return end
        H.Rect(bord, infos, pw-2*bord, 1, C.ActifBord)
        local tc = team.GetColor(p:Team())
        local metier = tostring(p.getDarkRPVar and p:getDarkRPVar("job") or team.GetName(p:Team()))
        local pseudo = fi and fi.nomSteam or "Chargement…"
        H.Rond(bord+S(3), infos+S(20), S(3), { tc.r, tc.g, tc.b })
        H.Texte(H.Couper(metier .. "  ·  " .. pseudo, P.Texte, pw-2*bord-S(14)), P.Texte, bord+S(14), infos+S(20)-L.Texte/2, C.Texte)
        local stats = H.Duree(H.TempsJeu(p)) .. " de jeu  ·  " .. p:Ping() .. " ms"
        if fi then
            stats = "Poche " .. H.Argent(fi.argent)
                .. (fi.banque and fi.banque >= 0 and ("  ·  Banque " .. H.Argent(fi.banque)) or "")
                .. "  ·  " .. stats
        end
        H.Texte(H.Couper(stats, P.Texte, pw-2*bord), P.Texte, bord, infos+S(41)-L.Texte/2, C.TexteGris)
    end
    y = y + hauteur + S(12)

    local function section(titre)
        local s = vgui.Create("DPanel", f)
        s:SetPos(pad, y)
        s:SetSize(cw, S(28))
        s.Paint = function(_, pw) H.Texte(titre, P.Section, 0, S(8), C.TexteGris) H.Rect(0, S(27), pw, 1, C.F4Ligne) end
        y = y + S(36)
    end

    if not absent then
        -- actions
        section("Actions")
        local x = 0
        for _, def in ipairs(LPMod.Actions) do
            if peut(def.acces) and (p ~= LocalPlayer() or (def.id ~= "goto" and def.id ~= "bring" and def.id ~= "spectate" and def.id ~= "salle")) then
                local bw = S(14) + S(14) + S(8) + H.Largeur(def.nom, P.Bouton) + S(14)
                if x + bw > cw then x, y = 0, y + S(40) end
                local b = bouton(f)
                b:SetPos(pad + x, y)
                b:SetSize(bw, S(32))
                local cible = p
                local autorise = LPMod.PeutCibler(LocalPlayer(), cible, def.acces)
                b.Paint = function(self, pw, ph)
                    local fondC = def.danger and (self:IsHovered() and { 90, 40, 48 } or { 64, 34, 42 }) or (self:IsHovered() and C.ActifBord or C.Champ)
                    H.Boite(0, 0, pw, ph, ph / 2, fondC, autorise and 255 or 110)
                    H.Icone(def.icone, S(14) + S(7), ph / 2, S(13), def.danger and C.Rouge or C.Texte, autorise and 255 or 110)
                    H.Texte(def.nom, P.Bouton, S(14) + S(14) + S(8), (ph - L.Bouton) / 2, C.Texte, autorise and 255 or 110)
                end
                b.DoClick = function()
                    if not autorise then H.Notifier("Tu ne peux pas cibler ce joueur avec cette action.", 1) return end
                    if def.id == "tuto" and cible:IsBot() then
                        H.Notifier("Le tutoriel est indisponible pour les bots.", 1)
                        return
                    end
                    if def.motif or def.id == "tuto" then modale(def, cible) else M.Executer(def, cible) end
                end
                x = x + bw + S(8)
            end
        end
        -- remboursement (cl_remboursements.lua)
        if LPMod.Remb and peut(A.rembourser) and p ~= LocalPlayer() then
            local label = "Rembourser"
            local bw = S(14) + S(14) + S(8) + H.Largeur(label, P.Bouton) + S(14)
            if x + bw > cw then x, y = 0, y + S(40) end
            local b = bouton(f)
            b:SetPos(pad + x, y) b:SetSize(bw, S(32))
            b.Paint = function(self, pw, ph)
                H.Boite(0, 0, pw, ph, ph / 2, self:IsHovered() and { 52, 120, 82 } or { 40, 92, 64 })
                H.Icone("money", S(14) + S(7), ph / 2, S(13), C.Texte)
                H.Texte(label, P.Bouton, S(14) + S(14) + S(8), (ph - L.Bouton) / 2, C.Texte)
            end
            b.DoClick = function() LPMod.Remb.Ouvrir(p) end
            x = x + bw + S(8)
        end
        y = y + S(32) + S(18)
    end

    if fi and fi.ips and LocalPlayer():GetUserGroup() == "superadmin" then
        section(absent and "Dernière IP publique connue" or "IP publique actuelle")
        y = carteIP(f, pad, y, cw, fi, absent)
    end

    -- personnages
    section("Personnages")
    if not fi then
        local v = vgui.Create("DPanel", f) v:SetPos(pad, y) v:SetSize(cw, S(30))
        v.Paint = function() H.Texte(absent and absent.erreur or "Chargement…", P.Texte, 0, S(6), C.TexteDoux) end
        y = y + S(30)
    elseif #fi.persos == 0 then
        local v = vgui.Create("DPanel", f) v:SetPos(pad, y) v:SetSize(cw, S(30))
        v.Paint = function() H.Texte("Aucun personnage chargé.", P.Texte, 0, S(6), C.TexteDoux) end
        y = y + S(30)
    else
        for _, pe in ipairs(fi.persos) do
            local r = vgui.Create("DPanel", f)
            r:SetPos(pad, y)
            r:SetSize(cw, S(36))
            r.Paint = function(_, pw, ph)
                H.Boite(0, 0, pw, ph, S(10), pe.actif and C.Actif or C.Carte)
                local nw = H.Texte(pe.nom, P.Nom, S(14), (ph - L.Nom) / 2, C.Texte)
                local decalage = LPConn and LPConn.Config and LPConn.Config.Decalage or 1000
                H.Texte("#" .. (pe.id + decalage), P.Texte, S(14) + nw + S(10), (ph - L.Texte) / 2, C.TexteDoux)
                local argent = "poche " .. H.Argent(pe.argent) .. (pe.banque and pe.banque >= 0 and ("  ·  banque " .. H.Argent(pe.banque)) or "")
                H.Texte(argent, P.Texte, pw - S(14) - (pe.actif and S(70) or 0), (ph - L.Texte) / 2, C.TexteGris, 255, 2)
                if pe.actif then
                    H.Boite(pw - S(14) - S(58), (ph - S(20)) / 2, S(58), S(20), S(10), C.Vert)
                    H.Texte("Joué", P.Badge, pw - S(14) - S(29), (ph - L.Badge) / 2, { 255, 255, 255 }, 255, 1)
                end
            end
            y = y + S(40)
        end
    end
    y = y + S(14)

    -- casier administratif (cl_casier.lua)
    if afficherCasier then
        y = LPMod.Casier.Section(f, pad, y, cw, p, absent, actionBan)
    end

    -- derniers logs
    if peut(A.logs) then
        section("Derniers logs")
        if fi then
            if #fi.logs == 0 then
                local v = vgui.Create("DPanel", f) v:SetPos(pad, y) v:SetSize(cw, S(30))
                v.Paint = function() H.Texte("Rien pour l'instant.", P.Texte, 0, S(6), C.TexteDoux) end
                y = y + S(30)
            end
            for _, l in ipairs(fi.logs) do
                local r = vgui.Create("DPanel", f)
                r:SetPos(pad, y)
                local t = cfg.Types[l.type] or { l.type, C.TexteGris }
                local tx = S(92) + H.Largeur(t[1], P.Badge) + S(12) + S(10)
                local mise, n = M.MiseEnPage(M.SegmentsLog(l), cw - tx, 3)
                r:SetSize(cw, S(26) + (n-1)*(L.Log+S(3)))
                M.LierLog(r, mise, tx, (S(26) - L.Log) / 2, l, t[1])
                r.Paint = function(_, pw, ph)
                    H.Texte(dateCourte(l.t), P.Petit, 0, (ph - L.Petit) / 2, C.TexteDoux)
                    local bw = H.Largeur(t[1], P.Badge) + S(12)
                    H.Boite(S(92), (ph - S(18)) / 2, bw, S(18), S(9), t[2])
                    H.Texte(t[1], P.Badge, S(92) + bw / 2, (ph - L.Badge) / 2, { 255, 255, 255 }, 255, 1)
                    M.DessinerLog(mise, tx, (S(26) - L.Log) / 2)
                end
                y = y + r:GetTall() + S(2)
            end
            -- 1.7.1 : tous les logs de ce joueur
            local tous = bouton(f)
            local label = "Voir tous ses logs"
            tous:SetPos(pad, y + S(6))
            tous:SetSize(H.Largeur(label, P.Bouton) + S(14) + S(14) + S(8) + S(14), S(32))
            tous.Paint = function(self, pw, ph)
                H.Boite(0, 0, pw, ph, ph / 2, self:IsHovered() and C.ActifBord or C.Champ)
                H.Icone("file", S(14) + S(7), ph / 2, S(13), C.Texte)
                H.Texte(label, P.Bouton, S(14) + S(14) + S(8), (ph - L.Bouton) / 2, C.Texte)
            end
            tous.DoClick = function()
                if absent then M.LogsDuJoueur(absent.sid, absent.nom)
                elseif IsValid(p) then M.LogsDuJoueur(p:SteamID64(), p:Nick()) end
            end
            y = y + S(6) + S(32)
            local fin = vgui.Create("DPanel", f) fin:SetPos(0, y) fin:SetSize(1, S(20)) fin.Paint = function() end
        end
    end
end

local function numeroJoueur(p)
    if LPConn and LPConn.Numero then return LPConn.Numero(p) end
end

local requeteAbsents = 0
net.Receive("LPMod.Absents", function()
    if net.ReadUInt(16) ~= requeteAbsents or not M.afficherAbsents then return end
    local ok, suite = net.ReadBool(), net.ReadBool()
    local rows = {}
    for i = 1, net.ReadUInt(5) do
        rows[i] = { sid = net.ReadString(), id = net.ReadUInt(32), nom = net.ReadString() }
    end
    M.afficherAbsents(rows, suite, not ok and "Recherche indisponible. Réessaye." or nil)
end)

net.Receive("LPMod.FicheAbsente", function()
    if not st.absent or net.ReadString() ~= st.absent.sid then return end
    st.absent.erreur = "Fiche indisponible. Sélectionne à nouveau le joueur."
    if M.reconstruireFiche then M.reconstruireFiche() end
end)

local function listeAbsents(zone, liste, lw, zh)
    local largeur = lw - S(40)
    local barre = vgui.Create("DPanel", zone)
    barre:SetPos(S(26), zh - S(56))
    barre:SetSize(largeur, S(44))
    local plage = ""
    barre:SetVisible(false)
    barre.Paint = function(_, w, h)
        H.Rect(0, 0, w, 1, C.F4Ligne)
        local page = "Page " .. (st.pageAbsents + 1)
        local badge = H.Largeur(page, P.Bouton) + S(20)
        local espace = plage ~= "" and S(12) or 0
        local x = (w - badge - espace - H.Largeur(plage, P.Petit)) / 2
        local cy = h - S(16)
        H.Boite(x, cy - S(13), badge, S(26), S(8), C.Actif)
        H.Texte(page, P.Bouton, x + badge / 2, cy - L.Bouton / 2, C.Texte, 255, 1)
        H.Texte(plage, P.Petit, x + badge + espace, cy - L.Petit / 2, C.TexteGris)
    end

    local function fleche(delta)
        local b = bouton(barre)
        b:SetSize(S(38), S(32))
        b:SetPos(delta < 0 and 0 or largeur - b:GetWide(), barre:GetTall() - b:GetTall())
        b:SetTooltip(delta < 0 and "Page précédente" or "Page suivante")
        b.Paint = function(self, w, h)
            local actif = self:IsEnabled()
            local survol = actif and self:IsHovered()
            H.Boite(0, 0, w, h, S(10), survol and C.Actif or C.Champ, actif and 255 or 110)
            H.Icone(delta < 0 and "left" or "right", w / 2, h / 2, S(16), C.Texte, actif and 255 or 65)
        end
        b.DoClick = function(self)
            if not self:IsEnabled() then return end
            st.pageAbsents = st.pageAbsents + delta
            M.remplirListe()
        end
        return b
    end
    local avant, apres = fleche(-1), fleche(1)
    local function activer(b, actif)
        b:SetEnabled(actif)
        b:SetCursor(actif and "hand" or "arrow")
    end

    function M.afficherAbsents(rows, suite, message, enCours)
        if not IsValid(liste) then return end
        liste:Clear()
        liste:GetVBar():SetScroll(0)
        local chargement = enCours or false
        local plusieurs = st.pageAbsents > 0 or suite or (chargement and barre:IsVisible())
        barre:SetVisible(plusieurs)
        liste:SetTall(zh - S(100) - S(plusieurs and 64 or 14))
        activer(avant, not chargement and st.pageAbsents > 0)
        activer(apres, not chargement and suite and st.pageAbsents < 65535)
        -- Le serveur renvoie 30 joueurs par page, sans total.
        local debut = st.pageAbsents * 30 + 1
        plage = #rows > 1 and (debut .. "–" .. (debut + #rows - 1)) or #rows == 1 and tostring(debut) or ""
        if #rows == 0 then
            local v = vgui.Create("DPanel", liste)
            v:SetSize(largeur, S(50))
            v.Paint = function(_, w) H.Texte(message or "Aucun joueur hors ligne trouvé.", P.Petit, w / 2, S(16), C.TexteGris, 255, 1) end
        end
        for i, r in ipairs(rows) do
            local b = bouton(liste)
            b:SetPos(S(10), (i - 1) * S(54)) b:SetSize(largeur, S(50))
            local numero = r.id + (LPConn and LPConn.Config.Decalage or 1000)
            local detail = "#" .. numero .. " · " .. util.SteamIDFrom64(r.sid)
            b.Paint = function(self, w, h)
                local choisi = st.absent and st.absent.sid == r.sid
                if choisi or self:IsHovered() then H.Boite(0, 0, w, h, S(10), choisi and C.Actif or C.Survol) end
                H.Rond(S(14), h / 2, S(3), C.TexteDoux)
                H.Texte(H.Couper(r.nom, P.Nom, w - S(36)), P.Nom, S(26), S(9), C.Texte)
                H.Texte(detail, P.Petit, S(26), S(12) + L.Nom, C.TexteGris)
            end
            lierBouton(b, identite(r.sid, r.nom), "Clic : fiche · clic droit : actions")
            b.DoClick = function()
                if IsValid(player.GetBySteamID64(r.sid)) then M.remplirListe() return end
                st.choisi, st.fiche, st.absent, r.erreur = nil, nil, r, nil
                net.Start("LPMod.FicheAbsente") net.WriteString(r.sid) net.SendToServer()
                M.reconstruireFiche()
            end
        end
    end
    function M.remplirListe()
        requeteAbsents = (requeteAbsents + 1) % 65536
        local id = requeteAbsents
        M.afficherAbsents({}, false, "Recherche…", true)
        timer.Create("LPMod.RechercheAbsents", 0.35, 1, function()
            if not IsValid(liste) or id ~= requeteAbsents then return end
            net.Start("LPMod.Absents")
                net.WriteUInt(id, 16)
                net.WriteUInt(st.pageAbsents, 16)
                net.WriteString(LPCore.Couper(st.recherchePlayers, 112))
            net.SendToServer()
        end)
    end
end

local function pageJoueurs(zone)
    local zw, zh = zone:GetSize()
    local lw = S(330)
    st.pageAbsents = st.pageAbsents or 0
    local function onglet(label, horsLigne, x)
        local b = bouton(zone)
        b:SetPos(x, S(60)) b:SetSize(S(142), S(30))
        b.Paint = function(self, w, h)
            local actif = (st.horsLigne or false) == horsLigne
            H.Boite(0, 0, w, h, h / 2, actif and C.Actif or self:IsHovered() and C.Survol or C.Champ)
            H.Texte(label, P.Bouton, w / 2, (h - L.Bouton) / 2, actif and C.Texte or C.TexteGris, 255, 1)
        end
        b.DoClick = function()
            st.horsLigne, st.pageAbsents = horsLigne, 0
            st.choisi, st.absent, st.fiche = nil, nil, nil
            M.Page("joueurs")
        end
    end
    onglet("En ligne", false, S(26))
    onglet("Hors ligne", true, S(174))
    local indication = st.horsLigne and "#Numéro, nom RP, SteamID…" or "#Numéro, nom, pseudo, SteamID…"
    local champ = champTexte(zone, lw - S(26) - S(14), S(36), indication, function(v)
        st.pageAbsents = 0
        st.recherchePlayers = string.lower(v or "")
        if M.remplirListe then M.remplirListe() end
    end)
    champ:SetPos(S(26), S(16))
    champ.saisie:SetText(st.recherchePlayers)

    local liste = vgui.Create("DScrollPanel", zone)
    liste:SetPos(S(16), S(100))
    liste:SetSize(lw - S(16), zh - S(100) - S(14))
    defilement(liste)
    local sep = vgui.Create("DPanel", zone)
    sep:SetPos(lw, 0) sep:SetSize(1, zh)
    sep.Paint = function(_, w, h) H.Rect(0, 0, 1, h, C.F4Ligne) end

    local numeros = {}
    local function remplirEnLigne()
        if not IsValid(liste) then return end
        liste:Clear()
        numeros = {}
        local q = string.Trim(st.recherchePlayers)
        local cible = q:match("^#%s*(%d+)$") or q:match("^inconnu%s*#%s*(%d+)$")
        if LPConn and LPConn.Numero and #q ~= 17 then cible = cible or q:match("^(%d+)$") end
        cible = tonumber(cible)
        local selectionVisible = false
        local joueurs = M.JoueursVisibles()
        table.sort(joueurs, function(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end)
        local y = 0
        for _, p in ipairs(joueurs) do
            local numero = numeroJoueur(p)
            numeros[p] = numero or false
            local ok = numero == cible
            if not cible then
                ok = q == "" or string.find(string.lower(p:Nick()), q, 1, true)
                    or string.find(string.lower(p.SteamName and p:SteamName() or ""), q, 1, true)
                    or string.find(string.lower(p:SteamID()), q, 1, true)
                    or q == p:SteamID64()
            end
            if ok then
                if st.choisi == p then selectionVisible = true end
                local prefixe = numero and ("#" .. numero .. " · ") or ""
                local b = bouton(liste)
                b:SetPos(S(10), y)
                b:SetSize(lw - S(16) - S(24), S(50))
                local av = vgui.Create("AvatarImage", b)
                av:SetSize(S(32), S(32)) av:SetPos(S(10), S(9)) av:SetPlayer(p, 32)
                av:SetPaintedManually(true) av:SetMouseInputEnabled(false)
                b.Paint = function(self, w, h)
                    if not IsValid(p) then return end
                    local choisi = st.choisi == p
                    if choisi then H.Boite(0, 0, w, h, S(10), C.Actif) elseif self:IsHovered() then H.Boite(0, 0, w, h, S(10), C.Survol) end
                    H.Masque(S(10), S(9), S(32), S(32), S(16)) av:PaintManual() H.FinMasque()
                    local tx = S(10) + S(32) + S(10)
                    local g = grade(p)
                    local gw = (p:GetUserGroup() ~= "user") and (H.Largeur(g, P.Badge) + S(12)) or 0
                    H.Texte(H.Couper(p:Nick(), P.Nom, w - tx - gw - S(16)), P.Nom, tx, S(9), C.Texte)
                    local tc = team.GetColor(p:Team())
                    H.Rond(tx + S(3), S(9) + L.Nom + S(3) + L.Petit / 2, S(3), { tc.r, tc.g, tc.b })
                    H.Texte(H.Couper(prefixe .. (p.SteamName and p:SteamName() or ""), P.Petit, w - tx - S(26)), P.Petit, tx + S(11), S(9) + L.Nom + S(3), C.TexteGris)
                    if gw > 0 then
                        H.Boite(w - S(10) - gw, S(10), gw, S(18), S(9), C.Champ)
                        H.Texte(g, P.Badge, w - S(10) - gw / 2, S(10) + (S(18) - L.Badge) / 2, C.TexteGris, 255, 1)
                    end
                end
                lierBouton(b, identite(p:SteamID64(), p:Nick()), "Clic : fiche · clic droit : actions")
                b.DoClick = function() demanderFiche(p) M.reconstruireFiche() end
                y = y + S(54)
            end
        end
        if st.choisi and (not visibleStaff(st.choisi) or (cible and not selectionVisible)) then
            st.choisi, st.fiche = nil, nil
            if M.reconstruireFiche then M.reconstruireFiche() end
        end
        if cible and y == 0 then
            local vide = vgui.Create("DPanel", liste)
            vide:SetSize(lw - S(32), S(50))
            vide.Paint = function(_, w) H.Texte("Aucun personnage actif trouvé.", P.Petit, w / 2, S(16), C.TexteGris, 255, 1) end
        end
    end
    if st.horsLigne then listeAbsents(zone, liste, lw, zh) else M.remplirListe = remplirEnLigne end
    M.remplirListe()

    function M.reconstruireFiche()
        if IsValid(M.ficheScroll) then M.ficheScroll:Remove() end
        if IsValid(zone) then construireFiche(zone, lw + 1, zw - lw - 1, zh) end
    end
    M.reconstruireFiche()
    zone.nb = #M.JoueursVisibles()
    zone.Think = function(self)
        if (self.prochain or 0) > RealTime() then return end
        self.prochain = RealTime() + 3
        local joueurs = M.JoueursVisibles()
        if st.horsLigne then
            if st.absent and IsValid(player.GetBySteamID64(st.absent.sid)) then
                st.absent, st.fiche = nil, nil
                M.reconstruireFiche()
                self.nb = nil
            end
            if self.nb ~= #joueurs then self.nb = #joueurs M.remplirListe() end
            return
        end
        if self.nb ~= #joueurs or (st.choisi and not visibleStaff(st.choisi)) then
            self.nb = #joueurs M.remplirListe() return
        end
        for _, p in ipairs(joueurs) do
            if numeros[p] ~= (numeroJoueur(p) or false) then M.remplirListe() return end
        end
    end
end

---------------------------------------------------------------- logs colorés
-- Une ligne de log = segments { texte, couleur, police } : nom RP de l'acteur,
-- pseudo Steam, métier (couleur du métier), cible, argent, nombres, détails après « · ».
local LC = {
    nom    = { 125, 170, 255 },   -- acteur
    cible  = { 240, 168, 98 },    -- cible
    steam  = { 120, 132, 156 },   -- (pseudo Steam)
    argent = { 92, 204, 132 },
    nombre = { 242, 204, 112 },
    detail = { 184, 156, 245 },   -- arme, raison, modèle… (après « · »)
    commande = { 112, 204, 214 },
}
M.CouleursLogs = LC

local couleursMetier = {}
local function couleurMetier(nom)
    if nom == "" then return LC.steam end
    if couleursMetier[nom] then return couleursMetier[nom] end
    local c
    for _, t in pairs(RPExtraTeams or {}) do if t.name == nom then c = t.color break end end
    if not c then for _, t in pairs(team.GetAllTeams()) do if t.Name == nom then c = t.Color break end end end
    c = c or Color(150, 160, 180)
    -- éclaircir les couleurs trop sombres pour rester lisible sur le fond bleu nuit
    local l = 0.3
    local r = { floor(c.r + (255 - c.r) * l), floor(c.g + (255 - c.g) * l), floor(c.b + (255 - c.b) * l) }
    couleursMetier[nom] = r
    return r
end

-- texte libre : argent en vert, nombres en jaune, le reste dans la couleur de base
local function estLettre(ch) return ch ~= "" and (string.find(ch, "[%w_%-:%.]") ~= nil or string.byte(ch) >= 128) end
local function colorer(segs, str, base, police)
    local pos = 1
    while pos <= #str do
        local a1, b1 = string.find(str, "%d[%d ]* €", pos)
        local a2, b2 = string.find(str, "%d+", pos)
        -- un nombre collé à des lettres (AK-74, npc_x2) n'est pas mis en valeur
        while a2 and (estLettre(string.sub(str, a2 - 1, a2 - 1)) or string.find(string.sub(str, b2 + 1, b2 + 1), "[%a_:]")) do
            a2, b2 = string.find(str, "%d+", b2 + 1)
        end
        local a, b, c
        if a1 and (not a2 or a1 <= a2) then a, b, c = a1, b1, LC.argent elseif a2 then a, b, c = a2, b2, LC.nombre end
        if not a then break end
        if a > pos then segs[#segs + 1] = { string.sub(str, pos, a - 1), base, police } end
        segs[#segs + 1] = { string.sub(str, a, b), c, P.LogGras }
        pos = b + 1
    end
    if pos <= #str then segs[#segs + 1] = { string.sub(str, pos), base, police } end
end

-- Le texte peut contenir le nom RP seul, même lorsque le journal a gardé le
-- pseudo Steam. L'identité provient toujours du compte enregistré dans le log.
local function ajouterNom(segs, nom, couleur, metier, sid, autre)
    local rp, steam = string.match(nom, "^(.-) %((.-)%)$")
    local j = identite(sid, nom)
    if j and autre and autre.sid ~= sid then j.autre = autre end
    segs[#segs + 1] = { rp or nom, couleur, P.LogGras, j }
    if steam then segs[#segs + 1] = { " (" .. steam .. ")", LC.steam, P.Log, j } end
    if metier and metier ~= "" then
        segs[#segs + 1] = { " [" .. metier .. "]", couleurMetier(metier), P.Log, { metier=metier, joueur=j } }
    end
end

local function positionNom(texte, nom)
    if not nom or nom == "" then return end
    local pos = 1
    while true do
        local a, b = texte:find(nom, pos, true)
        if not a then return end
        local function lettre(i)
            local c = texte:sub(i, i)
            return c:match("[%w_%-]") or (c ~= "" and c:byte() >= 128)
        end
        if (a == 1 or not lettre(a-1)) and not lettre(b+1) then return a, b end
        pos = b+1
    end
end

function M.SegmentsLog(l)
    local segs = {}
    local auteur, cible = identite(l.asid, l.acteur), identite(l.csid, l.cible)
    if l.acteur and l.acteur ~= "" then
        ajouterNom(segs, l.acteur, LC.nom, l.ametier, l.asid, cible)
        segs[#segs + 1] = { " ", C.Texte, P.Log }
    end
    local base = l.type == "commande" and LC.commande or C.Texte
    local rp = l.cible and l.cible:match("^(.-) %(")
    local trouve = false
    for i, m in ipairs(string.Explode(" · ", l.texte or "", false)) do
        local coul = i == 1 and base or LC.detail
        if i > 1 then segs[#segs + 1] = { "  ·  ", LC.steam, P.Log } end
        local a, b = positionNom(m, l.cible)
        if not a and cible then a, b = positionNom(m, rp) end
        if a then
            colorer(segs, m:sub(1, a-1), coul, P.Log)
            ajouterNom(segs, l.cible, LC.cible, l.cmetier, l.csid, auteur)
            colorer(segs, m:sub(b+1), coul, P.Log)
            trouve = true
        else
            colorer(segs, m, coul, P.Log)
        end
    end
    if cible and not trouve and l.csid ~= l.asid then
        segs[#segs + 1] = { "  ·  Cible : ", LC.steam, P.Log }
        ajouterNom(segs, cible.nom, LC.cible, l.cmetier, l.csid, auteur)
    end
    return segs
end

-- mise en page : retour à la ligne par mots ; au-delà de maxLignes, « … »
function M.MiseEnPage(segs, maxW, maxLignes)
    local out, x, ligne = {}, 0, 1
    local hl = L.Log + S(3)
    for _, sg in ipairs(segs) do
        if x > 0 and sg[1]:match("^%s+$") then x = x + H.Largeur(sg[1], sg[3]) end
        for mot in string.gmatch(sg[1], "%s*%S+%s*") do
            surface.SetFont(sg[3])
            local w = surface.GetTextSize(mot)
            if x > 0 and x + w > maxW then
                if ligne >= maxLignes then
                    out[#out + 1] = { x, (ligne - 1) * hl, "…", LC.steam, P.Log }
                    return out, ligne
                end
                ligne, x = ligne + 1, 0
                mot = string.TrimLeft(mot)
                w = surface.GetTextSize(mot)
            end
            out[#out + 1] = { x, (ligne - 1) * hl, mot, sg[2], sg[3], sg[4], w }
            x = x + w
        end
    end
    return out, ligne
end

local function lienMetier(parent, x, y, largeur, lien)
    if x >= parent:GetWide() then return end
    local b = bouton(parent)
    b:SetPos(x, y)
    b:SetSize(min(largeur, parent:GetWide()-x), L.Log)
    b.DoClick = function()
        local menu = M.Menu(lien.metier, "job")
        local function filtrer(j)
            st.filtre, st.recherche = "", "métier:" .. lien.metier
            M.LogsDuJoueur(j and j.sid, j and j.nom)
        end
        if peut(A.logs) then
            menu:AddOption("Tous les logs de ce métier", function() filtrer(nil) end, "search")
            if lien.joueur then
                menu:AddOption("Ce joueur dans ce métier", function() filtrer(lien.joueur) end, "user")
            end
        end
        menu:AddOption("Copier le métier", function()
            SetClipboardText(lien.metier)
            H.Notifier("Métier copié.", 4, 2)
        end, "copy")
        menu:Open()
    end
    b.DoRightClick = b.DoClick
    return b
end

-- Un bouton par portion visible du nom, même après un retour à la ligne.
function M.LierLog(r, mise, ox, oy, l, categorie)
    local function copier()
        SetClipboardText(os.date("%d/%m/%Y %H:%M:%S", l.t) .. " [" .. categorie .. "] " .. l.acteur .. " " .. l.texte)
        H.Notifier("Ligne copiée.", 4, 2)
    end
    r:SetCursor("hand")
    r.OnMousePressed = function(_, touche)
        if touche == MOUSE_LEFT then return copier() end
        if touche ~= MOUSE_RIGHT then return end
        local menu = M.Menu("Événement", "notes")
        local function ajouter(role, sid, nom)
            local j = identite(sid, nom)
            if j then optionsJoueur(menu:AddSubMenu(role .. " · " .. j.nom, "user", j), j) end
        end
        ajouter("Auteur", l.asid, l.acteur)
        if l.csid ~= l.asid then ajouter("Cible", l.csid, l.cible) end
        interactions(menu, identite(l.asid, l.acteur), identite(l.csid, l.cible))
        menu:AddOption("Copier la ligne", copier, "copy")
        menu:Open()
    end
    local i = 1
    while i <= #mise do
        local m = mise[i]
        local j = m[6]
        i = i + 1
        if j then
            local largeur = m[7]
            while mise[i] and mise[i][6] == j and mise[i][2] == m[2] do
                largeur = largeur + mise[i][7]
                i = i + 1
            end
            local b
            if j.metier then
                b = lienMetier(r, ox + m[1], oy + m[2], largeur, j)
            else
                b = M.LienJoueur(r, ox + m[1], oy + m[2], largeur, L.Log, j.sid, j.nom, j.autre)
            end
            if b then
                b.Paint = function() end
                b.lpLienLog = j
            end
        end
    end
end

function M.DessinerLog(mise, ox, oy)
    local panneau = vgui.GetHoveredPanel()
    local lien = IsValid(panneau) and panneau.lpLienLog
    for _, m in ipairs(mise) do
        local couleur = m[4]
        if lien and m[6] == lien then couleur = H.Melange(couleur, C.Texte, 0.4) end
        H.Texte(m[3], m[5], ox + m[1], oy + m[2], couleur)
    end
end

---------------------------------------------------------------- page Logs
-- Respecter le délai serveur lors des changements rapides de joueur.
local requeteLogs, prochainLog = 0, 0
local function envoyerLogs()
    prochainLog = CurTime() + 0.6
    net.Start("LPMod.Logs")
        net.WriteUInt(requeteLogs, 16)
        net.WriteString(st.filtre)
        net.WriteString(st.autreLogs and ("avec:" .. st.autreLogs.sid) or LPCore.Couper(st.recherche, 64))
        net.WriteUInt(st.pageLogs, 16)
        net.WriteString(st.joueurLogs and st.joueurLogs.sid or "")
    net.SendToServer()
end

local function demanderLogs()
    requeteLogs = (requeteLogs + 1) % 65536
    timer.Remove("LPMod.DemandeLogs")
    local delai = prochainLog - CurTime()
    if delai <= 0 then envoyerLogs() else timer.Create("LPMod.DemandeLogs", delai, 1, envoyerLogs) end
end

-- 1.7.1 : n'afficher que les logs d'un joueur (depuis la fiche, le clic droit sur une ligne ou le bouton « Joueur »)
function M.LogsDuJoueur(sid, nom, autre)
    st.autreLogs = autre
    st.joueurLogs = (isstring(sid) and sid ~= "") and { sid = sid, nom = nom or util.SteamIDFrom64(sid) } or nil
    st.pageLogs, st.logs = 0, nil
    st.page = "logs"
    if IsValid(M.fond) then construire() else M.Ouvrir() end
end

local function pageLogs(zone)
    local zw, zh = zone:GetSize()
    local pad = S(26)
    -- filtres
    local types = { { "", "Tout" } }
    for _, t in ipairs(cfg.OrdreTypes) do
        if t ~= "staff" or peut(A.logs_staff) then types[#types + 1] = { t, cfg.Types[t][1] } end
    end
    local x, y = pad, S(16)
    for _, t in ipairs(types) do
        local bw = H.Largeur(t[2], P.Bouton) + S(22)
        if x + bw > zw - pad then x, y = pad, y + S(34) end
        local b = bouton(zone)
        b:SetPos(x, y)
        b:SetSize(bw, S(28))
        b.Paint = function(self, w, h)
            local actif = st.filtre == t[1]
            local c = t[1] ~= "" and cfg.Types[t[1]][2] or C.Bouton
            H.Boite(0, 0, w, h, h / 2, actif and c or (self:IsHovered() and C.Actif or C.Champ))
            H.Texte(t[2], P.Bouton, w / 2, (h - L.Bouton) / 2, (actif and t[1] == "") and C.BoutonTexte or C.Texte, 255, 1)
        end
        b.DoClick = function() st.filtre, st.pageLogs, st.logs = t[1], 0, nil demanderLogs() M.remplirLogs() end
        x = x + bw + S(6)
    end
    y = y + S(28) + S(12)

    local largeurChamp = st.joueurLogs and S(250) or S(360)
    local champ = champTexte(zone, largeurChamp, S(36), "Joueur, SteamID, métier ou texte…", nil)
    champ:SetPos(pad, y)
    champ.saisie:SetText(st.recherche)
    champ.saisie:SetUpdateOnType(false)
    champ.saisie.OnEnter = function(self) st.recherche, st.pageLogs, st.logs = string.Trim(self:GetValue() or ""), 0, nil demanderLogs() M.remplirLogs() end
    local function petitBouton(px, label, action)
        local b = bouton(zone)
        local bw = H.Largeur(label, P.Bouton) + S(26)
        b:SetPos(px, y + S(2)) b:SetSize(bw, S(32))
        b.Paint = function(self, w, h)
            H.Boite(0, 0, w, h, h / 2, self:IsHovered() and C.Actif or C.Champ)
            H.Texte(label, P.Bouton, w / 2, (h - L.Bouton) / 2, C.Texte, 255, 1)
        end
        b.DoClick = action
        return bw
    end
    local px = pad + largeurChamp + S(8)
    if st.autreLogs then
        champ:SetVisible(false)
        local jl, autre = st.joueurLogs, st.autreLogs
        local b = bouton(zone)
        b:SetPos(pad, y+S(2))
        b:SetSize(largeurChamp, S(32))
        local label = H.Couper("Avec · " .. autre.nom, P.Bouton, largeurChamp-S(48))
        b.Paint = function(self, w, h)
            H.Boite(0, 0, w, h, h/2, self:IsHovered() and C.ActifBord or C.Actif)
            H.Texte(label, P.Bouton, S(13), (h-L.Bouton)/2, C.Texte)
            H.Icone("cross", w-S(16), h/2, S(12), C.Texte)
        end
        lierBouton(b, autre, "Clic : retirer · clic droit : actions")
        b.DoClick = function() M.LogsDuJoueur(jl.sid, jl.nom) end
    else
        px = px + petitBouton(px, "Rechercher", function() champ.saisie:OnEnter() end) + S(6)
    end
    px = px + petitBouton(px, "Actualiser", function() st.logs = nil demanderLogs() M.remplirLogs() end) + S(6)
    -- 1.7.1 : filtre « un joueur »
    if st.joueurLogs then
        local jl = st.joueurLogs
        local label = H.Couper("Joueur · " .. jl.nom, P.Bouton, max(S(64), zw - pad - px - S(256)))
        local b = bouton(zone)
        local bw = H.Largeur(label, P.Bouton) + S(26) + S(22)
        b:SetPos(px, y + S(2)) b:SetSize(bw, S(32))
        lierBouton(b, identite(jl.sid, jl.nom), "Clic : retirer · clic droit : actions")
        b.Paint = function(self, w, h)
            H.Boite(0, 0, w, h, h / 2, self:IsHovered() and C.Ivoire or C.Accent)
            H.Texte(label, P.Bouton, S(13), (h - L.Bouton) / 2, C.AccentTexte)
            H.Icone("cross", w - S(16), h / 2, S(12), C.AccentTexte)
        end
        b.DoClick = function()
            local autre = st.autreLogs
            M.LogsDuJoueur(autre and autre.sid, autre and autre.nom)
        end
    else
        petitBouton(px, "Un joueur…", function()
            local menu = M.Menu("Choisir un joueur", "users")
            local l = M.JoueursVisibles()
            table.sort(l, function(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end)
            for _, j in ipairs(l) do
                local steam = j.SteamName and j:SteamName() or ""
                menu:AddOption(j:Nick() .. ((steam ~= "" and steam ~= j:Nick()) and (" (" .. steam .. ")") or ""), function()
                    if IsValid(j) then M.LogsDuJoueur(j:SteamID64(), j:Nick()) end
                end, "user")
            end
            if #l == 0 then menu:AddOption("Aucun joueur connecté") end
            menu:AddSpacer()
            menu:AddOption("Joueur hors ligne…", function()
                local ouvrirDialogue = LPHud and LPHud.DemanderTexte or Derma_StringRequest
                ouvrirDialogue("Logs du joueur", "SteamID ou SteamID64", "", function(valeur)
                    local sid = string.Trim(valeur):upper()
                    if sid:match("^STEAM_[01]:[01]:%d+$") then sid = util.SteamIDTo64(sid) end
                    if not identite(sid) then return H.Notifier("SteamID invalide.", 1) end
                    M.LogsDuJoueur(sid)
                end, nil, "Afficher", "Annuler")
            end, "search")
            menu:Open()
        end)
    end
    -- pagination (à droite)
    local pag = vgui.Create("DPanel", zone)
    pag:SetSize(S(200), S(36))
    pag:SetPos(zw - pad - S(200), y)
    pag.Paint = function(_, w, h) H.Texte("Page " .. (st.pageLogs + 1), P.Texte, w / 2, (h - L.Texte) / 2, C.TexteGris, 255, 1) end
    local function fleche(sens)
        local b = bouton(pag)
        b:SetSize(S(32), S(32)) b:SetPos(sens < 0 and 0 or S(200) - S(32), S(2))
        b.Paint = function(self, w, h)
            local actif = (sens < 0 and st.pageLogs > 0) or (sens > 0 and st.suivante)
            H.Boite(0, 0, w, h, h / 2, self:IsHovered() and actif and C.Actif or C.Champ)
            H.Icone(sens < 0 and "left" or "right", w / 2, h / 2, S(15), actif and C.Texte or C.TexteDoux)
        end
        b.DoClick = function()
            if sens < 0 and st.pageLogs > 0 then st.pageLogs = st.pageLogs - 1
            elseif sens > 0 and st.suivante then st.pageLogs = st.pageLogs + 1
            else return end
            st.logs = nil demanderLogs() M.remplirLogs()
        end
    end
    fleche(-1) fleche(1)
    y = y + S(36) + S(12)

    -- en-tête des colonnes
    local colT, colC, colL = S(12), S(150), S(262)
    local entete = vgui.Create("DPanel", zone)
    entete:SetPos(pad, y) entete:SetSize(zw - pad * 2, S(28))
    entete.Paint = function(_, w, h)
        H.Boite(0, 0, w, h, S(8), C.Carte)
        local ty = (h - L.Section) / 2
        H.Texte("Heure", P.Section, colT, ty, C.TexteGris)
        H.Texte("Catégorie", P.Section, colC, ty, C.TexteGris)
        H.Texte("Événement", P.Section, colL, ty, C.TexteGris)
        H.Texte("Nom ou métier · actions     Ligne · copier", P.Petit, w - S(12), (h - L.Petit) / 2, C.TexteDoux, 255, 2)
    end
    y = y + S(28) + S(6)

    local liste = vgui.Create("DScrollPanel", zone)
    liste:SetPos(pad, y)
    liste:SetSize(zw - pad * 2 + S(8), zh - y - S(14))
    defilement(liste)
    local lwid = liste:GetWide() - S(20)

    function M.remplirLogs()
        if not IsValid(liste) then return end
        liste:Clear()
        if not st.logs then
            local v = vgui.Create("DPanel", liste) v:SetSize(lwid, S(60))
            v.Paint = function(_, w) H.Texte("Chargement…", P.Texte, w / 2, S(24), C.TexteGris, 255, 1) end
            return
        end
        if #st.logs == 0 then
            local v = vgui.Create("DPanel", liste) v:SetSize(lwid, S(60))
            v.Paint = function(_, w) H.Texte("Aucun log ne correspond.", P.Texte, w / 2, S(24), C.TexteGris, 255, 1) end
            return
        end
        local yy = 0
        for i, l in ipairs(st.logs) do
            local t = cfg.Types[l.type] or { l.type, C.TexteGris }
            local mise, n = M.MiseEnPage(M.SegmentsLog(l), lwid - colL - S(44), 4)
            local texteH = n * (L.Log + S(3)) - S(3)
            local hh = max(S(38), texteH + S(18))
            local oy = floor((hh - texteH) / 2)
            local date, heure = os.date("%d/%m", l.t), os.date("%H:%M:%S", l.t)
            local bw = H.Largeur(t[1], P.Badge) + S(28)
            local r = vgui.Create("DPanel", liste)
            r:SetPos(0, yy)
            r:SetSize(lwid, hh)
            r.Paint = function(self, w, h)
                local survol = vgui.GetHoveredPanel()
                if survol == self or (IsValid(survol) and survol:GetParent() == self) then H.Boite(0, 0, w, h, S(8), C.Survol)
                elseif i % 2 == 0 then H.Boite(0, 0, w, h, S(8), C.Carte) end
                local cy = oy + L.Log / 2
                H.Texte(date, P.Petit, colT, cy-L.Petit/2, C.TexteDoux)
                H.Texte(heure, P.Log, colT+S(46), cy-L.Log/2, C.Texte)
                H.Boite(colC, cy-S(11), bw, S(22), S(8), t[2], 36)
                H.Rond(colC+S(10), cy, S(3), t[2])
                H.Texte(t[1], P.Badge, colC+S(18), cy-L.Badge/2, C.Texte)
                M.DessinerLog(mise, colL, oy)
            end
            M.LierLog(r, mise, colL, oy, l, t[1])
            local actions = bouton(r)
            actions:SetSize(S(30), S(28))
            actions:SetPos(lwid-S(35), (hh-S(28))/2)
            actions.Paint = function(self, w, h)
                local survol = self:IsHovered()
                if survol then H.Boite(0, 0, w, h, S(8), C.Actif) end
                for d = -1, 1 do H.Rond(w/2+d*S(6), h/2, S(1.5), survol and C.Texte or C.TexteGris) end
            end
            actions.DoClick = function() r:OnMousePressed(MOUSE_RIGHT) end
            actions.DoRightClick = actions.DoClick
            yy = yy + hh + S(2)
        end
    end
    M.remplirLogs()
    if not st.logs then demanderLogs() end
end

construire = function()
    local zone = M.zone
    if not IsValid(zone) then return end
    zone:Clear()
    zone.Think = nil
    zone.Paint = nil
    M.afficherAbsents = nil
    M.remplirListe, M.remplirLogs, M.reconstruireFiche = nil, nil, nil
    for _, pe in ipairs(M.PagesExtra or {}) do
        if pe.id == st.page then
            if peut(pe.acces) then pe.construire(zone) return end
            st.page = "joueurs"
        end
    end
    if st.page == "logs" then pageLogs(zone) else pageJoueurs(zone) end
end

---------------------------------------------------------------- réseau
net.Receive("LPMod.Ouvrir", function() M.Ouvrir() end)

local function lireLog()
    return { t = net.ReadUInt(32), type = net.ReadString(), acteur = net.ReadString(), asid = net.ReadString(),
        ametier = net.ReadString(), cible = net.ReadString(), csid = net.ReadString(), cmetier = net.ReadString(), texte = net.ReadString() }
end

net.Receive("LPMod.IP", function()
    local fi = st.fiche
    if not IsValid(M.fond) or LocalPlayer():GetUserGroup() ~= "superadmin"
        or not fi or net.ReadString() ~= fi.steamid64 then return end
    local page = net.ReadUInt(16)
    if page > 0 and not fi.ips then return end
    local data = { page = page, ip = net.ReadString(), debut = net.ReadUInt(32),
        disponible = net.ReadBool(), suite = net.ReadBool(), lignes = {} }
    for i = 1, net.ReadUInt(3) do
        data.lignes[i] = { ip = net.ReadString(), t = net.ReadUInt(32) }
    end
    if page == 0 and st.absent then data.ip, data.debut = "", 0 end
    if page > 0 then
        if not data.disponible then H.Notifier("Historique indisponible. Réessaie.", 1) return end
        data.ip, data.debut = fi.ips.ip, fi.ips.debut
    else
        local premiere = data.lignes[1]
        -- La carte reprend une seule session, même si plusieurs ont la même IP.
        if premiere and (st.absent or (premiere.ip == data.ip and premiere.t == data.debut)) then
            data.ip, data.debut = premiere.ip, premiere.t
            table.remove(data.lignes, 1)
        end
    end
    fi.ips = data
    if not M.reconstruireFiche then return end
    local scroll = IsValid(M.ficheScroll) and M.ficheScroll:GetVBar():GetScroll() or 0
    M.reconstruireFiche()
    local f = M.ficheScroll
    timer.Simple(0, function() if IsValid(f) then f:GetVBar():SetScroll(scroll) end end)
end)

net.Receive("LPMod.Fiche", function()
    local p = net.ReadEntity()
    local fi = { steamid = net.ReadString(), steamid64 = net.ReadString(), nomSteam = net.ReadString(), argent = net.ReadDouble(), banque = net.ReadDouble(), persos = {}, logs = {} }
    for _ = 1, net.ReadUInt(4) do
        fi.persos[#fi.persos + 1] = { id = net.ReadUInt(32), nom = net.ReadString(), argent = net.ReadDouble(), actif = net.ReadBool(), banque = net.ReadDouble() }
    end
    for _ = 1, net.ReadUInt(6) do
        fi.logs[#fi.logs + 1] = lireLog()
    end
    fi.versionBan = net.ReadString()
    if st.absent then
        if (IsValid(p) and p:IsPlayer()) or fi.steamid64 ~= st.absent.sid then return end
    elseif not IsValid(p) or p ~= st.choisi then return end
    st.fiche = fi
    if M.reconstruireFiche then M.reconstruireFiche() end
end)

net.Receive("LPMod.Logs", function()
    if net.ReadUInt(16) ~= requeteLogs then return end
    local page = net.ReadUInt(16)
    st.suivante = net.ReadBool()
    local rows = {}
    for _ = 1, net.ReadUInt(8) do
        rows[#rows + 1] = lireLog()
    end
    if page ~= st.pageLogs then return end
    st.logs = rows
    if M.remplirLogs then M.remplirLogs() end
end)

net.Receive("LPMod.Resultat", function()
    local ok, msg = net.ReadBool(), net.ReadString()
    H.Notifier(msg, ok and 4 or 1, 4)
    if ok and st.absent then
        net.Start("LPMod.FicheAbsente") net.WriteString(st.absent.sid) net.SendToServer()
        if LPMod.Casier and peut(A.casier) then LPMod.Casier.Demander(st.absent.sid, true) end
    end
    -- rafraîchit la fiche (gel, métier…)
    if ok and IsValid(st.choisi) and M.reconstruireFiche then demanderFiche(st.choisi) M.reconstruireFiche() end
end)

---------------------------------------------------------------- touche F6 et commande
concommand.Add("lp_moderation", function() if IsValid(M.fond) then M.Fermer() else M.Ouvrir() end end)
local enfoncee = false
hook.Add("Think", "LPMod.Touche", function()
    local bas = input.IsKeyDown(cfg.Touche or KEY_F6) and not gui.IsGameUIVisible() and vgui.GetKeyboardFocus() == nil
    if bas and not enfoncee then
        if IsValid(M.fond) then M.Fermer() elseif peut(A.panel) then M.Ouvrir() end
    end
    enfoncee = bas
end)


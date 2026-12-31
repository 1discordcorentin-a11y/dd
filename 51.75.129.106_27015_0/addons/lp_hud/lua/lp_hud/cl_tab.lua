-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_tab.lua
--[[-------------------------------------------------------------------------
    LP HUD : tableau des joueurs (TAB) — v2
    - Maintenir TAB : ouvert ; relâcher : fermé.
    - Cliquer dans le tableau (joueur, recherche, colonne, épingle) l'épingle : il reste ouvert
      jusqu'à Échap, un nouvel appui sur TAB, l'épingle ou un clic à l'extérieur.
    - Une ligne par joueur : bande à la couleur du métier, avatar, nom (lp_reconnaissance),
      métier, grade, temps de jeu, éliminations / morts, ping. À gauche : étoile (toi) ou robot (bot).
      À droite : micro (couper / réactiver la voix de ce joueur, chez toi seulement).
    - Clic sur un joueur : sa fiche (portrait 3D, SteamID, actions, notes privées).
      Les actions viennent du hook LPHud_TabOptions (le staff y ajoute les siennes, lp_moderation).
    - Clic sur un titre de colonne : tri (mémorisé, lp_hud_tab_tri).
    Notes privées : enregistrées sur le PC de celui qui écrit (data/lp_hud/notes.json), jamais envoyées.
    3.4.0 (29/12) : Config.Tab.MasquerMetiers → un joueur ne voit plus le métier des AUTRES (colonne Métier retirée,
      bande de couleur neutre, plus de tri ni de recherche par métier, pas de portrait 3D des autres : la tenue
      trahirait le métier). Il garde sa propre fiche complète. Le staff voit tout, comme avant.
      À la place : pastilles d'effectifs dans le titre (Config.Tab.Effectifs : « Police 4 », « Pompiers 2 »).
      C'est un masquage d'affichage : le jeu envoie toujours le métier de chacun à tous les joueurs.
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local C   = cfg.Couleurs
local CT  = cfg.Tab or {}
local S   = H.S
local floor, max, min, ceil = math.floor, math.max, math.min, math.ceil

H.Tab = H.Tab or {}
local T = H.Tab

local P, L = {}, {}
local function polices()
    P.Logo    = H.Police("TabLogo", 800, 12)
    P.Titre   = H.Police("TabTitre", 800, 26)
    P.Compte  = H.Police("TabCompte", 700, 13)
    P.Col     = H.Police("TabCol", 700, 12)
    P.Nom     = H.Police("TabNom", 700, 14)
    P.Cellule = H.Police("TabCellule", 600, 13)
    P.Petit   = H.Police("TabPetit", 600, 12)
    P.Label   = H.Police("TabLabel", 700, 10)
    P.Valeur  = H.Police("TabValeur", 700, 15)
    P.Grand   = H.Police("TabGrand", 800, 18)
    P.Bouton  = H.Police("TabBouton", 700, 13)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPHud.Tab", function() polices() if IsValid(T.fond) then T.Fermer() end end)

local cvTri = CreateClientConVar("lp_hud_tab_tri", CT.TrierPar or "job", true, false, "Tri du tableau des joueurs : job, name, rank, time")
local st = { epingle = false, requete = "", ouvert = nil, tri = nil }

---------------------------------------------------------------- aides
local GROUPES_STAFF = (cfg.MenuC and cfg.MenuC.AppelAdmin and cfg.MenuC.AppelAdmin.Groupes) or {}
local function estStaff(p) return IsValid(p) and (p:IsAdmin() or GROUPES_STAFF[p:GetUserGroup()] == true) end

-- 3.4.0 : métier des autres joueurs caché pour les joueurs ; le staff voit tout, et chacun voit le sien
local function metiersCaches() return CT.MasquerMetiers == true and not estStaff(LocalPlayer()) end
local function metierVisible(p) return p == LocalPlayer() or not metiersCaches() end

-- 3.4.0 : effectifs des services affichés dans le titre (Config.Tab.Effectifs), sans dire qui.
-- Comptés chez le joueur à partir des métiers que le jeu lui envoie déjà : aucun message réseau.
local function compterEffectifs()
    local r = {}
    for i, e in ipairs(CT.Effectifs or {}) do
        local cats = {}
        for _, c in ipairs(e[2] or {}) do cats[c] = true end
        r[i] = { nom = tostring(e[1]), cats = cats, n = 0 }
    end
    if #r > 0 then
        for _, p in ipairs(H.JoueursVisibles()) do
            local job = RPExtraTeams and RPExtraTeams[p:Team()]
            if job then
                -- une entrée compte une catégorie de métiers ou un métier par son nom
                for _, e in ipairs(r) do
                    if (job.category and e.cats[job.category]) or (job.name and e.cats[job.name]) then e.n = e.n + 1 end
                end
            end
        end
    end
    T.compteurs = r
    return r
end

local function grade(p)
    local g = p:GetUserGroup()
    -- 2.2.2 : mêmes grades que le chat (staff, sinon VIP / VIP+ : Config.Chat)
    local gs = H.Chat and H.Chat.GradeStaff and H.Chat.GradeStaff(p)
    return gs or (CT.Grades or {})[g] or (cfg.F4.Groupes or {})[g] or g
end
-- 2.2.2 : couleur du grade (Config.Chat), sinon couleur d'avant
local function couleurGrade(p)
    -- 2.3.0 : appel direct (« a and f() » ne garde que la 1re valeur : la couleur était perdue → orange)
    local c
    if H.Chat and H.Chat.GradeStaff then local _, cc = H.Chat.GradeStaff(p) c = cc end
    return c or (estStaff(p) and C.Faim or C.TexteGris)
end

local function nomMetier(p) return tostring(H.DV(p, "job", team.GetName(p:Team())) or "") end

-- couleur du métier, éclaircie si elle est trop sombre pour être lue sur le fond bleu nuit
local lisibles = {}
local function couleurMetier(p)
    if not metierVisible(p) then return C.Separateur, C.TexteGris end      -- 3.4.0 : bande neutre
    -- 2.2.2 : couleur de la catégorie (Config.Chat.CouleursNoms, comme le chat), sinon couleur du métier
    local cat = H.Chat and H.Chat.CouleurCategorie and H.Chat.CouleurCategorie(p)
    local c = cat and Color(cat[1], cat[2], cat[3]) or team.GetColor(p:Team()) or color_white
    local e = lisibles[p:Team()]
    if e and e.r == c.r and e.g == c.g and e.b == c.b then return e.brute, e.texte end
    local brute = { c.r, c.g, c.b }
    local lum = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b
    local texte = brute
    if lum < 110 then texte = H.Melange(brute, C.Texte, math.Clamp((110 - lum) / (242 - lum) + 0.15, 0, 1)) end
    lisibles[p:Team()] = { r = c.r, g = c.g, b = c.b, brute = brute, texte = texte }
    return brute, texte
end

---------------------------------------------------------------- notes privées (fichier local)
local FICHIER = "lp_hud/notes.json"
local notes
local function chargerNotes()
    if notes then return notes end
    notes = {}
    local brut = file.Read(FICHIER, "DATA")
    local t = brut and util.JSONToTable(brut)
    if istable(t) then
        for k, v in pairs(t) do if isstring(k) and isstring(v) then notes[k] = v end end
    end
    return notes
end
local function ecrireNotes()
    timer.Remove("LPHud.TabNotes")
    if not notes then return end
    if not file.IsDir("lp_hud", "DATA") then file.CreateDir("lp_hud") end
    file.Write(FICHIER, util.TableToJSON(notes))
end
-- clé préfixée : util.JSONToTable transforme les clés purement numériques en nombres
local function cleNotes(p)
    if not IsValid(p) or p:IsBot() then return nil end
    local sid = p:SteamID64()
    if not sid or sid == "" or sid == "0" then return nil end
    return "s" .. sid
end
local function notesPermises()
    if CT.Notes == "tous" then return true end
    if CT.Notes == "staff" then return estStaff(LocalPlayer()) end
    return false
end

---------------------------------------------------------------- géométrie
-- [icône] [barre : bande · avatar · nom · métier · grade · temps · | tués · morts · ping ] [micro]
local G = {}
local function geometrie(W)
    G.gauche = S(30)
    G.droite = S(42)
    G.barreW = W - G.gauche - G.droite
    G.ligneH = S(44)
    G.nom    = S(14) + S(32) + S(12)
    G.metier = floor(G.barreW * 0.40)
    G.grade  = floor(G.barreW * 0.56)
    G.temps  = floor(G.barreW * 0.70)
    G.finNom = G.metier
    G.colW   = (G.grade - G.metier) - S(16)
    -- 3.4.0 : sans colonne Métier, Grade et Temps de jeu se rapprochent du nom
    G.sansMetier = metiersCaches()
    if G.sansMetier then
        G.grade = floor(G.barreW * 0.48)
        G.temps = floor(G.barreW * 0.64)
    end
    G.stats  = G.barreW - S(232)
end

---------------------------------------------------------------- ouverture / fermeture
function T.EstOuvert() return IsValid(T.fond) end

function T.Fermer()
    if timer.Exists("LPHud.TabNotes") then ecrireNotes() end
    if IsValid(T.fond) then T.fond:Remove() end
    T.fond, T.notesSaisie, st.epingle, st.ouvert = nil, nil, false, nil
end

local function epingler()
    if st.epingle or not IsValid(T.fond) then return end
    st.epingle = true
    T.fond:SetKeyboardInputEnabled(true)
end

local function desepingler()
    if not st.epingle or not IsValid(T.fond) then return end
    st.epingle = false
    T.fond:SetKeyboardInputEnabled(false)
    if not input.IsButtonDown(input.GetKeyCode(input.LookupBinding("+showscores") or "TAB") or KEY_TAB) then T.Fermer() end
end

local TRIS = { job = true, name = true, rank = true, time = true }
local function triActuel()
    local t = st.tri or cvTri:GetString()
    t = TRIS[t] and t or "job"
    if t == "job" and metiersCaches() then t = "name" end      -- 3.4.0 : regrouper par métier le trahirait
    return t
end

local construireListe, triJoueurs

function T.Ouvrir()
    if IsValid(T.fond) then return end
    st.requete, st.epingle, st.ouvert = "", false, nil
    local W = min(S(CT.Largeur or 1500), ScrW() - S(80))
    local Ht = min(S(860), ScrH() - S(60))
    local Wl = W - S(12)                       -- largeur des lignes (barre de défilement à droite)
    geometrie(Wl)
    local titreH, enteteH = S(74), S(46)

    local fond = vgui.Create("EditablePanel")
    fond:SetSize(ScrW(), ScrH())
    fond:SetAlpha(0)
    fond:AlphaTo(255, 0.12, 0)
    fond:MakePopup()
    fond:SetKeyboardInputEnabled(false)       -- TAB relâché reste détecté par le jeu
    fond.Paint = function(_, w, h) surface.SetDrawColor(6, 7, 9, 175) surface.DrawRect(0, 0, w, h) end
    fond.OnMousePressed = function() T.Fermer() end
    fond.Think = function()
        if st.epingle and input.IsKeyDown(KEY_ESCAPE) then
            if gui.IsGameUIVisible() then gui.HideGameUI() end
            T.Fermer()
        end
    end
    T.fond = fond

    local cadre = vgui.Create("EditablePanel", fond)
    cadre:SetSize(W, Ht)
    cadre:Center()
    cadre.OnMousePressed = function() epingler() end
    -- liste refaite seulement si des joueurs arrivent, partent ou changent d'ordre (pas pendant la saisie d'une note)
    cadre.Think = function(self)
        if (self.prochain or 0) > RealTime() then return end
        self.prochain = RealTime() + 2
        if IsValid(T.notesSaisie) and T.notesSaisie:HasFocus() then return end
        compterEffectifs()
        local sig = {}
        for _, p in ipairs(triJoueurs()) do sig[#sig + 1] = p:UserID() end
        if table.concat(sig, ",") ~= st.signature or (st.ouvert and not IsValid(st.ouvert)) then construireListe() end
    end
    cadre.Paint = function(_, w, h)
        -- titre : LIBERTY PARIS / Joueurs en ligne [● 13 / 64]
        local a, b = cfg.F4.LogoA or "LIBERTY", cfg.F4.LogoB or "PARIS"
        local la = H.Largeur(a .. " ", P.Logo)
        local lt = la + H.Largeur(b, P.Logo)
        H.Texte(a, P.Logo, w / 2 - lt / 2, S(4), C.Texte)
        H.Texte(b, P.Logo, w / 2 - lt / 2 + la, S(4), C.TexteDoux)
        local titre = "Joueurs en ligne"
        local n = (T.effectif or 0) .. " / " .. game.MaxPlayers()
        local tw = H.Largeur(titre, P.Titre)
        local nw = S(12) + S(6) + S(8) + H.Largeur(n, P.Compte) + S(12)
        -- 3.4.0 : pastilles d'effectifs (« Police 4 ») à la suite du nombre de joueurs
        local pastilles, lp = {}, 0
        for i, e in ipairs(T.compteurs or {}) do
            local lib = e.nom .. " "
            local wl, wn = H.Largeur(lib, P.Compte), H.Largeur(tostring(e.n), P.Compte)
            pastilles[i] = { lib, tostring(e.n), wl, S(12) + wl + wn + S(12), e.n }
            lp = lp + S(8) + pastilles[i][4]
        end
        local x0 = w / 2 - (tw + S(14) + nw + lp) / 2
        local ty = S(4) + L.Logo + S(4)
        H.Texte(titre, P.Titre, x0, ty, C.Texte)
        local ph = L.Compte + S(10)
        local px, py = x0 + tw + S(14), ty + (L.Titre - ph) / 2
        H.Boite(px, py, nw, ph, ph / 2, C.Champ)
        H.Rond(px + S(12) + S(3), py + ph / 2, S(3), C.Vert)
        H.Texte(n, P.Compte, px + S(12) + S(6) + S(8), py + S(5), C.Texte)
        local qx = px + nw
        for _, q in ipairs(pastilles) do
            qx = qx + S(8)
            H.Boite(qx, py, q[4], ph, ph / 2, C.Champ)
            H.Texte(q[1], P.Compte, qx + S(12), py + S(5), C.TexteGris)
            H.Texte(q[2], P.Compte, qx + S(12) + q[3], py + S(5), q[5] > 0 and C.Texte or C.TexteDoux)
            qx = qx + q[4]
        end
        H.Texte("Clic sur un joueur : sa fiche   ·   Clic sur une colonne : trier   ·   Échap : fermer",
            P.Petit, w / 2, h - L.Petit, C.TexteDoux, 255, 1)
    end

    -- en-tête : titres de colonnes (cliquables pour trier) + recherche
    local entete = vgui.Create("DPanel", cadre)
    entete:SetPos(G.gauche, titreH)
    entete:SetSize(G.barreW, enteteH)
    entete.Paint = function(_, w, h) H.Boite(0, 0, w, h, S(10), C.Fond) end
    entete.OnMousePressed = function() epingler() end

    local function colonne(texte, cle, x, centre)
        local tw = H.Largeur(texte, P.Col)
        local b = vgui.Create("DButton", entete)
        b:SetText("")
        b:SetSize(tw + S(18), enteteH)
        b:SetPos(centre and floor(x - tw / 2) or x, 0)
        b.Paint = function(self, _, h)
            local actif = triActuel() == cle
            local c = actif and C.Texte or (self:IsHovered() and C.TexteGris or C.TexteDoux)
            H.Texte(texte, P.Col, 0, (h - L.Col) / 2, c)
            if actif then H.Icone(cle == "time" and "chevronbas" or "chevronhaut", tw + S(9), h / 2, S(12), C.Faim) end
        end
        b.DoClick = function()
            epingler()
            st.tri = cle
            RunConsoleCommand("lp_hud_tab_tri", cle)
            construireListe()
        end
    end
    colonne("Nom", "name", G.nom)
    if not G.sansMetier then colonne("Métier", "job", G.metier, true) end
    colonne("Grade", "rank", G.grade, true)
    colonne("Temps de jeu", "time", G.temps, true)

    local hb = enteteH - S(12)
    local rw = G.barreW - G.stats - S(6)
    local champ = vgui.Create("DPanel", entete)
    champ:SetSize(rw, hb)
    champ:SetPos(G.stats, S(6))
    local saisie = vgui.Create("DTextEntry", champ)
    saisie:SetPos(S(34), S(3))
    saisie:SetSize(rw - S(44), hb - S(6))
    saisie:SetFont(P.Petit)
    saisie:SetDrawLanguageID(false)
    saisie:SetUpdateOnType(true)
    local cT, cS = Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(49, 67, 97)
    saisie.Paint = function(self) self:DrawTextEntryText(cT, cS, cT) end
    saisie.OnGetFocus = function() epingler() end
    saisie.OnValueChange = function(_, v) st.requete = string.lower(string.sub(v or "", 1, 32)) construireListe() end
    champ.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(8), C.Champ, saisie:HasFocus() and C.Or or C.Bord)
        H.Icone("search", S(18), h / 2, S(14), C.TexteDoux)
        if saisie:GetValue() == "" and not saisie:HasFocus() then H.Texte(G.sansMetier and "Rechercher un nom…" or "Rechercher un nom, un métier…", P.Petit, S(34), (h - L.Petit) / 2, C.TexteDoux) end
    end
    champ.OnMousePressed = function() epingler() saisie:RequestFocus() end

    -- épingle (garder ouvert)
    local tp = S(34)
    local pin = vgui.Create("DButton", cadre)
    pin:SetText("")
    pin:SetSize(tp, tp)
    pin:SetPos(G.gauche + G.barreW + S(6), titreH + (enteteH - tp) / 2)
    pin:SetTooltip("Garder le tableau ouvert")
    pin.Paint = function(self, w, h)
        H.Boite(0, 0, w, h, S(8), st.epingle and C.Actif or (self:IsHovered() and C.Survol or C.Fond))
        H.Icone("pin", w / 2, h / 2, S(15), st.epingle and C.Faim or C.TexteGris)
    end
    pin.DoClick = function() if st.epingle then desepingler() else epingler() end end

    local haut = titreH + enteteH + S(8)
    local pied = L.Petit + S(14)
    local scroll = vgui.Create("DScrollPanel", cadre)
    scroll:SetPos(0, haut)
    scroll:SetSize(W, Ht - haut - pied)
    -- la hauteur suit le nombre de lignes (au plus Ht), voir construireListe
    T.cadre, T.haut, T.pied, T.HtMax = cadre, haut, pied, Ht
    local vb = scroll:GetVBar()
    vb:SetWide(S(8))
    vb:SetHideButtons(true)
    vb.Paint = function() end
    vb.btnGrip.Paint = H.Poignee
    T.scroll, T.listeW = scroll, Wl
    compterEffectifs()
    construireListe()
end

---------------------------------------------------------------- tri / filtre
triJoueurs = function()
    local liste, cle = {}, {}
    local req = st.requete
    local effectif = 0
    local caches = metiersCaches()
    for _, p in ipairs(H.JoueursVisibles()) do
        effectif = effectif + 1
        local nom = H.NomVisible(p)
        -- 3.4.0 : la recherche par métier ne doit pas servir à retrouver qui fait quoi
        if req == "" or string.find(string.lower(nom), req, 1, true) or (not caches and string.find(string.lower(nomMetier(p)), req, 1, true)) then
            liste[#liste + 1] = p
            cle[p] = { nom = string.lower(nom), team = p:Team(), staff = estStaff(p) and 0 or 1,
                       grade = string.lower(grade(p)), minutes = floor(H.TempsJeu(p) / 60) }
        end
    end
    T.effectif = effectif
    local tri = triActuel()
    table.sort(liste, function(a, b)
        local A, B = cle[a], cle[b]
        if tri == "job" and not caches and A.team ~= B.team then return A.team < B.team end
        if tri == "rank" then
            if A.staff ~= B.staff then return A.staff < B.staff end
            if A.grade ~= B.grade then return A.grade < B.grade end
        end
        if tri == "time" and A.minutes ~= B.minutes then return A.minutes > B.minutes end
        if A.nom ~= B.nom then return A.nom < B.nom end
        return a:UserID() < b:UserID()
    end)
    return liste
end

---------------------------------------------------------------- fiche d'un joueur
local function options(p)
    local opts = {}
    if not p:IsBot() then
        opts[#opts + 1] = { "Profil Steam", "user", function() p:ShowProfile() end }
        opts[#opts + 1] = { "Copier le SteamID", "copy", function() SetClipboardText(p:SteamID()) H.Notifier("SteamID copié : " .. p:SteamID(), 4, 2.5) end }
    end
    -- options ajoutées par d'autres addons (ex. actions du staff) :
    -- hook.Add("LPHud_TabOptions", id, function(joueur, opts) opts[#opts + 1] = { "Libellé", "icone", fn, danger } end)
    -- Les options de modération ajoutent staff = true dans leur table.
    hook.Run("LPHud_TabOptions", p, opts)
    return opts
end

-- portrait 3D (buste), tenue du joueur recopiée : skin, groupes de corps, sous-matériaux, couleur
local function portrait(parent, p, x, y, w, h)
    local mp = vgui.Create("DModelPanel", parent)
    mp:SetPos(x, y)
    mp:SetSize(w, h)
    mp:SetFOV(24)
    mp:SetModel(p:GetModel())
    mp.lacet = 18
    mp.LayoutEntity = function(self, ent)
        if self.glisse then
            local mx = gui.MousePos()
            self.lacet = self.lacet + (mx - (self.dernierX or mx)) * 0.6
            self.dernierX = mx
            if not input.IsMouseDown(MOUSE_LEFT) then self.glisse = false end
        end
        ent:SetAngles(Angle(0, self.lacet, 0))
        self:RunAnimation()
    end
    mp.OnMousePressed = function(self, code)
        epingler()
        if code == MOUSE_LEFT then self.glisse = true self.dernierX = gui.MousePos() end
    end
    local ent = mp.Entity
    if not IsValid(ent) then return mp end
    ent:SetSkin(p:GetSkin())
    for _, bg in ipairs(p:GetBodyGroups() or {}) do ent:SetBodygroup(bg.id, p:GetBodygroup(bg.id)) end
    for i = 0, #(p:GetMaterials() or {}) - 1 do
        local m = p:GetSubMaterial(i)
        if m and m ~= "" then ent:SetSubMaterial(i, m) end
    end
    local couleur = p:GetPlayerColor()
    ent.GetPlayerColor = function() return couleur end
    local seq = ent:LookupSequence("idle_all_01")
    if seq and seq > 0 then ent:ResetSequence(seq) end
    local mn, mx = ent:GetModelBounds()
    local hauteur = max(40, mx.z - mn.z)
    local centre = Vector(0, 0, mn.z + hauteur * 0.79)
    local fovV = math.rad(mp:GetFOV()) * min(1, h / max(1, w))
    local dist = (hauteur * 0.46 * 0.5) / math.tan(fovV / 2)
    mp:SetLookAt(centre)
    mp:SetCamPos(centre + Vector(dist, 0, 0))
    return mp
end

local function construireDetail(rang, p, y0)
    local rp, staff = H.SeparerActions(options(p))
    local ongletsH = #staff > 0 and S(38) or 0
    local nombre = max(#rp, #staff)
    local cle = notesPermises() and cleNotes(p)
    local bw0 = G.barreW
    local pad = S(14)
    local portraitW = S(124)
    local infoX = pad + portraitW + S(20)
    local notesW = cle and S(290) or 0
    local droite = bw0 - pad - (cle and (notesW + S(14)) or 0)   -- bord droit de la grille d'actions
    local gap, bh = S(6), S(34)
    local place = droite - infoX - S(250)
    local cols = nombre > 8 and 3 or 2
    local bw = min(S(170), floor((place - (cols - 1) * gap) / cols))
    if cols == 3 and bw < S(120) then cols = 2 bw = min(S(170), floor((place - gap) / 2)) end
    local rangs = max(1, ceil(nombre / cols))
    local h = max(S(168), pad * 2 + ongletsH + rangs * bh + (rangs - 1) * gap)
    local gridX = droite - (cols * bw + (cols - 1) * gap)

    local det = vgui.Create("DPanel", rang)
    det:SetPos(G.gauche, y0)
    det:SetSize(bw0, h)
    det.OnMousePressed = function() epingler() end
    local nom = H.NomVisible(p)
    local sid = p:IsBot() and "Bot" or p:SteamID()
    local sid64 = p:IsBot() and "—" or (p:SteamID64() or "—")
    local libX = infoX
    local yNom = pad + S(2)
    local yJob = yNom + L.Grand + S(2)
    local ySid = yJob + L.Petit + S(14)
    local ySid64 = ySid + L.Label + S(1) + L.Valeur + S(8)
    det.Paint = function(_, w, hh)
        if not IsValid(p) then return end
        local brute, texte = couleurMetier(p)
        H.Boite(0, 0, w, hh, S(10), C.Fond)
        H.Masque(0, 0, w, hh, S(10))
        H.Rect(0, 0, S(4), hh, brute)
        H.FinMasque()
        if H.Apercu then H.Apercu(pad, pad, portraitW, hh - pad * 2, S(10), brute)
        else H.Boite(pad, pad, portraitW, hh - pad * 2, S(10), C.Apercu) end
        local infoW = gridX - libX - S(16)
        H.Texte(H.Couper(nom, P.Grand, infoW), P.Grand, libX, yNom, C.Texte)
        if metierVisible(p) then
            H.Rond(libX + S(3), yJob + L.Petit / 2, S(3), brute)
            H.Texte(H.Couper(nomMetier(p), P.Petit, infoW - S(14)), P.Petit, libX + S(13), yJob, texte)
        end
        H.Texte("STEAMID", P.Label, libX, ySid, C.TexteDoux)
        H.Texte("STEAMID 64", P.Label, libX, ySid64, C.TexteDoux)
        if cle then
            local nx = w - pad - notesW
            H.Boite(nx, pad, notesW, hh - pad * 2, S(10), C.Carte)
            H.Icone("notes", nx + S(22), pad + S(20), S(14), C.TexteGris)
            H.Texte(CT.Notes == "staff" and "Notes privées · STAFF" or "Notes privées", P.Bouton, nx + S(36), pad + S(20) - L.Bouton / 2, CT.Notes == "staff" and H.VioletStaff or C.Texte)
            H.Texte("Visibles uniquement par toi", P.Label, nx + S(36), pad + S(20) + L.Bouton / 2 + S(1), C.TexteDoux)
        end
    end

    -- SteamID : clic = copier
    local function valeur(texte, y, copie)
        local b = vgui.Create("DButton", det)
        b:SetText("")
        b:SetPos(libX, y + L.Label + S(1))
        b:SetSize(max(S(40), gridX - libX - S(16)), L.Valeur)
        b.Paint = function(self, w, hh)
            local tw = H.Texte(H.Couper(texte, P.Valeur, w - S(22)), P.Valeur, 0, 0, C.Texte)
            if copie and self:IsHovered() then H.Icone("copy", tw + S(12), hh / 2, S(12), C.TexteGris) end
        end
        if copie then
            b:SetTooltip("Copier")
            b.DoClick = function() epingler() SetClipboardText(texte) H.Notifier("Copié : " .. texte, 4, 2) end
        else
            b:SetCursor("arrow")
        end
    end
    valeur(sid, ySid, not p:IsBot())
    valeur(sid64, ySid64, not p:IsBot())

    -- 3.4.0 : pas de portrait 3D d'un autre joueur quand les métiers sont cachés (sa tenue le trahirait)
    if metierVisible(p) then portrait(det, p, pad, pad, portraitW, h - pad * 2) end

    -- actions (2 ou 3 colonnes)
    local largeur = droite - gridX
    local function creerGrille(opts)
        local grille = vgui.Create("EditablePanel", det)
        grille:SetPos(gridX, pad + ongletsH)
        grille:SetSize(largeur, h - pad * 2 - ongletsH)
        for i, o in ipairs(opts) do
            local c = (i - 1) % cols
            local r = floor((i - 1) / cols)
            local b = vgui.Create("DButton", grille)
            b:SetText("")
            b:SetPos(c * (bw + gap), r * (bh + gap))
            b:SetSize(bw, bh)
            b.danger = o[4]
            b.Paint = function(self, pw, ph)
                local fondB = self.danger and (self:IsHovered() and { 90, 40, 48 } or { 64, 34, 42 }) or (self:IsHovered() and C.ActifBord or C.Champ)
                H.Boite(0, 0, pw, ph, S(8), fondB)
                H.Icone(o[2], S(19), ph / 2, S(14), self.danger and C.Rouge or o.staff and H.VioletStaff or C.Texte)
                H.Texte(H.Couper(o[1], P.Bouton, pw - S(44)), P.Bouton, S(36), (ph - L.Bouton) / 2, C.Texte)
            end
            b.DoClick = function()
                if not grille:IsVisible() or not IsValid(p) then return end
                epingler()
                o[3]()
            end
        end
        return grille
    end
    local joueur = creerGrille(rp)
    if #staff > 0 then
        local outils = creerGrille(staff)
        outils:SetVisible(false)
        H.OngletsStaff(det, gridX, pad, largeur, P.Bouton, function(actif)
            epingler()
            joueur:SetVisible(not actif)
            outils:SetVisible(actif)
        end)
    end

    -- notes
    if cle then
        local nx = bw0 - pad - notesW
        local zone = vgui.Create("DTextEntry", det)
        zone:SetPos(nx + S(10), pad + S(52))
        zone:SetSize(notesW - S(20), h - pad * 2 - S(60))
        zone:SetMultiline(true)
        zone:SetFont(P.Petit)
        zone:SetDrawLanguageID(false)
        zone:SetUpdateOnType(true)
        zone:SetValue(chargerNotes()[cle] or "")
        local cT, cS = Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(49, 67, 97)
        zone.Paint = function(self, w)
            if self:GetValue() == "" and not self:HasFocus() then
                local yy = S(3)
                for _, l in ipairs(H.Lignes("Écris ici ce que tu veux retenir sur ce joueur. Rien n'est envoyé au serveur.", P.Petit, w - S(8), 3)) do
                    H.Texte(l, P.Petit, S(3), yy, C.TexteDoux)
                    yy = yy + L.Petit + S(2)
                end
            end
            self:DrawTextEntryText(cT, cS, cT)
        end
        zone.OnGetFocus = function() epingler() end
        zone.OnValueChange = function(_, v)
            v = string.sub(v or "", 1, 1000)
            chargerNotes()[cle] = (string.Trim(v) ~= "") and v or nil
            timer.Create("LPHud.TabNotes", 1, 1, ecrireNotes)
        end
        T.notesSaisie = zone
    end
    return h
end

---------------------------------------------------------------- lignes
local function barresPing(x, cy, ping)
    local n = ping < 60 and 4 or (ping < 100 and 3 or (ping < 160 and 2 or 1))
    local c = n >= 3 and C.Vert or (n == 2 and C.Faim or C.Rouge)
    if ping <= 0 then n = 0 end   -- bot
    local bw, gap = S(3), S(2)
    for i = 1, 4 do
        local hh = S(3) + S(3) * i
        H.Rect(x + (i - 1) * (bw + gap), cy + S(7) - hh, bw, hh, i <= n and c or C.Separateur)
    end
end

local function creerLigne(parent, p, y)
    local hB = G.ligneH
    local ouvert = st.ouvert == p
    local rang = vgui.Create("Panel", parent)
    rang:SetPos(0, y)
    rang:SetSize(T.listeW, hB)
    rang.OnMousePressed = function() epingler() end
    rang.Paint = function()
        if not IsValid(p) then return end
        if p == LocalPlayer() then H.Icone("star", G.gauche / 2, hB / 2, S(15), C.Faim)
        elseif p:IsBot() then H.Icone("bot", G.gauche / 2, hB / 2, S(15), C.TexteDoux) end
    end

    local barre = vgui.Create("DButton", rang)
    barre:SetText("")
    barre:SetPos(G.gauche, 0)
    barre:SetSize(G.barreW, hB)

    local d = S(32)
    local av = vgui.Create("AvatarImage", barre)
    av:SetSize(d, d)
    av:SetPos(S(14), (hB - d) / 2)
    av:SetPlayer(p, 64)
    av:SetPaintedManually(true)
    av:SetMouseInputEnabled(false)

    barre.Paint = function(self, w, h)
        if not IsValid(p) then return end
        local brute, texte = couleurMetier(p)
        local fondL = ouvert and C.Actif or (self:IsHovered() and C.Survol or C.Fond)
        H.Boite(0, 0, w, h, S(8), fondL)
        H.Boite(G.stats, 0, w - G.stats, h, S(8), C.F4Fond)
        H.Masque(0, 0, w, h, S(8))
        H.Rect(0, 0, S(4), h, brute)
        H.FinMasque()
        H.Masque(S(14), (h - d) / 2, d, d, S(8))
        av:PaintManual()
        H.FinMasque()
        local cy = h / 2
        local ty = cy - L.Cellule / 2
        H.Texte(H.Couper(H.NomVisible(p), P.Nom, G.finNom - G.nom - S(80)), P.Nom, G.nom, cy - L.Nom / 2, C.Texte)
        local larg = G.colW
        if not G.sansMetier then H.Texte(H.Couper(nomMetier(p), P.Cellule, larg), P.Cellule, G.metier, ty, texte, 255, 1) end
        H.Texte(H.Couper(grade(p), P.Cellule, larg), P.Cellule, G.grade, ty, couleurGrade(p), 255, 1)
        H.Texte(H.Duree(H.TempsJeu(p)), P.Cellule, G.temps, ty, C.TexteGris, 255, 1)
        local sx = G.stats
        H.Icone("target", sx + S(22), cy, S(14), C.TexteDoux)
        H.Texte(tostring(p:Frags()), P.Cellule, sx + S(36), ty, C.Texte)
        H.Icone("skull", sx + S(84), cy, S(14), C.TexteDoux)
        H.Texte(tostring(p:Deaths()), P.Cellule, sx + S(98), ty, C.Texte)
        local ping = p:Ping()
        barresPing(sx + S(144), cy, ping)
        H.Texte(p:IsBot() and "bot" or (ping .. " ms"), P.Cellule, w - S(14), ty, ping > 150 and C.Rouge or (ping > 80 and C.Faim or C.TexteGris), 255, 2)
    end
    barre.DoClick = function()
        epingler()
        st.ouvert = (st.ouvert == p) and nil or p
        construireListe()
    end

    -- micro : couper / réactiver la voix de ce joueur (chez soi uniquement)
    local tm = S(32)
    local micro = vgui.Create("DButton", rang)
    micro:SetText("")
    micro:SetSize(tm, tm)
    micro:SetPos(G.gauche + G.barreW + S(7), (hB - tm) / 2)
    local soi = p == LocalPlayer() or p:IsBot()
    if not soi then micro:SetTooltip("Couper / réactiver la voix de ce joueur (pour toi)") else micro:SetCursor("arrow") end
    micro.Paint = function(self, w, h)
        if not IsValid(p) then return end
        local muet = not soi and p:IsMuted()
        H.Boite(0, 0, w, h, S(8), muet and { 64, 34, 42 } or ((not soi and self:IsHovered()) and C.Survol or C.Fond))
        H.Icone(muet and "micoff" or "mic", w / 2, h / 2, S(15), muet and C.Rouge or (soi and C.Separateur or C.TexteGris))
    end
    micro.DoClick = function()
        epingler()
        if soi or not IsValid(p) then return end
        p:SetMuted(not p:IsMuted())
        H.Notifier((p:IsMuted() and "Voix coupée : " or "Voix réactivée : ") .. H.NomVisible(p), 4, 2.5)
    end

    local total = hB
    if ouvert then
        total = hB + S(4) + construireDetail(rang, p, hB + S(4))
        rang:SetTall(total)
    end
    return total
end

construireListe = function()
    local scroll = T.scroll
    if not IsValid(scroll) then return end
    if st.ouvert and not H.JoueurVisible(st.ouvert) then st.ouvert = nil end
    local vb = scroll:GetVBar()
    local defil = vb:GetScroll()
    T.notesSaisie = nil
    scroll:Clear()
    local y = 0
    local liste = triJoueurs()
    local sig = {}
    for _, p in ipairs(liste) do
        y = y + creerLigne(scroll, p, y) + S(6)
        sig[#sig + 1] = p:UserID()
    end
    st.signature = table.concat(sig, ",")
    if #liste == 0 then
        local v = vgui.Create("DPanel", scroll)
        v:SetSize(T.listeW, S(80))
        v.Paint = function(_, w) H.Texte("Aucun joueur ne correspond à « " .. st.requete .. " »", P.Petit, w / 2, S(30), C.TexteGris, 255, 1) end
    end
    if IsValid(T.cadre) then
        local ht = min(T.HtMax, max(T.haut + S(120) + T.pied, T.haut + y + T.pied))
        T.cadre:SetTall(ht)
        T.cadre:Center()
        scroll:SetTall(ht - T.haut - T.pied)
    end
    scroll:InvalidateLayout(true)
    vb:SetScroll(defil)
end

---------------------------------------------------------------- touches
hook.Add("ScoreboardShow", "LPHud.Tab", function()
    if T.EstOuvert() and st.epingle then T.Fermer() return true end
    T.Ouvrir()
    return true
end)
hook.Add("ScoreboardHide", "LPHud.Tab", function()
    if not st.epingle then T.Fermer() end
    return true
end)

-- retire les autres tableaux (FAdmin, gamemode de base…) qui écoutent TAB
hook.Add("InitPostEntity", "LPHud.TabSeul", function()
    if not cfg.Tab.RemplacerAutres then return end
    local ht = hook.GetTable()
    for _, ev in ipairs({ "ScoreboardShow", "ScoreboardHide" }) do
        for id in pairs(ht[ev] or {}) do
            if id ~= "LPHud.Tab" then hook.Remove(ev, id) end
        end
    end
end)
hook.Add("ShutDown", "LPHud.TabNotes", function() if timer.Exists("LPHud.TabNotes") then ecrireNotes() end end)


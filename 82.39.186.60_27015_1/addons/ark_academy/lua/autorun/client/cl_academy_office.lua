-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_office.lua
-- ───────────────────────────────────────────────────────────────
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
--  ARK_ACADEMY — les bureaux, côté client
--
--  Une fenêtre, des onglets, et un principe : le client ne calcule RIEN. Il
--  demande un onglet, il reçoit un paquet, il le dessine. Les moyennes, les
--  salaires et les droits sont décidés au serveur, ici on met en page.
--
--  Le contenu d'un onglet arrive de façon asynchrone (la base est derrière).
--  On affiche donc toujours quelque chose entre-temps : une zone blanche sans
--  explication laisse croire que c'est cassé.
--
--  ─────────────────────────────────────────────────────────────────────────
--  CE N'EST PAS UN TABLEAU DE BORD, C'EST UN REGISTRE.
--
--  Le bureau d'une académie tient des papiers : un registre du personnel, un
--  cahier de cours, des bulletins, un registre des équipes. L'écran le dit —
--  papier, encre, filet de marge rouge, réglure, et un cachet de cire pour la
--  couleur du brassard. Toute la matière vient de `ARK_ACADEMY.Papier` ; ici on
--  ne fait que poser les mots sur les lignes.
--
--  AUCUN JETON DE COULEUR D'ARK_UI N'EST UTILISÉ dans cet écran : ils sont
--  calibrés pour du fond sombre, et `UI.TEXT` (un blanc bleuté) sur du papier
--  crème ne se lit pas. La palette est celle de l'encre, et elle est unique.
-- ============================================================================

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.OfficeCL = ARK_ACADEMY.OfficeCL or {}

local CL = ARK_ACADEMY.OfficeCL

-- ark_academy se charge AVANT ark_ui : on ne capture les globales qu'au premier
-- usage, bien après le chargement complet.
local UI, S, PAP

local function Charte()
    if not UI then
        UI  = ARK_UI
        S   = UI and UI.S
        PAP = ARK_ACADEMY.Papier
    end
    return UI and PAP and true or false
end

-- L'encre verte des bonnes notes : la seule couleur de cet écran qui ne soit
-- pas déjà dans la palette du papier, parce qu'elle ne sert qu'ici.
local ENCRE_VERTE = Color(48, 96, 56)

local function Envoyer(action, payload)
    if not IsValid(CL.Bureau) then return end

    net.Start("ARK_Academy_OfficeAction")
    net.WriteEntity(CL.Bureau)
    net.WriteString(action)
    net.WriteString(payload or "")
    net.SendToServer()
end

-- L'onglet EQUIPES et la fiche d'une equipe se rappellent l'un l'autre : la
-- reference est remplie apres leur definition.
local OngletEquipes_Ref, RENDU_EQUIPES

--- « il y a 3 h », plutôt qu'un horodatage que personne ne lit.
local function Depuis(ts)
    ts = tonumber(ts) or 0
    if ts <= 0 then return "jamais" end

    local d = os.time() - ts
    if d < 90 then return "a l'instant" end
    if d < 5400 then return "il y a " .. math.floor(d / 60) .. " min" end
    if d < 172800 then return "il y a " .. math.floor(d / 3600) .. " h" end
    return "il y a " .. math.floor(d / 86400) .. " j"
end

local function Duree(s)
    s = math.max(0, math.floor(tonumber(s) or 0))
    return string.format("%d min %02d", math.floor(s / 60), s % 60)
end

--- La couleur d'une note : encre verte au-dessus de la barre, rouge en dessous.
local function CouleurNote(note, seuil)
    if note >= (seuil or 10) then return ENCRE_VERTE end
    if note >= (seuil or 10) - 3 then return PAP.ENCRE end
    return PAP.ROUGE
end

--- Le numéro de greffe d'une entrée : « 01 », « 07 », « 12 ».
local function Numero(i)
    return (i < 10 and "0" or "") .. i
end

-- ── PERSONNEL ───────────────────────────────────────────────────────────────

local function OngletPersonnel(zone, d)
    -- la caisse du village, et l'acte de nomination en dessous
    -- 172 -> 216 : la ligne du tarif des cours s'ajoute sous la caisse.
    local haut = PAP.Fiche(zone, { h = 216, accent = PAP.ROUGE })
    haut:Dock(TOP)
    haut:DockMargin(0, 0, 0, S(UI.SP.sm))
    haut.PaintInner = function(_, w, h)
        PAP.Texte("CAISSE DU VILLAGE", PAP.F("Label"), S(34), S(20),
            PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte(d.solde and (string.Comma(d.solde) .. " ryos")
                or (d.soldeErreur or "indisponible"),
            UI.F("Num"), S(34), S(40),
            d.solde and PAP.ENCRE_FORT or PAP.ROUGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte((d.tauxCours or 0) > 0
                and "Les salaires sortent d'ici, et la paie des cours aussi, a la cloture."
                or "Les salaires sortent d'ici. La paie automatique des cours est coupee.",
            PAP.F("Label"), S(34), S(80), PAP.ENCRE_MORTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local ligne = vgui.Create("EditablePanel", haut)
    ligne:SetTall(S(40))
    ligne:Dock(BOTTOM)
    ligne:DockMargin(S(34), 0, S(30), S(18))

    -- LE TARIF DES COURS.
    --
    -- Créé APRÈS la ligne de nomination et docké BOTTOM comme elle : l'ancrage
    -- empile dans l'ordre de création, donc celui-ci se pose AU-DESSUS. Il vit
    -- dans la fiche de la caisse parce que c'est d'elle que sort l'argent.
    local ligneTaux = vgui.Create("EditablePanel", haut)
    ligneTaux:SetTall(S(38))
    ligneTaux:Dock(BOTTOM)
    ligneTaux:DockMargin(S(34), 0, S(30), S(6))
    ligneTaux.Paint = function(_, w, h)
        PAP.Texte("PAIE AUTOMATIQUE DES COURS  —  ryos par 2 minutes enseignees",
            PAP.F("Label"), 0, h * 0.5, PAP.ENCRE_MORTE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local taux = PAP.Champ(ligneTaux, tostring(d.tauxCours or 0),
        { host = CL.Frame, numeric = true, h = 34 })
    taux:Dock(RIGHT)
    taux:SetWide(S(130))
    taux:SetValue(tostring(d.tauxCours or 0))
    -- Même geste que le salaire : on valide en quittant le champ, pas à chaque
    -- frappe — sinon « 200 » part en trois messages dont « 2 » et « 20 ».
    taux.OnLoseFocus = function(self)
        if IsValid(CL.Frame) then CL.Frame:SetKeyboardInputEnabled(false) end
        Envoyer("tauxcours", tostring(tonumber(self:GetValue()) or 0))
    end

    -- Les éléments à droite AVANT celui qui remplit : l'ordre de création décide
    -- du docking, et un FILL posé en premier ne laisse rien aux autres.
    local nommer = PAP.Bouton(ligne, "NOMMER", { style = "primary", h = 38 })
    nommer:Dock(RIGHT)
    nommer:SetWide(S(150))

    local role = PAP.Selecteur(ligne, nil, "Role...")
    role:Dock(RIGHT)
    role:SetWide(S(190))
    role:DockMargin(0, 0, S(UI.SP.sm), 0)
    for _, r in ipairs(d.roles or {}) do role:AddChoice(r.nom, r.id) end
    role:ChooseOptionID(#(d.roles or {}))   -- le rang le plus bas par defaut

    local qui = PAP.Choisir(ligne, d.candidats, {
        host = CL.Frame, h = 38, placeholder = "Rechercher un personnage connecte...",
    })
    qui:Dock(FILL)
    qui:DockMargin(0, 0, S(UI.SP.sm), 0)

    nommer.DoClick = function(self)
        local _, cid  = qui:GetSelected()
        local _, rid  = role:GetSelected()
        if not cid or not rid then
            PAP.Son("rature")
            PAP.Prevenir{ title = "Nomination",
                text = "Choisissez un personnage et un role." }
            return
        end
        PAP.Son("cachet")
        Envoyer("nommer", cid .. "|" .. rid)
    end

    -- le corps enseignant : il se cherche, comme toute liste de personnes
    local recherche
    recherche = PAP.Recherche(zone, {
        host = CL.Frame, memo = "bureau_personnel", placeholder = "Rechercher un membre du personnel...",
        onChange = function(v) if recherche.ArkFiltrer then recherche.ArkFiltrer(v) end end,
    })
    recherche:Dock(TOP)
    recherche:DockMargin(0, 0, 0, S(UI.SP.sm))

    local liste = PAP.Defilement(zone)
    liste:Dock(FILL)

    local function Remplir(requete)
    liste:Clear()

    if #(d.staff or {}) == 0 then
        PAP.Vide(liste, "Aucun personnel", "Nommez un premier professeur ci-dessus.")
        return
    end

    local n = 0
    for rang, r in ipairs(d.staff) do
        if not PAP.Correspond(r.nom, requete) then continue end
        n = n + 1
        local directeur = (r.role == "directeur")
        local encre = directeur and PAP.ROUGE or PAP.BLEU

        local row = PAP.Ligne(liste, { h = 84, accent = encre })
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, S(UI.SP.xs))

        -- Ce qui se pose dans une ligne est DOCKÉ : lire GetWide() maintenant
        -- rendrait la largeur d'avant le docking (CLAUDE.md §26, piège n°1).
        if not (r.cid == d.moi) then
            local vider = PAP.Bouton(row, "RENVOYER", { style = "danger", h = 36 })
            vider:Dock(RIGHT)
            vider:SetWide(S(140))
            vider:DockMargin(S(UI.SP.xs), S(24), S(UI.SP.md), S(24))
            vider.DoClick = function()
                PAP.Confirmer{
                    title = "Renvoyer " .. r.nom,
                    text = "Ce personnage perdra l'acces aux bureaux et aux tableaux.",
                    confirm = "RENVOYER", danger = true,
                    onConfirm = function()
                        PAP.SonEx("rature", 82, 0.7)
                        Envoyer("renvoyer", tostring(r.cid))
                    end,
                }
            end
        end

        local payer = PAP.Bouton(row, "PAYER", { style = "success", h = 36 })
        payer:Dock(RIGHT)
        payer:SetWide(S(120))
        payer:DockMargin(S(UI.SP.xs), S(24), 0, S(24))
        payer.DoClick = function() Envoyer("payer", tostring(r.cid)) end

        local salaire = PAP.Champ(row, tostring(d.salaireDefaut),
            { host = CL.Frame, numeric = true, h = 36 })
        salaire:Dock(RIGHT)
        salaire:SetWide(S(130))
        salaire:DockMargin(S(UI.SP.sm), S(24), 0, S(24))
        salaire:SetValue(tostring(r.salaire or 0))
        salaire.OnLoseFocus = function(self)
            if IsValid(CL.Frame) then CL.Frame:SetKeyboardInputEnabled(false) end
            Envoyer("salaire", r.cid .. "|" .. (tonumber(self:GetValue()) or 0))
        end

        row.PaintInner = function(row, w, h)
            -- LA COLONNE DES STATISTIQUES SUIT LA LARGEUR. Elle etait a 220 px
            -- fixes : un nom un peu long passait dessous. Le nom est rogne a sa
            -- colonne, et les statistiques commencent apres.
            local colStats = math.max(S(280), w * 0.42)

            -- LE CLIP EST MEMORISE PAR LARGEUR, pas refait par image : PAP.Clip
            -- construit une cle de cache a chaque appel (OPTIMISATION.md §2).
            if row.NomW ~= w then
                row.NomW = w
                row.NomClip = PAP.Clip(r.nom, PAP.F("MainB"), colStats - S(70))
            end

            PAP.Texte(Numero(rang), PAP.F("Label"), S(42), S(20),
                PAP.ENCRE_PALE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

            PAP.Texte(row.NomClip, PAP.F("MainB"), S(54), S(14),
                PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Etiquette(S(54), S(50), directeur and "DIRECTEUR" or "PROFESSEUR", encre)

            PAP.Texte(r.cours .. " cours  ·  " .. r.eleves .. " eleve(s) formes",
                PAP.F("Petit"), colStats, S(18), PAP.ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Texte("Dernier cours " .. Depuis(r.dernier),
                PAP.F("Petit"), colStats, S(48), PAP.ENCRE_PALE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    if n == 0 then PAP.Vide(liste, "Aucun nom ne correspond", "") end
    end

    recherche.ArkFiltrer = Remplir
    Remplir(PAP.RequeteMemo("bureau_personnel"))
end

-- ── COURS ───────────────────────────────────────────────────────────────────

--- Un chiffre du registre, écrit dans sa case.
local function Compteur(parent, titre, valeur, encre)
    local c = PAP.Fiche(parent, { h = 104, accent = encre, corne = false })
    c.PaintInner = function(_, w, h)
        PAP.Texte(titre, PAP.F("Label"), S(30), S(18), PAP.ENCRE_PALE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte(valeur, UI.F("Num"), S(30), h - S(18), encre,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end
    return c
end

local function OngletCours(zone, d)
    local bandeau = vgui.Create("EditablePanel", zone)
    bandeau:SetTall(S(104))
    bandeau:Dock(TOP)
    bandeau:DockMargin(0, 0, 0, S(UI.SP.sm))

    local a = Compteur(bandeau, "COURS DONNES", tostring(d.total or 0), PAP.BLEU)
    a:Dock(LEFT)
    a:SetWide(S(280))

    local b = Compteur(bandeau, "PRESENCES CUMULEES", tostring(d.eleves or 0), PAP.ENCRE)
    b:Dock(LEFT)
    b:SetWide(S(300))
    b:DockMargin(S(UI.SP.sm), 0, 0, 0)

    local c = Compteur(bandeau, "SALLES OCCUPEES", tostring(#(d.encours or {})), ENCRE_VERTE)
    c:Dock(FILL)
    c:DockMargin(S(UI.SP.sm), 0, 0, 0)

    local liste = PAP.Defilement(zone)
    liste:Dock(FILL)

    -- ce qui tourne maintenant : une ligne par salle, ON CLIQUE pour voir la classe
    for _, s in ipairs(d.encours or {}) do
        local row = PAP.Ligne(liste, { h = 70, accent = ENCRE_VERTE, clickable = true })
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, S(UI.SP.xs))
        row.DoClick = function()
            PAP.Son("page")
            Envoyer("cours_detail", tostring(s.index or 0))
        end
        row.PaintInner = function(row, w, h)
            local col2 = math.max(S(420), w * 0.5)
            if row.ClipW ~= w then
                row.ClipW = w
                row.TitreClip = PAP.Clip(s.titre, PAP.F("Petit"), col2 - S(50))
                row.InstClip  = PAP.Clip(s.instructeur, PAP.F("Petit"), w - col2 - S(30))
            end

            PAP.Texte(s.salle, PAP.F("MainB"), S(30), S(12), ENCRE_VERTE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Texte(row.TitreClip, PAP.F("Petit"), S(30), S(42), PAP.ENCRE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            PAP.Texte(row.InstClip, PAP.F("Petit"), col2, S(14), PAP.ENCRE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Texte(s.effectif .. " inscrit(s)  ·  depuis " .. Duree(s.depuis),
                PAP.F("Petit"), col2, S(42), PAP.ENCRE_MORTE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Texte("voir la classe  >", PAP.F("Label"), w - S(UI.SP.lg), h * 0.5,
                ENCRE_VERTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    if #(d.profs or {}) == 0 and #(d.encours or {}) == 0 then
        PAP.Vide(liste, "Aucun cours", "Le registre se remplira au premier cours cloture.")
        return
    end

    for rang, p in ipairs(d.profs or {}) do
        local row = PAP.Ligne(liste, { h = 64 })
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, S(UI.SP.xs))
        row.PaintInner = function(_, w, h)
            PAP.Texte(Numero(rang), PAP.F("Label"), S(30), h * 0.5, PAP.ENCRE_MORTE,
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            PAP.Texte(p.nom, PAP.F("Main"), S(44), h * 0.5, PAP.ENCRE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            PAP.Points(S(44) + S(180), S(400), h * 0.5)
            PAP.Texte(p.cours .. " cours", PAP.F("Petit"), S(410), h * 0.5, PAP.BLEU,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            PAP.Texte(p.eleves .. " presence(s)", PAP.F("Petit"), S(550), h * 0.5,
                PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            PAP.Texte(Depuis(p.dernier), PAP.F("Label"), w - S(30), h * 0.5,
                PAP.ENCRE_MORTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
end

-- ── ÉLÈVES ──────────────────────────────────────────────────────────────────

local function OngletEleves(zone, d)
    local recherche
    recherche = PAP.Recherche(zone, {
        host = CL.Frame, memo = "bureau_eleves", placeholder = "Rechercher un eleve...",
        onChange = function(v) if recherche.ArkFiltrer then recherche.ArkFiltrer(v) end end,
    })
    recherche:Dock(TOP)
    recherche:DockMargin(0, 0, 0, S(UI.SP.sm))

    local liste = PAP.Defilement(zone)
    liste:Dock(FILL)

    local function Remplir(requete)
    liste:Clear()

    if #(d.eleves or {}) == 0 then
        PAP.Vide(liste, "Aucune note",
            "Les bulletins apparaissent des le premier cours cloture.")
        return
    end

    local n = 0
    for rang, e in ipairs(d.eleves) do
        if not PAP.Correspond(e.nom, requete) then continue end
        n = n + 1
        local row = PAP.Ligne(liste, { h = 64, clickable = true })
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, S(UI.SP.xs))
        row.DoClick = function()
            PAP.Son("page")
            Envoyer("bulletin", tostring(e.cid))
        end

        row.PaintInner = function(row, w, h)
            if row.NomW ~= w then
                row.NomW = w
                row.NomClip = PAP.Clip(e.nom, PAP.F("Main"), S(270))
            end

            PAP.Texte(Numero(rang), PAP.F("Label"), S(42), h * 0.5, PAP.ENCRE_PALE,
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            PAP.Texte(row.NomClip, PAP.F("Main"), S(54), h * 0.5, PAP.ENCRE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            if e.equipe ~= "" then
                PAP.Etiquette(S(340), h * 0.5 - S(12), string.upper(e.equipe), PAP.BLEU)
            end

            PAP.Points(S(500), w - S(220), h * 0.5)
            PAP.Texte(e.cours .. " cours", PAP.F("Petit"), w - S(200), h * 0.5,
                PAP.ENCRE_PALE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            PAP.Texte(string.format("%.1f / %d", e.moyenne, d.noteMax),
                PAP.F("MainB"), w - S(30), h * 0.5,
                CouleurNote(e.moyenne, d.noteOK), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    if n == 0 then PAP.Vide(liste, "Aucun nom ne correspond", "") end
    end

    recherche.ArkFiltrer = Remplir
    Remplir(PAP.RequeteMemo("bureau_eleves"))
end

-- ── ÉQUIPES ─────────────────────────────────────────────────────────────────
--
--  DEUX ECRANS, PAS UNE LISTE. Le registre empilait chaque equipe avec toutes
--  ses commandes, son nuancier et ses membres : trois equipes, et plus rien ne
--  se lisait. On separe ce qu'on REGARDE de ce qu'on FAIT :
--
--    · LA GRILLE — une carte par equipe : son cachet, son nom, son sensei, son
--      effectif. D'un coup d'oeil on sait qui existe et qui est pleine.
--    · LA FICHE — on clique une carte : les membres (retirer, transferer),
--      l'ajout, le sensei, la couleur, le nom, la dissolution. Tout ce qui
--      concerne CETTE equipe, et rien d'une autre.
--
--  L'equipe ouverte est memorisee a l'echelle du module : le serveur renvoie
--  l'onglet apres chaque action, et retomber sur la grille a chaque retrait de
--  membre rendrait la fiche inutilisable.

--- L'angle d'un cachet, decide par son identifiant et non tire au sort : un
--- cachet qui pivote a chaque image donnerait le tournis, et `math.random` dans
--- un Paint est une allocation d'etat deguisee.
local function AngleCachet(i)
    return ((i * 37) % 19) - 9
end

local function CouleurEquipe(d, idx)
    for _, c in ipairs(d.couleurs or {}) do
        if c.i == idx then return Color(c.r, c.g, c.b), c.n end
    end
    return nil, nil
end

-- ── La fiche d'une equipe ───────────────────────────────────────────────────

local function FicheEquipe(zone, d, e)
    local col, colNom = CouleurEquipe(d, e.couleur or 0)
    local X = S(UI.SP.lg)

    -- ── l'en-tete : retour, nom, cachet, sensei ────────────────────────────
    local tete = PAP.Fiche(zone, { h = 150, accent = col or PAP.ROUGE })
    tete:Dock(TOP)
    tete:DockMargin(0, 0, 0, S(UI.SP.sm))

    local retour = PAP.Bouton(tete, "<  EQUIPES", { style = "ghost", h = 34 })
    retour:SetSize(S(150), S(34))
    retour:SetPos(X, S(12))
    retour.DoClick = function()
        CL.EquipeOuverte = nil
        PAP.Son("page")
        if IsValid(CL.Zone) and RENDU_EQUIPES then CL.Zone:Clear() RENDU_EQUIPES(CL.Zone, d) end
    end

    tete.PaintInner = function(_, w, h)
        PAP.Texte(e.nom, PAP.F("Titre"), X + S(170), S(2), PAP.ENCRE_FORT,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte(colNom and ("brassard " .. string.lower(colNom)) or "sans brassard",
            PAP.F("Petit"), X + S(172), S(60), PAP.ENCRE_MORTE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        PAP.Texte("SENSEI", PAP.F("Label"), X, S(100), PAP.ENCRE_PALE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local vacant = (e.senseiNom == "")
        PAP.Texte(vacant and "— poste vacant —" or e.senseiNom, PAP.F("MainB"),
            X + S(110), S(94), vacant and PAP.ENCRE_MORTE or PAP.ENCRE_FORT,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        PAP.Texte("EFFECTIF", PAP.F("Label"), w * 0.55, S(100), PAP.ENCRE_PALE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte(#e.membres .. " / 8", UI.F("Num"), w * 0.55 + S(110), S(88),
            PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        if col then PAP.Cachet(w - S(76), S(60), S(84), col, AngleCachet(e.id)) end
    end

    -- ── les actions sur l'equipe : nom, couleur, dissolution ───────────────
    local actions = PAP.Fiche(zone, { h = 108 })
    actions:Dock(TOP)
    actions:DockMargin(0, 0, 0, S(UI.SP.sm))
    actions.PaintInner = function(_, w, h)
        PAP.Texte("COULEUR DU BRASSARD", PAP.F("Label"), X, S(12), PAP.ENCRE_PALE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    -- Le nuancier : un carre par couleur, le choisi cerne d'encre.
    local nuancier = vgui.Create("EditablePanel", actions)
    nuancier:SetPos(X, S(34))
    nuancier:SetSize(S(22) * 32, S(30))
    do
        local x = 0
        local function Pastille(idx, c, nomC)
            local b = vgui.Create("DButton", nuancier)
            b:SetText("")
            b:SetPos(x, 0)
            b:SetSize(S(28), S(28))
            b:SetTooltip(nomC)
            x = x + S(31)
            b.Paint = function(self, bw, bh)
                if c then
                    surface.SetDrawColor(c.r, c.g, c.b, 255)
                    surface.DrawRect(S(2), S(2), bw - S(4), bh - S(4))
                else
                    surface.SetDrawColor(PAP.C(PAP.PAPIER, 255))
                    surface.DrawRect(S(2), S(2), bw - S(4), bh - S(4))
                end
                local actif = (e.couleur or 0) == idx
                surface.SetDrawColor(PAP.C(actif and PAP.ENCRE_FORT or PAP.ENCRE, actif and 255 or 90))
                surface.DrawOutlinedRect(0, 0, bw, bh, actif and S(3) or 1)
            end
            b.DoClick = function()
                PAP.Son("cachet")
                Envoyer("eq_couleur", e.id .. "|" .. idx)
            end
        end
        Pastille(0, nil, "Sans brassard")
        for _, c in ipairs(d.couleurs or {}) do
            Pastille(c.i, Color(c.r, c.g, c.b), c.n)
        end
    end

    local barre = vgui.Create("EditablePanel", actions)
    barre:SetTall(S(34))
    barre:Dock(BOTTOM)
    barre:DockMargin(X, 0, X, S(UI.SP.sm))

    local dissoudre = PAP.Bouton(barre, "DISSOUDRE", { style = "danger", h = 34 })
    dissoudre:Dock(RIGHT)
    dissoudre:SetWide(S(150))
    dissoudre.DoClick = function()
        PAP.Confirmer{
            title = "Dissoudre " .. e.nom,
            text = "Les membres redeviennent sans affectation.",
            confirm = "DISSOUDRE", danger = true,
            onConfirm = function()
                PAP.SonEx("rature", 78, 0.75)
                CL.EquipeOuverte = nil
                Envoyer("eq_dissoudre", tostring(e.id))
            end,
        }
    end

    local renommer = PAP.Bouton(barre, "RENOMMER", { style = "ghost", h = 34 })
    renommer:Dock(RIGHT)
    renommer:SetWide(S(150))
    renommer:DockMargin(0, 0, S(UI.SP.xs), 0)
    renommer.DoClick = function()
        PAP.Demander{
            title = "Renommer l'equipe", text = "Nouveau nom :", default = e.nom,
            onConfirm = function(v)
                PAP.Son("plume")
                Envoyer("eq_renommer", e.id .. "|" .. tostring(v))
            end,
        }
    end

    -- ── ajouter quelqu'un ──────────────────────────────────────────────────
    local ajout = PAP.Fiche(zone, { h = 74, accent = ENCRE_VERTE })
    ajout:Dock(TOP)
    ajout:DockMargin(0, 0, 0, S(UI.SP.sm))

    local ligneAjout = vgui.Create("EditablePanel", ajout)
    ligneAjout:SetTall(S(38))
    ligneAjout:Dock(FILL)
    ligneAjout:DockMargin(X, S(18), X, S(18))

    local ajouter = PAP.Bouton(ligneAjout, "AJOUTER", { style = "primary", h = 38 })
    ajouter:Dock(RIGHT)
    ajouter:SetWide(S(140))

    local sensei = PAP.Bouton(ligneAjout, "NOMMER SENSEI", { style = "ghost", h = 38 })
    sensei:Dock(RIGHT)
    sensei:SetWide(S(180))
    sensei:DockMargin(0, 0, S(UI.SP.xs), 0)

    local pick = PAP.Choisir(ligneAjout, d.candidats, {
        host = CL.Frame, h = 38, placeholder = "Rechercher un personnage connecte...",
    })
    pick:Dock(FILL)
    pick:DockMargin(0, 0, S(UI.SP.sm), 0)

    ajouter.DoClick = function()
        local _, cid = pick:GetSelected()
        if not cid then PAP.Son("rature") return end
        PAP.Son("plume")
        Envoyer("eq_membre", e.id .. "|" .. cid)
    end
    sensei.DoClick = function()
        local _, cid = pick:GetSelected()
        if not cid then PAP.Son("rature") return end
        PAP.Son("cachet")
        Envoyer("eq_sensei", e.id .. "|" .. cid)
    end

    -- ── les membres ────────────────────────────────────────────────────────
    local liste = PAP.Defilement(zone)
    liste:Dock(FILL)

    if #e.membres == 0 then
        PAP.Vide(liste, "Aucun membre", "Ajoutez un personnage ci-dessus.")
        return
    end

    -- Les autres equipes du village : ce vers quoi on peut transferer.
    local autres = {}
    for _, a in ipairs(d.equipes or {}) do
        if a.id ~= e.id then autres[#autres + 1] = a end
    end

    for i, m in ipairs(e.membres) do
        local row = PAP.Ligne(liste, { h = 56 })
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, S(UI.SP.xs))

        -- Ancre a droite AVANT ce qui remplit (CLAUDE.md §26).
        local retirer = PAP.Bouton(row, "RETIRER", { style = "danger", h = 32 })
        retirer:Dock(RIGHT)
        retirer:SetWide(S(120))
        retirer:DockMargin(S(UI.SP.xs), S(12), S(UI.SP.md), S(12))
        retirer.DoClick = function()
            PAP.SonEx("rature", 90, 0.6)
            Envoyer("eq_retirer", tostring(m.cid))
        end

        local transferer = PAP.Bouton(row, "TRANSFERER", { style = "ghost", h = 32 })
        transferer:Dock(RIGHT)
        transferer:SetWide(S(150))
        transferer:DockMargin(0, S(12), 0, S(12))
        transferer.DoClick = function()
            if #autres == 0 then
                PAP.Prevenir{ title = "Aucune autre equipe",
                    text = "Inscrivez d'abord une seconde equipe pour y transferer quelqu'un." }
                return
            end
            local menu = DermaMenu()
            for _, a in ipairs(autres) do
                menu:AddOption(a.nom .. "  (" .. #a.membres .. " / 8)", function()
                    PAP.Son("plume")
                    Envoyer("eq_transferer", a.id .. "|" .. m.cid)
                end)
            end
            menu:Open()
        end

        local estSensei = (m.cid == e.senseiCID)
        row.PaintInner = function(_, w, h)
            PAP.Texte(Numero(i), PAP.F("Label"), S(42), h * 0.5, PAP.ENCRE_PALE,
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            PAP.Texte(m.nom, PAP.F("Main"), S(54), h * 0.5, PAP.ENCRE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if estSensei then
                PAP.Etiquette(S(330), h * 0.5 - S(12), "SENSEI", col or PAP.ROUGE)
            end
        end
    end
end

-- ── La grille ───────────────────────────────────────────────────────────────

local function OngletEquipes(zone, d)
    -- La fiche ouverte passe devant — si son equipe existe encore.
    if CL.EquipeOuverte then
        for _, e in ipairs(d.equipes or {}) do
            if e.id == CL.EquipeOuverte then
                FicheEquipe(zone, d, e)
                return
            end
        end
        CL.EquipeOuverte = nil
    end

    -- ── CREER UNE EQUIPE : une carte a elle, qui dit ce qu'elle fait ───────
    --
    -- Le champ de creation etait pose a cote du champ de recherche, meme
    -- hauteur, meme papier, avec un bouton « INSCRIRE » : deux champs gris
    -- cote a cote, personne ne voyait lequel creait quoi. Le proprietaire a
    -- dit « il manque un endroit pour creer une equipe » devant l'ecran qui
    -- l'avait sous les yeux. On lui donne sa carte, son titre, et un bouton
    -- qui dit « CREER ».
    local function Creer(v)
        v = string.Trim(v or "")
        if v == "" then PAP.Son("rature") return end
        PAP.Son("cachet")
        Envoyer("eq_creer", v)
    end

    local haut = PAP.Fiche(zone, { h = 96, accent = PAP.ROUGE })
    haut:Dock(TOP)
    haut:DockMargin(0, 0, 0, S(UI.SP.sm))
    haut.PaintInner = function(_, w, h)
        PAP.Texte("NOUVELLE EQUIPE", PAP.F("Label"), S(UI.SP.lg), S(12),
            PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local ligne = vgui.Create("EditablePanel", haut)
    ligne:SetTall(S(38))
    ligne:Dock(BOTTOM)
    ligne:DockMargin(S(UI.SP.lg), 0, S(UI.SP.lg), S(14))

    local creer = PAP.Bouton(ligne, "CREER L'EQUIPE", { style = "primary", h = 38 })
    creer:Dock(RIGHT)
    creer:SetWide(S(220))

    local nom = PAP.Champ(ligne, "Nom de l'equipe (ex : Equipe 7)", { host = CL.Frame, h = 38 })
    nom:Dock(FILL)
    nom:DockMargin(0, 0, S(UI.SP.sm), 0)

    creer.DoClick = function()
        Creer(nom:GetValue())
        nom:SetValue("")
    end
    -- Entree dans le champ cree aussi : on tape un nom, on valide.
    nom.OnEnter = function(self)
        Creer(self:GetValue())
        self:SetValue("")
    end

    -- ── la recherche, sur sa ligne ─────────────────────────────────────────
    local recherche
    recherche = PAP.Recherche(zone, {
        host = CL.Frame, h = 38, memo = "bureau_equipes",
        placeholder = "Rechercher une equipe ou un membre...",
        onChange = function(v) if recherche.ArkFiltrer then recherche.ArkFiltrer(v) end end,
    })
    recherche:Dock(TOP)
    recherche:DockMargin(0, 0, 0, S(UI.SP.sm))

    local liste = PAP.Defilement(zone)
    liste:Dock(FILL)

    if #(d.equipes or {}) == 0 then
        -- Un registre vide ne se contente pas de le dire : il propose le geste.
        PAP.Vide(liste, "Aucune equipe", "Donnez un nom ci-dessus, puis CREER L'EQUIPE.")
        local premier = PAP.Bouton(liste, "CREER LA PREMIERE EQUIPE", { style = "primary", h = 52 })
        premier:Dock(TOP)
        premier:DockMargin(S(UI.SP.xl) * 4, S(UI.SP.md), S(UI.SP.xl) * 4, 0)
        premier.DoClick = function()
            PAP.Demander{
                title = "Nouvelle equipe", text = "Son nom :", default = "Equipe 1",
                onConfirm = function(v) Creer(v) end,
            }
        end
        return
    end

    -- LA GRILLE. Trois cartes par rangee, placees a la main dans
    -- `PerformLayout` : le docking ne sait faire que des piles, et la largeur
    -- n'est connue qu'au layout (CLAUDE.md §26, piege n°1).
    local grille = vgui.Create("EditablePanel", liste)
    grille:Dock(TOP)
    local cartes = {}

    local COLS, GAP, CARTE_H = 3, S(UI.SP.sm), S(160)

    grille.PerformLayout = function(self, w)
        local cw = (w - GAP * (COLS - 1)) / COLS
        local n = 0
        for _, c in ipairs(cartes) do
            if c:IsVisible() then
                local col, row = n % COLS, math.floor(n / COLS)
                c:SetPos(col * (cw + GAP), row * (CARTE_H + GAP))
                c:SetSize(cw, CARTE_H)
                n = n + 1
            end
        end
        local rangees = math.ceil(n / COLS)
        self:SetTall(math.max(1, rangees * (CARTE_H + GAP)))
    end

    --- Une equipe repond-elle a la recherche ? Par son nom, son sensei, ou l'un
    --- de ses membres : on cherche aussi « dans quelle equipe est X ».
    local function Correspond(e, requete)
        if PAP.Correspond(e.nom, requete) then return true end
        if PAP.Correspond(e.senseiNom, requete) then return true end
        for _, m in ipairs(e.membres) do
            if PAP.Correspond(m.nom, requete) then return true end
        end
        return false
    end

    for _, e in ipairs(d.equipes) do
        local col, colNom = CouleurEquipe(d, e.couleur or 0)

        local c = PAP.Ligne(grille, { h = 160, clickable = true, accent = col })
        c:Dock(NODOCK)
        cartes[#cartes + 1] = c
        c.Equipe = e

        local pleine = #e.membres >= 8
        c.PaintInner = function(self, w, h)
            if self.NomW ~= w then
                self.NomW = w
                self.NomClip = PAP.Clip(e.nom, PAP.F("MainB"), w - S(120))
                self.SenseiClip = PAP.Clip(e.senseiNom ~= "" and e.senseiNom or "— poste vacant —",
                    PAP.F("Petit"), w - S(120))
            end

            if col then PAP.Cachet(w - S(48), S(48), S(60), col, AngleCachet(e.id)) end

            PAP.Texte(self.NomClip, PAP.F("MainB"), S(UI.SP.lg), S(16),
                PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Texte(colNom and ("brassard " .. string.lower(colNom)) or "sans brassard",
                PAP.F("Label"), S(UI.SP.lg), S(50), PAP.ENCRE_PALE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            PAP.Texte("SENSEI", PAP.F("Label"), S(UI.SP.lg), S(82), PAP.ENCRE_PALE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Texte(self.SenseiClip, PAP.F("Petit"), S(UI.SP.lg), S(100),
                e.senseiNom ~= "" and PAP.ENCRE or PAP.ENCRE_MORTE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            PAP.Texte(#e.membres .. " / 8", UI.F("Num"), w - S(UI.SP.lg), h - S(14),
                pleine and PAP.ROUGE or PAP.ENCRE_FORT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
            PAP.Texte("membres", PAP.F("Label"), S(UI.SP.lg), h - S(16),
                PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        end

        c.DoClick = function()
            CL.EquipeOuverte = e.id
            PAP.Son("page")
            if IsValid(CL.Zone) then CL.Zone:Clear() OngletEquipes_Ref(CL.Zone, d) end
        end
    end

    local function Filtrer(requete)
        local n = 0
        for _, c in ipairs(cartes) do
            local ok = Correspond(c.Equipe, requete)
            c:SetVisible(ok)
            if ok then n = n + 1 end
        end
        grille:InvalidateLayout(true)
        if IsValid(grille.Vide) then grille.Vide:Remove() end
        if n == 0 then
            grille.Vide = PAP.Vide(liste, "Aucune equipe ne correspond", "")
        end
    end

    recherche.ArkFiltrer = Filtrer
    Filtrer(PAP.RequeteMemo("bureau_equipes"))
end

-- Les deux ecrans se rappellent l'un l'autre : la reference est posee apres la
-- definition, d'ou ces deux alias.
OngletEquipes_Ref = OngletEquipes
RENDU_EQUIPES     = OngletEquipes

-- ── La classe d'un cours ────────────────────────────────────────────────────
--
--  Ce que le directeur (ou un collegue) veut savoir d'un cours qui tourne :
--  qui est dans la salle, depuis combien de temps, a quel grade, qui a la main,
--  et ce qui s'y passe (projection, question, examen). Une fenetre a part,
--  comme le bulletin : on la consulte, on la referme, le bureau n'a pas bouge.

local function DetailCours(d)
    if IsValid(CL.Detail) then CL.Detail:Remove() end

    local f = PAP.Fenetre{
        title = string.upper(d.salle or "SALLE"),
        sub = (d.titre or "") .. "   ·   " .. (d.matiereNom or "") .. "   ·   " .. (d.instructeur or ""),
        w = 860, h = 720, accent = ENCRE_VERTE,
    }
    CL.Detail = f

    -- ── l'etat du cours ─────────────────────────────────────────────────────
    local tete = PAP.Fiche(f.Body, { h = 118, accent = ENCRE_VERTE })
    tete:Dock(TOP)
    tete:DockMargin(0, 0, 0, S(UI.SP.sm))
    tete.PaintInner = function(_, w, h)
        PAP.Texte("OUVERT DEPUIS", PAP.F("Label"), S(30), S(16), PAP.ENCRE_PALE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte(Duree(d.depuis), UI.F("Num"), S(30), S(36), PAP.ENCRE_FORT,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        PAP.Texte("DANS LA SALLE", PAP.F("Label"), w * 0.30, S(16), PAP.ENCRE_PALE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte((d.assis or 0) .. " / " .. #(d.eleves or {}), UI.F("Num"), w * 0.30, S(36),
            PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        PAP.Texte("INSCRIPTIONS", PAP.F("Label"), w * 0.52, S(16), PAP.ENCRE_PALE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local insc = d.inscriptions == nil and "ouvertes"
            or (d.inscriptions > 0 and ("encore " .. Duree(d.inscriptions)) or "closes")
        PAP.Texte(insc, PAP.F("MainB"), w * 0.52, S(40),
            d.inscriptions == 0 and PAP.ROUGE or PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        -- ce qui se passe, en une ligne
        local quoi
        if d.activite then
            quoi = (d.activite.type == "examen" and "Examen : " or "QCM : ") .. (d.activite.titre or "")
                .. (d.activite.type == "qcm" and ("  ·  question " .. d.activite.question .. " / " .. d.activite.total) or "")
                -- Plusieurs promotions passent parfois des epreuves differentes dans la
                -- meme salle : ne nommer que la premiere laisserait croire qu'il n'y a
                -- que celle-la.
                .. ((d.activite.n or 1) > 1 and ("  ·  +" .. (d.activite.n - 1) .. " autre(s)") or "")
        elseif d.projection then
            quoi = "Une projection est en cours au tableau."
        else
            quoi = "Rien n'est projete."
        end
        if d.parole then quoi = quoi .. "   ·   La parole est a " .. d.parole .. "." end

        PAP.Texte(PAP.Clip(quoi, PAP.F("Petit"), w - S(60)), PAP.F("Petit"), S(30), S(86),
            d.activite and PAP.BLEU or PAP.ENCRE_MORTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    -- ── la classe, et elle se cherche ───────────────────────────────────────
    local recherche
    recherche = PAP.Recherche(f.Body, {
        host = f, memo = "bureau_classe", placeholder = "Rechercher un eleve...",
        onChange = function(v) if recherche.ArkFiltrer then recherche.ArkFiltrer(v) end end,
    })
    recherche:Dock(TOP)
    recherche:DockMargin(0, 0, 0, S(UI.SP.sm))

    local liste = PAP.Defilement(f.Body)
    liste:Dock(FILL)

    local function Remplir(requete)
        liste:Clear()

        if #(d.eleves or {}) == 0 then
            PAP.Vide(liste, "Personne n'est inscrit", "Les eleves s'inscrivent a l'affiche de la salle.")
            return
        end

        local n = 0
        for i, e in ipairs(d.eleves) do
            if not PAP.Correspond(e.nom, requete) then continue end
            n = n + 1

            local accent = e.assis and ENCRE_VERTE or (e.jamais and nil or PAP.BLEU)
            local row = PAP.Ligne(liste, { h = 64, accent = accent, clickable = true })
            row:Dock(TOP)
            row:DockMargin(0, 0, 0, S(UI.SP.xs))
            row.DoClick = function()
                PAP.Son("page")
                Envoyer("bulletin", tostring(e.cid))
            end

            local etat
            if e.assis then etat = "Assis  ·  " .. Duree(e.duree) .. " en place"
            elseif e.jamais then etat = "Inscrit, jamais assis"
            else etat = "Parti  ·  " .. Duree(e.duree) .. " en place" end
            if not e.enLigne then etat = etat .. "  ·  deconnecte" end

            row.PaintInner = function(row, w, h)
                if row.NomW ~= w then
                    row.NomW = w
                    row.NomClip = PAP.Clip(e.nom, PAP.F("Main"), w * 0.40)
                end
                PAP.Texte(Numero(i), PAP.F("Label"), S(42), S(12), PAP.ENCRE_PALE,
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                PAP.Texte(row.NomClip, PAP.F("Main"), S(54), S(8),
                    e.jamais and PAP.ENCRE_PALE or PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                PAP.Texte(etat, PAP.F("Label"), S(54), S(40),
                    e.jamais and PAP.ROUGE or PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

                if e.grade then
                    PAP.Etiquette(w * 0.46, S(10), string.upper(e.grade), PAP.BLEU)
                end
                if e.parole then
                    PAP.Etiquette(w * 0.46, S(36), "A LA PAROLE", ENCRE_VERTE)
                elseif e.main then
                    PAP.Etiquette(w * 0.46, S(36), "MAIN LEVEE", Color(170, 120, 30))
                end

                PAP.Texte("bulletin  >", PAP.F("Label"), w - S(UI.SP.lg), h * 0.5,
                    PAP.ENCRE_PALE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end

        if n == 0 then PAP.Vide(liste, "Aucun nom ne correspond", "") end
    end

    recherche.ArkFiltrer = Remplir
    Remplir(PAP.RequeteMemo("bureau_classe"))
end

-- ── Le bulletin ─────────────────────────────────────────────────────────────

local function Bulletin(d)
    if IsValid(CL.Bulletin) then CL.Bulletin:Remove() end

    local somme, n = 0, 0
    for _, l in ipairs(d.lignes or {}) do somme = somme + l.moyenne n = n + 1 end
    local generale = n > 0 and (somme / n) or 0

    local f = PAP.Fenetre{
        title = "BULLETIN",
        sub = d.equipe ~= "" and ("Equipe " .. d.equipe) or "Sans affectation",
        w = 620, h = 560, accent = PAP.BLEU,
    }
    CL.Bulletin = f

    -- LE CARNET EST A UN CLIC DU BULLETIN. Les notes disent ce qu'un eleve
    -- vaut ; le carnet dit comment il se tient. Un professeur qui consulte l'un
    -- veut l'autre dans la seconde — pas apres avoir refait toute la recherche.
    local carnet = PAP.Bouton(f.Body, "OUVRIR SON CARNET DE LIAISON",
        { style = "ghost", h = 46 })
    carnet:Dock(BOTTOM)
    carnet:DockMargin(0, S(UI.SP.sm), 0, 0)
    carnet.DoClick = function()
        PAP.Son("page")
        if ARK_ACADEMY.CarnetCL then ARK_ACADEMY.CarnetCL.Ouvrir(d.cid) end
    end

    local tete = PAP.Fiche(f.Body, { h = 104, accent = PAP.BLEU, corne = false })
    tete:Dock(TOP)
    tete:DockMargin(0, 0, 0, S(UI.SP.sm))
    tete.PaintInner = function(_, w, h)
        PAP.Texte("MOYENNE GENERALE", PAP.F("Label"), S(30), S(18), PAP.ENCRE_PALE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte(n > 0 and string.format("%.2f / %d", generale, d.noteMax)
                or "aucune note",
            UI.F("Num"), S(30), h - S(18),
            n > 0 and CouleurNote(generale, d.noteOK) or PAP.ENCRE_MORTE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end

    local liste = PAP.Defilement(f.Body)
    liste:Dock(FILL)

    if n == 0 then
        PAP.Vide(liste, "Bulletin vide", "Cet eleve n'a encore assiste a aucun cours.")
        return
    end

    local CFG = ARK_ACADEMY.Config
    for _, l in ipairs(d.lignes) do
        local mat = CFG and CFG.MatieresPar[l.matiere]

        local row = PAP.Ligne(liste, { h = 62 })
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, S(UI.SP.xs))
        row.PaintInner = function(row, w, h)
            if row.MatW ~= w then
                row.MatW = w
                row.MatClip = PAP.Clip(mat and mat.nom or l.matiere, PAP.F("Main"), S(240))
            end
            PAP.Texte(row.MatClip, PAP.F("Main"), S(30), S(10),
                PAP.ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Texte(l.cours .. " cours  ·  " .. Depuis(l.dernier),
                PAP.F("Label"), S(30), S(38), PAP.ENCRE_MORTE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Points(S(280), w - S(90), h * 0.5)
            PAP.Texte(string.format("%.1f", l.moyenne), UI.F("Num"),
                w - S(30), h * 0.5, CouleurNote(l.moyenne, d.noteOK),
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
end

-- ── L'écran ─────────────────────────────────────────────────────────────────

local RENDU = {
    personnel = OngletPersonnel,
    cours     = OngletCours,
    eleves    = OngletEleves,
    equipes   = OngletEquipes,
}

net.Receive("ARK_Academy_OfficeOpen", function()
    local bureau = net.ReadEntity()
    local d = util.JSONToTable(net.ReadString() or "") or {}
    if not Charte() or not IsValid(bureau) then return end

    if IsValid(CL.Frame) then CL.Frame:Remove() end
    CL.Bureau = bureau

    local direction = d.direction and d.directeur

    local f = PAP.Fenetre{
        title = direction and "DIRECTION" or "BUREAU",
        sub = (d.faction or "") .. "   ·   " .. (d.nom or ""),
        w = direction and 1180 or 980, h = 760,
        accent = direction and PAP.ROUGE or PAP.BLEU,
    }
    CL.Frame = f

    -- Les ÉQUIPES sont le métier des professeurs autant que du directeur : le
    -- serveur leur ouvre déjà ces actions, l'écran doit suivre. Seul PERSONNEL
    -- (nominations, salaires) reste au bureau de direction.
    local noms = direction
        and { "PERSONNEL", "COURS", "ELEVES", "EQUIPES" }
        or  { "COURS", "ELEVES", "EQUIPES" }
    local cles = direction
        and { "personnel", "cours", "eleves", "equipes" }
        or  { "cours", "eleves", "equipes" }
    -- Le planning du village (ark_planning) : cours, examens et reunions de
    -- l'academie, pour le directeur comme pour les professeurs.
    if ARK_PLANNING and ARK_PLANNING.OuvrirEditeur then
        noms[#noms + 1] = "PLANNING"
        cles[#cles + 1] = "planning"
    end

    -- L'ORDRE DE CRÉATION décide du docking, pas l'ordre des appels à `Dock` :
    -- une zone FILL créée en premier avalerait toute la hauteur et la barre
    -- d'onglets se retrouverait dessous, invisible. La barre d'abord, donc.
    local zone
    local function Aller(i)
        CL.Onglet = cles[i]
        -- On n'affiche jamais l'ancien onglet sous le nouveau le temps que la
        -- base réponde.
        zone:Clear()
        if cles[i] == "planning" then
            -- le planning se demande lui-meme au serveur (ark_planning)
            ARK_PLANNING.OuvrirEditeur(zone, { source = "academie", bureau = CL.Bureau, host = CL.Frame })
            PAP.Son("feuille")
            return
        end
        PAP.Vide(zone, "UN INSTANT", "On va chercher la page au registre.")
        Envoyer("onglet", cles[i])
    end

    PAP.Onglets(f.Body, noms, Aller)

    zone = vgui.Create("EditablePanel", f.Body)
    zone:Dock(FILL)
    CL.Zone = zone

    Aller(1)
end)

net.Receive("ARK_Academy_OfficeData", function()
    local onglet = net.ReadString() or ""
    local d = util.JSONToTable(net.ReadString() or "") or {}
    if not Charte() then return end

    if onglet == "bulletin" then Bulletin(d) return end
    if onglet == "cours_detail" then DetailCours(d) return end

    -- Une réponse en retard ne doit pas repeindre l'onglet qu'on vient de
    -- quitter : on la laisse tomber.
    if not IsValid(CL.Zone) or CL.Onglet ~= onglet then return end

    CL.Zone:Clear()
    local fn = RENDU[onglet]
    if fn then
        fn(CL.Zone, d)
        -- la feuille qu'on pose sur le bureau : elle dit que la page a changé
        PAP.Son("feuille")
    end
end)


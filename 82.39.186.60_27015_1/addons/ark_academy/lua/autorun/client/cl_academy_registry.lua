-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_registry.lua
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
--  ARK_ACADEMY — le tableau d'inscription, côté client
--
--  Un seul écran, trois visages, décidés par le SERVEUR (`d.instructeur`,
--  `d.jAnime`) et jamais par le client :
--
--    · l'élève voit ce qui se passe et s'inscrit ;
--    · l'instructeur libre choisit une matière et ouvre le cours ;
--    · l'instructeur qui anime appelle, note et clôture.
--
--  Le client ne fait que ne pas dessiner des boutons qui seraient refusés de
--  toute façon : toutes les décisions sont revérifiées à l'arrivée.
-- ============================================================================

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.RegistryCL = ARK_ACADEMY.RegistryCL or {}

local CL = ARK_ACADEMY.RegistryCL

-- ark_academy se charge AVANT ark_ui (ordre alphabétique) : la globale n'existe
-- pas encore ici. On ne la capture qu'au premier usage.
local UI, S, PAP

local function Charte()
    if not UI then
        UI  = ARK_UI
        S   = UI and UI.S
        PAP = ARK_ACADEMY.Papier
    end
    return UI and PAP and true or false
end

-- L'encre verte : la seule couleur de cet ecran qui ne soit pas deja dans la
-- palette du papier, parce qu'elle ne sert qu'a dire « c'est bon ».
local ENCRE_VERTE = Color(48, 96, 56)

local function Envoyer(tableau, action, payload)
    net.Start("ARK_Academy_RegistryAction")
    net.WriteEntity(tableau)
    net.WriteString(action)
    net.WriteString(payload or "")
    net.SendToServer()
end

--- Minutes:secondes, pour dire depuis combien de temps le cours tourne.
local function Duree(s)
    s = math.max(0, math.floor(tonumber(s) or 0))
    return string.format("%d min %02d", math.floor(s / 60), s % 60)
end

-- ── L'élève ─────────────────────────────────────────────────────────────────

local function VueEleve(f, tableau, d)
    if not d.ouvert then
        local vide = PAP.Fiche(f.Body, { h = 150 })
        vide:Dock(TOP)
        vide.PaintInner = function(_, w, h)
            PAP.Texte("AUCUN COURS", UI.F("H2"), w * 0.5, h * 0.5 - S(16),
                PAP.ENCRE_MORTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            PAP.Texte("Revenez quand un instructeur aura ouvert la salle.",
                PAP.F("Petit"), w * 0.5, h * 0.5 + S(14),
                PAP.ENCRE_PALE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if d.pourquoiPasProf then
            local note = PAP.Fiche(f.Body, { h = 92, accent = PAP.ROUGE })
            note:Dock(TOP)
            note:DockMargin(0, S(UI.SP.sm), 0, 0)
            note.PaintInner = function(_, w, h)
                PAP.Texte("ENSEIGNER ICI", PAP.F("Label"), S(UI.SP.lg), S(UI.SP.md),
                    PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                PAP.Texte(PAP.Clip(d.pourquoiPasProf, PAP.F("Petit"), w - S(UI.SP.lg) * 2),
                    PAP.F("Petit"), S(UI.SP.lg), S(38), PAP.ENCRE_MORTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
        end
        return
    end

    local carte = PAP.Fiche(f.Body, { h = 210, accent = PAP.BLEU })
    carte:Dock(TOP)
    carte.PaintInner = function(_, w, h)
        PAP.Texte("COURS EN SALLE", PAP.F("Label"), S(UI.SP.lg), S(UI.SP.md),
            PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte(PAP.Clip(d.titre or "", PAP.F("Titre"), w - S(UI.SP.lg) * 2),
            PAP.F("Titre"), S(UI.SP.lg), S(34), PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        PAP.Texte("INSTRUCTEUR", PAP.F("Label"), S(UI.SP.lg), S(92),
            PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte(d.instructeurNom or "?", PAP.F("Main"), S(UI.SP.lg), S(110),
            PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        PAP.Texte("INSCRITS", PAP.F("Label"), w * 0.5, S(92),
            PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte(tostring(d.effectif or 0), PAP.F("Main"), w * 0.5, S(110),
            PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local depuis = "OUVERT DEPUIS  " .. Duree(d.depuis)
        if d.inscriptionsReste then
            depuis = depuis .. "        INSCRIPTIONS  "
                .. (d.inscriptionsReste > 0
                    and ("encore " .. Duree(d.inscriptionsReste))
                    or "closes")
        end
        PAP.Texte(depuis, PAP.F("Label"), S(UI.SP.lg), S(150),
            (d.inscriptionsReste == 0 and not d.inscrit) and PAP.ROUGE or PAP.ENCRE_MORTE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local mot
        if d.inscrit then
            mot = "Vous etes inscrit. Asseyez-vous : l'appel se fait sur les places occupees."
        elseif d.inscriptionsReste == 0 then
            mot = "Les inscriptions sont closes. Voyez l'instructeur."
        else
            mot = "Inscrivez-vous, puis installez-vous a une place."
        end

        PAP.Texte(mot, PAP.F("Petit"), S(UI.SP.lg), S(172),
            d.inscrit and ENCRE_VERTE or PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    -- Le bouton disparaît quand il ne peut plus rien faire. Un bouton qui refuse
    -- à chaque clic finit par passer pour cassé.
    if d.inscrit or d.inscriptionsReste ~= 0 then
        local b = PAP.Bouton(f.Body, d.inscrit and "ME RETIRER DU COURS" or "M'INSCRIRE AU COURS",
            { style = d.inscrit and "ghost" or "primary", h = 56 })
        b:Dock(TOP)
        b:DockMargin(0, S(UI.SP.sm), 0, 0)
        b.DoClick = function() Envoyer(tableau, "inscrire") end
    end
end

--- Le réglage de la salle — nom et village. Visible du seul staff.
---
--- Posé en BAS de l'écran quel que soit l'onglet : c'est une opération de mise
--- en place, pas une opération de cours. On la voit sans qu'elle prenne la place
--- de ce qu'on est venu faire.
local function Reglage(f, tableau, d)
    if not d.peutRegler then return end

    local carte = PAP.Fiche(f.Body, { h = 104, accent = PAP.ROUGE })
    carte:Dock(BOTTOM)
    carte:DockMargin(0, S(UI.SP.sm), 0, 0)
    carte.PaintInner = function(_, w, h)
        PAP.Texte("MISE EN PLACE", PAP.F("Label"), S(34), S(14),
            PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte("Le nom de la salle, et l'academie a laquelle elle appartient.",
            PAP.F("Label"), S(34), S(32), PAP.ENCRE_MORTE,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local ligne = vgui.Create("EditablePanel", carte)
    ligne:SetTall(S(38))
    ligne:Dock(BOTTOM)
    ligne:DockMargin(S(34), 0, S(30), S(14))

    -- Ce qui est ancré à droite AVANT ce qui remplit : l'ordre de création
    -- décide du docking (CLAUDE.md §26).
    local appliquer = PAP.Bouton(ligne, "APPLIQUER", { style = "primary", h = 38 })
    appliquer:Dock(RIGHT)
    appliquer:SetWide(S(150))

    local village = PAP.Champ(ligne, "Village (vide = tous)", { host = f, h = 38 })
    village:Dock(RIGHT)
    village:SetWide(S(190))
    village:DockMargin(0, 0, S(UI.SP.sm), 0)
    village:SetValue(d.village or "")

    local salle = PAP.Champ(ligne, "Nom de la salle", { host = f, h = 38 })
    salle:Dock(FILL)
    salle:DockMargin(0, 0, S(UI.SP.sm), 0)
    salle:SetValue(d.salle or "")

    appliquer.DoClick = function()
        local v = string.Trim(salle:GetValue() or "")
        if v == "" then
            PAP.Son("rature")
            return
        end
        Envoyer(tableau, "salle", v)
        Envoyer(tableau, "village", string.Trim(village:GetValue() or ""))
    end
end

-- ── L'instructeur, salle libre ──────────────────────────────────────────────

local function VueOuverture(f, tableau, d)
    local choix = d.matieres[1] and d.matieres[1].id or ""

    local entete = PAP.Fiche(f.Body, { h = 74, accent = PAP.ROUGE })
    entete:Dock(TOP)
    entete:DockMargin(0, 0, 0, S(UI.SP.sm))

    -- LA MINUTERIE D'INSCRIPTION EST AU PROFESSEUR. Ancrée à droite AVANT ce qui
    -- remplit : l'ordre de création décide du docking.
    local minutes = PAP.Champ(entete, "Inscriptions (min, 0 = libre)",
        { host = f, numeric = true })
    minutes:Dock(RIGHT)
    minutes:SetWide(S(250))
    minutes:DockMargin(S(UI.SP.sm), S(14), S(UI.SP.md), S(14))
    minutes:SetValue("0")

    local titre = PAP.Champ(entete, "Intitule du cours (laisser vide = nom de la matiere)",
        { host = f })
    titre:Dock(FILL)
    titre:DockMargin(S(UI.SP.md), S(14), 0, S(14))

    -- Le bouton du bas AVANT la liste qui remplit : l'ordre de création décide
    -- du docking, et un FILL posé en premier ne laisse rien au BOTTOM.
    local go = PAP.Bouton(f.Body, "OUVRIR LE COURS", { style = "primary", h = 56 })
    go:Dock(BOTTOM)

    local liste = PAP.Defilement(f.Body)
    liste:Dock(FILL)
    liste:DockMargin(0, 0, 0, S(UI.SP.sm))

    for _, m in ipairs(d.matieres) do
        local r = PAP.Ligne(liste, { h = 76, clickable = true })
        r:Dock(TOP)
        r:DockMargin(0, 0, 0, S(UI.SP.xs))

        r.PaintInner = function(_, w, h)
            local actif = (choix == m.id)
            if actif then
                surface.SetDrawColor(PAP.C(PAP.BLEU, 26))
                surface.DrawRect(0, 0, w, h)
                surface.SetDrawColor(PAP.BLEU)
                surface.DrawRect(0, 0, S(3), h)
            end

            PAP.Texte(m.nom, PAP.F("MainB"), S(UI.SP.lg), S(16),
                actif and PAP.BLEU or PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Texte(PAP.Clip(m.desc, PAP.F("Petit"), w - S(UI.SP.lg) * 2),
                PAP.F("Petit"), S(UI.SP.lg), S(42), PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        r.DoClick = function() choix = m.id end
    end

    go.DoClick = function()
        if choix == "" then return end
        Envoyer(tableau, "ouvrir", choix
            .. "|" .. math.floor(tonumber(minutes:GetValue()) or 0)
            .. "|" .. string.sub(titre:GetValue() or "", 1, 96))
    end
end

-- ── L'instructeur, cours en route ───────────────────────────────────────────

local function VueAppel(f, corps, tableau, d)
    -- Les notes SURVIVENT à la reconstruction du panneau.
    --
    -- Le serveur renvoie l'écran après chaque action, et un appui sur E le
    -- rouvre : repartir d'une table vide remettait à 10 les neuf notes qu'on
    -- venait de taper, sans un mot. Elles sont donc gardées à l'échelle du
    -- module, et remises à zéro seulement quand le jeton change — c'est-à-dire
    -- quand ce n'est plus la même séance.
    if CL.NotesJeton ~= d.jeton then
        CL.Notes = {}
        CL.NotesJeton = d.jeton
    end
    local notes = CL.Notes
    -- Les champs vivants, par eleve : la cloture RELIT ce qui est ecrit dedans.
    local champs = {}

    local entete = PAP.Fiche(corps, { h = 96, accent = PAP.BLEU })
    entete:Dock(TOP)
    entete:DockMargin(0, 0, 0, S(UI.SP.sm))
    entete.PaintInner = function(_, w, h)
        PAP.Texte("VOUS ANIMEZ", PAP.F("Label"), S(UI.SP.lg), S(UI.SP.md),
            PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte(PAP.Clip(d.titre or "", UI.F("H2"), w * 0.6),
            UI.F("H2"), S(UI.SP.lg), S(32), PAP.ENCRE_FORT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local assez = (d.depuis or 0) >= (d.dureeMini or 0)
        PAP.Texte(assez and ("Ouvert depuis " .. Duree(d.depuis))
                or ("Ouvert depuis " .. Duree(d.depuis) .. "  ·  minimum "
                    .. Duree(d.dureeMini)),
            PAP.F("Petit"), S(UI.SP.lg), S(66),
            assez and ENCRE_VERTE or PAP.ROUGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        PAP.Texte(#(d.presents or {}) .. " present(s)", UI.F("Num"),
            w - S(UI.SP.lg), S(30), PAP.ENCRE_FORT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    -- Tout ce qui se cale en bas AVANT la liste qui remplit : l'ordre de
    -- création décide du docking, et un FILL posé en premier ne laisse rien aux
    -- panneaux du bas.
    local barre = vgui.Create("EditablePanel", corps)
    barre:Dock(BOTTOM)
    barre:SetTall(S(56))


    -- ── LA LISTE D'APPEL : TOUS LES INSCRITS, ET ELLE SE CHERCHE ──────────
    --
    -- Presents ET inscrits-pas-assis, dans la meme liste, chacun avec son etat.
    -- On ne note que les presents — la regle ne change pas — mais on VOIT tout
    -- le monde : un professeur qui ne voit pas ses inscrits croit que personne
    -- ne s'est inscrit.
    -- `presents` : ceux qui ont ete assis (en ce moment ou avant) — ils se
    -- notent. `absents` : inscrits jamais assis — ils ne se notent pas.
    local tous = {}
    for _, e in ipairs(d.presents or {}) do e.notable = true  tous[#tous + 1] = e end
    for _, e in ipairs(d.absents  or {}) do e.notable = false tous[#tous + 1] = e end
    table.sort(tous, function(a, b)
        if a.notable ~= b.notable then return a.notable end
        if (a.assis or false) ~= (b.assis or false) then return a.assis end
        return (a.nom or "") < (b.nom or "")
    end)

    local recherche
    recherche = PAP.Recherche(corps, {
        host = f, memo = "appel", placeholder = "Rechercher un eleve...",
        onChange = function(v) if recherche.ArkFiltrer then recherche.ArkFiltrer(v) end end,
    })
    recherche:Dock(TOP)
    recherche:DockMargin(0, 0, 0, S(UI.SP.sm))

    local liste = PAP.Defilement(corps)
    liste:Dock(FILL)
    liste:DockMargin(0, 0, 0, S(UI.SP.sm))

    local function Remplir(requete)
        liste:Clear()

        local n = 0
        for _, e in ipairs(tous) do
            if not PAP.Correspond(e.nom, requete) then continue end
            n = n + 1

            if e.notable then notes[e.cid] = notes[e.cid] or e.note or 10 end

            local r = PAP.Ligne(liste, { h = 64,
                accent = e.assis and ENCRE_VERTE or (e.notable and PAP.BLEU or nil) })
            r:Dock(TOP)
            r:DockMargin(0, 0, 0, S(UI.SP.xs))

            if e.notable then
                -- LA NOTE SE LIT A CHAQUE FRAPPE, PAR LE SEUL RAPPEL QUE LE
                -- COMPOSANT DECLENCHE. `PAP.Champ` ne fait suivre que son
                -- `onChange` ; le `OnValueChange` pose ici auparavant ne partait
                -- que sur Entree ou perte de focus — et selon le chemin, jamais.
                -- Resultat rapporte a Kiri : « peu importe la note, ils auront
                -- 10 », le 10 etant la valeur de depart jamais remplacee.
                local cid = e.cid
                local function Noter(v)
                    notes[cid] = math.Clamp(tonumber(v) or 0, 0, d.noteMax or 20)
                end
                -- Ce qui se pose dans une ligne est DOCKE (CLAUDE.md §26).
                local champ = PAP.Champ(r, "10", { host = f, numeric = true,
                    onChange = function(self) Noter(self:GetValue()) end })
                champ:Dock(RIGHT)
                champ:SetWide(S(96))
                champ:DockMargin(S(UI.SP.sm), S(12), S(UI.SP.md), S(12))
                champ:SetValue(tostring(notes[cid]))
                champ.OnValueChange = function(_, v) Noter(v) end
                champs[cid] = champ
            end

            local detail
            if e.notable then
                detail = (e.assis and "Assis" or "Parti") .. "  ·  " .. Duree(e.duree or 0) .. " en place"
                if e.total then
                    detail = detail .. "  ·  " .. (e.juste or 0) .. " / " .. e.total .. " bonnes reponses"
                    if e.vu == false then
                        detail = detail .. "  ·  fenetre non mesuree"
                    elseif (e.hors or 0) >= 15 then
                        detail = detail .. "  ·  fenetre quittee " .. Duree(e.hors)
                    end
                end
            else
                detail = "Inscrit, jamais assis : pas de note tant qu'il ne s'installe pas."
            end

            r.PaintInner = function(_, w, h)
                PAP.Texte(PAP.Clip(e.nom, PAP.F("Main"), w * 0.5),
                    PAP.F("Main"), S(UI.SP.lg), detail and h * 0.34 or h * 0.5,
                    e.notable and PAP.ENCRE_FORT or PAP.ENCRE_PALE,
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                if detail then
                    PAP.Texte(detail, PAP.F("Label"), S(UI.SP.lg), h * 0.70,
                        e.notable and PAP.ENCRE_PALE or PAP.ROUGE,
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                if e.notable then
                    PAP.Texte("/ " .. (d.noteMax or 20), PAP.F("Label"),
                        w - S(96) - S(UI.SP.md) - S(UI.SP.sm) - S(6), h * 0.5,
                        PAP.ENCRE_PALE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                else
                    PAP.Etiquette(w - S(170), h * 0.5 - S(12), "JAMAIS ASSIS", PAP.ROUGE)
                end
            end
        end

        if n == 0 then
            PAP.Vide(liste, #tous == 0 and "Personne n'est inscrit" or "Aucun nom ne correspond",
                #tous == 0 and "Les eleves s'inscrivent sur cette affiche, puis s'assoient." or "")
        end
    end

    recherche.ArkFiltrer = Remplir
    Remplir(PAP.RequeteMemo("appel"))

    local majour = PAP.Bouton(barre, "REFAIRE L'APPEL", { style = "ghost", h = 52 })
    majour:Dock(LEFT)
    majour:SetWide(S(220))
    majour.DoClick = function() Envoyer(tableau, "rafraichir") end

    -- LES INSCRIPTIONS SE FERMENT ET SE ROUVRENT AU MÊME BOUTON. Le professeur
    -- attend les retardataires, puis coupe pour commencer — et s'il a coupé trop
    -- tôt, il rouvre. Il n'existe pas d'état dont on ne revienne pas.
    local closes = d.inscriptionsReste == 0

    local insc = PAP.Bouton(barre,
        closes and "ROUVRIR LES INSCRIPTIONS" or "FERMER LES INSCRIPTIONS",
        { style = "ghost", h = 52 })
    insc:Dock(LEFT)
    insc:SetWide(S(300))
    insc:DockMargin(S(UI.SP.sm), 0, 0, 0)
    insc.DoClick = function()
        if closes then
            Envoyer(tableau, "inscriptions", "0")
            return
        end
        Envoyer(tableau, "inscriptions", "-1")
    end

    local fin = PAP.Bouton(barre, "CLOTURER ET NOTER", { style = "primary", h = 52 })
    fin:Dock(FILL)
    fin:DockMargin(S(UI.SP.sm), 0, 0, 0)
    fin.DoClick = function()
        PAP.Confirmer{
            title = "Cloturer le cours",
            text = "Les notes partent au bulletin et l'experience aux eleves presents. "
                .. "C'est definitif.",
            confirm = "CLOTURER",
            onConfirm = function()
                -- ON RELIT LES CHAMPS AU MOMENT DE PARTIR : quel que soit le
                -- rappel qui a ou n'a pas tire, c'est ce qui est ECRIT dans la
                -- case qui part au bulletin.
                for cid, champ in pairs(champs) do
                    if IsValid(champ) then
                        local v = tonumber(champ:GetValue())
                        if v then notes[cid] = math.Clamp(v, 0, d.noteMax or 20) end
                    end
                end
                -- Les clés d'un JSON sont des chaînes : on les écrit telles
                -- quelles, le serveur les ramène à des nombres.
                local sortie = {}
                for cid, n in pairs(notes) do sortie[tostring(cid)] = n end
                Envoyer(tableau, "cloturer", util.TableToJSON(sortie) or "{}")

                -- La seance est finie : les notes gardees n'ont plus d'objet.
                CL.Notes, CL.NotesJeton = {}, nil
                f:Remove()
            end,
        }
    end
end

-- ── L'écran ─────────────────────────────────────────────────────────────────

net.Receive("ARK_Academy_RegistryOpen", function()
    local tableau = net.ReadEntity()
    local d = util.JSONToTable(net.ReadString() or "") or {}
    if not Charte() or not IsValid(tableau) then return end

    if IsValid(CL.Panneau) then CL.Panneau:Remove() end

    local accent = d.jAnime and PAP.BLEU or (d.ouvert and ENCRE_VERTE or PAP.ROUGE)

    local f = PAP.Fenetre{
        title = d.salle ~= "" and string.upper(d.salle) or "SALLE",
        sub = d.ouvert and (d.titre or "Cours en cours") or "Aucun cours ouvert",
        w = 860, h = 700, accent = accent,
    }
    CL.Panneau = f
    f.Tableau  = tableau

    -- LE RÉGLAGE EN PREMIER. L'ordre de création décide du docking : créée après
    -- une vue qui pose un FILL, la carte de mise en place n'aurait plus un pixel
    -- de hauteur (CLAUDE.md §26, piège n°1).
    Reglage(f, tableau, d)

    if d.jAnime then
        -- DEUX ONGLETS QUAND ON ANIME : l'appel (qui note et clôture) et
        -- l'épreuve (qui interroge). Ce sont deux gestes du même métier, mais
        -- pas au même moment du cours — les empiler sur un seul écran aurait
        -- donné une liste de dix élèves et un formulaire de vingt questions dans
        -- la même colonne.
        local onglet = CL.Onglet or 1
        local corps

        local function Batir()
            if not IsValid(corps) then return end
            corps:Clear()
            if onglet == 2 and ARK_ACADEMY.EpreuveCL then
                ARK_ACADEMY.EpreuveCL.Vue(f, corps, tableau, d)
            else
                VueAppel(f, corps, tableau, d)
            end
        end
        f.Rebatir = Batir

        -- LES ONGLETS AVANT LE CORPS. `Dock` sert les enfants dans leur ordre de
        -- CRÉATION : un FILL créé en premier prend toute la place, et la barre
        -- d'onglets posée ensuite se retrouve avec zéro pixel de haut.
        local barre = PAP.Onglets(f.Body, { "APPEL", "EPREUVE" }, function(i)
            onglet, CL.Onglet = i, i
            Batir()
        end)

        -- L'onglet retenu se réapplique : le serveur renvoie l'écran après
        -- chaque action, et retomber sur « APPEL » à chaque fois rendrait
        -- l'onglet ÉPREUVE inutilisable.
        barre.Index = onglet

        corps = vgui.Create("EditablePanel", f.Body)
        corps:Dock(FILL)

        Batir()
    elseif d.instructeur and not d.ouvert then
        VueOuverture(f, tableau, d)
    else
        VueEleve(f, tableau, d)
    end
end)

--- Le serveur dit « ca a change » ; on redemande SI l'ecran est encore la, pour
--- CE tableau. Jamais une ouverture forcee : un ecran ferme reste ferme.
net.Receive("ARK_Academy_RegistryTouch", function()
    local tableau = net.ReadEntity()
    if not IsValid(tableau) then return end
    if not IsValid(CL.Panneau) or CL.Panneau.Tableau ~= tableau then return end
    Envoyer(tableau, "rafraichir")
end)


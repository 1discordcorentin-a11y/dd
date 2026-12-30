-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_board.lua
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
--  ARK_ACADEMY — le tableau, côté client
--
--  Deux écrans, et ils ne s'adressent pas aux mêmes gens :
--
--    · LE PUPITRE de l'instructeur — prendre le tableau, projeter un support du
--      hub, dessiner (et laisser dessiner), rendre. Ouvert par E sur le tableau.
--
--    · LA PROJECTION de l'élève — une page web dans un panneau. C'est ici, et
--      nulle part ailleurs, qu'on affiche du HTML : peint sur le tableau du
--      monde il traverserait les murs (voir sh_academy_board.lua).
-- ============================================================================

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.BoardCL = ARK_ACADEMY.BoardCL or {}

local CL = ARK_ACADEMY.BoardCL

-- ark_academy se charge AVANT ark_ui (ordre alphabétique) : la globale n'existe
-- pas encore ici. On ne la capture qu'au premier usage — bien après le
-- chargement complet.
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
    net.Start("ARK_Academy_BoardAction")
    net.WriteEntity(tableau)
    net.WriteString(action)
    net.WriteString(payload or "")
    net.SendToServer()
end

-- ── Le pupitre de l'instructeur ─────────────────────────────────────────────

-- Catalogue des cours du hub, relayé par le serveur (la clé ne vient jamais ici).
ARK_ACADEMY.CoursHub = ARK_ACADEMY.CoursHub or {}

net.Receive("ARK_Academy_CoursList", function()
    local n = net.ReadUInt(8)
    local out = {}
    for i = 1, n do
        out[i] = { titre = net.ReadString(), matiere = net.ReadString(), url = net.ReadString() }
    end
    ARK_ACADEMY.CoursHub = out
    if ARK_ACADEMY.OnCoursHub then ARK_ACADEMY.OnCoursHub(out) end
end)

net.Receive("ARK_Academy_BoardOpen", function()
    local tableau = net.ReadEntity()
    local d = util.JSONToTable(net.ReadString() or "") or {}
    if not Charte() or not IsValid(tableau) then return end

    if IsValid(CL.Pupitre) then CL.Pupitre:Remove() end

    -- CE QUI DECIDE DE L'ECRAN : est-ce que JE tiens ce tableau ?
    --
    -- Le pupitre montrait tout a tout le monde, tout le temps : prendre un
    -- tableau qu'on tient deja, rendre un tableau qu'on ne tient pas, regler le
    -- mobilier quand on n'en a pas le droit. Chaque bouton de trop est une
    -- question que le professeur se pose devant sa classe.
    local jeTiens = (d.tenu or 0) ~= 0 and d.tenu == d.moi
    local libre   = (d.tenu or 0) == 0

    -- LA FENETRE EST TAILLEE SUR CE QU'ELLE CONTIENT. Une hauteur fixe, c'est
    -- la carte du bas qui passe sous le bouton du pied des que le contenu
    -- change d'un cran — c'est ce qui est arrive a DESSINER.
    local parole = jeTiens and d.parole and (d.parole.nom or #d.parole.mains > 0)
    local hParole = parole and (60 + math.min(#d.parole.mains, 4) * 36 + (d.parole.nom and 44 or 0)) or 0

    local hauteur = 116                                  -- en-tete + marges
        + (jeTiens and 0 or 158)                          -- prendre le tableau
        + 288                                             -- projeter
        + 120                                             -- dessiner
        + (parole and (hParole + 8) or 0)                 -- la parole
        + 52                                              -- le pied

    local f = PAP.Fenetre{
        title = "TABLEAU",
        sub = (d.titre ~= "" and d.titre or "Aucun cours en cours")
            .. "   ·   " .. (d.assis or 0) .. " eleve(s) installe(s)",
        w = 860, h = hauteur, accent = PAP.BLEU,
    }
    CL.Pupitre = f

    -- ── 1. Prendre le tableau ───────────────────────────────────────────────
    --
    -- Tant qu'on ne le tient pas, c'est la SEULE chose a faire ici : le reste
    -- n'a aucun sens sur un tableau qu'on n'anime pas.
    if not jeTiens then
        local carte = PAP.Fiche(f.Body, { h = 150, accent = PAP.BLEU })
        carte:Dock(TOP)
        carte.PaintInner = function(_, w2, h2)
            PAP.Texte(libre and "TABLEAU LIBRE" or "TABLEAU TENU PAR UN COLLEGUE",
                PAP.F("Label"), S(UI.SP.lg), S(UI.SP.md),
                PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Texte(libre
                    and "Donne un intitule a ton cours, puis prends le tableau."
                    or  "Le prendre le reprendra a ton collegue, qui en sera prevenu.",
                PAP.F("Petit"), S(UI.SP.lg), S(34),
                PAP.ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        local ligne = vgui.Create("EditablePanel", carte)
        ligne:SetTall(S(46))
        ligne:Dock(BOTTOM)
        ligne:DockMargin(S(UI.SP.lg), 0, S(UI.SP.lg), S(UI.SP.md))

        local prendre = PAP.Bouton(ligne, "PRENDRE LE TABLEAU", { style = "primary", h = 46 })
        prendre:Dock(RIGHT)
        prendre:SetWide(S(250))

        local titre = PAP.Champ(ligne, "Intitule du cours (ex : Theorie du chakra)", { host = f })
        titre:Dock(FILL)
        titre:DockMargin(0, 0, S(UI.SP.sm), 0)
        titre:SetValue(d.titre or "")

        prendre.DoClick = function()
            Envoyer(tableau, "prendre", string.sub(titre:GetValue() or "", 1, 64))
        end
    end

    -- ── 2. Projeter ─────────────────────────────────────────────────────────
    --
    -- LE TABLEAU N'ACCEPTE QUE LES COURS DU HUB. Un professeur depose son support
    -- sur le hub, le retrouve ici, le projette. Rien d'autre a comprendre.
    local proj = PAP.Fiche(f.Body, { h = 280, accent = PAP.BLEU })
    proj:Dock(TOP)
    proj:DockMargin(0, jeTiens and 0 or S(UI.SP.sm), 0, 0)
    proj.PaintInner = function(_, w2, h2)
        PAP.Texte("PROJETER", PAP.F("Label"), S(UI.SP.lg), S(UI.SP.md),
            PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte("Un cours depose sur le hub : video ou image.",
            PAP.F("Petit"), S(UI.SP.lg), S(30), PAP.ENCRE_MORTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    -- LA LISTE EST REPEINTE, PAS REMPLACEE. Un `DListView` sait trier et
    -- selectionner ; le refaire en lignes de papier couterait cent lignes pour
    -- le meme service.
    local cours = vgui.Create("DListView", proj)
    cours.Paint = function(_, w2, h2)
        surface.SetDrawColor(PAP.C(PAP.OMBRE, 14))
        surface.DrawRect(0, 0, w2, h2)
        surface.SetDrawColor(PAP.C(PAP.ENCRE, 70))
        surface.DrawOutlinedRect(0, 0, w2, h2, 1)
    end
    cours:Dock(TOP)
    cours:DockMargin(S(UI.SP.lg), S(58), S(UI.SP.lg), 0)
    cours:SetTall(S(150))
    cours:SetMultiSelect(false)
    cours:AddColumn("Cours du hub")
    cours:AddColumn("Matiere"):SetFixedWidth(S(140))

    -- Ce qui partira a la projection. Rempli par la SELECTION, jamais saisi a la
    -- main : c'est ce qui garantit qu'on ne projette que ce qui vient du hub.
    local choisi = ""
    local donnees = {}

    local function Remplir(liste)
        donnees = liste or {}
        if not IsValid(cours) then return end
        cours:Clear()

        for _, col in ipairs(cours.Columns or {}) do
            local tete = col.Header or col
            if tete.SetTextColor then tete:SetTextColor(PAP.ENCRE_PALE) end
            tete.Paint = function(_, w2, h2)
                surface.SetDrawColor(PAP.LIGNE)
                surface.DrawRect(0, h2 - 1, w2, 1)
            end
        end

        for i, c in ipairs(donnees) do
            local l = cours:AddLine(c.titre or "(sans titre)", c.matiere or "")
            l.Idx = i
            l.Paint = function(self, w2, h2)
                if self:IsLineSelected() then
                    surface.SetDrawColor(PAP.C(PAP.BLEU, 30))
                    surface.DrawRect(0, 0, w2, h2)
                    surface.SetDrawColor(PAP.BLEU)
                    surface.DrawRect(0, 0, S(3), h2)
                elseif self:IsHovered() then
                    surface.SetDrawColor(PAP.C(PAP.OMBRE, 18))
                    surface.DrawRect(0, 0, w2, h2)
                end
                surface.SetDrawColor(PAP.LIGNE)
                surface.DrawRect(0, h2 - 1, w2, 1)
            end
            for _, cel in ipairs(l.Columns or {}) do
                if cel.SetTextColor then cel:SetTextColor(PAP.ENCRE) end
                if cel.SetFont then cel:SetFont(UI.F("Body")) end
            end
            -- On reselectionne ce qui est DEJA projete : sinon, rouvrir le pupitre
            -- en plein cours donne une liste sans selection, et PROJETER ne fait rien.
            if d.proj and d.proj ~= "" and c.url == d.proj then
                cours:SelectItem(l)
                choisi = c.url
            end
        end
        if #donnees == 0 then
            cours:AddLine("Aucun cours publie sur le hub", "")
        end
    end
    Remplir(ARK_ACADEMY.CoursHub)
    ARK_ACADEMY.OnCoursHub = function(l) Remplir(l) end
    f.OnRemove = function() ARK_ACADEMY.OnCoursHub = nil end
    net.Start("ARK_Academy_CoursReq") net.SendToServer()

    cours.OnRowSelected = function(_, _, ligne)
        local c = ligne and ligne.Idx and donnees[ligne.Idx]
        choisi = (c and c.url) or ""
    end

    local ligneProj = vgui.Create("EditablePanel", proj)
    ligneProj:Dock(TOP)
    ligneProj:SetTall(S(44))
    ligneProj:DockMargin(S(UI.SP.lg), S(10), S(UI.SP.lg), 0)

    local lancer = PAP.Bouton(ligneProj, "PROJETER", { style = "primary", h = 40 })
    lancer:Dock(RIGHT)
    lancer:SetWide(S(180))
    lancer.DoClick = function()
        if choisi == "" then
            PAP.Son("rature")
            PAP.Prevenir{ title = "Rien a projeter", text = "Choisis d'abord un cours dans la liste." }
            return
        end
        Envoyer(tableau, "projeter", choisi)
    end

    if d.proj and d.proj ~= "" then
        local couper = PAP.Bouton(ligneProj, "COUPER", { style = "danger", h = 40 })
        couper:Dock(RIGHT)
        couper:SetWide(S(140))
        couper:DockMargin(0, 0, S(UI.SP.xs), 0)
        couper.DoClick = function() Envoyer(tableau, "projeter", "") end
    end

    -- ── 3. Dessiner ─────────────────────────────────────────────────────────
    --
    -- TOUJOURS LA, tenu ou pas. Une premiere version la cachait derriere
    -- « prendre le tableau » : un professeur qui arrive pour annoter une image
    -- ne voyait plus comment dessiner, et croyait la fonction retiree. Dessiner
    -- sur un tableau libre est permis par le serveur (PeutGerer) ; l'ecran doit
    -- le montrer.
    local dessin = PAP.Fiche(f.Body, { h = 112, accent = ENCRE_VERTE })
    dessin:Dock(TOP)
    dessin:DockMargin(0, S(UI.SP.sm), 0, 0)
    dessin.PaintInner = function(_, w2, h2)
        PAP.Texte("DESSINER", PAP.F("Label"), S(UI.SP.lg), S(UI.SP.md),
            PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        PAP.Texte(d.libre
                and "La planche est ouverte a la classe : un eleve appuie sur E devant le tableau."
                or  "A main levee, par-dessus ce qui est projete.",
            PAP.F("Petit"), S(UI.SP.lg), S(30),
            d.libre and ENCRE_VERTE or PAP.ENCRE_MORTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local ligneDessin = vgui.Create("EditablePanel", dessin)
    ligneDessin:Dock(BOTTOM)
    ligneDessin:SetTall(S(40))
    ligneDessin:DockMargin(S(UI.SP.lg), 0, S(UI.SP.lg), S(UI.SP.md))

    local planche = PAP.Bouton(ligneDessin, "OUVRIR LA PLANCHE", { style = "primary", h = 40 })
    planche:Dock(RIGHT)
    planche:SetWide(S(220))
    planche.DoClick = function()
        f:Remove()   -- on quitte le pupitre pour la planche plein ecran
        if ARK_ACADEMY.TraitsCL then ARK_ACADEMY.TraitsCL.Ouvrir(tableau) end
    end

    local effacer = PAP.Bouton(ligneDessin, "TOUT EFFACER", { style = "ghost", h = 40 })
    effacer:Dock(RIGHT)
    effacer:SetWide(S(150))
    effacer:DockMargin(0, 0, S(UI.SP.xs), 0)
    effacer.DoClick = function()
        if ARK_ACADEMY.TraitsCL then ARK_ACADEMY.TraitsCL.Vider(tableau) end
    end

    -- LES ELEVES AUSSI. Un seul bouton, qui dit son etat : ouvert ou ferme.
    local eleves = PAP.Bouton(ligneDessin,
        d.libre and "FERMER AUX ELEVES" or "OUVRIR AUX ELEVES",
        { style = d.libre and "success" or "ghost", h = 40 })
    eleves:Dock(LEFT)
    eleves:SetWide(S(220))
    eleves.DoClick = function() Envoyer(tableau, "dessin_libre") end

    -- Tant qu'on ne tient pas le tableau, on s'arrete la : la parole et le
    -- rendu n'ont de sens que pour celui qui l'anime.
    if not jeTiens then
        if d.regler then
            local regler = PAP.Bouton(f.Body, "REGLER LA TAILLE", { style = "ghost", h = 44 })
            regler:Dock(BOTTOM)
            regler.DoClick = function()
                net.Start("ARK_Academy_TableauReglage")
                net.WriteEntity(tableau)
                net.SendToServer()
            end
        end
        return
    end

    -- ── 4. La parole ────────────────────────────────────────────────────────
    --
    -- LE GESTE PRINCIPAL EST DANS LA SALLE : l'instructeur vise une main levee et
    -- appuie sur E (voir cl_academy_parole). Cette carte n'est que le rappel,
    -- pour qui prefere la liste — elle ne s'affiche que s'il y a quelque chose.
    if d.parole and (d.parole.nom or #d.parole.mains > 0) then
        local par = d.parole

        local carte = PAP.Fiche(f.Body, { h = hParole, accent = ENCRE_VERTE })
        carte:Dock(TOP)
        carte:DockMargin(0, S(UI.SP.sm), 0, 0)
        carte.PaintInner = function(_, w2, h2)
            PAP.Texte("LA PAROLE", PAP.F("Label"), S(UI.SP.lg), S(UI.SP.md),
                PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Texte(par.nom and ("Elle est a " .. par.nom) or "Mains levees :",
                PAP.F("Petit"), S(UI.SP.lg), S(30),
                par.nom and ENCRE_VERTE or PAP.ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        if par.nom then
            local reprendre = PAP.Bouton(carte, "REPRENDRE LA PAROLE", { style = "ghost", h = 34 })
            reprendre:Dock(BOTTOM)
            reprendre:DockMargin(S(UI.SP.lg), 0, S(UI.SP.lg), S(UI.SP.sm))
            reprendre.DoClick = function() Envoyer(tableau, "parole", "") end
        end

        local mains = PAP.Defilement(carte)
        mains:Dock(FILL)
        mains:DockMargin(S(UI.SP.lg), S(56), S(UI.SP.lg), S(6))

        for i, m in ipairs(par.mains) do
            local l = PAP.Ligne(mains, { h = 32, clickable = true })
            l:Dock(TOP)
            l:DockMargin(0, 0, 0, S(UI.SP.xs))
            l.PaintInner = function(_, w2, h2)
                PAP.Texte(i .. ".  " .. m.nom, PAP.F("Main"), S(12), h2 * 0.5,
                    PAP.ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                PAP.Texte("donner la parole", PAP.F("Label"), w2 - S(14), h2 * 0.5,
                    ENCRE_VERTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            l.DoClick = function() Envoyer(tableau, "parole", tostring(m.id)) end
        end
    end

    -- ── 5. Le pied ──────────────────────────────────────────────────────────
    --
    -- Rendre, toujours. Regler, seulement si on en a le droit : un professeur
    -- ordinaire n'a pas a voir un bouton qui lui repondra « reserve au staff ».
    local pied = vgui.Create("EditablePanel", f.Body)
    pied:Dock(BOTTOM)
    pied:SetTall(S(44))

    local rendre = PAP.Bouton(pied, "EFFACER ET RENDRE LE TABLEAU", { style = "ghost", h = 44 })
    rendre:Dock(FILL)
    rendre.DoClick = function()
        Envoyer(tableau, "rendre")
        f:Remove()
    end

    if d.regler then
        local regler = PAP.Bouton(pied, "REGLER LA TAILLE", { style = "ghost", h = 44 })
        regler:Dock(RIGHT)
        regler:SetWide(S(220))
        regler:DockMargin(S(UI.SP.sm), 0, 0, 0)
        regler.DoClick = function()
            net.Start("ARK_Academy_TableauReglage")
            net.WriteEntity(tableau)
            net.SendToServer()
        end
    end
end)

-- ── La projection de l'élève ────────────────────────────────────────────────

net.Receive("ARK_Academy_Projection", function()
    local tableau = net.ReadEntity()
    -- L'INDEX EST LU MEME QUAND L'ENTITE MANQUE, et c'est tout l'interet.
    --
    -- `net.ReadEntity` rend NULL tant que l'entite n'est pas arrivee chez nous : on vient
    -- d'apparaitre, ou on entre dans la piece. On perdait alors l'URL, et le serveur, lui,
    -- notait la projection comme delivree — elle n'etait PLUS JAMAIS renvoyee. Le tableau
    -- restait vide pour cette personne jusqu'a ce que le professeur reprojette, et personne
    -- ne pouvait comprendre pourquoi.
    --
    -- L'index, lui, suffit : `DessinerWeb` lit `Proj[self:EntIndex()]` quand l'entite finit
    -- par arriver. L'image se pose alors toute seule.
    local idx     = net.ReadUInt(13)
    local url     = net.ReadString() or ""
    local titre   = net.ReadString() or ""
    local ecoule  = net.ReadFloat() or 0

    if not IsValid(tableau) and idx > 0 then
        CL.Proj = CL.Proj or {}
        CL.Proj[idx] = url
        ARK_ACADEMY.BoardCL = ARK_ACADEMY.BoardCL or {}
        ARK_ACADEMY.BoardCL.Depart = ARK_ACADEMY.BoardCL.Depart or {}
        ARK_ACADEMY.BoardCL.Depart[idx] = (url ~= "") and (CurTime() - ecoule) or nil
        return
    end

    -- On note l'instant OU LA PROJECTION A COMMENCE, pas la duree ecoulee : le lecteur
    -- peut etre monte plusieurs secondes plus tard (chargement, distance), et c'est
    -- l'ecart au moment du montage qui doit servir de point de depart.
    ARK_ACADEMY.BoardCL = ARK_ACADEMY.BoardCL or {}
    ARK_ACADEMY.BoardCL.Depart = ARK_ACADEMY.BoardCL.Depart or {}
    if IsValid(tableau) then
        ARK_ACADEMY.BoardCL.Depart[tableau:EntIndex()] = (url ~= "") and (CurTime() - ecoule) or nil
    end

    -- LE TABLEAU DU MONDE D'ABORD : c'est lui qui projette. On note l'URL, son
    -- `Draw` s'occupe du lecteur et du son.
    CL.Proj = CL.Proj or {}
    if IsValid(tableau) then CL.Proj[tableau:EntIndex()] = url end

    -- Le panneau ne double plus la projection : deux lecteurs, ce serait deux
    -- fois le son. Il ne sert qu'à celui qui n'a pas le tableau en vue.
    if IsValid(tableau) then
        if IsValid(CL.Ecran) then CL.Ecran:Remove() end
        return
    end

    if IsValid(CL.Ecran) then CL.Ecran:Remove() end
    if url == "" then return end          -- coupure : on ferme, c'est tout
    if not Charte() then return end

    local f = PAP.Fenetre{
        title = "PROJECTION",
        sub = titre ~= "" and titre or "Cours en salle",
        w = 1180, h = 760, accent = PAP.BLEU,
    }
    CL.Ecran = f

    -- Le clavier reste AU JEU : un élève doit pouvoir parler pendant le cours.
    -- Le DHTML n'a donc pas le focus clavier, ce qui suffit pour une vidéo ou
    -- un diaporama que l'instructeur pilote.
    f:SetKeyboardInputEnabled(false)

    local html = vgui.Create("DHTML", f.Body)
    CL.EcranHTML = html   -- pour le volume en direct (cl_academy_volume)
    html:Dock(FILL)
    html:SetAllowLua(false)
    -- Même règle que sur le tableau : nos fichiers passent par notre lecteur.
    local B = ARK_ACADEMY and ARK_ACADEMY.Board
    if B and B.EstCoursHub and B.EstCoursHub(url) then
        html:SetHTML((B.PageMedia or B.PageVideo)(url, false))
    else
        html:OpenURL(url)
        -- Meme parade que sur le tableau pour l'erreur 153 du lecteur YouTube.
        if B and B.EstYouTube and B.EstYouTube(url) then
            local js = B.JSIframe(url)
            local rejouer = function() if IsValid(html) then html:RunJavascript(js) end end
            html.OnDocumentReady = rejouer
            timer.Simple(1.5, rejouer)
            timer.Simple(4.0, rejouer)
        end
    end

    -- L'ÉCRAN NE SE FERME PLUS TOUT SEUL.
    --
    -- Il se fermait dès que le joueur n'était plus dans un pod. C'était une
    -- deuxième autorité, en désaccord avec le serveur : en mode montage la
    -- projection s'adresse à toute la salle, debout compris, et l'écran se
    -- refermait aussitôt ouvert.
    --
    -- Le serveur tient maintenant la liste de ceux qui doivent voir, la
    -- rafraîchit chaque seconde et envoie une URL vide à ceux qui en sortent.
    -- Le client se contente d'obéir — une seule autorité, pas deux.
end)


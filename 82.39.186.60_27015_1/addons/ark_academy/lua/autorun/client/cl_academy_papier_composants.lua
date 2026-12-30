-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_papier_composants.lua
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
--  ARK_ACADEMY — LES COMPOSANTS DE PAPIER
--
--  Chacun part d'un composant ARK_UI et n'en remplace QUE la peinture. Le
--  survol animé, l'enfoncement, la reprise du clavier, la touche ÉCHAP, le
--  défilement : tout ça reste celui de la charte, et restera corrigé avec elle.
--
--  La matière (matériaux, encre, sons, tracés) vit dans `cl_academy_papier.lua`.
-- ============================================================================

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.Papier = ARK_ACADEMY.Papier or {}

local PAP = ARK_ACADEMY.Papier

local UI, S, M_PANNEAU

--- ark_academy se charge AVANT ark_ui (ordre alphabétique) : la globale n'existe
--- pas à la lecture de ce fichier. On ne la capture qu'au premier usage — et le
--- matériau avec, pour ne dépendre d'aucun ordre entre nos deux fichiers.
local function Charte()
    if not UI then
        UI = ARK_UI
        S  = UI and UI.S
        M_PANNEAU = PAP.MAT and PAP.MAT.panneau
    end
    return UI and M_PANNEAU and true or false
end
PAP.Charte = Charte

--- Texte à l'encre : une ombre très faible d'un pixel, comme de l'encre qui a
--- bu dans la fibre. C'est ce qui empêche le texte de flotter sur le papier.
---
--- SON OMBRE A SA PROPRE COULEUR DE TRAVAIL, ET C'EST TOUT LE SUJET. La version
--- précédente appelait `PAP.C` pour l'ombre — or `PAP.C` réécrit la couleur
--- partagée `sc1`, celle-là même que l'appelant venait d'en tirer pour son
--- `col`. Les deux traits partaient donc dans l'encre de l'ombre, à alpha 26 :
--- TOUT le texte de l'académie s'affichait en gris très pâle sur du papier
--- clair, titres compris. Une couleur partagée ne se réécrit jamais entre le
--- moment où on la produit et celui où on la consomme.
local ombre = Color(0, 0, 0, 26)

function PAP.Texte(txt, police, x, y, col, ax, ay)
    ombre.r, ombre.g, ombre.b = PAP.OMBRE.r, PAP.OMBRE.g, PAP.OMBRE.b
    ombre.a = 26

    draw.SimpleText(txt, police, x + 1, y + 1, ombre, ax, ay)
    draw.SimpleText(txt, police, x, y, col, ax, ay)
end

-- ── La fenêtre ──────────────────────────────────────────────────────────────

--- Une fenêtre de l'académie : une feuille posée, avec sa plaque de titre.
---
--- ON REMPLACE `f.Paint`, ET C'EST UN ENGAGEMENT. Ce champ est le seul endroit
--- où ARK_UI écrit `self.CloseRect`, que `f:OnMousePressed` relit pour savoir si
--- le clic a touché la croix. Une peinture de remplacement qui oublie cette
--- ligne donne une fenêtre qu'on ne peut plus fermer à la souris. Le voile,
--- l'animation d'ouverture et le titre sont dans le même cas : ils vivent tous
--- dans `Paint`, donc ils sont tous refaits ici.
function PAP.Fenetre(opts)
    if not Charte() then return ARK_UI and ARK_UI.Frame(opts) end
    opts = opts or {}

    local f = UI.Frame(opts)
    if not IsValid(f) then return end

    local accent  = opts.accent or PAP.ROUGE
    local headerH = f.HeaderH
    -- LA POLICE DU TITRE EST NEGOCIABLE, la charte reste le defaut. Les fenetres de
    -- l'Academie titrent en Caveat (manuscrit) ; un ecran dont tout le reste est en Chinese
    -- Rocks peut demander la meme, sans qu'on change la charte pour tout le monde.
    local titrePolice = opts.titrePolice or PAP.F("Titre")
    f.Accent = accent

    function f:Paint(pw, ph)
        local k = self:Anim()
        local off = (1 - k) * S(18)
        local a = 255 * k

        -- le voile : dessiné ici, clipping coupé, comme dans la charte
        if self.DimAlpha > 0 then
            local sx, sy = self:LocalToScreen(0, 0)
            surface.DisableClipping(true)
            surface.SetDrawColor(PAP.C(UI.BG, self.DimAlpha * k))
            surface.DrawRect(-sx, -sy, ScrW(), ScrH())
            surface.DisableClipping(false)
        end

        UI.Shadow(S(UI.R.md), S(6), off + S(6), pw - S(12), ph - S(12),
            PAP.C(UI.SHADOW, 220 * k), S(40), S(52))

        -- LA FEUILLE. Le panneau donne la silhouette et les bords déchirés ; le
        -- grain vient par dessus, EN RETRAIT de la marge — poussé jusqu'au bord
        -- il déborderait de la déchirure et la feuille redeviendrait un
        -- rectangle beige.
        local m = S(22)
        PAP.Neuf(M_PANNEAU, 0, off, pw, ph, m, PAP.C(color_white, a))
        PAP.Fond(m, off + m, pw - m * 2, ph - m * 2, S(420),
            PAP.C(color_white, 105 * k))

        -- L'EN-TÊTE EST ÉCRIT, PAS PLAQUÉ. La première version posait le
        -- parchemin en bandeau de titre : c'est un dessin vectoriel gris froid,
        -- avec un cadre noir dur et un rouleau de métal, et comprimé sur 1180
        -- de large il donnait une fenêtre bicolore — barre grise sur corps
        -- crème. Le titre d'un registre est écrit sur sa couverture ; il lui
        -- faut de l'encre et un filet, pas une plaque.
        local hy, hh = off + S(10), headerH - S(14)

        -- TITRE ET SOUS-TITRE NE SE CHEVAUCHENT PLUS. Le sous-titre etait pose
        -- a 42 px sous le haut du titre, or la police de titre en fait 54 : la
        -- seconde ligne s'ecrivait dans les jambages de la premiere. On aligne
        -- le titre sur sa LIGNE DE BASE (au bas de l'en-tete) et le sous-titre
        -- juste dessous, dans la marge restante.
        if opts.sub then
            -- Le titre part du HAUT de l'en-tete ; avec les titres en capitales
            -- (DIRECTION, TABLEAU, SALLE 1) son encre s'arrete vers +50, et le
            -- sous-titre imprime commence a +54 : les deux tiennent dans les
            -- 74 px de l'en-tete a sous-titre d'ARK_UI, sans se toucher.
            PAP.Texte(opts.title or "", titrePolice, S(46), hy,
                PAP.C(PAP.ENCRE_FORT, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            PAP.Texte(opts.sub, PAP.F("Sous"), S(48), hy + S(52),
                PAP.C(PAP.ENCRE_PALE, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        else
            PAP.Texte(opts.title or "", titrePolice, S(46), hy + hh * 0.5 - S(4),
                PAP.C(PAP.ENCRE_FORT, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        -- le double filet qui ferme l'en-tête, comme en tête de registre
        surface.SetDrawColor(PAP.C(accent, 170 * k))
        surface.DrawRect(S(46), hy + hh - S(2), pw - S(150), S(2))
        surface.SetDrawColor(PAP.C(PAP.ENCRE, 60 * k))
        surface.DrawRect(S(46), hy + hh + S(3), pw - S(150), 1)

        -- le cachet de l'établissement, apposé de travers sur la couverture
        PAP.Cachet(pw - S(88), hy + hh * 0.5 - S(4), S(46), accent, -12)

        -- LA CROIX. `CloseRect` est relu par le clic : sans ces quatre lignes,
        -- la fenêtre ne se ferme plus qu'à la touche ÉCHAP.
        if not opts.noClose then
            local cs = S(30)
            local cx, cy = pw - S(52), off + S(18)
            local mx, my = self:CursorPos()
            local hov = mx >= cx and mx <= cx + cs and my >= cy and my <= cy + cs
            self.CloseHover = UI.Approach(self.CloseHover, hov and 1 or 0, FrameTime(), 14)

            PAP.Texte("✕", UI.F("H2"), cx + cs * 0.5, cy + cs * 0.5,
                PAP.Mix(PAP.ENCRE_PALE, PAP.ROUGE, self.CloseHover),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            self.CloseRect = self.CloseRect or {}
            self.CloseRect[1], self.CloseRect[2] = cx, cy
            self.CloseRect[3], self.CloseRect[4] = cs, cs
        end
    end

    -- UN SIXIÈME DE SECONDE PLUS TARD. `UI.Frame` joue un clic d'application à
    -- la toute fin de sa construction : lancé au même instant, il écrase
    -- l'attaque de la couverture qu'on ouvre et on n'entend que le clic.
    timer.Simple(0.06, function()
        if IsValid(f) then PAP.Son("ouvre") end
    end)

    -- fermer un registre, ça s'entend aussi
    local avant = f.Close
    f.Close = function(self) PAP.Son("ferme") avant(self) end

    -- L'ACCENT NE DESCEND PAS TOUT SEUL. `UI.Frame` pose `f.Accent` mais jamais
    -- `f.Body.Accent`, et tous les composants de la charte lisent
    -- `parent.Accent` : créés dans le Body, ils repartiraient sur l'or.
    if IsValid(f.Body) then f.Body.Accent = accent end

    return f
end

-- ── La feuille posée ────────────────────────────────────────────────────────

--- Une fiche du dossier. `o.accent` colore le filet de marge.
function PAP.Fiche(parent, o)
    if not Charte() then return ARK_UI and ARK_UI.Card(parent, o) end
    o = o or {}

    local c = UI.Card(parent, o)
    c.Accent = o.accent
    -- LE COIN CORNÉ EST HORS-CHARTE PAR DÉFAUT. Un coin qui se replie dit
    -- « papier » une fois ; posé sur douze fiches empilées il dit « j'ai collé
    -- le même PNG douze fois ». Et ses bords de coupe sont droits alors que la
    -- feuille est déchirée : deux tranches différentes à angle droit.
    c.Corne  = o.corne == true

    c.Paint = function(self, w, h)
        PAP.Neuf(M_PANNEAU, 0, 0, w, h, S(16))
        if self.Accent then
            surface.SetDrawColor(PAP.C(self.Accent, 160))
            surface.DrawRect(S(11), S(14), S(3), h - S(28))
        end
        if self.Corne then PAP.Coin(w - S(32), S(3), S(30)) end
        if self.PaintInner then self:PaintInner(w, h) end
    end
    return c
end

-- ── La ligne de registre ────────────────────────────────────────────────────

--- Une entrée : pas une carte, une LIGNE, comme dans un cahier. Le survol pose
--- un liseré d'encre à gauche plutôt qu'un fond plus clair — sur du papier, un
--- rectangle qui s'éclaire ne veut rien dire.
function PAP.Ligne(parent, o)
    if not Charte() then return ARK_UI and ARK_UI.Row(parent, o) end
    o = o or {}

    local r = UI.Row(parent, o)
    r.Accent = o.accent

    r.Paint = function(self, w, h)
        self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)

        if self.Hover > 0.02 then
            surface.SetDrawColor(PAP.C(PAP.OMBRE, 16 * self.Hover))
            surface.DrawRect(0, 0, w, h)
        end

        -- la ligne réglée sur laquelle l'entrée est écrite
        surface.SetDrawColor(PAP.LIGNE)
        surface.DrawRect(S(6), h - 1, w - S(12), 1)

        surface.SetDrawColor(PAP.C(self.Accent or PAP.ROUGE, 40 + 190 * self.Hover))
        surface.DrawRect(0, S(4), S(3), h - S(8))

        if self.PaintInner then self:PaintInner(w, h) end
    end

    if o.clickable then
        local avant = r.DoClick
        r.DoClick = function(self)
            if avant then avant(self) end
        end
    end
    return r
end

-- ── Le bouton ───────────────────────────────────────────────────────────────

--- La peinture d'un bouton de papier. Sortie du composant parce que les
--- dialogues de la charte fabriquent LEURS boutons eux-mêmes : c'est la même
--- peinture qu'il faut leur poser, pas une copie qui divergera.
local function PeintureBouton(self, w, h)
    local dt = FrameTime()
    self.Hover = UI.Approach(self.Hover, (self:IsHovered() and self.Enabled) and 1 or 0, dt, 14)
    self.Press = UI.Approach(self.Press, (self:IsDown() and self.Enabled) and 1 or 0, dt, 22)

    local st = self.Style
    local fond, encre
    if not self.Enabled then
        fond, encre = nil, PAP.ENCRE_MORTE
    elseif st == "primary" or st == "accent" then
        fond, encre = self.PapAccent or PAP.ENCRE, PAP.PAPIER
    elseif st == "danger" then
        fond, encre = PAP.ROUGE, PAP.PAPIER
    elseif st == "success" then
        fond, encre = PAP.BLEU, PAP.PAPIER
    else
        fond, encre = nil, PAP.ENCRE
    end

    local off = self.Press * S(2)
    local hh = h - off

    if fond then
        surface.SetDrawColor(PAP.C(fond, 200 + 55 * self.Hover))
        surface.DrawRect(0, off, w, hh)
        surface.SetDrawColor(PAP.C(PAP.OMBRE, 50))
        surface.DrawOutlinedRect(0, off, w, hh, 1)
    else
        -- un trait tracé à la règle, épaissi au survol
        surface.SetDrawColor(PAP.C(PAP.ENCRE, 90 + 120 * self.Hover))
        surface.DrawOutlinedRect(0, off, w, hh, self.Hover > 0.5 and 2 or 1)
        if self.Hover > 0.02 then
            surface.SetDrawColor(PAP.C(PAP.OMBRE, 20 * self.Hover))
            surface.DrawRect(0, off, w, hh)
        end
    end

    PAP.Texte(self.Label, UI.F("H2"), w * 0.5, off + hh * 0.5,
        PAP.C(encre, self.Enabled and 255 or 150),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- ── Reconnaître un panel, sans se tromper ───────────────────────────────────
--
--  `Panel:DrawTextEntryText` EXISTE SUR TOUS LES PANELS. C'est une méthode de
--  la classe de base, pas la marque d'un champ de saisie : tester sa présence
--  revenait à dire « oui » pour n'importe quoi. Le repeintage des dialogues
--  posait donc la peinture d'un champ sur des panneaux ordinaires, qui n'ont ni
--  `SetTextColor` ni `GetPlaceholderText` — d'où le plantage au clic, puis
--  l'erreur répétée à chaque image.
--
--  On teste ce qu'AUCUN panel de base ne porte : `SetCursorColor` et
--  `SetPlaceholderText` sont propres au DTextEntry, `Hover`/`Press` sont posés
--  par `UI.Button` lui-même.
local function EstChamp(p)
    return p.SetCursorColor ~= nil and p.SetPlaceholderText ~= nil
        and p.GetValue ~= nil
end

local function EstBouton(p)
    return isstring(p.Label) and isstring(p.Style) and p.Hover ~= nil
end

--- La peinture d'un champ : on n'écrit pas dans une boîte, on écrit SUR UNE
--- LIGNE.
local function PeintureChamp(self, w, h)
    self.Focus = UI.Approach(self.Focus or 0, self:HasFocus() and 1 or 0, FrameTime(), 14)

    surface.SetDrawColor(PAP.C(PAP.OMBRE, 12 + 10 * self.Focus))
    surface.DrawRect(0, 0, w, h)

    surface.SetDrawColor(PAP.Mix(PAP.LIGNE, PAP.ROUGE, self.Focus))
    surface.DrawRect(S(4), h - S(6), w - S(8), self.Focus > 0.5 and 2 or 1)

    -- L'INVITE EST À NOTRE CHARGE. `DrawTextEntryText` ne peint que le texte
    -- saisi ; l'invite, elle, est dessinée par le Paint d'origine du
    -- DTextEntry — celui qu'on vient justement de remplacer. Sans ces trois
    -- lignes, tous les champs de l'académie sont vides et ne disent plus ce
    -- qu'on attend d'eux.
    if self.GetPlaceholderText and (self:GetValue() or "") == "" and not self:HasFocus() then
        local invite = self:GetPlaceholderText()
        if invite and invite ~= "" then
            draw.SimpleText(invite, PAP.F("Petit"), S(6), h * 0.5 - S(3),
                PAP.ENCRE_MORTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    self:DrawTextEntryText(PAP.ENCRE, PAP.C(PAP.ROUGE, 90), PAP.ENCRE_FORT)
end

--- Un bouton tamponné : pas de pastille pleine et arrondie, un cadre tracé à
--- l'encre. `primary` est un tampon plein, `danger` un tampon rouge.
function PAP.Bouton(parent, texte, o)
    if not Charte() then return ARK_UI and ARK_UI.Button(parent, texte, o) end
    o = o or {}

    local b = UI.Button(parent, texte, o)
    b.Style = o.style or "ghost"
    b.PapAccent = o.color or PAP.ENCRE
    b.Paint = PeintureBouton

    b.DoClick = function(self)
        -- Ne rien faire ne fait pas de bruit : un bouton desactive se tait.
        if not self.Enabled then return end
        PAP.Son(self.Style == "danger" and "rature" or "cachet")
        if o.onClick then o.onClick(self) end
    end
    return b
end

-- ── Les intercalaires ───────────────────────────────────────────────────────

--- Les onglets sont des ONGLETS DE CLASSEUR : ils dépassent en haut, l'actif
--- descend d'un cran et se fond dans la page. En changer tourne une page.
function PAP.Onglets(parent, noms, onChange)
    if not Charte() then return ARK_UI and ARK_UI.Tabs(parent, noms, onChange) end

    local t = UI.Tabs(parent, noms, onChange)
    t:SetTall(S(48))

    t.Paint = function(self, w, h)
        local dt = FrameTime()
        local mx, my = self:CursorPos()
        local x, cible = 0, 0

        for i, nom in ipairs(noms) do
            surface.SetFont(UI.F("H2"))
            local tw = surface.GetTextSize(nom)
            local bw = tw + S(38)

            self.Rects[i] = self.Rects[i] or {}
            local r = self.Rects[i]
            r[1], r[2], r[3], r[4] = x, 0, bw, h
            if i == self.Index then cible = x end

            if i ~= self.Index then
                local hov = mx >= x and mx <= x + bw and my >= 0 and my <= h
                local dy = hov and S(3) or S(7)
                PAP.Neuf(M_PANNEAU, x, dy, bw, h - dy, S(12),
                    PAP.C(color_white, hov and 240 or 200))
                PAP.Texte(nom, UI.F("H2"), x + bw * 0.5, dy + (h - dy) * 0.5,
                    PAP.Mix(PAP.ENCRE_PALE, PAP.ENCRE, hov and 1 or 0),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            x = x + bw + S(UI.SP.xs)
        end

        -- l'intercalaire actif en dernier : il doit passer devant ses voisins
        self.Slide = UI.Approach(self.Slide, cible, dt, 16)
        local cur = self.Rects[self.Index]
        if cur then
            PAP.Neuf(M_PANNEAU, self.Slide, 0, cur[3], h + S(8), S(12))
            surface.SetDrawColor(PAP.C(parent.Accent or PAP.ROUGE, 220))
            surface.DrawRect(self.Slide + S(12), S(5), cur[3] - S(24), S(2))
            PAP.Texte(noms[self.Index], UI.F("H2"),
                self.Slide + cur[3] * 0.5, h * 0.5 + S(3), PAP.ENCRE_FORT,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    t.OnMousePressed = function(self, mc)
        if mc ~= MOUSE_LEFT then return end
        local mx, my = self:CursorPos()
        for i, r in ipairs(self.Rects) do
            if mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then
                if self.Index ~= i then
                    self.Index = i
                                    if onChange then onChange(i, noms[i]) end
                end
                return
            end
        end
    end
    return t
end

-- ── Le champ ────────────────────────────────────────────────────────────────

--- On n'écrit pas dans une boîte, on écrit SUR UNE LIGNE. Et chaque caractère
--- posé fait crisser la plume : c'est ce détail qui donne l'impression d'écrire
--- plutôt que de remplir un formulaire.
function PAP.Champ(parent, placeholder, o)
    if not Charte() then return ARK_UI and ARK_UI.Input(parent, placeholder, o) end
    o = o or {}

    local e = UI.Input(parent, placeholder, o)

    e.Paint = PeintureChamp
    e:SetFont(PAP.F("Main"))
    e:SetTextColor(PAP.ENCRE)
    e:SetCursorColor(PAP.ENCRE)

    -- PAS DE SON PAR CARACTERE. Un crissement a chaque touche, c'etait la
    -- moitie de la plainte « les sons ne sont pas bons » : un son qui part dix
    -- fois par seconde n'est plus un son, c'est un bruit de fond.
    e.OnTextChanged = function(self)
        if o.onChange then o.onChange(self) end
    end
    return e
end

-- ── Le défilement ───────────────────────────────────────────────────────────

--- Le curseur est un SIGNET : un ruban qui descend le long de la tranche.
function PAP.Defilement(parent)
    if not Charte() then return ARK_UI and ARK_UI.Scroll(parent) end

    local s = UI.Scroll(parent)
    local bar = s:GetVBar()
    bar:SetWide(S(8))
    bar.Paint = function(_, w, h)
        surface.SetDrawColor(PAP.C(PAP.OMBRE, 18))
        surface.DrawRect(w * 0.5 - 1, 0, 2, h)
    end
    bar.btnGrip.Paint = function(self, w, h)
        surface.SetDrawColor(PAP.C(PAP.ROUGE,
            self.Depressed and 235 or (self:IsHovered() and 205 or 165)))
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(PAP.C(PAP.OMBRE, 60))
        surface.DrawRect(0, h - S(6), w, S(6))
    end
    return s
end

-- ── L'état vide ─────────────────────────────────────────────────────────────

--- Une page blanche, et ce qu'il faudrait y écrire.
---
--- Dockée en TOP avec une hauteur RÉELLE : dans une zone défilante, un FILL
--- vaut zéro et le texte se dessine à cheval sur le bord.
function PAP.Vide(parent, titre, sous)
    if not Charte() then return end

    local e = vgui.Create("DPanel", parent)
    e:Dock(TOP)
    e:SetTall(S(240))
    e.Paint = function(_, w, h)
        PAP.Sceau(w * 0.5, h * 0.5 - S(48), S(54), PAP.C(PAP.ENCRE_MORTE, 80), 8)
        PAP.Texte(titre, PAP.F("Titre"), w * 0.5, h * 0.5 + S(6), PAP.ENCRE_PALE,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if sous then
            PAP.Texte(sous, PAP.F("Petit"), w * 0.5, h * 0.5 + S(38), PAP.ENCRE_MORTE,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    return e
end

-- ── Le sélecteur ────────────────────────────────────────────────────────────

--- Une liste déroulante d'encre. Le skin Derma la peindrait en sombre : sur du
--- papier, c'est le seul contrôle standard qui détonne vraiment.
function PAP.Selecteur(parent, candidats, placeholder)
    if not Charte() then return end

    local box = vgui.Create("DComboBox", parent)
    box:SetFont(PAP.F("Petit"))
    box:SetTextColor(PAP.ENCRE)
    box:SetValue(placeholder or "Choisir...")
    box.Hover = 0

    box.Paint = function(self, w, h)
        self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
        surface.SetDrawColor(PAP.C(PAP.OMBRE, 12 + 10 * self.Hover))
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(PAP.C(PAP.ENCRE, 70 + 90 * self.Hover))
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        PAP.Texte("v", UI.F("Tiny"), w - S(14), h * 0.5, PAP.ENCRE_PALE,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    for _, c in ipairs(candidats or {}) do
        box:AddChoice(c.nom, c.cid)
    end

    -- LE MENU OUVERT EST LA DERNIÈRE COUTURE SOMBRE. Le skin Derma d'ARK_UI le
    -- peint pour du fond noir, et il s'ouvre pile là où on regarde le plus :
    -- choisir un personnage avant AJOUTER ou SENSEI. On l'habille à l'instance,
    -- sans toucher au skin partagé — le reste du serveur garde le sien.
    local ouvrir = box.OpenMenu
    box.OpenMenu = function(self, ...)
        ouvrir(self, ...)

        local menu = self.Menu
        if not IsValid(menu) then return end

        menu.Paint = function(_, w, h)
            PAP.Neuf(M_PANNEAU, 0, 0, w, h, S(12))
        end

        local toile = menu.GetCanvas and menu:GetCanvas()
        for _, opt in ipairs(toile and toile:GetChildren() or menu:GetChildren()) do
            if opt.SetTextColor then
                opt:SetTextColor(PAP.ENCRE)
                opt:SetTextInset(S(10), 0)
                opt.Paint = function(o, w, h)
                    if o:IsHovered() then
                        surface.SetDrawColor(PAP.C(PAP.OMBRE, 26))
                        surface.DrawRect(0, 0, w, h)
                        surface.SetDrawColor(PAP.C(PAP.ROUGE, 200))
                        surface.DrawRect(0, 0, S(3), h)
                    end
                    surface.SetDrawColor(PAP.LIGNE)
                    surface.DrawRect(S(8), h - 1, w - S(16), 1)
                end
            end
        end
    end

    local avant = box.OnSelect
    box.OnSelect = function(self, i, val, data)
        if avant then avant(self, i, val, data) end
    end
    return box
end

-- ── Les dialogues ───────────────────────────────────────────────────────────
--
--  `UI.Dialog` fabrique SES boutons et SON champ lui-même, dans sa closure : on
--  ne peut pas lui passer une peinture. On repeint donc l'objet rendu, ce qui a
--  l'avantage de garder son voile, sa touche ÉCHAP, son clic « à côté » et sa
--  hauteur calculée sur le texte réel.

--- Repeint un dialogue de la charte en note de papier.
local function Papieriser(d, titre, texte, accent)
    if not IsValid(d) then return d end

    -- le texte est découpé UNE fois, pas à chaque image : `surface.GetTextSize`
    -- dans un Paint est exactement ce qu'OPTIMISATION.md §2 interdit.
    -- LA MEME POLICE QUE CELLE QUI A DIMENSIONNE LE DIALOGUE. `UI.Dialog`
    -- calcule sa hauteur sur UI.F("Body") ; re-envelopper ici avec une autre
    -- police donne plus de lignes que de place, et la derniere sort de la note.
    local lignes = UI.Wrap(texte or "", UI.F("Body"), d:GetWide() - S(60))
    surface.SetFont(UI.F("Body"))
    local _, hl = surface.GetTextSize("A")
    hl = hl + S(5)

    d.Accent = accent or PAP.ROUGE

    d.Paint = function(self, pw, ph)
        local k = UI.EaseOut(math.Clamp((SysTime() - self.Born) / 0.20, 0, 1))
        local off = (1 - k) * S(10)

        UI.Shadow(S(UI.R.md), S(4), off + S(4), pw - S(8), ph - S(8),
            PAP.C(UI.SHADOW, 215 * k), S(38), S(48))
        PAP.Neuf(M_PANNEAU, 0, off, pw, ph, S(18), PAP.C(color_white, 255 * k))

        PAP.Sceau(pw * 0.5, off + S(6), S(34), PAP.C(self.Accent, 220 * k), 14)

        local y = off + S(34)
        if titre then
            PAP.Texte(titre, PAP.F("Titre"), pw * 0.5, y,
                PAP.C(PAP.ENCRE_FORT, 255 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + S(38)
        end
        for i = 1, #lignes do
            PAP.Texte(lignes[i], UI.F("Body"), pw * 0.5, y + S(10) + (i - 1) * hl,
                PAP.C(PAP.ENCRE, 240 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end

    -- le voile de fond, dans la teinte de l'encre plutôt que du bleu nuit
    if IsValid(d.Back) then
        d.Back.Paint = function(_, bw, bh)
            local k = math.Clamp((SysTime() - d.Born) / 0.20, 0, 1)
            surface.SetDrawColor(PAP.C(UI.BG, 165 * k))
            surface.DrawRect(0, 0, bw, bh)
        end
    end

    -- les boutons et le champ, où qu'ils soient dans l'arbre
    local function Parcourir(p)
        for _, c in ipairs(p:GetChildren()) do
            if EstBouton(c) then
                c.PapAccent = c.PapAccent or accent or PAP.ENCRE
                c.Paint = PeintureBouton
            elseif EstChamp(c) then
                c.Paint = PeintureChamp
                c:SetTextColor(PAP.ENCRE)
                c:SetCursorColor(PAP.ENCRE)
            end
            Parcourir(c)
        end
    end
    Parcourir(d)

    return d
end

--- Confirmation, sur papier.
function PAP.Confirmer(opts)
    if not Charte() then return ARK_UI and ARK_UI.Confirm(opts) end
    opts = opts or {}

    local d = UI.Confirm(opts)

    return Papieriser(d, opts.title or "CONFIRMATION", opts.text,
        opts.danger and PAP.ROUGE or (opts.accent or PAP.ENCRE))
end

--- Saisie, sur papier. La plume crisse pendant qu'on écrit.
function PAP.Demander(opts)
    if not Charte() then return ARK_UI and ARK_UI.Prompt(opts) end
    opts = opts or {}

    local d = UI.Prompt(opts)
    Papieriser(d, opts.title or "SAISIE", opts.text, opts.accent or PAP.ENCRE)

    -- Le champ n'existe pas encore quand `Papieriser` parcourt l'arbre dans
    -- certains ordres de création : on repasse une image plus tard, et on en
    -- profite pour lui brancher le son d'écriture.
    timer.Simple(0, function()
        if not IsValid(d) then return end
        for _, c in ipairs(d:GetChildren()) do
            if EstChamp(c) then
                c.Paint = PeintureChamp
                c:SetTextColor(PAP.ENCRE)
                c:SetCursorColor(PAP.ENCRE)
                c.OnTextChanged = function(self)
                    local n = #(self:GetValue() or "")
                    if n ~= self.ArkDernier then
                        self.ArkDernier = n
                        PAP.Son("plume")
                    end
                end
            end
        end
    end)
    return d
end

--- Message, sur papier.
function PAP.Prevenir(opts)
    if not Charte() then return ARK_UI and ARK_UI.Alert(opts) end
    opts = opts or {}

    local d = UI.Alert(opts)
    return Papieriser(d, opts.title or "INFORMATION", opts.text,
        opts.accent or PAP.ENCRE)
end

-- ── L'étiquette ─────────────────────────────────────────────────────────────

--- `UI.Pill` est une pastille arrondie translucide : sur du papier elle a l'air
--- d'un bouton d'application. Ici c'est un TAMPON : un cadre à l'encre, le mot
--- dedans. Rend sa largeur, pour poser ce qui suit.
--  LA MESURE EST MÉMOÏSÉE. `surface.GetTextSize` dans un chemin de rendu est
--  exactement ce qu'interdit OPTIMISATION.md §2, et une étiquette est peinte
--  par ligne de liste, donc des dizaines de fois par image. Les libellés ne
--  changent pas : on les mesure une fois pour toutes.
local MESURES = {}

function PAP.Etiquette(x, y, texte, col)
    -- (police : PAP.F("Label") — les petites capitales doivent se lire, et
    --  ArkUI_Tiny a 15 px ne le permettait pas sur du papier texture)
    local police = PAP.F("Label")
    local m = MESURES[texte]
    if not m then
        surface.SetFont(police)
        local tw, th = surface.GetTextSize(texte)
        m = { tw, th }
        MESURES[texte] = m
    end
    local pw, ph = m[1] + S(16), m[2] + S(7)

    surface.SetDrawColor(PAP.C(col, 30))
    surface.DrawRect(x, y, pw, ph)
    surface.SetDrawColor(PAP.C(col, 170))
    surface.DrawOutlinedRect(x, y, pw, ph, 1)
    draw.SimpleText(texte, police, x + pw * 0.5, y + ph * 0.5, PAP.C(col, 245),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return pw, ph
end

-- Les polices sont remises à l'échelle au changement de résolution : les
-- mesures gardées ne valent plus rien.
hook.Add("OnScreenSizeChanged", "ARK_Academie_PapierMesures", function()
    MESURES = {}
end)

--- Tronque un texte à la largeur donnée, MÉMOÏSÉ.
---
--- `UI.Clip` remesure et retaille caractère par caractère à chaque appel : dans
--- un `Paint`, sur une liste, c'est une boucle de mesure par ligne et par image
--- (OPTIMISATION.md §2). Le résultat ne dépend que du texte, de la police et de
--- la largeur — donc il se garde.
local COUPES = {}

function PAP.Clip(texte, police, large)
    texte = tostring(texte or "")
    large = math.floor(large or 0)

    local cle = police .. "\1" .. large .. "\1" .. texte
    local out = COUPES[cle]
    if out == nil then
        out = UI.Clip(texte, police, large)
        COUPES[cle] = out
    end
    return out
end

hook.Add("OnScreenSizeChanged", "ARK_Academie_PapierCoupes", function()
    COUPES = {}
end)

--- Une conduite de points entre un intitulé et sa valeur, comme dans un
--- sommaire. C'est ce qui fait lire une ligne de registre comme une ligne de
--- registre, et pas comme deux textes posés loin l'un de l'autre.
function PAP.Points(x1, x2, y, col)
    col = col or PAP.TRAME
    if x2 - x1 < 8 then return end
    surface.SetDrawColor(col or PAP.C(PAP.ENCRE_MORTE, 120))
    local x = x1
    local pas = S(6)
    while x < x2 do
        surface.DrawRect(x, y, 2, 2)
        x = x + pas
    end
end

-- ── La recherche ────────────────────────────────────────────────────────────
--
--  TOUTE LISTE DE PERSONNES SE CHERCHE. Un village compte des centaines de
--  personnages ; une liste qu'on fait defiler pour trouver un nom n'est pas une
--  liste, c'est une punition. C'est la regle du bureau medical, et elle vaut ici.

--- Vrai si `nom` repond a `requete`. Insensible a la casse et aux accents les
--- plus courants : on tape « senju » pour trouver « Sukirama Senju ».
local ACCENTS = { ["é"]="e", ["è"]="e", ["ê"]="e", ["ë"]="e", ["à"]="a", ["â"]="a",
                  ["î"]="i", ["ï"]="i", ["ô"]="o", ["ù"]="u", ["û"]="u", ["ç"]="c",
                  ["É"]="e", ["È"]="e", ["À"]="a", ["Ô"]="o" }

local function Plat(t)
    t = string.lower(tostring(t or ""))
    return (t:gsub("[%z\1-\127\194-\244][\128-\191]*", function(c) return ACCENTS[c] or c end))
end

function PAP.Correspond(nom, requete)
    requete = Plat(requete)
    if requete == "" then return true end
    return string.find(Plat(nom), requete, 1, true) ~= nil
end

--- Un champ de recherche. `onChange(texte)` est appele a CHAQUE frappe : c'est a
--- l'appelant de refiltrer sa liste — elle est deja en memoire, c'est instantane.
---
--- `o.memo` : une cle sous laquelle la requete SURVIT a la reconstruction du
--- panneau. Le serveur renvoie l'ecran apres chaque action ; sans memo, la
--- recherche se viderait sous les doigts du joueur.
PAP.Requetes = PAP.Requetes or {}

function PAP.Recherche(parent, o)
    o = o or {}
    local memo = o.memo

    local e = PAP.Champ(parent, o.placeholder or "Rechercher un nom...", {
        host = o.host, h = o.h or 40,
        onChange = function(self)
            local v = self:GetValue() or ""
            if memo then PAP.Requetes[memo] = v end
            if o.onChange then o.onChange(v) end
        end,
    })
    if memo and PAP.Requetes[memo] and PAP.Requetes[memo] ~= "" then
        e:SetValue(PAP.Requetes[memo])
    end
    return e
end

--- La requete memorisee sous cette cle (pour filtrer DES la construction).
function PAP.RequeteMemo(memo)
    return memo and PAP.Requetes[memo] or ""
end

--- Ecrire dans un champ qui peut avoir le focus clavier. `DTextEntry:SetValue`
--- ne fait RIEN quand le champ a le focus (garde « Don't update if we're typing
--- into it! » du moteur) : la liste des noms n'a pas le clavier, le champ le
--- garde pendant le clic, et le nom choisi n'apparaissait jamais — « je tape
--- Alex, je clique Alexandre, il reste Alex ».
function PAP.EcrireChamp(champ, texte)
    if not IsValid(champ) then return end
    texte = tostring(texte or "")
    champ:SetText(texte)
    champ:SetCaretPos(utf8.len(texte) or #texte)
end

--- Choisir une personne parmi des candidats `{ {cid, nom}, ... }`.
---
--- UN CHAMP, PAS UNE LISTE DEROULANTE. On tape, les noms qui correspondent
--- s'alignent dessous, on clique. Expose `:GetSelected()` comme le selecteur
--- qu'il remplace : `nom, cid`.
function PAP.Choisir(parent, candidats, o)
    if not Charte() then return nil end
    o = o or {}

    local boite = vgui.Create("EditablePanel", parent)
    boite:SetTall(S(o.h or 40))
    boite.Nom, boite.Cid = nil, nil

    local champ = PAP.Champ(boite, o.placeholder or "Rechercher un personnage...",
        { host = o.host, h = o.h or 40 })
    champ:Dock(FILL)

    -- Les resultats, dans un panneau SEPARE pose par-dessus : un enfant plus
    -- grand que la boite serait rogne, et le parent est souvent docke.
    local liste

    local function Fermer()
        if IsValid(liste) then liste:Remove() end
        liste = nil
    end

    local function Ouvrir(requete)
        Fermer()
        local trouves = {}
        for _, c in ipairs(candidats or {}) do
            if PAP.Correspond(c.nom, requete) then
                trouves[#trouves + 1] = c
                if #trouves >= 6 then break end
            end
        end
        if #trouves == 0 then return end

        local x, y = champ:LocalToScreen(0, champ:GetTall())
        local lh = S(34)

        liste = vgui.Create("EditablePanel")
        liste:SetPos(x, y + S(2))
        liste:SetSize(champ:GetWide(), lh * #trouves + S(8))
        liste:MakePopup()
        liste:SetKeyboardInputEnabled(false)
        liste:SetDrawOnTop(true)
        liste.Paint = function(_, w, h)
            PAP.Neuf(M_PANNEAU, 0, 0, w, h, S(10))
        end

        for i, c in ipairs(trouves) do
            local l = vgui.Create("DButton", liste)
            l:SetText("")
            l:SetPos(S(4), S(4) + (i - 1) * lh)
            l:SetSize(champ:GetWide() - S(8), lh)
            l.Paint = function(self, w, h)
                if self:IsHovered() then
                    surface.SetDrawColor(PAP.C(PAP.OMBRE, 22))
                    surface.DrawRect(0, 0, w, h)
                    surface.SetDrawColor(PAP.ENCRE)
                    surface.DrawRect(0, 0, S(2), h)
                end
                PAP.Texte(c.nom, PAP.F("Main"), S(12), h * 0.5, PAP.ENCRE,
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            l.DoClick = function()
                boite.Nom, boite.Cid = c.nom, c.cid
                PAP.EcrireChamp(champ, c.nom)
                PAP.Son("plume")
                Fermer()
                if o.onSelect then o.onSelect(c.nom, c.cid) end
            end
        end
    end

    champ.OnTextChanged = function(self)
        local v = self:GetValue() or ""
        -- Modifier le texte defait le choix : le nom affiche doit toujours etre
        -- celui qu'on a choisi, jamais un nom tape a moitie.
        if v ~= boite.Nom then boite.Nom, boite.Cid = nil, nil end
        -- le nom qu'on vient de choisir ne rouvre pas la liste
        if v == "" or boite.Cid then Fermer() else Ouvrir(v) end
    end
    champ.OnGetFocus = function(self)
        if IsValid(o.host) then o.host:SetKeyboardInputEnabled(true) end
        local v = self:GetValue() or ""
        if v ~= "" and not boite.Cid then Ouvrir(v) end
    end
    champ.OnLoseFocus = function()
        if IsValid(o.host) then o.host:SetKeyboardInputEnabled(false) end
        -- Un instant, pour que le clic sur un resultat parte avant la fermeture.
        timer.Simple(0.15, Fermer)
    end
    boite.OnRemove = Fermer

    function boite:GetSelected() return self.Nom, self.Cid end
    function boite:Vider() self.Nom, self.Cid = nil, nil PAP.EcrireChamp(champ, "") Fermer() end
    boite.Champ = champ
    return boite
end


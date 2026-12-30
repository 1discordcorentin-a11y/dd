-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_ui.lua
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
--  ARK_MEDICAL — panel "Dossier Médical" PLEIN ÉCRAN (client)
--  Silhouette 5 zones + torse, balayage de scan, pulsations sur les plaies,
--  vignette rouge en cas de blessure critique, panneau de détail à droite
--  (chaîne d'actes, prix), facture + paiement. Même recette que ark_qte.
--  Médecin : clic zone (ou ligne de détail) -> acte -> QTE.
--  Patient : lecture seule + PAYER.
-- ============================================================================

if SERVER then return end

ARK_MEDICAL_UI = ARK_MEDICAL_UI or {}
ARK_MEDICAL_UI.SelfState = ARK_MEDICAL_UI.SelfState or nil -- dernier état reçu (vue lit)

-- ----------------------------------------------------------------------------
-- Fonts
-- ----------------------------------------------------------------------------

local function ScaleH(v)
    return math.max(1, math.Round(v * (ScrH() / 1080)))
end

local function CreateFonts()
    local defs = {
        { "ARK_MED_Title", "Chinese Rocks Rg",  46 },
        { "ARK_MED_Sub",   "Chinese Rocks Rg",  26 },
        { "ARK_MED_Info",  "Rajdhani SemiBold", 22 },
        { "ARK_MED_Small", "Rajdhani SemiBold", 17 },
        { "ARK_MED_Num",   "Chakra Petch",      22 },
        { "ARK_MED_Btn",   "Rajdhani SemiBold", 20 },
    }
    for _, d in ipairs(defs) do
        surface.CreateFont(d[1], {
            font = d[2], size = ScaleH(d[3]), weight = 600,
            antialias = true, extended = true,
        })
    end
end
CreateFonts()
hook.Add("OnScreenSizeChanged", "ARK_MED_Fonts", CreateFonts)

-- ----------------------------------------------------------------------------
-- Palette / matériaux
-- ----------------------------------------------------------------------------

local COL_BG       = Color(5, 12, 19, 240)
local COL_PANEL    = Color(10, 22, 33, 235)
local COL_EDGE     = Color(34, 78, 86, 255)
local COL_ACCENT   = Color(62, 205, 210)
local COL_ACCENT_D = Color(30, 96, 102)
local COL_AMBER    = Color(238, 178, 62)
local COL_RED      = Color(232, 84, 84)
local COL_DARKRED  = Color(140, 34, 34)
local COL_GREEN    = Color(96, 214, 130)
local COL_GOLD     = Color(255, 208, 88)
local COL_TEXT     = Color(226, 238, 240)
local COL_TEXT_DIM = Color(132, 158, 166)
local COL_BLACK    = Color(0, 0, 0)
local COL_WHITE    = Color(255, 255, 255)
local COL_TORSO    = Color(26, 34, 42, 255)

local MAT_BLUR   = Material("pp/blurscreen")
local MAT_GLOW   = Material("sprites/light_glow02_add")
local MAT_GRAD_U = Material("gui/gradient_up")
local MAT_GRAD_D = Material("gui/gradient_down")

local sc_a = Color(0, 0, 0, 0)
local sc_b = Color(0, 0, 0, 0)
local sc_grid = Color(70, 160, 170, 12)
local sc_scan = Color(120, 220, 225, 8)
local sc_vred = Color(180, 30, 30, 0)
local sc_ecg = Color(62, 205, 210, 70)
local sc_shadow = Color(0, 0, 0, 170)

local function SetCol(sc, base, a)
    sc.r, sc.g, sc.b, sc.a = base.r, base.g, base.b, a or base.a
    return sc
end

local function DrawTextS(text, font, x, y, col, ax, ay)
    sc_shadow.a = math.min(170, (col.a or 255) * 0.7)
    draw.SimpleText(text, font, x + 2, y + 2, sc_shadow, ax, ay)
    draw.SimpleText(text, font, x, y, col, ax, ay)
end

local function DrawGlow(cx, cy, size, col)
    surface.SetMaterial(MAT_GLOW)
    surface.SetDrawColor(col)
    surface.DrawTexturedRect(cx - size, cy - size, size * 2, size * 2)
end

-- anneaux (stencil) — pools réutilisés, même technique que le moteur QTE
local CIRCLE_SEGS = 40
local UNIT = {}
for i = 1, CIRCLE_SEGS do
    local a = (i / CIRCLE_SEGS) * math.pi * 2
    UNIT[i] = { math.cos(a), math.sin(a) }
end
local POLY = {}
for i = 1, CIRCLE_SEGS do POLY[i] = { x = 0, y = 0 } end

local function DrawFilledCircle(cx, cy, r, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    for i = 1, CIRCLE_SEGS do
        POLY[i].x = cx + UNIT[i][1] * r
        POLY[i].y = cy + UNIT[i][2] * r
    end
    surface.DrawPoly(POLY)
end

local function DrawRing(cx, cy, r, thickness, col)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.OverrideColorWriteEnable(true, false)
    DrawFilledCircle(cx, cy, math.max(0, r - thickness), COL_WHITE)
    render.OverrideColorWriteEnable(false, false)
    render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
    DrawFilledCircle(cx, cy, r, col)
    render.SetStencilEnable(false)
end

local function DrawBlur(pnl)
    local x, y = pnl:LocalToScreen(0, 0)
    surface.SetMaterial(MAT_BLUR)
    surface.SetDrawColor(COL_WHITE)
    MAT_BLUR:SetFloat("$blur", 5)
    MAT_BLUR:Recompute()
    render.UpdateScreenEffectTexture()
    surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
end

local function easeOutCubic(t) local u = 1 - t return 1 - u * u * u end

local function PlaySnd(path, pitch, vol)
    local lp = LocalPlayer()
    if IsValid(lp) then lp:EmitSound(path, 60, pitch or 100, vol or 0.5, CHAN_STATIC) end
end

-- ----------------------------------------------------------------------------
-- État
-- ----------------------------------------------------------------------------

local function ZoneState(state, zone)
    local worst
    for _, inj in ipairs(state.inj or {}) do
        if inj.z == zone and not inj.t then
            local def = ARK_MEDICAL.Injuries[inj.id]
            if def then
                if def.effects and def.effects.amputated then return "amputated", inj end
                if not worst or def.severity > (ARK_MEDICAL.Injuries[worst.id].severity or 0) then
                    worst = inj
                end
            end
        end
    end
    if not worst then return "healthy", nil end
    local def = ARK_MEDICAL.Injuries[worst.id]
    return (def.severity >= 3) and "critical" or "injured", worst
end

local ZONE_COLS = {
    healthy   = COL_GREEN,
    injured   = COL_AMBER,
    critical  = COL_RED,
    amputated = COL_DARKRED,
    -- corps non examine : ni vert ni rouge. Peindre du vert dirait « sain »
    -- alors qu'on ne sait simplement RIEN.
    inconnu   = COL_TEXT_DIM,
}

-- Duree restante en clair : la convalescence descend sous l'heure (elle se regle
-- au panel d'equilibrage), et « 0h09 » ne se lit pas.
local function Reste(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    -- en jours au-dela : la convalescence d'un membre perdu en dure trois
    local j = math.floor(sec / 86400)
    if j > 0 then
        local hj = math.floor((sec % 86400) / 3600)
        return hj > 0 and string.format("%d j %d h", j, hj) or string.format("%d j", j)
    end
    local h, m = math.floor(sec / 3600), math.floor((sec % 3600) / 60)
    if h > 0 then
        return m > 0 and string.format("%dh%02d", h, m) or string.format("%d h", h)
    end
    if m > 0 then return string.format("%d min", m) end
    return string.format("%d s", sec)
end

-- Les libelles d'equipe se preparent A LA RECEPTION de l'etat, pas au dessin :
-- un table.concat et deux string.upper par frame et par ligne, c'est de la
-- fabrication de chaines dans un chemin de rendu (OPTIMISATION.md).
local function PreparerEquipe(state)
    if not state then return state end
    state.eqLigne   = nil
    state.eqBusyTxt = nil

    local eq = state.eq
    if not eq then return state end

    if eq.m and #eq.m > 1 then
        state.eqLigne = "EQUIPE — " .. string.upper(table.concat(eq.m, "   ·   "))
    end
    if eq.b then
        local t = {}
        for _, nom in pairs(eq.b) do
            if not t[nom] then t[nom] = "EN COURS — " .. string.upper(nom) end
        end
        state.eqBusyTxt = t
    end
    return state
end

-- Blessure prise en main par un CONFRERE (pas par nous) : le serveur nous a
-- envoye son nom dans state.eq.b, indexe par uid de blessure. Rend le nom, ou
-- nil si la plaie est libre.
local function OccupeePar(state, inj)
    if not state or not inj or not state.eq or not state.eq.b then return nil end
    -- Le serveur a deja retire NOS propres verrous de cette table : ce qui reste
    -- est tenu par quelqu'un d'autre, homonymes compris.
    local nom = state.eq.b[tostring(inj.u or "")]
    if not nom or nom == "" then return nil end
    return nom
end

-- ----------------------------------------------------------------------------
-- Panel principal (plein écran)
-- ----------------------------------------------------------------------------

function ARK_MEDICAL_UI.Close()
    if IsValid(ARK_MEDICAL_UI.Panel) then
        -- Le depart du chevet part de OnRemove, via ARK_MED_PanelClosed : ce
        -- message existe deja, il passe par TOUS les chemins de fermeture (la
        -- croix, ECHAP, F10) et le serveur l'ignore de lui-meme pendant un acte.
        ARK_MEDICAL_UI.Panel:Remove()
    end
end

function ARK_MEDICAL_UI.Open(patient, state)
    ARK_MEDICAL_UI.Close()

    local scrW, scrH = ScrW(), ScrH()
    local p = vgui.Create("EditablePanel")
    ARK_MEDICAL_UI.Panel = p
    p:SetSize(scrW, scrH)
    p:SetPos(0, 0)
    p:MakePopup()
    -- clavier RENDU AU JEU : le médecin doit pouvoir parler (chat + vocal)
    -- pendant les soins. Les binds parasites (menus F-x) sont neutralisés par
    -- le filtre PlayerBindPress en bas de fichier — pas par la capture clavier
    p:SetKeyboardInputEnabled(false)

    p.Patient = patient
    p.State = state
    p.DetailTab = 1
    -- le dossier affiché doit appartenir au patient ouvert : sinon on garderait
    -- sous les yeux les antécédents du patient précédent
    if ARK_MEDICAL_UI.RecordWho ~= patient then
        ARK_MEDICAL_UI.Record = nil
    end
    p.Born = SysTime()
    p.HoverZone = nil
    p.Clock = 0
    p.LastReal = RealTime()
    p.RowRects = {}

    -- colonne silhouette (centre-gauche) — mêmes fractions que la maquette
    local bodyH = scrH * 0.62
    local bodyW = bodyH * 0.72
    p.Body = {
        area    = { x = scrW * 0.30 - bodyW * 0.5, y = scrH * 0.20, w = bodyW, h = bodyH },
        tete    = { shape = "circle", cx = 0.5, cy = 0.115, r = 0.105 },
        bras_g  = { shape = "rect", x = 0.145, y = 0.26, w = 0.115, h = 0.33 },
        bras_d  = { shape = "rect", x = 0.74,  y = 0.26, w = 0.115, h = 0.33 },
        jambe_g = { shape = "rect", x = 0.33,  y = 0.63, w = 0.125, h = 0.35 },
        jambe_d = { shape = "rect", x = 0.545, y = 0.63, w = 0.125, h = 0.35 },
        -- LES DEUX ORBITES, DANS LE CRANE. Petites, et c'est voulu : on ne
        -- vise pas un oeil comme on vise une jambe. Elles suivent la
        -- convention des bras — le cote GAUCHE du personnage est a gauche
        -- de l'ecran, comme `bras_g` a 0.145 contre `bras_d` a 0.74.
        oeil_g  = { shape = "circle", cx = 0.468, cy = 0.100, r = 0.024 },
        oeil_d  = { shape = "circle", cx = 0.532, cy = 0.100, r = 0.024 },
    }

    -- L'ORDRE DE TEST, ET IL N'EST PAS DECORATIF.
    --
    -- `ZoneAt` parcourait `pairs(self.Body)`, dont l'ordre n'est pas defini.
    -- Tant que les zones ne se touchaient pas, ca marchait. Les orbites sont
    -- DANS le cercle de la tete : sans ordre, un clic sur un oeil tombait
    -- tantot sur l'oeil, tantot sur le crane, et le chirurgien ne comprenait
    -- pas pourquoi. Le plus PETIT passe en premier.
    p.BodyOrdre = { "oeil_g", "oeil_d", "tete",
                    "bras_g", "bras_d", "jambe_g", "jambe_d" }
    p.Torso = { x = 0.29, y = 0.245, w = 0.42, h = 0.36 }

    -- panneau de détail (droite)
    p.Detail = { x = scrW * 0.52, y = scrH * 0.20, w = scrW * 0.40, h = scrH * 0.56 }

    -- ------------------------------------------------------------------
    -- Onglet DOSSIER MÉDICAL : antécédents + notes du personnel
    -- ------------------------------------------------------------------
    -- droit de RÉDIGER une ordonnance depuis cette vue : soignant reconnu par
    -- le serveur (state.rx, radiographie comprise) ou dossier en mode soin.
    -- Sur SON PROPRE dossier, jamais : on ne s'auto-prescrit pas.
    -- ------------------------------------------------------------------
    -- Éditeur de facture (praticien) : ajouter une ligne, en retirer une
    -- ------------------------------------------------------------------
    function p:OpenInvoiceEditor()
        if IsValid(ARK_MEDICAL_UI.InvEditor) then ARK_MEDICAL_UI.InvEditor:Remove() end
        local patient = self.Patient
        if not IsValid(patient) then return end

        local pw = math.min(ScaleH(680), ScrW() * 0.6)
        local ph = math.min(ScaleH(760), ScrH() * 0.86)
        local f = vgui.Create("DFrame")
        ARK_MEDICAL_UI.InvEditor = f
        f:SetSize(pw, ph)
        f:Center()
        f:SetTitle("")
        f:MakePopup()
        -- La note en cours est-elle deja reglee ? Alors on n'edite pas celle-la :
        -- la premiere ligne posee en ouvrira une neuve cote serveur. On ne
        -- montre donc pas les anciennes lignes, qui ne sont plus retouchables
        -- et disparaitraient sous les yeux du praticien au premier ajout.
        local reglee = self.State.inv and self.State.inv.paid
            and (self.State.inv.total or 0) > 0

        -- CE QUE LE RENDU AFFICHE EST LU ICI, UNE FOIS, PAS A CHAQUE IMAGE.
        --
        -- Les `Paint` plus bas allaient rechercher `self.State` a chaque frame.
        -- `self` est le PANNEAU DE SOINS, et cette fenetre-ci n'est pas sa
        -- fille : elle lui survit. Des que le dossier se ferme — la croix,
        -- ECHAP, un `ARK_MED_ClosePanel` du serveur — le panneau est detruit,
        -- ses champs tombent a nil, et le rendu de la facture se mettait a
        -- crier « attempt to index field 'State' » a chaque image, en boucle,
        -- jusqu'a ce que le joueur pense a fermer la fenetre lui-meme.
        --
        -- Un titre et un total ne changent pas pendant la vie de cette
        -- fenetre : les lire une fois est plus juste ET moins cher.
        local titre = string.upper(self.State.n or "?")
        local totalRegle = (self.State.inv and self.State.inv.total) or 0

        f.Paint = function(_, w2, h2)
            draw.RoundedBox(ScaleH(8), 0, 0, w2, h2, SetCol(sc_a, COL_BG, 245))
            surface.SetDrawColor(SetCol(sc_a, COL_AMBER, 235))
            surface.DrawRect(0, 0, w2, ScaleH(4))
            draw.SimpleText((reglee and "NOUVELLE NOTE — " or "FACTURE — ")
                .. titre,
                "ARK_MED_Title", ScaleH(20), ScaleH(18), COL_TEXT)
        end

        -- Mise en page du bas, calculee du BAS VERS LE HAUT : chaque bloc se
        -- cale sur le precedent, donc rien ne peut en recouvrir un autre quel
        -- que soit le nombre de prereglages. L'ancienne version posait des
        -- coordonnees fixes calees sur une seule rangee : des qu'il y a eu cinq
        -- prereglages, la deuxieme rangee mordait sur les champs de saisie.
        -- Deux colonnes et pas trois : "Intervention d'urgence" a besoin de la
        -- largeur pour rester lisible.
        local presets  = ARK_MEDICAL.Config.billing.presets or {}
        local COLS     = 2
        local MARGE    = ScaleH(16)
        local ECART    = ScaleH(10)
        local H_PRESET = ScaleH(54)
        local H_CHAMP  = ScaleH(46)
        local H_AJOUT  = ScaleH(56)
        local L_MONTANT = ScaleH(130)

        local rangees  = math.ceil(#presets / COLS)
        local hPresets = rangees > 0 and (rangees * H_PRESET + (rangees - 1) * ECART) or 0

        local yAjout   = ph - MARGE - H_AJOUT
        local yChamps  = yAjout - ECART * 2 - H_CHAMP
        local yPresets = yChamps - ECART * 2 - hPresets
        local hScroll  = yPresets - ECART - ScaleH(76)

        local scroll = vgui.Create("DScrollPanel", f)
        scroll:SetPos(MARGE, ScaleH(76))
        scroll:SetSize(pw - MARGE * 2, hScroll)

        local cur = ARK_MEDICAL.Config.billing.currency_label
        local lines = reglee and {} or (self.State.invl or {})

        if reglee then
            local avis = vgui.Create("DPanel", scroll)
            avis:SetTall(ScaleH(52))
            avis:Dock(TOP)
            avis:DockMargin(0, 0, ScaleH(6), ScaleH(6))
            avis.Paint = function(_, w2, h2)
                draw.RoundedBox(ScaleH(4), 0, 0, w2, h2, SetCol(sc_a, COL_PANEL, 235))
                draw.SimpleText(string.format("Note precedente reglee (%d %s).",
                        totalRegle, cur),
                    "ARK_MED_Info", ScaleH(12), ScaleH(9), COL_GREEN)
                draw.SimpleText("La premiere ligne posee ouvre une note neuve.",
                    "ARK_MED_Small", ScaleH(12), ScaleH(30), COL_TEXT_DIM)
            end
        elseif #lines == 0 then
            local vide = vgui.Create("DPanel", scroll)
            vide:SetTall(ScaleH(40))
            vide:Dock(TOP)
            vide:DockMargin(0, 0, ScaleH(6), ScaleH(6))
            vide.Paint = function(_, w2, h2)
                draw.RoundedBox(ScaleH(4), 0, 0, w2, h2, SetCol(sc_a, COL_PANEL, 200))
                draw.SimpleText("Aucune ligne. Choisissez un prereglage ou saisissez la votre.",
                    "ARK_MED_Small", w2 * 0.5, h2 * 0.5, COL_TEXT_DIM,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        for i, l in ipairs(lines) do
            local row = vgui.Create("DPanel", scroll)
            row:SetTall(ScaleH(44))
            row:Dock(TOP)
            row:DockMargin(0, 0, ScaleH(6), ScaleH(6))
            row.Paint = function(_, w2, h2)
                draw.RoundedBox(ScaleH(4), 0, 0, w2, h2, SetCol(sc_a, COL_PANEL, 235))
                draw.SimpleText(l.l or "?", "ARK_MED_Info", ScaleH(12), ScaleH(6), COL_TEXT)
                draw.SimpleText((l.mn or "?"), "ARK_MED_Small", ScaleH(12), ScaleH(26),
                    COL_TEXT_DIM)
                draw.SimpleText((l.p or 0) .. " " .. cur, "ARK_MED_Num",
                    w2 - ScaleH(120), h2 * 0.5, COL_AMBER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            local del = vgui.Create("DButton", row)
            del:Dock(RIGHT)
            del:DockMargin(ScaleH(6), ScaleH(7), ScaleH(8), ScaleH(7))
            del:SetWide(ScaleH(90))
            del:SetText("")
            del.Paint = function(self2, w2, h2)
                draw.RoundedBox(ScaleH(4), 0, 0, w2, h2,
                    SetCol(sc_a, self2:IsHovered() and COL_RED or COL_EDGE, 255))
                draw.SimpleText("RETIRER", "ARK_MED_Small", w2 * 0.5, h2 * 0.5,
                    COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            del.DoClick = function()
                PlaySnd("buttons/button10.wav", 110, 0.5)
                net.Start("ARK_MED_Inv_Edit")
                net.WriteEntity(patient)
                net.WriteString("remove")
                net.WriteString("")
                net.WriteUInt(0, 32)
                net.WriteUInt(math.Clamp(i, 0, 255), 8)
                net.SendToServer()
                f:Remove()
            end
        end

        -- Lignes pretes a poser : ce qui n'est pas un acte de soin mais se
        -- facture quand meme — la consultation qui ne debouche sur rien, la
        -- nuit d'observation. Un clic remplit les deux champs, le praticien
        -- ajuste le montant s'il veut, et valide.
        local lbl, amt   -- declares avant les prereglages, qui les remplissent

        if #presets > 0 then
            local bw4 = math.floor((pw - MARGE * 2 - ECART * (COLS - 1)) / COLS)

            for i, pr in ipairs(presets) do
                local col = (i - 1) % COLS
                local rang = math.floor((i - 1) / COLS)
                -- Derniere rangee incomplete : on etale le bouton solitaire sur
                -- toute la largeur plutot que de laisser un trou a cote.
                local seul = (i == #presets) and (#presets % COLS == 1)
                local b = vgui.Create("DButton", f)
                b:SetText("")
                b:SetSize(seul and (pw - MARGE * 2) or bw4, H_PRESET)
                b:SetPos(MARGE + col * (bw4 + ECART), yPresets + rang * (H_PRESET + ECART))
                b.Paint = function(self2, w2, h2)
                    draw.RoundedBox(ScaleH(5), 0, 0, w2, h2,
                        SetCol(sc_a, self2:IsHovered() and COL_AMBER or COL_EDGE, 255))
                    draw.SimpleText(pr.l, "ARK_MED_Info", w2 * 0.5, h2 * 0.5 - ScaleH(11),
                        self2:IsHovered() and COL_BLACK or COL_TEXT,
                        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    draw.SimpleText(pr.p .. " " .. cur, "ARK_MED_Num", w2 * 0.5,
                        h2 * 0.5 + ScaleH(13),
                        self2:IsHovered() and COL_BLACK or COL_AMBER,
                        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                b.DoClick = function()
                    PlaySnd("ui/buttonclickrelease.wav", 120, 0.4)
                    if IsValid(lbl) then lbl:SetValue(pr.l) end
                    if IsValid(amt) then amt:SetValue(tostring(pr.p)) end
                end
            end
        end

        -- ligne libre : libellé + montant
        lbl = vgui.Create("DTextEntry", f)
        lbl:SetPos(MARGE, yChamps)
        lbl:SetSize(pw - MARGE * 2 - L_MONTANT - ECART, H_CHAMP)
        lbl:SetFont("ARK_MED_Info")
        lbl:SetPlaceholderText("Libelle (consommables, honoraires...)")

        amt = vgui.Create("DTextEntry", f)
        amt:SetPos(pw - MARGE - L_MONTANT, yChamps)
        amt:SetSize(L_MONTANT, H_CHAMP)
        amt:SetFont("ARK_MED_Info")
        amt:SetNumeric(true)
        amt:SetPlaceholderText("ryos")

        local add = vgui.Create("DButton", f)
        add:SetPos(MARGE, yAjout)
        add:SetSize(pw - MARGE * 2, H_AJOUT)
        add:SetText("")
        add.Paint = function(self2, w2, h2)
            draw.RoundedBox(ScaleH(6), 0, 0, w2, h2,
                SetCol(sc_a, self2:IsHovered() and COL_GREEN or COL_EDGE, 255))
            draw.SimpleText("AJOUTER LA LIGNE", "ARK_MED_Sub", w2 * 0.5, h2 * 0.5,
                self2:IsHovered() and COL_BLACK or COL_TEXT,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        add.DoClick = function()
            local txt = string.Trim(lbl:GetValue() or "")
            if txt == "" then
                PlaySnd("common/wpn_denyselect.wav", 100, 0.4)
                return
            end
            PlaySnd("buttons/button14.wav", 120, 0.5)
            net.Start("ARK_MED_Inv_Edit")
            net.WriteEntity(patient)
            net.WriteString("add")
            net.WriteString(string.sub(txt, 1, 64))
            -- Le montant part tel quel : c'est le serveur qui le borne (par
            -- ligne et par note) et qui dit pourquoi s'il le refuse.
            net.WriteUInt(math.Clamp(math.Round(tonumber(amt:GetValue()) or 0),
                0, 4294967295), 32)
            net.WriteUInt(0, 8)
            net.SendToServer()
            f:Remove()
        end
    end

    function p:CanWriteRx()
        if IsValid(self.Patient) and self.Patient == LocalPlayer() then return false end
        return (self.State.rx or not self.State.ro) and true or false
    end

    function p:RequestRecord()
        if self.RecAsked and SysTime() - self.RecAsked < 2 then return end
        self.RecAsked = SysTime()
        net.Start("ARK_MED_Rec_Req")
        net.WriteEntity(IsValid(self.Patient) and self.Patient or LocalPlayer())
        net.SendToServer()
    end

    local KIND_COL = {
        admission = COL_RED,
        acte      = COL_ACCENT,
        sequelle  = COL_DARKRED,
        sortie    = COL_GREEN,
    }

    function p:PaintRecord(dpx, dpy, dpw, k)
        local rec = ARK_MEDICAL_UI.Record
        local y0 = dpy + ScaleH(58)

        if not rec then
            draw.SimpleText("Consultation du dossier...", "ARK_MED_Info",
                dpx + dpw * 0.5, y0 + ScaleH(20), SetCol(sc_a, COL_TEXT_DIM, 235),
                TEXT_ALIGN_CENTER)
            return
        end

        -- bandeau : identité + compteur de passages
        draw.SimpleText(string.upper(rec.n or "?"), "ARK_MED_Sub", dpx + ScaleH(20), y0,
            SetCol(sc_a, COL_TEXT, 255 * k))
        draw.SimpleText(string.format("%d passage(s) enregistre(s)  —  %d ligne(s) au dossier",
                rec.deaths or 0, #(rec.hist or {})),
            "ARK_MED_Small", dpx + dpw - ScaleH(24), y0 + ScaleH(6),
            SetCol(sc_a, COL_TEXT_DIM, 235), TEXT_ALIGN_RIGHT)

        local ry = y0 + ScaleH(34)
        local maxY = dpy + self.Detail.h - ScaleH(150)

        -- notes du personnel d'abord (ce qui compte pour le praticien)
        if #(rec.notes or {}) > 0 then
            draw.SimpleText("NOTES DU PERSONNEL", "ARK_MED_Small", dpx + ScaleH(20), ry,
                SetCol(sc_a, COL_AMBER, 255))
            ry = ry + ScaleH(22)
            for i = 1, math.min(#rec.notes, 4) do
                local nt = rec.notes[i]
                if ry > maxY then break end
                draw.RoundedBox(ScaleH(4), dpx + ScaleH(16), ry, dpw - ScaleH(32), ScaleH(46),
                    SetCol(sc_a, COL_BLACK, 130))
                surface.SetDrawColor(COL_AMBER)
                surface.DrawRect(dpx + ScaleH(16), ry, ScaleH(3), ScaleH(46))
                draw.SimpleText(string.sub(nt.n or "", 1, 72), "ARK_MED_Small",
                    dpx + ScaleH(28), ry + ScaleH(8), COL_TEXT)
                draw.SimpleText((nt.m or "?") .. "  —  " .. os.date("%d/%m %H:%M", nt.t or 0),
                    "ARK_MED_Small", dpx + ScaleH(28), ry + ScaleH(28), COL_TEXT_DIM)
                ry = ry + ScaleH(52)
            end
            ry = ry + ScaleH(8)
        end

        -- antécédents
        draw.SimpleText("ANTECEDENTS", "ARK_MED_Small", dpx + ScaleH(20), ry,
            SetCol(sc_a, COL_ACCENT, 255))
        ry = ry + ScaleH(22)
        if #(rec.hist or {}) == 0 then
            draw.SimpleText("Aucun antecedent enregistre.", "ARK_MED_Info",
                dpx + dpw * 0.5, ry + ScaleH(10), SetCol(sc_a, COL_TEXT_DIM, 220),
                TEXT_ALIGN_CENTER)
        end
        for _, h in ipairs(rec.hist or {}) do
            if ry > maxY then break end
            local col = KIND_COL[h.k] or COL_TEXT_DIM
            surface.SetDrawColor(SetCol(sc_a, col, 235))
            surface.DrawRect(dpx + ScaleH(20), ry + ScaleH(8), ScaleH(8), ScaleH(8))
            draw.SimpleText(string.sub(h.l or "?", 1, 58), "ARK_MED_Small",
                dpx + ScaleH(36), ry, SetCol(sc_a, h.ok and COL_TEXT or COL_RED, 255))
            draw.SimpleText(os.date("%d/%m %H:%M", h.t or 0) ..
                ((h.m and h.m ~= "") and ("  ·  " .. h.m) or ""),
                "ARK_MED_Small", dpx + dpw - ScaleH(24), ry,
                SetCol(sc_a, COL_TEXT_DIM, 220), TEXT_ALIGN_RIGHT)
            ry = ry + ScaleH(24)
        end

        -- bouton note (personnel uniquement : le patient lit son dossier)
        if not self.State.ro then
            local mx, my = self:CursorPos()
            local bw2, bh2 = ScaleH(210), ScaleH(38)
            local bx2 = dpx + ScaleH(20)
            local by2 = dpy + self.Detail.h - ScaleH(122)
            local hov = mx >= bx2 and mx <= bx2 + bw2 and my >= by2 and my <= by2 + bh2
            draw.RoundedBox(ScaleH(6), bx2, by2, bw2, bh2,
                SetCol(sc_a, hov and COL_AMBER or COL_EDGE, 255))
            draw.SimpleText("AJOUTER UNE NOTE", "ARK_MED_Btn", bx2 + bw2 * 0.5, by2 + bh2 * 0.5,
                hov and COL_BLACK or COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            self.NoteRect = self.NoteRect or {}
            self.NoteRect[1], self.NoteRect[2], self.NoteRect[3], self.NoteRect[4] =
                bx2, by2, bw2, bh2
        else
            self.NoteRect = nil
        end
    end

    -- ------------------------------------------------------------------
    -- Onglet FICHE PATIENT : identité médicale + compatibilités sanguines
    -- ------------------------------------------------------------------
    local FILE_ROWS = {
        { key = "allergies", label = "ALLERGIES",  empty = "Aucune connue", col = COL_RED },
        { key = "chronic",   label = "ANTECEDENTS CHRONIQUES", empty = "Aucun", col = COL_AMBER },
        { key = "remarks",   label = "OBSERVATIONS", empty = "—", col = COL_TEXT_DIM },
    }

    function p:PaintFile(dpx, dpy, dpw, k)
        local rec = ARK_MEDICAL_UI.Record
        local y0 = dpy + ScaleH(58)
        if not rec or not rec.file then
            draw.SimpleText("Consultation de la fiche...", "ARK_MED_Info",
                dpx + dpw * 0.5, y0 + ScaleH(20), SetCol(sc_a, COL_TEXT_DIM, 235),
                TEXT_ALIGN_CENTER)
            return
        end
        local f = rec.file
        self.FileRects = self.FileRects or {}
        for i = 1, #self.FileRects do self.FileRects[i] = nil end

        -- carte "groupe sanguin"
        local cardW, cardH = ScaleH(150), ScaleH(120)
        draw.RoundedBox(ScaleH(8), dpx + ScaleH(20), y0, cardW, cardH,
            SetCol(sc_a, COL_DARKRED, 200))
        draw.SimpleText("GROUPE", "ARK_MED_Small", dpx + ScaleH(20) + cardW * 0.5,
            y0 + ScaleH(16), SetCol(sc_a, COL_TEXT, 220), TEXT_ALIGN_CENTER)
        draw.SimpleText(f.blood or "?", "ARK_MED_Title", dpx + ScaleH(20) + cardW * 0.5,
            y0 + cardH * 0.58, SetCol(sc_a, COL_WHITE, 255 * k),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- identité / mensurations
        local ix = dpx + ScaleH(190)
        draw.SimpleText(string.upper(rec.n or "?"), "ARK_MED_Sub", ix, y0,
            SetCol(sc_a, COL_TEXT, 255 * k))
        draw.SimpleText(string.format("%d cm   ·   %d kg", f.height or 0, f.weight or 0),
            "ARK_MED_Info", ix, y0 + ScaleH(30), SetCol(sc_a, COL_TEXT_DIM, 240))
        local maladie = rec.maladie
        draw.SimpleText(string.format("%d passage(s)   ·   %s",
                rec.deaths or 0, maladie and string.format("%s, stade %d", maladie.n or "?", maladie.s or 1)
                    or (rec.ata and "ATA EN COURS" or "apte")),
            "ARK_MED_Small", ix, y0 + ScaleH(56),
            SetCol(sc_a, (maladie or rec.ata) and COL_RED or COL_GREEN, 240))
        if f.by and f.by ~= "" then
            draw.SimpleText("Fiche mise a jour par " .. f.by, "ARK_MED_Small",
                ix, y0 + ScaleH(78), SetCol(sc_a, COL_TEXT_DIM, 200))
        else
            draw.SimpleText("Fiche jamais corrigee (donnees de naissance)", "ARK_MED_Small",
                ix, y0 + ScaleH(78), SetCol(sc_a, COL_TEXT_DIM, 160))
        end

        -- compatibilités transfusionnelles
        local cy = y0 + cardH + ScaleH(18)
        local FF = ARK_MEDICAL.File
        local give = FF.CanGiveTo[f.blood or ""] or {}
        local recv = FF.CanReceiveFrom[f.blood or ""] or {}
        draw.SimpleText("TRANSFUSION", "ARK_MED_Small", dpx + ScaleH(20), cy,
            SetCol(sc_a, COL_ACCENT, 255))
        draw.SimpleText("Peut RECEVOIR de :  " .. table.concat(recv, "  "),
            "ARK_MED_Info", dpx + ScaleH(20), cy + ScaleH(22), SetCol(sc_a, COL_GREEN, 245))
        draw.SimpleText("Peut DONNER a :     " .. table.concat(give, "  "),
            "ARK_MED_Info", dpx + ScaleH(20), cy + ScaleH(46), SetCol(sc_a, COL_TEXT, 245))

        -- champs textuels + bouton de correction (personnel)
        local ry = cy + ScaleH(84)
        local canEdit = self:CanWriteRx()
        for _, row in ipairs(FILE_ROWS) do
            local val = f[row.key]
            if not val or val == "" then val = row.empty end
            draw.SimpleText(row.label, "ARK_MED_Small", dpx + ScaleH(20), ry,
                SetCol(sc_a, row.col, 235))
            draw.SimpleText(string.sub(val, 1, 64), "ARK_MED_Info",
                dpx + ScaleH(20), ry + ScaleH(20), SetCol(sc_a, COL_TEXT, 250))
            if canEdit then
                local bw2, bh2 = ScaleH(92), ScaleH(28)
                local bx2 = dpx + dpw - bw2 - ScaleH(24)
                local by2 = ry + ScaleH(4)
                local mx, my = self:CursorPos()
                local hov = mx >= bx2 and mx <= bx2 + bw2 and my >= by2 and my <= by2 + bh2
                draw.RoundedBox(ScaleH(4), bx2, by2, bw2, bh2,
                    SetCol(sc_a, hov and COL_ACCENT or COL_EDGE, 255))
                draw.SimpleText("MODIFIER", "ARK_MED_Small", bx2 + bw2 * 0.5, by2 + bh2 * 0.5,
                    hov and COL_BLACK or COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                -- on pré-remplit la VRAIE valeur, jamais le texte d'affichage
                -- (sinon la saisie repartait de "Aucune connue" ou de "—")
                self.FileRects[#self.FileRects + 1] =
                    { bx2, by2, bw2, bh2, row.key, row.label, f[row.key] or "" }
            end
            ry = ry + ScaleH(56)
        end

        -- groupe sanguin / mensurations : corrigeables aussi
        if canEdit then
            local items = { { "blood", "Groupe sanguin" }, { "height", "Taille (cm)" },
                { "weight", "Poids (kg)" } }
            local bw2, bh2 = ScaleH(140), ScaleH(30)
            local bx2 = dpx + ScaleH(20)
            for _, it in ipairs(items) do
                local mx, my = self:CursorPos()
                local hov = mx >= bx2 and mx <= bx2 + bw2 and my >= ry and my <= ry + bh2
                draw.RoundedBox(ScaleH(4), bx2, ry, bw2, bh2,
                    SetCol(sc_a, hov and COL_AMBER or COL_EDGE, 255))
                draw.SimpleText(it[2], "ARK_MED_Small", bx2 + bw2 * 0.5, ry + bh2 * 0.5,
                    hov and COL_BLACK or COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                self.FileRects[#self.FileRects + 1] =
                    { bx2, ry, bw2, bh2, it[1], it[2], tostring(f[it[1]] or "") }
                bx2 = bx2 + bw2 + ScaleH(10)
            end
        end
    end

    function p:DispPrice(actID, injID)
        -- même calcul que le serveur : tarif du chef (state.pr) sinon config
        local base = self.State.pr and self.State.pr[actID]
        return math.Round(ARK_MEDICAL.ActPrice(actID, injID, base) * (self.State.pm or 1))
    end

    function p:ZoneRect(z)
        local a = self.Body.area
        local d = self.Body[z]
        if d.shape == "circle" then
            local r = d.r * a.w
            return a.x + d.cx * a.w - r, a.y + d.cy * a.h - r, r * 2, r * 2, true
        end
        return a.x + d.x * a.w, a.y + d.y * a.h, d.w * a.w, d.h * a.h, false
    end

    function p:ZoneCenter(z)
        local x, y, w2, h2 = self:ZoneRect(z)
        return x + w2 * 0.5, y + h2 * 0.5
    end

    function p:ZoneAt(mx, my)
        for _, z in ipairs(self.BodyOrdre) do
            if self.Body[z] then
                local x, y, w2, h2, circle = self:ZoneRect(z)
                if circle then
                    local r = w2 * 0.5
                    if math.Distance(mx, my, x + r, y + r) <= r then return z end
                elseif mx >= x and mx <= x + w2 and my >= y and my <= y + h2 then
                    return z
                end
            end
        end
        return nil
    end

    function p:Think()
        -- ESC : OnPauseMenuShow ne fire pas sur tous les builds — filet local
        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            self:Remove()
            return
        end
        local now = RealTime()
        self.Clock = self.Clock + math.min(now - self.LastReal, 0.1)
        self.LastReal = now
        local mx, my = self:CursorPos()
        local z = self:ZoneAt(mx, my)
        if z ~= self.HoverZone then
            self.HoverZone = z
            if z then PlaySnd("ui/buttonrollover.wav", 130, 0.25) end
        end
        if self.Patient ~= nil and not IsValid(self.Patient) and not self.State.ro then
            self:Remove()
        end
    end

    function p:OpenActMenu(zone, inj)
        local def = ARK_MEDICAL.Injuries[inj.id]
        if not def then return end
        -- un confrere vient de la prendre : on le dit tout de suite plutot que
        -- de laisser ouvrir un menu dont chaque option sera refusee au clic
        local tenue = OccupeePar(self.State, inj)
        if tenue then
            PlaySnd("common/wpn_denyselect.wav", 100, 0.5)
            self.Msg = string.upper(tenue) .. " travaille deja sur cette blessure"
            self.MsgClock = SysTime()
            return
        end
        -- convalescence : le menu ne s'ouvre même pas
        if inj.cd and os.time() < inj.cd then
            local left = inj.cd - os.time()
            PlaySnd("common/wpn_denyselect.wav", 100, 0.5)
            self.Msg = "Convalescence forcee — encore " .. Reste(left)
            self.MsgClock = SysTime()
            return
        end
        PlaySnd("ui/buttonclickrelease.wav", 120, 0.5)

        local menu = DermaMenu(false, self)
        local cur = ARK_MEDICAL.Config.billing.currency_label
        local nextAct = ARK_MEDICAL.NextAct(inj.id, inj.p)
        if nextAct then
            local act = ARK_MEDICAL.Acts[nextAct]
            if act then
                menu:AddOption(string.format("%s  (%d %s)", act.name,
                    self:DispPrice(nextAct, inj.id), cur), function()
                    net.Start("ARK_MED_DoAct")
                    net.WriteUInt(inj.u, 16)
                    net.WriteString(nextAct)
                    net.SendToServer()
                end)
            end
        end
        if def.allow_amputation then
            menu:AddOption(string.format("Amputation  (%d %s)",
                self:DispPrice("amputation", inj.id), cur), function()
                net.Start("ARK_MED_DoAct")
                net.WriteUInt(inj.u, 16)
                net.WriteString("amputation")
                net.SendToServer()
            end)
        end
        menu:Open()
    end

    function p:OnMousePressed(mc)
        if mc ~= MOUSE_LEFT then return end
        local mx, my = self:CursorPos()

        -- croix fermer
        if mx > self:GetWide() - ScaleH(70) and my < ScaleH(70) then
            self:Remove()
            return
        end

        -- onglets SOINS / DOSSIER MEDICAL
        for i, r in ipairs(self.TabRects or {}) do
            if mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then
                if (self.DetailTab or 1) ~= i then
                    self.DetailTab = i
                    PlaySnd("ui/buttonclickrelease.wav", 120, 0.4)
                    -- dossier ET fiche viennent du même message serveur
                    if i >= 2 then self:RequestRecord() end
                end
                return
            end
        end

        -- FICHE PATIENT : correction d'un champ (personnel uniquement)
        if (self.DetailTab or 1) == 3 and self.FileRects and self:CanWriteRx() then
            for _, r in ipairs(self.FileRects) do
                if mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then
                    PlaySnd("ui/buttonclickrelease.wav", 120, 0.45)
                    local patient, key, label = self.Patient, r[5], r[6]
                    local cur = r[7] or ""
                    Derma_StringRequest("Fiche patient", label .. " :", cur,
                        function(txt)
                            if not IsValid(patient) then return end
                            net.Start("ARK_MED_File_Set")
                            net.WriteEntity(patient)
                            net.WriteString(key)
                            net.WriteString(string.sub(txt or "", 1, 255))
                            net.SendToServer()
                        end)
                    return
                end
            end
        end

        -- AJOUTER UNE NOTE (onglet dossier, personnel uniquement)
        if self.NoteRect and (self.DetailTab or 1) == 2 and not self.State.ro then
            local r = self.NoteRect
            if mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then
                PlaySnd("ui/buttonclickrelease.wav", 120, 0.45)
                local patient = self.Patient
                Derma_StringRequest("Note au dossier",
                    "Observation a consigner (visible par le personnel) :", "",
                    function(txt)
                        txt = string.Trim(txt or "")
                        if txt == "" or not IsValid(patient) then return end
                        net.Start("ARK_MED_Note_Add")
                        net.WriteEntity(patient)
                        net.WriteString(string.sub(txt, 1, 240))
                        net.SendToServer()
                    end)
                return
            end
        end

        -- ORDONNANCE : le soignant rédige à la main ; le patient relit les siennes
        if self.RxRect then
            local r = self.RxRect
            if mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then
                PlaySnd("ui/buttonclickrelease.wav", 120, 0.45)
                if ARK_MEDICAL_RX then
                    -- MÊME test que le libellé du bouton : state.rx = le
                    -- serveur reconnaît un soignant sur le dossier d'autrui
                    -- (radiographie comprise). Sans ça le bouton annonçait
                    -- "REDIGER" et ouvrait la liste.
                    if not self:CanWriteRx() then -- son propre dossier : consultation
                        net.Start("ARK_MED_Rx_ListReq")
                        net.WriteEntity(LocalPlayer())
                        net.SendToServer()
                    else
                        -- le dossier est MASQUÉ, pas détruit : le détruire
                        -- enverrait ARK_MED_PanelClosed et couperait la
                        -- canalisation (anim + particules) du praticien en
                        -- pleine rédaction. Il est restauré à la fermeture.
                        self:SetVisible(false)
                        ARK_MEDICAL_RX.OpenPad(self.Patient, self.State.n or "?",
                            LocalPlayer():GetNWString("CharacterFaction", ""),
                            LocalPlayer():GetNWString("CharacterName", LocalPlayer():Nick()),
                            self)
                    end
                end
                return
            end
        end

        -- historique des ordonnances du PATIENT (soignant, radiographie incluse)
        if self.RxHistRect and self:CanWriteRx() then
            local r = self.RxHistRect
            if mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then
                PlaySnd("ui/buttonclickrelease.wav", 110, 0.45)
                -- la cible revient par le message : aucun global à tenir
                net.Start("ARK_MED_Rx_ListReq")
                net.WriteEntity(self.Patient)
                net.SendToServer()
                return
            end
        end

        -- PHARMACIE : le comptoir s'ouvre par-dessus le dossier (il ne le
        -- ferme pas : fermer le dossier couperait la canalisation du praticien)
        if self.PharmaRect and self:CanWriteRx() then
            local r = self.PharmaRect
            if mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then
                PlaySnd("ui/buttonclickrelease.wav", 120, 0.45)
                net.Start("ARK_MED_Stock_Req")
                net.WriteEntity(self.Patient)
                net.SendToServer()
                return
            end
        end

        -- MODIFIER LA NOTE (praticien)
        if self.InvRect and self:CanWriteRx() then
            local r = self.InvRect
            if mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then
                PlaySnd("ui/buttonclickrelease.wav", 120, 0.45)
                self:OpenInvoiceEditor()
                return
            end
        end

        -- bouton PAYER (patient)
        if self.PayRect and self.State.inv and not self.State.inv.paid and self.State.ro then
            local r = self.PayRect
            if mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then
                PlaySnd("buttons/button14.wav", 110, 0.6)
                -- le règlement passe par le ticket détaillé (actes, praticiens,
                -- solde) : le dossier ne débite plus à l'aveugle
                net.Start("ARK_MED_InvoiceReq")
                net.SendToServer()
                self:Remove()
                return
            end
        end

        if self.State.ro then
            -- refus jamais muet : clic dans la vue diagnostic = rappel
            if IsValid(self.Patient) and self.Patient ~= LocalPlayer()
                and (self:ZoneAt(mx, my) or #self.RowRects > 0) then
                PlaySnd("common/wpn_denyselect.wav", 100, 0.4)
                self.RoHintClock = SysTime()
            end
            return
        end

        -- lignes du panneau de détail
        for _, rr in ipairs(self.RowRects) do
            if mx >= rr[1] and mx <= rr[1] + rr[3] and my >= rr[2] and my <= rr[2] + rr[4] then
                self:OpenActMenu(rr[5], rr[6])
                return
            end
        end

        local z = self:ZoneAt(mx, my)
        if not z then return end
        local zstate, inj = ZoneState(self.State, z)
        if zstate == "healthy" or not inj then
            -- Un bras sain n'a rien a soigner, mais c'est LA d'ou l'on tire du
            -- sang : le geste se prend donc au meme endroit qu'en vrai, plutot
            -- que dans un bouton de plus au bas du dossier.
            if self:CanWriteRx() and (z == "bras_d" or z == "bras_g") then
                self:OpenPrelevMenu()
                return
            end
            -- MEME LOGIQUE POUR LES ORBITES : une pupille se preleve et se
            -- greffe sur un oeil SAIN, par decision. Ce n'est pas un soin, donc
            -- ca ne peut pas passer par la chaine d'actes d'une lesion.
            if self:CanWriteRx() and (z == "oeil_g" or z == "oeil_d") then
                self:OpenOeilMenu(z)
                return
            end
            PlaySnd("common/wpn_denyselect.wav", 100, 0.4)
            return
        end
        self:OpenActMenu(z, inj)
    end

    --- Menu d'une orbite : retirer l'œil qui s'y trouve, ou en greffer un.
    ---
    --- L'ORBITE DICTE LE GESTE. Pleine, on peut en retirer l'œil — quel qu'il
    --- soit, pupille ou œil ordinaire — et le menu dit ce que le patient
    --- perdrait. Vide, on y greffe un œil tiré d'un bocal du sac du
    --- CHIRURGIEN : un prélèvement (qui dit ce qu'il porte) ou un bocal d'yeux
    --- sains de la pharmacie. Remplacer un œil, c'est donc deux gestes.
    function p:OpenOeilMenu(zone)
        local cur = ARK_MEDICAL.Config.billing.currency_label
        PlaySnd("ui/buttonclickrelease.wav", 120, 0.5)

        local patient = self.Patient
        local menu = DermaMenu(false, self)
        local s = (zone == "oeil_g") and "g" or "d"
        local orb = istable(self.State.orb) and self.State.orb[s] or nil

        local function Demander(quoi, slot)
            if not IsValid(patient) then return end
            net.Start("ARK_MED_Oeil_Act")
                net.WriteEntity(patient)
                net.WriteString(quoi)
                net.WriteString(zone)
                net.WriteUInt(slot or 0, 16)
            net.SendToServer()
        end

        --- Les bocaux d'œil du sac, case par case : c'est LA CASE qui part au
        --- serveur, jamais l'identifiant annoncé.
        local function Bocaux()
            local out = {}
            local bag = ArkInventory and ArkInventory.GetBag and ArkInventory.GetBag() or {}
            for slot, entry in pairs(bag) do
                local cfg = istable(entry) and entry.item
                    and ArkItemConfig and ArkItemConfig[entry.item]
                if cfg and (cfg.document == "oeil" or cfg.greffe_oeil) then
                    local def = ARK_MED_DOCS and ARK_MED_DOCS.Defs
                        and ARK_MED_DOCS.Defs[entry.item]
                    local ordinaire = cfg.greffe_oeil or not def or (def.pu or "") == ""
                    out[#out + 1] = { slot = slot, nom = cfg.name or "bocal",
                        acte = ordinaire and "greffe_oeil_sain" or "greffe_pupille" }
                end
            end
            table.sort(out, function(a, b) return a.slot < b.slot end)
            return out
        end

        if not orb then
            -- le dossier du patient n'est pas encore lu : on ne propose rien
            -- plutôt qu'un geste fondé sur un état inconnu
            menu:AddOption("Dossier du patient en cours de chargement", function() end)
                :SetIcon("icon16/hourglass.png")
        elseif orb.v then
            local bocaux = Bocaux()
            for _, b in ipairs(bocaux) do
                menu:AddOption(string.format("Greffer : %s  (%d %s)", b.nom,
                    self:DispPrice(b.acte, nil), cur), function()
                    Demander("greffe_pupille", b.slot)
                end):SetIcon("icon16/eye.png")
            end
            if #bocaux == 0 then
                menu:AddOption("Orbite vide : aucun bocal d'oeil dans votre sac", function() end)
                    :SetIcon("icon16/cross.png")
            end
        else
            local quoi = orb.c or "oeil"
            menu:AddOption(string.format("Enucleation — %s  (%d %s)", quoi,
                self:DispPrice("enucleation", nil), cur), function()
                Demander("enucleation", 0)
            end):SetIcon("icon16/eye.png")
            -- ce que le patient perdrait : le chirurgien le sait avant de demander
            if orb.l and ARK_PUPILLES then
                local t = ARK_PUPILLES.Lire(orb.l)
                if t and next(t) then
                    menu:AddOption("Le patient perdra : " .. ARK_PUPILLES.NomContenu(t),
                        function() end):SetIcon("icon16/error.png")
                end
            end
            if #Bocaux() > 0 then
                menu:AddOption("Orbite occupee : retirez l'oeil pour greffer", function() end)
                    :SetIcon("icon16/information.png")
            end
        end

        menu:Open()
    end

    --- Menu du bras sain : la prise de sang, et rien d'autre.
    function p:OpenPrelevMenu()
        local act = ARK_MEDICAL.Acts and ARK_MEDICAL.Acts.prise_de_sang
        if not act then return end
        PlaySnd("ui/buttonclickrelease.wav", 120, 0.5)

        local menu = DermaMenu(false, self)
        menu:AddOption(string.format("%s  (%d %s)", act.name,
            self:DispPrice("prise_de_sang", nil),
            ARK_MEDICAL.Config.billing.currency_label), function()
                net.Start("ARK_MED_Blood_Prelev")
                net.WriteEntity(self.Patient)
                net.SendToServer()
            end):SetIcon("icon16/eyedropper.png")
        menu:Open()
    end

    function p:OnKeyCodePressed(key)
        if key == KEY_F10 then self:Remove() end
    end
    -- le clavier reste au jeu : F10 se lit en direct (OnKeyCodePressed ne
    -- fire que si un panel a le focus clavier)
    local oldThink = p.Think
    function p:Think()
        -- F10 sur FRONT montant + verrou partagé : un seul appui ne doit pas
        -- fermer en cascade le pad d'ordonnance PUIS le dossier derrière
        -- (fermer le dossier coupe la canalisation du praticien)
        local f10 = input.IsKeyDown(KEY_F10)
        local free = not ARK_MEDICAL_RX or SysTime() > (ARK_MEDICAL_RX.KeyLock or 0)
        if f10 and not self.F10Was and free and not vgui.GetKeyboardFocus()
            and not (ARK_MEDICAL_RX and (IsValid(ARK_MEDICAL_RX.Pad)
                or IsValid(ARK_MEDICAL_RX.View) or IsValid(ARK_MEDICAL_RX.List))) then
            if ARK_MEDICAL_RX then ARK_MEDICAL_RX.KeyLock = SysTime() + 0.4 end
            self:Remove()
            return
        end
        self.F10Was = f10
        oldThink(self)
    end

    function p:OnRemove()
        if ARK_MEDICAL_UI.Panel == self then ARK_MEDICAL_UI.Panel = nil end

        -- L'EDITEUR DE FACTURE PART AVEC LE DOSSIER.
        --
        -- Ce n'est pas une fille de ce panneau : c'est une `DFrame` a part,
        -- pour qu'elle flotte par-dessus. Elle lui survivait donc a toutes les
        -- fermetures, et restait a l'ecran devant un dossier qui n'existe plus
        -- — une facture qu'on peut encore remplir pour un patient qu'on a
        -- quitte, et dont l'envoi partirait dans le vide.
        if IsValid(ARK_MEDICAL_UI.InvEditor) then
            ARK_MEDICAL_UI.InvEditor:Remove()
        end
        -- le serveur coupe la canalisation (loop + particules mains) — il
        -- ignore cet appel si un acte est en cours.
        --
        -- L'ENTITE EST OBLIGATOIRE : ouvrir un dossier ferme le precedent, qui
        -- envoie donc son echo de fermeture APRES que le serveur nous a mis au
        -- chevet du nouveau patient. Sans cette identite, le serveur appliquait
        -- la fermeture de l'ancien dossier au nouveau et nous sortait de
        -- l'equipe que nous venions de rejoindre.
        net.Start("ARK_MED_PanelClosed")
        net.WriteEntity(self.Patient)
        net.SendToServer()
    end

    -- ------------------------------------------------------------------
    -- Rendu
    -- ------------------------------------------------------------------

    function p:Paint(w, h)
        local k = easeOutCubic(math.Clamp((SysTime() - self.Born) / 0.3, 0, 1))
        local clock = self.Clock
        local state = self.State
        local area = self.Body.area

        -- fond : blur + voile + grille + vignettes
        DrawBlur(self)
        surface.SetDrawColor(SetCol(sc_a, COL_BG, 240 * k))
        surface.DrawRect(0, 0, w, h)

        local grid = ScaleH(52)
        local drift = (clock * 5) % grid
        surface.SetDrawColor(sc_grid)
        for x = -grid + drift, w, grid do surface.DrawRect(x, 0, 1, h) end
        for y = -grid + drift * 0.6, h, grid do surface.DrawRect(0, y, w, 1) end

        surface.SetMaterial(MAT_GRAD_U)
        surface.SetDrawColor(SetCol(sc_a, COL_BLACK, 150))
        surface.DrawTexturedRect(0, h - ScaleH(220), w, ScaleH(220))
        surface.SetMaterial(MAT_GRAD_D)
        surface.DrawTexturedRect(0, 0, w, ScaleH(220))

        -- vignette rouge pulsante si blessure critique non soignée
        local hasCrit = false
        for _, inj in ipairs(state.inj or {}) do
            local def = not inj.t and ARK_MEDICAL.Injuries[inj.id]
            if def and def.severity >= 3 and not (def.effects and def.effects.amputated) then
                hasCrit = true
                break
            end
        end
        if hasCrit then
            sc_vred.a = 40 + 26 * math.sin(clock * 3.2)
            surface.SetMaterial(MAT_GRAD_D)
            surface.SetDrawColor(sc_vred)
            surface.DrawTexturedRect(0, 0, w, h * 0.35)
            surface.SetMaterial(MAT_GRAD_U)
            surface.DrawTexturedRect(0, h * 0.65, w, h * 0.35)
        end

        -- header
        DrawTextS("DOSSIER MEDICAL", "ARK_MED_Title", w * 0.5, ScaleH(36) - (1 - k) * ScaleH(40),
            SetCol(sc_a, COL_TEXT, 255 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        surface.SetDrawColor(SetCol(sc_a, COL_ACCENT, 130 * k))
        surface.DrawRect(w * 0.5 - ScaleH(180), ScaleH(92), ScaleH(360), ScaleH(2))
        draw.SimpleText("Patient : " .. (state.n or "?"), "ARK_MED_Info", w * 0.5, ScaleH(102),
            SetCol(sc_a, COL_TEXT_DIM, 235 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        if state.ata then
            local pu = 0.7 + 0.3 * math.sin(clock * 5)
            DrawTextS("ATA ACTIF — SOINS REQUIS", "ARK_MED_Sub", w * 0.5, ScaleH(130),
                SetCol(sc_a, COL_RED, 255 * pu * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        -- Les lignes d'entete s'empilent sur un curseur au lieu d'ordonnees
        -- figees : a trois lignes, les constantes se recouvraient.
        local hy = ScaleH(130)
        if state.ata then hy = hy + ScaleH(26) end

        -- Qui d'autre est au chevet. On ne l'affiche qu'a plusieurs : seul, la
        -- ligne serait du bruit.
        if state.eqLigne then
            local pu = 0.75 + 0.25 * math.sin(clock * 3)
            draw.SimpleText(state.eqLigne, "ARK_MED_Small", w * 0.5, hy,
                SetCol(sc_a, COL_GREEN, 255 * pu * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            hy = hy + ScaleH(24)
        end

        -- vue diagnostic (Radiographie) : bien dire que rien n'est cliquable
        if state.ro and IsValid(self.Patient) and self.Patient ~= LocalPlayer() then
            draw.SimpleText("LECTURE SEULE — utilisez la technique Chirurgie pour traiter",
                "ARK_MED_Info", w * 0.5, hy,
                SetCol(sc_a, COL_ACCENT, 220 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        draw.SimpleText("X", "ARK_MED_Title", w - ScaleH(44), ScaleH(40),
            SetCol(sc_a, COL_RED, 230 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- cadre de la silhouette
        surface.SetDrawColor(SetCol(sc_a, COL_EDGE, 120 * k))
        surface.DrawOutlinedRect(area.x - ScaleH(24), area.y - ScaleH(18),
            area.w + ScaleH(48), area.h + ScaleH(36), 1)

        -- torse décoratif
        do
            local a = area
            local t = self.Torso
            draw.RoundedBox(ScaleH(10), a.x + t.x * a.w, a.y + t.y * a.h,
                t.w * a.w, t.h * a.h, COL_TORSO)
        end

        -- zones + pulsations de plaie
        --
        -- ON PEINT DU PLUS GRAND AU PLUS PETIT, donc l'ordre de test A
        -- L'ENVERS : les orbites sont dans le crane, et peintes avant lui
        -- elles disparaissaient dessous.
        for i = #self.BodyOrdre, 1, -1 do
            local z = self.BodyOrdre[i]
            if self.Body[z] then
                local x, y, zw, zh, circle = self:ZoneRect(z)
                local zstate = state.nox and "inconnu" or ZoneState(state, z)
                local col = ZONE_COLS[zstate]
                local hovered = self.HoverZone == z and not state.ro
                local alpha = 235
                if zstate == "critical" then
                    alpha = 180 + 75 * math.sin(clock * 6)
                elseif zstate == "amputated" then
                    alpha = 140 + 60 * math.sin(clock * 3)
                end
                if hovered then
                    DrawGlow(x + zw * 0.5, y + zh * 0.5, math.max(zw, zh) * 0.9,
                        SetCol(sc_b, col, 80))
                end
                if circle then
                    draw.RoundedBox(zw * 0.5, x, y, zw, zh, SetCol(sc_a, col, alpha * k))
                else
                    draw.RoundedBox(ScaleH(8), x, y, zw, zh, SetCol(sc_a, col, alpha * k))
                end
                if hovered then
                    surface.SetDrawColor(COL_WHITE)
                    surface.DrawOutlinedRect(x - 1, y - 1, zw + 2, zh + 2, 1)
                end
                -- onde pulsante sur les plaies non soignées
                if zstate ~= "healthy" then
                    local cx, cy = x + zw * 0.5, y + zh * 0.5
                    local speed = zstate == "critical" and 1.4 or 2.2
                    local t = (clock % speed) / speed
                    local rr = ScaleH(14) + t * ScaleH(44)
                    DrawRing(cx, cy, rr, ScaleH(2), SetCol(sc_b, col, 200 * (1 - t)))
                end
            end
        end

        -- balayage de scan sur la silhouette
        local scanY = area.y + ((clock * ScaleH(90)) % (area.h + ScaleH(120))) - ScaleH(60)
        surface.SetMaterial(MAT_GRAD_D)
        surface.SetDrawColor(sc_scan)
        surface.DrawTexturedRect(area.x - ScaleH(24), scanY, area.w + ScaleH(48), ScaleH(60))
        surface.SetDrawColor(SetCol(sc_a, COL_ACCENT, 60))
        surface.DrawRect(area.x - ScaleH(24), scanY + ScaleH(60), area.w + ScaleH(48), 1)

        -- ------------------------------------------------------------------
        -- panneau de détail (droite)
        -- ------------------------------------------------------------------
        local dpx, dpy, dpw = self.Detail.x, self.Detail.y, self.Detail.w
        draw.RoundedBox(ScaleH(8), dpx, dpy, dpw, self.Detail.h, SetCol(sc_a, COL_PANEL, 235 * k))
        surface.SetDrawColor(SetCol(sc_a, COL_ACCENT, 160 * k))
        surface.DrawRect(dpx, dpy, dpw, ScaleH(3))
        -- onglets du panneau : soins en cours / dossier médical (antécédents)
        do
            local mx, my = self:CursorPos()
            local tabs = { "SOINS", "DOSSIER MEDICAL", "FICHE PATIENT" }
            local tx = dpx + ScaleH(20)
            self.TabRects = self.TabRects or {}
            for i, name in ipairs(tabs) do
                surface.SetFont("ARK_MED_Sub")
                local tw2 = surface.GetTextSize(name)
                local bw3 = tw2 + ScaleH(26)
                local active = (self.DetailTab or 1) == i
                local hov = mx >= tx and mx <= tx + bw3 and my >= dpy + ScaleH(8)
                    and my <= dpy + ScaleH(42)
                draw.RoundedBox(ScaleH(4), tx, dpy + ScaleH(8), bw3, ScaleH(34),
                    SetCol(sc_a, active and COL_ACCENT or (hov and COL_ACCENT_D or COL_BLACK),
                        active and 255 or 150))
                draw.SimpleText(name, "ARK_MED_Sub", tx + bw3 * 0.5, dpy + ScaleH(25),
                    active and COL_BLACK or COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                self.TabRects[i] = self.TabRects[i] or {}
                local r = self.TabRects[i]
                r[1], r[2], r[3], r[4] = tx, dpy + ScaleH(8), bw3, ScaleH(34)
                tx = tx + bw3 + ScaleH(8)
            end

            -- ----------------------------------------------------------------
            -- VOLEMIE, en tete de dossier.
            --
            -- C'est une CONSTANTE VITALE : elle se lit sans radiographie, comme
            -- un pouls, et elle est visible quel que soit l'onglet ouvert. Elle
            -- descend tant que le patient est allonge avec une plaie ouverte —
            -- c'est elle qui dit s'il faut transfuser avant de continuer.
            local bl = math.Clamp(tonumber(state.bl) or 100, 0, 100)
            local col = (bl < 35 and COL_RED) or (bl < 60 and COL_AMBER) or COL_GREEN
            local gw = ScaleH(150)
            local gx = dpx + dpw - gw - ScaleH(20)
            local gy = dpy + ScaleH(14)

            -- `tx` sort de la boucle : c'est le bord droit du dernier onglet.
            -- En 16:9 la place ne manque pas ; en 4:3 le bandeau est trop court
            -- pour la jauge complete, et on se rabat sur le seul chiffre — qui
            -- reste l'information utile.
            -- JAMAIS de `return` ici : on est au milieu du Paint du dossier,
            -- en sortir sauterait les lesions, les boutons et la facture.
            if gx <= tx + ScaleH(12) then
                -- bandeau trop court (4:3) : le chiffre seul, qui suffit
                draw.SimpleText(bl .. " %", "ARK_MED_Sub", dpx + dpw - ScaleH(20),
                    dpy + ScaleH(25), SetCol(sc_a, col, 255 * k),
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText("VOLEMIE", "ARK_MED_Small", gx, gy - ScaleH(2),
                    SetCol(sc_a, COL_TEXT_DIM, 235 * k))
                draw.SimpleText(bl .. " %", "ARK_MED_Small", gx + gw, gy - ScaleH(2),
                    SetCol(sc_a, col, 255 * k), TEXT_ALIGN_RIGHT)

                local gh = ScaleH(9)
                draw.RoundedBox(ScaleH(3), gx, gy + ScaleH(17), gw, gh,
                    SetCol(sc_a, COL_BLACK, 180 * k))
                if bl > 0 then
                    draw.RoundedBox(ScaleH(3), gx, gy + ScaleH(17), gw * (bl / 100), gh,
                        SetCol(sc_a, col, 245 * k))
                end
                -- les deux seuils qui comptent : sous 60 il faiblit, sous 35 il
                -- faut une poche
                for _, s in ipairs({ 35, 60 }) do
                    surface.SetDrawColor(SetCol(sc_a, COL_PANEL, 240 * k))
                    surface.DrawRect(gx + gw * (s / 100), gy + ScaleH(17), 1, gh)
                end

                if bl < 60 then
                    local pu = 0.65 + 0.35 * math.sin(SysTime() * 3)
                    draw.SimpleText(bl < 35 and "TRANSFUSION REQUISE" or "SAIGNEMENT",
                        "ARK_MED_Small", gx + gw, gy + ScaleH(30),
                        SetCol(sc_a, col, 255 * k * (bl < 35 and pu or 1)), TEXT_ALIGN_RIGHT)
                end
            end
        end

        if (self.DetailTab or 1) == 2 then
            self:PaintRecord(dpx, dpy, dpw, k)
            return
        elseif (self.DetailTab or 1) == 3 then
            self:PaintFile(dpx, dpy, dpw, k)
            return
        end

        local cur = ARK_MEDICAL.Config.billing.currency_label
        local ry = dpy + ScaleH(58)
        local n = 0
        for i = 1, #self.RowRects do self.RowRects[i] = nil end
        for _, inj in ipairs(state.inj or {}) do
            local def = ARK_MEDICAL.Injuries[inj.id]
            if def and not inj.t then
                n = n + 1
                local zdef = ARK_MEDICAL.Config.zones[inj.z]
                local isAmp = def.effects and def.effects.amputated
                local col = isAmp and COL_DARKRED or (def.severity >= 3 and COL_RED or COL_AMBER)
                local rh = ScaleH(64)
                local hovered = false
                do
                    local mx, my = self:CursorPos()
                    hovered = not state.ro and mx >= dpx + ScaleH(12) and mx <= dpx + dpw - ScaleH(12)
                        and my >= ry and my <= ry + rh
                end
                draw.RoundedBox(ScaleH(6), dpx + ScaleH(12), ry, dpw - ScaleH(24), rh,
                    SetCol(sc_a, hovered and COL_ACCENT_D or COL_BLACK, hovered and 160 or 120))
                surface.SetDrawColor(col)
                surface.DrawRect(dpx + ScaleH(12), ry, ScaleH(4), rh)
                draw.SimpleText(def.name, "ARK_MED_Info", dpx + ScaleH(28), ry + ScaleH(8),
                    COL_TEXT)
                draw.SimpleText(zdef and zdef.name or inj.z, "ARK_MED_Small",
                    dpx + ScaleH(28), ry + ScaleH(36), COL_TEXT_DIM)

                -- progression de la chaîne d'actes
                local total = #def.acts
                local segW = ScaleH(26)
                local sx = dpx + dpw - ScaleH(30) - total * (segW + ScaleH(4))
                for s = 1, total do
                    local done = (inj.p or 0) >= s
                    draw.RoundedBox(ScaleH(2), sx + (s - 1) * (segW + ScaleH(4)), ry + ScaleH(12),
                        segW, ScaleH(8), SetCol(sc_a, done and COL_GREEN or COL_EDGE, 255))
                end
                -- Trois informations se disputent la MEME bande, a droite de la
                -- ligne : la convalescence, le prochain acte avec son prix, et le
                -- confrere qui tient la plaie. Elles s'excluent — un acte deja
                -- pris n'est pas a vendre — donc une seule s'affiche, dans cet
                -- ordre de priorite. La barre de progression garde sa hauteur.
                local parQui = OccupeePar(state, inj)
                local left = inj.cd and (inj.cd - os.time()) or 0

                if parQui then
                    local pulse = 0.55 + 0.45 * math.sin(SysTime() * 4)
                    draw.SimpleText(state.eqBusyTxt and state.eqBusyTxt[parQui] or parQui,
                        "ARK_MED_Small", dpx + dpw - ScaleH(30), ry + ScaleH(34),
                        SetCol(sc_a, COL_ACCENT, 120 + 135 * pulse), TEXT_ALIGN_RIGHT)
                    surface.SetDrawColor(SetCol(sc_a, COL_ACCENT, 40 + 40 * pulse))
                    surface.DrawOutlinedRect(dpx + ScaleH(12), ry, dpw - ScaleH(24), rh, 1)
                elseif left > 0 then
                    -- La chaine change chaque minute, pas chaque frame : on la
                    -- garde sur la ligne tant que la minute ne tourne pas.
                    local minute = math.floor(left / 60)
                    if inj._cdMin ~= minute then
                        inj._cdMin = minute
                        inj._cdTxt = "CONVALESCENCE — " .. Reste(left)
                    end
                    draw.SimpleText(inj._cdTxt, "ARK_MED_Small",
                        dpx + dpw - ScaleH(30), ry + ScaleH(34),
                        COL_RED, TEXT_ALIGN_RIGHT)
                else
                    local nextAct = ARK_MEDICAL.NextAct(inj.id, inj.p)
                    local adef = nextAct and ARK_MEDICAL.Acts[nextAct]
                    if adef then
                        draw.SimpleText(adef.name .. "  —  " .. self:DispPrice(nextAct, inj.id) .. " " .. cur,
                            "ARK_MED_Small", dpx + dpw - ScaleH(30), ry + ScaleH(34),
                            COL_ACCENT, TEXT_ALIGN_RIGHT)
                    end
                end

                if not parQui then
                    self.RowRects[#self.RowRects + 1] =
                        { dpx + ScaleH(12), ry, dpw - ScaleH(24), rh, inj.z, inj }
                end
                ry = ry + rh + ScaleH(10)
            end
        end
        if n == 0 then
            -- « rien a traiter » et « je n'ai rien examine » ne veulent pas dire
            -- la meme chose : sans radio le serveur n'envoie AUCUNE lesion, et
            -- annoncer un patient sain serait un mensonge.
            if state.nox then
                local pu = 0.7 + 0.3 * math.sin(clock * 3)
                draw.SimpleText("AUCUN EXAMEN", "ARK_MED_Sub",
                    dpx + dpw * 0.5, ry + ScaleH(8),
                    SetCol(sc_a, COL_AMBER, 255 * pu), TEXT_ALIGN_CENTER)
                draw.SimpleText("Passez la radiographie pour voir son corps et ses lesions.",
                    "ARK_MED_Small", dpx + dpw * 0.5, ry + ScaleH(40),
                    COL_TEXT_DIM, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText("Aucune blessure a traiter.", "ARK_MED_Info",
                    dpx + dpw * 0.5, ry + ScaleH(20), COL_GREEN, TEXT_ALIGN_CENTER)
            end
        end

        -- ------------------------------------------------------------------
        -- Ordonnance : le soignant rédige, le patient relit les siennes
        -- ------------------------------------------------------------------
        do
            local mx, my = self:CursorPos()
            local bw2, bh2 = ScaleH(210), ScaleH(38)
            local bx2 = dpx + ScaleH(20)
            local by2 = dpy + self.Detail.h - ScaleH(122)
            local hov = mx >= bx2 and mx <= bx2 + bw2 and my >= by2 and my <= by2 + bh2
            local canWrite = self:CanWriteRx()
            local label = canWrite and "REDIGER UNE ORDONNANCE" or "MES ORDONNANCES"
            local usable = canWrite or not IsValid(self.Patient)
                or self.Patient == LocalPlayer()
            if usable then
                draw.RoundedBox(ScaleH(6), bx2, by2, bw2, bh2,
                    SetCol(sc_a, hov and COL_AMBER or COL_EDGE, 255))
                draw.SimpleText(label, "ARK_MED_Btn", bx2 + bw2 * 0.5, by2 + bh2 * 0.5,
                    hov and COL_BLACK or COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                self.RxRect = self.RxRect or {}
                self.RxRect[1], self.RxRect[2], self.RxRect[3], self.RxRect[4] = bx2, by2, bw2, bh2
            else
                self.RxRect = nil
            end

            -- côté soignant : relire l'historique du patient
            if canWrite then
                local hw = ScaleH(180)
                local hx = bx2 + bw2 + ScaleH(12)
                local hh = mx >= hx and mx <= hx + hw and my >= by2 and my <= by2 + bh2
                draw.RoundedBox(ScaleH(6), hx, by2, hw, bh2,
                    SetCol(sc_a, hh and COL_ACCENT or COL_EDGE, 255))
                draw.SimpleText("HISTORIQUE", "ARK_MED_Btn", hx + hw * 0.5, by2 + bh2 * 0.5,
                    hh and COL_BLACK or COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                self.RxHistRect = self.RxHistRect or {}
                self.RxHistRect[1], self.RxHistRect[2], self.RxHistRect[3], self.RxHistRect[4] =
                    hx, by2, hw, bh2
            else
                self.RxHistRect = nil
            end

            -- PHARMACIE : remettre une boite au patient depuis la reserve de
            -- l'hopital. Cale a droite de la meme ligne, et retreci plutot que
            -- de deborder sur les ecrans etroits (le panneau fait 40% de la
            -- largeur, ce qui est court en 4:3).
            if canWrite then
                local droite = dpx + dpw - ScaleH(20)
                -- fin du bouton HISTORIQUE (dessine juste au-dessus, ses
                -- variables sont locales a son propre bloc)
                local gauche = bx2 + bw2 + ScaleH(12) + ScaleH(180) + ScaleH(10)
                local pw2 = math.min(ScaleH(170), droite - gauche)
                if pw2 >= ScaleH(100) then
                    local px2 = droite - pw2
                    local ph = mx >= px2 and mx <= px2 + pw2 and my >= by2 and my <= by2 + bh2
                    draw.RoundedBox(ScaleH(6), px2, by2, pw2, bh2,
                        SetCol(sc_a, ph and COL_GREEN or COL_EDGE, 255))
                    draw.SimpleText("PHARMACIE", "ARK_MED_Btn", px2 + pw2 * 0.5,
                        by2 + bh2 * 0.5, ph and COL_BLACK or COL_TEXT,
                        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    self.PharmaRect = self.PharmaRect or {}
                    self.PharmaRect[1], self.PharmaRect[2], self.PharmaRect[3],
                        self.PharmaRect[4] = px2, by2, pw2, bh2
                else
                    self.PharmaRect = nil
                end
            else
                self.PharmaRect = nil
            end
        end

        -- facture (bas du panneau de détail)
        local fy = dpy + self.Detail.h - ScaleH(64)
        surface.SetDrawColor(SetCol(sc_a, COL_EDGE, 140))
        surface.DrawRect(dpx + ScaleH(16), fy - ScaleH(10), dpw - ScaleH(32), 1)
        local inv = state.inv
        -- Le soignant voit TOUJOURS ce bloc, meme a zero : c'est la seule porte
        -- vers l'editeur de note, et un ninja venu pour un simple controle n'a
        -- justement aucune ligne. Le patient, lui, ne voit sa note que s'il en
        -- a une — un « 0 ryos » permanent sur son dossier n'apprend rien.
        local pourSoignant = self:CanWriteRx()
        if inv and ((inv.total or 0) > 0 or pourSoignant) then
            draw.SimpleText("FACTURE", "ARK_MED_Sub", dpx + ScaleH(20), fy,
                SetCol(sc_a, COL_AMBER, 255))
            draw.SimpleText(string.format("%d %s%s", inv.total or 0, cur,
                    inv.paid and "  — PAYEE" or ((inv.total or 0) <= 0 and "  — rien a payer" or "")),
                "ARK_MED_Num",
                dpx + ScaleH(20), fy + ScaleH(30),
                SetCol(sc_a, inv.paid and COL_GREEN or COL_TEXT, 255))
            -- MODIFIER : le praticien retouche la note (ajout/retrait de ligne).
            -- Une note reglee ne ferme plus la porte : le patient qui revient
            -- une heure plus tard doit pouvoir etre facture a nouveau. Le
            -- serveur ouvre alors une note NEUVE (AddInvoiceLine, branche
            -- inv.paid), l'ancienne est archivee telle quelle — d'ou le
            -- libelle qui change, pour que le praticien sache ce qu'il fait.
            if pourSoignant then
                local reglee = inv.paid and (inv.total or 0) > 0
                local bw3, bh3 = ScaleH(190), ScaleH(40)
                local bx3, by3 = dpx + dpw - bw3 - ScaleH(24), fy + ScaleH(4)
                local mx, my = self:CursorPos()
                local hov3 = mx >= bx3 and mx <= bx3 + bw3 and my >= by3 and my <= by3 + bh3
                draw.RoundedBox(ScaleH(6), bx3, by3, bw3, bh3,
                    SetCol(sc_a, hov3 and COL_AMBER or COL_EDGE, 255))
                draw.SimpleText(reglee and "NOUVELLE NOTE" or "MODIFIER LA NOTE",
                    "ARK_MED_Btn", bx3 + bw3 * 0.5,
                    by3 + bh3 * 0.5, hov3 and COL_BLACK or COL_TEXT,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                self.InvRect = self.InvRect or {}
                self.InvRect[1], self.InvRect[2], self.InvRect[3], self.InvRect[4] =
                    bx3, by3, bw3, bh3
            else
                self.InvRect = nil
            end

            -- PAYER : uniquement sur SON PROPRE dossier (pas en diagnostic)
            if state.ro and not inv.paid
                and IsValid(self.Patient) and self.Patient == LocalPlayer() then
                local bw2, bh2 = ScaleH(190), ScaleH(40)
                local bx2, by2 = dpx + dpw - bw2 - ScaleH(24), fy + ScaleH(4)
                local mx, my = self:CursorPos()
                local hov = mx >= bx2 and mx <= bx2 + bw2 and my >= by2 and my <= by2 + bh2
                draw.RoundedBox(ScaleH(6), bx2, by2, bw2, bh2,
                    SetCol(sc_a, hov and COL_ACCENT or COL_EDGE, 255))
                draw.SimpleText("VOIR LA FACTURE", "ARK_MED_Btn", bx2 + bw2 * 0.5, by2 + bh2 * 0.5,
                    hov and COL_BLACK or COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                self.PayRect = self.PayRect or {}
                self.PayRect[1], self.PayRect[2], self.PayRect[3], self.PayRect[4] = bx2, by2, bw2, bh2
            end
        else
            draw.SimpleText(state.ro and "Aucune facture en attente"
                    or "Cliquez sur une zone ou une ligne — un bras sain pour une prise de sang",
                "ARK_MED_Info", dpx + dpw * 0.5, fy + ScaleH(14),
                SetCol(sc_a, COL_TEXT_DIM, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end

        -- ECG décoratif bas-gauche
        do
            local ey = h - ScaleH(60)
            local ew = w * 0.24
            local ex = ScaleH(40)
            local prevX, prevY
            surface.SetDrawColor(sc_ecg)
            for i = 0, 48 do
                local fx2 = i / 48
                local tt = (fx2 * 3 + clock * 0.9) % 1
                local amp = 0
                if tt > 0.42 and tt < 0.5 then
                    amp = math.sin((tt - 0.42) / 0.08 * math.pi) * ScaleH(20)
                elseif tt > 0.55 and tt < 0.62 then
                    amp = -math.sin((tt - 0.55) / 0.07 * math.pi) * ScaleH(6)
                end
                local px = ex + ew * fx2
                local py = ey - amp
                if prevX then surface.DrawLine(prevX, prevY, px, py) end
                prevX, prevY = px, py
            end
        end

        draw.SimpleText("ARKAIA MED-SYS v2.1", "ARK_MED_Small", w - ScaleH(40), h - ScaleH(34),
            SetCol(sc_a, COL_TEXT_DIM, 90), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)

        -- refus expliqué (convalescence forcée, acte impossible…)
        if self.Msg and SysTime() - (self.MsgClock or 0) < 3 then
            local fade = 1 - math.Clamp((SysTime() - self.MsgClock - 2) / 1, 0, 1)
            draw.SimpleText(self.Msg, "ARK_MED_Sub", w * 0.5, h - ScaleH(96),
                SetCol(sc_a, COL_RED, 255 * fade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    PlaySnd("buttons/button9.wav", 130, 0.4)
    return p
end

-- ESC ferme le panel proprement (ESC n'atteint jamais le VGUI).
-- Priorité aux feuilles posées PAR-DESSUS : fermer le dossier alors qu'une
-- ordonnance est en cours d'écriture couperait la canalisation du praticien.
local function EchapDossier()
    if ARK_MEDICAL_RX then
        if IsValid(ARK_MEDICAL_RX.Pad) then ARK_MEDICAL_RX.Pad:Remove() return true end
        if IsValid(ARK_MEDICAL_RX.View) then ARK_MEDICAL_RX.View:Remove() return true end
        if IsValid(ARK_MEDICAL_RX.List) then ARK_MEDICAL_RX.List:Remove() return true end
    end
    if IsValid(ARK_MEDICAL_UI.Panel) then
        ARK_MEDICAL_UI.Close()
        return true
    end
end

-- Le menu echap maison est enregistre avant nous et coupe la chaine : il demande
-- ARK_EscapeCapture avant de s'ouvrir, c'est par la que passe notre ECHAP.
hook.Add("ARK_EscapeCapture", "ARK_MED_UI_Esc", EchapDossier)

hook.Add("OnPauseMenuShow", "ARK_MED_UI_Esc", function()
    if ARK_MEDICAL_RX then
        if IsValid(ARK_MEDICAL_RX.Pad) then ARK_MEDICAL_RX.Pad:Remove() return false end
        if IsValid(ARK_MEDICAL_RX.View) then ARK_MEDICAL_RX.View:Remove() return false end
        if IsValid(ARK_MEDICAL_RX.List) then ARK_MEDICAL_RX.List:Remove() return false end
    end
    if IsValid(ARK_MEDICAL_UI.Panel) then
        ARK_MEDICAL_UI.Close()
        return false
    end
end)

-- ----------------------------------------------------------------------------
-- Filtre de binds pendant les menus médicaux (dossier / opération / bureau).
-- Le clavier est rendu au jeu pour que le soignant puisse PARLER : on laisse
-- passer le chat et le vocal, on avale tout le reste (sinon chaque touche
-- bindée ouvre un menu par-dessus les soins — la plaie d'origine).
-- ----------------------------------------------------------------------------

local ALLOWED_BINDS = { "messagemode", "messagemode2", "+voicerecord" }

hook.Add("PlayerBindPress", "ARK_MED_MenuBinds", function(_, bind)
    local blocking = IsValid(ARK_MEDICAL_UI.Panel)
        or (ARK_MEDICAL_OP and IsValid(ARK_MEDICAL_OP.Panel))
        or (ARK_MEDICAL_OFFICE and IsValid(ARK_MEDICAL_OFFICE.Panel))
    if not blocking then return end
    bind = string.lower(bind or "")
    for _, ok in ipairs(ALLOWED_BINDS) do
        if string.find(bind, ok, 1, true) then return end
    end
    return true
end)

-- ----------------------------------------------------------------------------
-- Réseau
-- ----------------------------------------------------------------------------

net.Receive("ARK_MED_OpenPanel", function()
    local patient = net.ReadEntity()
    local raw = net.ReadString()
    local state = util.JSONToTable(raw)
    if not state then return end
    PreparerEquipe(state)
    if state.ro then ARK_MEDICAL_UI.SelfState = state end
    ARK_MEDICAL_UI.Open(patient, state)
end)

net.Receive("ARK_MED_State", function()
    local who = net.ReadEntity()
    local raw = net.ReadString()
    local state = util.JSONToTable(raw)
    if not state then return end
    PreparerEquipe(state)
    -- toujours garder son propre état à jour (vue lit / carte patient)
    if state.ro and IsValid(who) and who == LocalPlayer() then
        ARK_MEDICAL_UI.SelfState = state
    end
    local p = ARK_MEDICAL_UI.Panel
    if not IsValid(p) then return end
    if IsValid(p.Patient) and IsValid(who) and who ~= p.Patient then return end
    -- le panel du soignant ne doit pas être écrasé par l'état ro du patient
    if p.State and not p.State.ro and state.ro then return end
    p.State = state
end)

net.Receive("ARK_MED_ClosePanel", function()
    ARK_MEDICAL_UI.Close()
end)

-- dossier médical (antécédents + notes) : gardé à côté de l'état de soins
net.Receive("ARK_MED_Rec", function()
    local who = net.ReadEntity()
    local rec = util.JSONToTable(net.ReadString() or "")
    if not rec then return end
    ARK_MEDICAL_UI.Record = rec
    ARK_MEDICAL_UI.RecordWho = who
    -- reçu hors panel (commande ark_medical_historique) : on ouvre son dossier
    if not IsValid(ARK_MEDICAL_UI.Panel) and rec.self then
        ARK_MEDICAL_UI.Open(LocalPlayer(), {
            n = rec.n, ro = true, ata = rec.ata, inj = {}, pm = 1,
            inv = { total = 0, paid = true },
        })
        if IsValid(ARK_MEDICAL_UI.Panel) then
            ARK_MEDICAL_UI.Panel.DetailTab = 2
        end
    end
end)


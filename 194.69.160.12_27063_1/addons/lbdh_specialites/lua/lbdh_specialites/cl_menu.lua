-- oink.industries
-- lua source: addons/lbdh_specialites/lua/lbdh_specialites/cl_menu.lua
--[[---------------------------------------------------------------------------
    LBDH - Maîtrise des Spécialités
    MENU  (!specialites / /specialites, console lbdh_specialites)

    Refait le 10/11 avec les composants de LimuleLib v3 seulement (sa demande :
    « il faut les refaire avec la lib v3, pas simplement les convertir ») :
      - boutons et onglets LimuleUIButton, croix LimuleUIIconButton, listes
        LimuleUIScroll, curseurs de l'onglet Progression LimuleUISlider ;
      - cadre, cartes, barres et textes dessinés par UI.RoundRect, UI.DrawIcon,
        UI.Text, UI.TextMid et UI.Wrap ; couleurs lues dans UI.Colors au dessin,
        tailles en UI.S, polices en UI.Font aux tailles sûres (13, 14, 20, 24),
        sans capitales ;
      - saisie d'un nombre par UI.Prompt (bornes vérifiées par la lib),
        confirmations par UI.Confirm, retours d'action par Limule.Notify.
    Avant : DFrame, DButton peints à la main, DLabel, DNumSlider, polices
    Roboto, palette en dur, Derma_StringRequest et Derma_Query.
    Sans la lib v3, la commande répond dans le chat (niveaux du joueur).

    Même disposition qu'avant. Une carte par spécialité : icône, nom, palier
    actuel, niveau, barre de progression, XP, temps joué, palier suivant.
    Selon les droits signalés par le serveur, des onglets en plus :
    Administration et Limites (permission SAM), Progression (liste nominative).

    Les cartes lisent le miroir local (cl_hud.lua) à chaque Paint : les mises à
    jour réseau apparaissent en direct, sans reconstruire le menu.
-----------------------------------------------------------------------------]]

local cfg = LBDH_SPEC.Config

-- Limule.UI complète, composants compris (l'or de lbdh_limule3 arrive après le
-- chargement : les couleurs sont lues au dessin).
local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIScroll", "LimuleUISlider" }

local function UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end

    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.RoundRect and UI.Font
        and UI.DrawIcon and UI.S and UI.Text and UI.TextMid and UI.TextMidFit and UI.Wrap and UI.Mix
        and UI.Alpha and UI.Anim and UI.Sound and UI.Confirm and UI.Prompt) then
        return nil
    end

    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end

    return UI
end

-- Traduction avant découpage (fenêtres de la lib, paragraphes) : voir cl_hud.lua.
local function Tr(texte)
    return LBDH_SPEC.Tr and LBDH_SPEC.Tr(texte) or texte
end

-------------------------------------------------------------------------------
-- ICÔNES DES SPÉCIALITÉS
-------------------------------------------------------------------------------

local matCache = {}

--- Les jobs déclarent leur icône en "materials/f4/grades/at.png" ; Material()
--- attend un chemin relatif à materials/. On normalise et on met en cache.
--- C'est l'insigne de la spécialité (le même que dans le F4), pas un décor.
local function GetIcon(path)
    if not isstring(path) or path == "" then return nil end

    if matCache[path] ~= nil then
        return matCache[path] or nil
    end

    local clean = path
    if string.StartWith(string.lower(clean), "materials/") then
        clean = string.sub(clean, 11)
    end

    local mat = Material(clean, "smooth")
    matCache[path] = (mat and not mat:IsError()) and mat or false

    return matCache[path] or nil
end

-------------------------------------------------------------------------------
-- DESSIN COMMUN
-------------------------------------------------------------------------------

--- Fond d'une carte ou d'une ligne : filet et surface.
local function Fond(UI, x, y, w, h, r)
    local C = UI.Colors
    UI.RoundRect(x, y, w, h, r, C.Line)
    UI.RoundRect(x + 1, y + 1, w - 2, h - 2, r - 1, C.Surface2)
end

--- Liseré à la couleur de la spécialité, sur le bord gauche d'une carte.
local function Lisere(UI, h, col)
    local S = UI.S
    UI.RoundRect(S(6), S(12), S(3), h - S(24), 1, col)
end

--- Lignes d'un paragraphe coupé à la largeur. Traduit d'abord (la version
--- anglaise connaît le bloc entier) ; les guillemets français tiennent à leur
--- mot par une espace insécable, pour ne pas rester seuls en bout de ligne.
local function Lignes(UI, texte, police, largeur)
    texte = string.gsub(Tr(texte), "« ", "«\194\160")
    texte = string.gsub(texte, " »", "\194\160»")
    return UI.Wrap(texte, police, largeur)
end

--- Paragraphe coupé à la largeur ; renvoie le y suivant.
local function Paragraphe(UI, texte, police, x, y, col, largeur, interligne)
    for _, ligne in ipairs(Lignes(UI, texte, police, largeur)) do
        UI.Text(ligne, police, x, y, col)
        y = y + interligne
    end
    return y
end

local function HauteurParagraphe(UI, texte, police, largeur, interligne)
    return #Lignes(UI, texte, police, largeur) * interligne
end

--- Bouton d'action d'une ligne, rangé à droite (le premier ajouté est le plus
--- à droite). Renvoie le bouton et la largeur qu'il occupe.
local function BoutonLigne(UI, parent, label, icone, onClick)
    local S = UI.S

    local b = vgui.Create("LimuleUIButton", parent)
    b:SetVariant("secondary")
    if icone then b:SetIcon(icone) end
    b:SetLabel(label)
    b:Dock(RIGHT)
    b:DockMargin(S(6), S(10), 0, S(10))
    b.DoClick = onClick

    return b, b:GetWide() + S(6)
end

--- Titre de section d'un camp (« Forces américaines »...) dans une liste.
local function EnTeteCamp(UI, parent, side, first)
    local S = UI.S
    local label = (cfg.SideLabels or {})[side or ""] or "Autres"

    local head = vgui.Create("Panel", parent)
    head:Dock(TOP)
    head:DockMargin(0, first and 0 or S(10), S(6), S(6))
    head:SetTall(S(22))

    head.Paint = function(_, hw, hh)
        local C = UI.Colors
        local tw = UI.TextMid(label, UI.Font(13, 600), S(2), hh / 2, C.Text3)

        surface.SetDrawColor(C.Line)
        surface.DrawRect(S(2) + tw + S(12), math.floor(hh / 2), hw - tw - S(14), 1)
    end
end

--- Remplit une liste avec une ligne par spécialité, groupées par camp.
--- SortedIDs est déjà groupé par camp (sh_specialities.lua) : il suffit de
--- poser un titre à chaque changement de camp.
local function ParCamp(UI, liste, construire)
    local lastSide, isFirst = nil, true

    for _, specId in ipairs(LBDH_SPEC.SortedIDs) do
        local side = LBDH_SPEC.Specialities[specId].side

        if side ~= lastSide then
            EnTeteCamp(UI, liste, side, isFirst)
            lastSide, isFirst = side, false
        end

        construire(liste, specId)
    end
end

-------------------------------------------------------------------------------
-- ONGLET « MES SPÉCIALITÉS »
-------------------------------------------------------------------------------

local function CarteSpecialite(UI, parent, specId)
    local S = UI.S
    local spec = LBDH_SPEC.Specialities[specId]

    local card = vgui.Create("Panel", parent)
    card:Dock(TOP)
    card:DockMargin(0, 0, S(6), S(8))
    card:SetTall(S(116))

    card.Paint = function(s, w, h)
        local C       = UI.Colors
        local f13     = UI.Font(13, 500)
        local d       = LBDH_SPEC.GetClientData(specId)
        local needed  = LBDH_SPEC.XPToNext(d.level)
        local current = LBDH_SPEC.GetCurrentTier(specId, d.level)
        local nxt     = LBDH_SPEC.GetNextTier(specId, d.level)
        local accent  = spec.color

        Fond(UI, 0, 0, w, h, S(10))
        Lisere(UI, h, accent)

        -- Icône (insigne du job), sinon une médaille à la couleur de la spécialité
        local icon = GetIcon(spec.icon)
        if icon then
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(icon)
            surface.DrawTexturedRect(S(20), S(16), S(44), S(44))
        else
            UI.RoundRect(S(20), S(16), S(44), S(44), S(10), C.Surface3)
            UI.DrawIcon("medal-military", S(42), S(38), 18, accent)
        end

        -- Nom + palier actuel
        UI.TextMidFit(s, spec.name, UI.Font(20, 700), S(78), S(27), w - S(78) - S(110), C.Text)
        UI.TextMidFit(s,
            spec.displayOnly and "Niveau d'expérience (sans palier)"
                or ("Palier actuel : " .. (current and current.label or "aucun")),
            f13, S(78), S(50), w - S(78) - S(110), C.Text2)

        -- Niveau
        UI.TextMid(tostring(d.level), UI.Font(24, 700), w - S(18), S(27), accent, TEXT_ALIGN_RIGHT)
        UI.TextMid("Niveau", f13, w - S(18), S(52), C.Text3, TEXT_ALIGN_RIGHT)

        -- Barre de progression vers le niveau suivant
        local barX, barY, barW, barH = S(20), h - S(40), w - S(38), S(8)
        UI.RoundRect(barX, barY, barW, barH, barH / 2, C.Surface3)

        local frac = math.Clamp(d.xp / needed, 0, 1)
        if frac > 0 then
            UI.RoundRect(barX, barY, math.max(barH, math.Round(barW * frac)), barH, barH / 2, accent)
        end

        -- Ligne d'informations
        local right
        if spec.displayOnly then
            right = "Monte avec le temps de service et les entraînements"
        elseif nxt then
            local remaining = nxt.level - d.level
            right = string.format("Palier suivant : %s (niveau %d) — encore %d niveau%s",
                nxt.label, nxt.level, remaining, remaining > 1 and "x" or "")
        else
            right = "Tous les paliers sont débloqués"
        end

        -- XP à gauche, temps joué au milieu, palier suivant à droite (coupé avant le temps joué s'il est long)
        local cy = h - S(17)
        UI.TextMid(string.format("%d / %d XP", d.xp, needed), f13, S(20), cy, C.Text)
        local tw = UI.TextMid(LBDH_SPEC.FormatTime(d.playtime) .. " joué", f13, w / 2, cy, C.Text2, TEXT_ALIGN_CENTER)
        UI.TextMidFit(s, right, f13, w - S(18), cy, w / 2 - S(18) - tw / 2 - S(16), C.Text2, TEXT_ALIGN_RIGHT)
    end

    return card
end

local function OngletJoueur(UI, zone, w, h)
    local liste = vgui.Create("LimuleUIScroll", zone)
    liste:SetPos(0, 0)
    liste:SetSize(w, h)

    ParCamp(UI, liste, function(parent, specId) CarteSpecialite(UI, parent, specId) end)
end

-------------------------------------------------------------------------------
-- ONGLET « ADMINISTRATION »
-------------------------------------------------------------------------------
-- Cet onglet n'apparaît que si le serveur a signalé le droit (LBDH_SPEC.IsAdmin,
-- reçu dans lbdh_spec_full). Ce n'est qu'un affichage : chaque action est
-- revérifiée côté serveur, un client modifié n'obtiendrait rien de plus.
-------------------------------------------------------------------------------

-- Doivent rester alignées sur les constantes de sv_admin.lua.
local ACT_ADDXP, ACT_REMOVEXP, ACT_SETLEVEL, ACT_RESET = 0, 1, 2, 3
local XP_MAX = 10000000   -- même plafond que le serveur

-- Données du joueur consulté : [specId] = { xp, level, playtime }
local adminTarget, adminData, adminLoaded = nil, {}, false
local adminRefresh                                  -- reconstruit le panneau de droite

net.Receive("lbdh_spec_admin_data", function()
    local target = net.ReadEntity()
    local loaded = net.ReadBool()
    local count  = net.ReadUInt(8)

    local data = {}
    for _ = 1, count do
        local specId = net.ReadString()
        data[specId] = {
            xp       = net.ReadUInt(32),
            level    = net.ReadUInt(16),
            playtime = net.ReadUInt(32),
        }
    end

    -- Réponse concernant un joueur qu'on ne regarde plus : on l'ignore.
    if adminTarget ~= target then return end

    adminData, adminLoaded = data, loaded
    if adminRefresh then adminRefresh() end
end)

local function QueryPlayer(ply)
    adminTarget, adminData, adminLoaded = ply, {}, false

    net.Start("lbdh_spec_admin_query")
        net.WriteEntity(ply)
    net.SendToServer()

    if adminRefresh then adminRefresh() end
end

local function SendAction(action, specId, amount)
    if not IsValid(adminTarget) then return end

    net.Start("lbdh_spec_admin_act")
        net.WriteEntity(adminTarget)
        net.WriteUInt(action, 2)
        net.WriteString(specId)
        net.WriteUInt(math.max(0, math.floor(amount or 0)), 32)
    net.SendToServer()
end

--- Demande un nombre entier entre `mini` et `maxi`, puis exécute `fn(n)`.
--- La fenêtre de la lib refuse elle-même une saisie qui n'est pas un nombre ou
--- qui sort des bornes ; le serveur les revérifie de toute façon.
local function DemanderNombre(UI, titre, defaut, mini, maxi, fn)
    UI.Prompt({
        title  = Tr(titre),
        text   = Tr("Entre un nombre :"),
        number = { min = mini, max = maxi, step = 1, decimals = 0, default = defaut },
        value  = defaut,
        cancel = "Annuler",
        onSubmit = function(n)
            n = tonumber(n)
            if n then fn(math.floor(n)) end
        end,
    })
end

local function LigneAdmin(UI, parent, specId)
    local S = UI.S
    local spec = LBDH_SPEC.Specialities[specId]

    local row = vgui.Create("Panel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, S(6), S(6))
    row:DockPadding(0, 0, S(10), 0)
    row:SetTall(S(54))

    local boutonsW = S(10)
    local function Bouton(label, onClick)
        local _, bw = BoutonLigne(UI, row, label, nil, onClick)
        boutonsW = boutonsW + bw
    end

    -- Rangés à droite : le dernier ajouté finit le plus à gauche.
    Bouton("Reset", function()
        local d = adminData[specId] or { level = 0 }

        -- La phrase d'origine, traduite d'un bloc puis coupée : titre, détail.
        local phrase = Tr(string.format("Réinitialiser %s de %s ?\nNiveau %d, XP et temps joué seront perdus.",
            spec.name, IsValid(adminTarget) and adminTarget:Nick() or "?", d.level))
        local titre, detail = string.match(phrase, "^(.-)\n(.*)$")

        UI.Confirm({
            kind    = "danger",
            title   = titre or phrase,
            text    = detail,
            confirm = "Réinitialiser",
            cancel  = "Annuler",
            guard   = false,   -- une seule confirmation, comme avant
            onConfirm = function() SendAction(ACT_RESET, specId, 0) end,
        })
    end)

    Bouton("Niveau", function()
        local d = adminData[specId] or { level = 0 }
        DemanderNombre(UI, "Définir le niveau — " .. spec.name, d.level, 0, cfg.MaxLevel, function(n)
            SendAction(ACT_SETLEVEL, specId, n)
        end)
    end)

    Bouton("− XP", function()
        DemanderNombre(UI, "Retirer de l'XP — " .. spec.name, 100, 1, XP_MAX, function(n)
            if n > 0 then SendAction(ACT_REMOVEXP, specId, n) end
        end)
    end)

    Bouton("+ XP", function()
        DemanderNombre(UI, "Ajouter de l'XP — " .. spec.name, 100, 1, XP_MAX, function(n)
            if n > 0 then SendAction(ACT_ADDXP, specId, n) end
        end)
    end)

    row.Paint = function(s, rw, rh)
        local C = UI.Colors
        local d = adminData[specId] or { xp = 0, level = 0, playtime = 0 }
        local dispo = rw - S(18) - boutonsW - S(8)

        Fond(UI, 0, 0, rw, rh, S(8))
        Lisere(UI, rh, spec.color)

        UI.TextMidFit(s, spec.name, UI.Font(14, 700), S(18), S(18), dispo, C.Text)
        UI.TextMidFit(s,
            string.format("Niveau %d  ·  %d/%d XP  ·  %s",
                d.level, d.xp, LBDH_SPEC.XPToNext(d.level), LBDH_SPEC.FormatTime(d.playtime)),
            UI.Font(13, 500), S(18), S(37), dispo, C.Text2)
    end

    return row
end

local function OngletAdmin(UI, zone, w, h)
    local S = UI.S
    local gaucheW = S(230)
    local dx = gaucheW + S(14)
    local dw = w - dx

    adminTarget, adminData, adminLoaded = nil, {}, false

    zone.Paint = function(s)
        local C = UI.Colors
        local f13 = UI.Font(13, 500)

        UI.TextMid("Joueurs connectés", UI.Font(13, 600), S(2), S(11), C.Text3)

        -- filet entre les deux colonnes
        surface.SetDrawColor(C.Line)
        surface.DrawRect(gaucheW + S(6), 0, 1, h)

        if not IsValid(adminTarget) then
            UI.DrawIcon("users", dx + dw / 2, h / 2 - S(18), 18, C.Text3)
            UI.TextMid("Sélectionne un joueur à gauche.", f13, dx + dw / 2, h / 2 + S(8), C.Text3, TEXT_ALIGN_CENTER)
            return
        end

        local tw = UI.TextMidFit(s, adminTarget:Nick() .. "  ·  " .. tostring(adminTarget:SteamID64() or "bot"),
            UI.Font(14, 600), dx, S(11), dw - S(260), C.Text)

        if not adminLoaded then
            UI.TextMid("   (données en cours de chargement…)", f13, dx + tw, S(11), C.Text3)
        end
    end

    -- Colonne gauche : joueurs connectés
    local joueurs = vgui.Create("LimuleUIScroll", zone)
    joueurs:SetPos(0, S(28))
    joueurs:SetSize(gaucheW, h - S(28))

    -- Colonne droite : spécialités du joueur sélectionné
    local lignes = vgui.Create("LimuleUIScroll", zone)
    lignes:SetPos(dx, S(28))
    lignes:SetSize(dw, h - S(28))

    adminRefresh = function()
        if not IsValid(lignes) then return end

        lignes:Clear()
        if not IsValid(adminTarget) then return end

        for _, specId in ipairs(LBDH_SPEC.SortedIDs) do
            LigneAdmin(UI, lignes, specId)
        end
    end

    local function Rebuild()
        joueurs:Clear()
        joueurs.shown = player.GetCount()

        for _, ply in ipairs(player.GetAll()) do
            local b = vgui.Create("DButton", joueurs)
            b:SetText("")
            b:Dock(TOP)
            b:DockMargin(0, 0, S(6), S(4))
            b:SetTall(S(32))

            b.Paint = function(s, bw, bh)
                if not IsValid(ply) then return true end

                local C = UI.Colors
                local selected = adminTarget == ply
                local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)

                if selected then
                    UI.RoundRect(0, 0, bw, bh, S(6), UI.Mix(C.Surface2, C.Accent, 0.16))
                else
                    UI.RoundRect(0, 0, bw, bh, S(6), C.Surface2)
                    if hov > 0 then UI.RoundRect(0, 0, bw, bh, S(6), UI.Alpha(C.Surface3, 255 * hov)) end
                end

                UI.TextMidFit(s, ply:Nick(), UI.Font(13, selected and 600 or 500), S(10), bh / 2, bw - S(20),
                    selected and C.Text or C.Text2)

                return true
            end

            b.DoClick = function()
                if not IsValid(ply) then return end
                UI.Sound("pick")
                QueryPlayer(ply)
            end
        end
    end

    Rebuild()

    -- Un joueur peut se connecter ou partir pendant que le menu est ouvert.
    -- On compare au nombre réellement affiché, pas au nombre d'enfants de la
    -- liste (qui compte aussi sa toile et sa barre).
    joueurs.Think = function(self)
        if (self.nextCheck or 0) > CurTime() then return end
        self.nextCheck = CurTime() + 2

        if self.shown ~= player.GetCount() then Rebuild() end
    end
end

-------------------------------------------------------------------------------
-- ONGLET « PROGRESSION »
-------------------------------------------------------------------------------
-- Règle la courbe d'XP pour TOUTES les spécialités : XP = pente × niveau + base.
--
-- On expose les deux paramètres plutôt qu'un simple curseur de vitesse, parce
-- qu'ils contrôlent des choses différentes :
--   base  = coût du 1er niveau      -> le rythme du DÉBUT
--   pente = surcoût de chaque niveau -> à quel point la fin devient longue
-- Un multiplicateur unique étirerait tout uniformément, sans permettre
-- d'allonger un palier tout en raccourcissant un autre.
--
-- Les niveaux des paliers (15/45/75) viennent de jobs.lua et ne se règlent pas
-- ici : on règle le TEMPS pour les atteindre.
-------------------------------------------------------------------------------

local PRESETS = {
    { name = "Rapide",     base = 30, perLevel = 5 },
    { name = "Normal",     base = 45, perLevel = 10 },
    { name = "Long",       base = 60, perLevel = 15 },
    { name = "Très long",  base = 90, perLevel = 25 },
}

local INTRO_PROGRESSION = "Règle la durée de progression de toutes les spécialités. " ..
    "Le changement est immédiat et rétroactif : l'XP et les niveaux déjà acquis sont conservés, " ..
    "seul le coût des niveaux change."

local ATTENTE_SERVEUR = 3   -- secondes sans réponse avant de rendre la main

local function OngletProgression(UI, zone, w)
    local S = UI.S
    local T = LBDH_SPEC.Tuning
    local f13 = UI.Font(13, 500)

    -- Copie de travail : rien n'est appliqué tant qu'on n'a pas cliqué.
    local draft = { base = T.base, perLevel = T.perLevel }

    -- On n'affiche que les paliers réellement utilisés par les jobs, puis le maximum.
    local montres = {}
    for _, lvl in ipairs(LBDH_SPEC.GetTierLevels()) do montres[#montres + 1] = lvl end
    montres[#montres + 1] = cfg.MaxLevel

    -- Heures par niveau montré, recalculées seulement quand le brouillon change.
    local heures, heuresDe = {}, ""
    local function Heures()
        local cle = draft.base .. "/" .. draft.perLevel
        if cle ~= heuresDe then
            heuresDe = cle
            for i, lvl in ipairs(montres) do heures[i] = LBDH_SPEC.HoursForLevel(lvl, draft) end
        end
        return heures
    end

    local y = HauteurParagraphe(UI, INTRO_PROGRESSION, f13, w, S(18)) + S(12)
    local apercuY, apercuH = y, S(112)
    y = y + apercuH + S(18)

    -- ---------------------------------------------------------------- curseurs
    local libelleW = S(240)
    local curseurs = {}

    local function Curseur(label, field, help)
        local limits = cfg.TuningLimits[field]

        local s = vgui.Create("LimuleUISlider", zone)
        s:SetMinMax(limits[1], limits[2])
        s:SetDecimals(0)
        s:SetValue(draft[field])
        s:SetPos(libelleW, y)
        s:SetSize(w - libelleW, S(34))
        s.OnChange = function(_, v) draft[field] = math.floor(v) end

        curseurs[#curseurs + 1] = { y = y, label = label, help = help }
        y = y + S(34) + S(22) + S(14)

        return s
    end

    local sBase = Curseur("Coût du premier niveau", "base",
        "Plus c'est haut, plus les premiers niveaux sont lents.")

    local sSlope = Curseur("Surcoût par niveau", "perLevel",
        "Plus c'est haut, plus les derniers niveaux deviennent longs. À 0, tous les niveaux coûtent pareil.")

    -- --------------------------------------------------------------- préréglages
    local px = 0
    for _, p in ipairs(PRESETS) do
        local b = vgui.Create("LimuleUIButton", zone)
        b:SetVariant("secondary")
        b:SetLabel(Tr(p.name) .. "  ·  " .. string.format("%.0fh", LBDH_SPEC.HoursForLevel(75, p)))
        b:SetPos(px, y)
        b:SetSize(S(150), S(34))
        b.DoClick = function()
            draft.base, draft.perLevel = p.base, p.perLevel
            sBase:SetValue(p.base)
            sSlope:SetValue(p.perLevel)
        end

        px = px + S(150) + S(8)
    end
    y = y + S(34) + S(16)

    -- ------------------------------------------------------------------ action
    local appH = S(38)
    local appliquer = vgui.Create("LimuleUIButton", zone)
    appliquer:SetVariant("primary")
    appliquer:SetIcon("check")
    appliquer:SetPos(0, y)

    local attente, etat

    appliquer.DoClick = function()
        if attente or (draft.base == T.base and draft.perLevel == T.perLevel) then return end

        local base, perLevel = draft.base, draft.perLevel
        local lignes = {}
        for _, lvl in ipairs({ 15, 45, 75 }) do
            lignes[#lignes + 1] = Tr(string.format("Niveau %d : %.0f h  (actuellement %.0f h)",
                lvl, LBDH_SPEC.HoursForLevel(lvl, draft), LBDH_SPEC.HoursForLevel(lvl)))
        end

        UI.Confirm({
            kind    = "warn",
            title   = Tr("Appliquer cette progression à toutes les spécialités ?"),
            text    = table.concat(lignes, "\n"),
            note    = Tr("Les niveaux et l'XP déjà acquis sont conservés."),
            confirm = "Appliquer",
            cancel  = "Annuler",
            guard   = false,
            onConfirm = function()
                net.Start("lbdh_spec_tuning_set")
                    net.WriteUInt(base, 16)
                    net.WriteUInt(perLevel, 16)
                net.SendToServer()

                -- Le serveur renvoie le réglage à tous : le bouton attend son retour.
                attente = RealTime() + ATTENTE_SERVEUR
            end,
        })
    end

    -- État du bouton : rien à appliquer, à appliquer, envoi en cours.
    zone.Think = function()
        local dirty = draft.base ~= T.base or draft.perLevel ~= T.perLevel
        if attente and (not dirty or RealTime() > attente) then attente = nil end

        local e = attente and "envoi" or (dirty and "oui" or "non")
        if e == etat then return end
        etat = e

        appliquer:SetLabel(dirty and "Appliquer à tout le serveur" or "Aucun changement à appliquer")
        appliquer:SetBusy(e == "envoi", "Envoi…")
        appliquer:SetEnabled(e == "oui")
        appliquer:SetSize(w, appH)   -- SetLabel et SetBusy remettent le bouton à la largeur de son libellé
    end

    zone.Paint = function()
        local C = UI.Colors

        Paragraphe(UI, INTRO_PROGRESSION, f13, 0, 0, C.Text2, w, S(18))

        -- Aperçu : temps de jeu pour atteindre chaque palier avec le brouillon
        Fond(UI, 0, apercuY, w, apercuH, S(10))
        UI.TextMid("Aperçu — temps de jeu dans une spécialité", f13, S(16), apercuY + S(20), C.Text3)
        UI.TextMid(string.format("Actuellement en vigueur : base %d · pente %d", T.base, T.perLevel),
            f13, w - S(16), apercuY + S(20), C.Text3, TEXT_ALIGN_RIGHT)

        local h = Heures()
        local colW = (w - S(32)) / math.max(#montres, 1)

        for i, lvl in ipairs(montres) do
            local x = S(16) + math.floor((i - 1) * colW)
            local isMax = (lvl == cfg.MaxLevel)

            UI.TextMid("Niveau " .. lvl .. (isMax and " (max)" or ""), f13, x, apercuY + S(52),
                isMax and C.Text3 or C.Text2)
            UI.TextMid(string.format("%.0f h", h[i]), UI.Font(24, 700), x, apercuY + S(82),
                isMax and C.Text3 or C.Ok)
        end

        for _, c in ipairs(curseurs) do
            UI.TextMid(c.label, UI.Font(14, 600), 0, c.y + S(17), C.Text)
            UI.TextMid(c.help, f13, 0, c.y + S(34) + S(10), C.Text3)
        end
    end
end

-------------------------------------------------------------------------------
-- ONGLET « LIMITES »
-------------------------------------------------------------------------------
-- Nombre de joueurs simultanés par spécialité, TOUS PALIERS CONFONDUS.
--
-- Chaque specialityGroup étant propre à un camp (us_recon vs all_aufklarung),
-- la limite est mécaniquement « par faction » : 2 sur Recon = 2 Recon US, et
-- l'Aufklärung allemande a son propre compteur.
--
-- La valeur par défaut vient du `max` du job de palier 0 dans jobs.lua. Tant
-- qu'on n'a rien forcé ici, modifier jobs.lua reste pris en compte.
-------------------------------------------------------------------------------

local INTRO_LIMITES = "Nombre de joueurs simultanés par spécialité, tous paliers confondus. " ..
    "Chaque spécialité étant propre à un camp, la limite est de fait par faction. " ..
    "« Défaut » revient à la valeur déclarée dans jobs.lua."

local function LigneLimite(UI, parent, specId)
    local S = UI.S
    local spec = LBDH_SPEC.Specialities[specId]

    local row = vgui.Create("Panel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, S(6), S(6))
    row:DockPadding(0, 0, S(10), 0)
    row:SetTall(S(54))

    local function Send(useDefault, value)
        net.Start("lbdh_spec_limits_set")
            net.WriteString(specId)
            net.WriteBool(useDefault)
            net.WriteUInt(math.Clamp(math.floor(value or 0), 0, 255), 8)
        net.SendToServer()
    end

    local boutonsW = S(10)
    local function Bouton(label, icone, onClick)
        local _, bw = BoutonLigne(UI, row, label, icone, onClick)
        boutonsW = boutonsW + bw
    end

    -- Rangés à droite : le dernier ajouté finit le plus à gauche.
    Bouton("Défaut", nil, function()
        Send(true, 0)
    end)

    Bouton("Illimitée", nil, function()
        Send(false, 0)
    end)

    Bouton("", "plus", function()
        Send(false, math.min(LBDH_SPEC.GetCap(specId) + 1, 64))
    end)

    Bouton("", "minus", function()
        local cap = LBDH_SPEC.GetCap(specId)
        if cap <= 0 then return end   -- déjà illimitée : rien à décrémenter
        Send(false, cap - 1)
    end)

    row.Paint = function(s, rw, rh)
        local C        = UI.Colors
        local cap      = LBDH_SPEC.GetCap(specId)
        local override = LBDH_SPEC.Limits[specId] ~= nil

        Fond(UI, 0, 0, rw, rh, S(8))
        Lisere(UI, rh, spec.color)

        -- Occupation en direct : combien de joueurs sont dedans maintenant.
        local used = 0
        for _, p in ipairs(player.GetAll()) do
            if LBDH_SPEC.TeamMap[p:Team()] == specId then used = used + 1 end
        end

        local ox = rw - boutonsW - S(14)
        local col = (cap > 0 and used >= cap) and C.Bad or C.Text
        local occW
        if cap == 0 then
            -- pas de signe « infini » dans la police : l'icône de la lib
            UI.DrawIcon("infinity", ox - S(9), rh / 2, 18, col)
            occW = S(18) + S(6) + UI.TextMid(used .. " /", UI.Font(20, 700), ox - S(18) - S(6), rh / 2, col, TEXT_ALIGN_RIGHT)
        else
            occW = UI.TextMid(used .. " / " .. cap, UI.Font(20, 700), ox, rh / 2, col, TEXT_ALIGN_RIGHT)
        end

        local dispo = ox - occW - S(16) - S(18)
        UI.TextMidFit(s, spec.name, UI.Font(14, 700), S(18), S(18), dispo, C.Text)

        local sub = (cap == 0 and "Illimitée" or (cap .. " place" .. (cap > 1 and "s" or "") .. " simultanée" .. (cap > 1 and "s" or "")))
            .. "  ·  " .. #spec.tiers .. " palier" .. (#spec.tiers > 1 and "s" or "")
            .. (override and ("  ·  forcé (défaut : " .. spec.capDefault .. ")") or "  ·  défaut jobs.lua")

        UI.TextMidFit(s, sub, UI.Font(13, 500), S(18), S(37), dispo, override and C.Warn or C.Text2)
    end

    return row
end

local function OngletLimites(UI, zone, w, h)
    local S = UI.S
    local f13 = UI.Font(13, 500)
    local introH = HauteurParagraphe(UI, INTRO_LIMITES, f13, w, S(18)) + S(12)

    zone.Paint = function()
        Paragraphe(UI, INTRO_LIMITES, f13, 0, 0, UI.Colors.Text2, w, S(18))
    end

    local liste = vgui.Create("LimuleUIScroll", zone)
    liste:SetPos(0, introH)
    liste:SetSize(w, h - introH)

    ParCamp(UI, liste, function(parent, specId) LigneLimite(UI, parent, specId) end)
end

-------------------------------------------------------------------------------
-- FENÊTRE
-------------------------------------------------------------------------------

local ONGLETS = {
    player = { label = "Mes spécialités", icone = "medal-military",  construire = OngletJoueur },
    admin  = { label = "Administration",  icone = "users",           construire = OngletAdmin },
    limits = { label = "Limites",         icone = "gauge",           construire = OngletLimites },
    tuning = { label = "Progression",     icone = "chart-line-up",   construire = OngletProgression },
}

local CROCHET = "LBDH_SPEC_Menu"

--- Sans LimuleLib v3 : les niveaux du joueur dans le chat.
local function SansLib()
    local tag, gris = Color(210, 160, 50), Color(200, 200, 205)

    chat.AddText(tag, "[Spécialités] ", color_white, "Le menu demande LimuleLib v3. Tes niveaux :")

    for _, specId in ipairs(LBDH_SPEC.SortedIDs) do
        local spec = LBDH_SPEC.Specialities[specId]
        local d = LBDH_SPEC.GetClientData(specId)

        chat.AddText(color_white, spec.name, gris, string.format(" : niveau %d, %d / %d XP, %s",
            d.level, d.xp, LBDH_SPEC.XPToNext(d.level), LBDH_SPEC.FormatTime(d.playtime)))
    end
end

--- Ouvre le menu. `onglet` : onglet à montrer d'abord ("player" par défaut).
function LBDH_SPEC.OpenMenu(onglet)
    LBDH_SPEC.EnsureBuilt()

    if IsValid(LBDH_SPEC.Menu) then LBDH_SPEC.Menu:Remove() end

    if #LBDH_SPEC.SortedIDs == 0 then
        LBDH_SPEC.Notifier("Aucune spécialité n'est configurée sur ce serveur.", "WARN", 6)
        return
    end

    local UI = UIv3()
    if not UI then
        SansLib()
        return
    end

    local S = UI.S

    -- Deux droits distincts : l'administration (permission SAM) et le réglage de
    -- la progression (liste nominative). L'un n'implique pas l'autre, la barre
    -- d'onglets s'adapte donc aux droits réellement accordés.
    local isAdmin  = LBDH_SPEC.IsAdmin == true
    local isTuning = LBDH_SPEC.IsTuning == true
    local hasTabs  = isAdmin or isTuning

    local pad = S(20)
    local W = math.min(S(hasTabs and 1000 or 960), ScrW() - S(40))
    local H = math.min(S(700), ScrH() - S(40))
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)

    local ongletY, ongletH = by + S(78), S(34)
    local zoneY = hasTabs and (ongletY + ongletH + S(14)) or (by + S(80))
    local zoneW, zoneH = W - 2 * pad, by + H - pad - zoneY

    local actif
    local boutons = {}   -- [id] = bouton d'onglet

    -- plein écran : le voile couvre le jeu, la boîte est centrée dedans
    local fr = vgui.Create("EditablePanel")
    LBDH_SPEC.Menu = fr
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.16, 0)

    local function Fermer()
        if not IsValid(fr) or fr.ferme then return end
        fr.ferme = true
        UI.Sound("close")
        fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
    end
    fr.Fermer = Fermer

    fr.Paint = function(_, w, h)
        local C = UI.Colors

        -- voile : la couleur du thème, à l'opacité des autres menus LBDH
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        -- en-tête : icône dans un rond, titre, aide
        local r = S(18)
        UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("medal-military", bx + pad + r, by + pad + r, 18, C.Accent)

        local tx = bx + pad + r * 2 + S(12)
        UI.TextMid("Maîtrise des spécialités", UI.Font(20, 700), tx, by + pad + S(8), C.Text)
        UI.TextMid("Chaque spécialité progresse indépendamment, avec le temps passé dans ses jobs.",
            UI.Font(13, 500), tx, by + pad + S(29), C.Text2)

        -- onglets : filet sous la barre, trait d'accent sous l'onglet ouvert
        if hasTabs then
            local ly = ongletY + ongletH + S(5)
            surface.SetDrawColor(C.Line)
            surface.DrawRect(bx + pad, ly, W - 2 * pad, 1)

            local b = boutons[actif]
            if IsValid(b) then
                local x = b:GetPos()
                UI.RoundRect(x + S(10), ly - 1, b:GetWide() - S(20), S(2), 1, C.Accent)
            end
        end
    end
    -- un clic sur le voile ne fait rien : la fenêtre se ferme par sa croix ou par Échap

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetTip("Fermer")
    croix:SetPos(bx + W - pad - croix:GetWide(), by + pad + S(4))
    croix.DoClick = Fermer

    -- Contenu de l'onglet ouvert : vidé et reconstruit à chaque changement.
    local zone = vgui.Create("Panel", fr)
    zone:SetPos(bx + pad, zoneY)
    zone:SetSize(zoneW, zoneH)
    fr.zone = zone

    local function Choisir(id)
        if not ONGLETS[id] or (id ~= "player" and not boutons[id]) then id = "player" end
        actif = id
        fr.onglet = id

        zone:Clear()
        zone.Paint, zone.Think = nil, nil
        adminRefresh = nil

        for autre, b in pairs(boutons) do
            b:SetVariant(autre == id and "secondary" or "ghost")
        end

        ONGLETS[id].construire(UI, zone, zoneW, zoneH)
    end
    fr.Choisir = Choisir

    if hasTabs then
        local x = bx + pad

        local function Onglet(id)
            local o = ONGLETS[id]

            local b = vgui.Create("LimuleUIButton", fr)
            b:SetVariant("ghost")
            b:SetIcon(o.icone)
            b:SetLabel(o.label)
            b:SetPos(x, ongletY)
            b:SetTall(ongletH)
            b.noClickSound = true
            b.DoClick = function()
                if actif == id then return end
                UI.Sound("tab")
                Choisir(id)
            end

            boutons[id] = b
            x = x + b:GetWide() + S(6)
        end

        Onglet("player")

        if isAdmin then
            Onglet("admin")
            Onglet("limits")
        end

        if isTuning then
            Onglet("tuning")
        end
    end

    Choisir(onglet or "player")

    -- Échap : le menu du jeu ne s'ouvre pas, la fenêtre se ferme. Si une question de la lib est ouverte
    -- (UI.Prompt, UI.Confirm), c'est elle qui se ferme d'abord : son propre crochet s'en charge. Pendant le
    -- fondu de fermeture, Échap reste retenu. Le crochet est retiré avec la fenêtre.
    hook.Add("OnPauseMenuShow", CROCHET, function()
        if not IsValid(fr) then return end
        if IsValid(UI.Dialog) then return end
        Fermer()
        return false
    end)

    fr.OnRemove = function()
        -- une fenêtre remplacée par une autre (réouverture) laisse le crochet à la nouvelle
        if LBDH_SPEC.Menu ~= fr then return end
        LBDH_SPEC.Menu = nil
        adminRefresh = nil
        hook.Remove("OnPauseMenuShow", CROCHET)
    end

    UI.Sound("open")
    return fr
end

-- L'échelle de l'interface change : la fenêtre se refait à la bonne taille, sur le même onglet.
hook.Add("Limule.UI.ScaleChanged", "LBDH_SPEC_Menu", function()
    local fr = LBDH_SPEC.Menu
    if not IsValid(fr) or fr.ferme then return end

    timer.Simple(0, function()
        if IsValid(LBDH_SPEC.Menu) then LBDH_SPEC.OpenMenu(LBDH_SPEC.Menu.onglet) end
    end)
end)

-------------------------------------------------------------------------------
-- OUVERTURE
-------------------------------------------------------------------------------
-- Le serveur renvoie les données à jour puis demande l'ouverture (voir
-- lbdh_spec_full dans cl_hud.lua) : le menu n'affiche jamais de valeurs
-- périmées.
-------------------------------------------------------------------------------

-- Les commandes chat (!specialites, /specialites...) sont interceptées côté
-- serveur par sv_save.lua, qui répond directement par un lbdh_spec_full avec
-- openMenu = true. Rien à faire ici : intercepter aussi le chat côté client
-- provoquerait une double ouverture.
local function RequestMenu()
    net.Start("lbdh_spec_request")
    net.SendToServer()
end

concommand.Add("lbdh_specialites", RequestMenu)


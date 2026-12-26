-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/70_jobs.lua
--[[ Écran des postes (maquette V3 du 11/11, retenue) : à gauche le régiment et sa liste, au centre le personnage du
     poste (LimuleUIScene, arme de base en main en pose de sécurité), à droite sa fiche.

       Régiment : choix segmenté Grades | Spécialités | Escouade (seulement les groupes qui existent).
         Grades       hommes du rang, sous-officiers, officiers (rôles en ligne compris), puis les autres postes
         Spécialités  un bloc par spécialité : en-tête dans le style des titres de groupe (niveau en barre fine),
                      paliers dessous ; un seul ouvert
         Escouade     les rôles d'escouade, en consultation : ils se prennent par le menu d'escouade (F2, ww2_squads)
       Civil : les métiers, puis un bloc dépliant par groupe (le Clergé). Staff, Événement : une liste.

     Lignes « pattes d'épaule, sans boîtes » (piste A du 29/11, client/68_job_rows.lua) : posées sur la photo, séparées
     par un filet, l'insigne du poste en grand à gauche ; titres de groupe en petites capitales de l'accent. Les en-têtes
     des spécialités sont de la même famille (05/12) ; seul l'en-tête du groupe civil (le Clergé) garde un fond « verre ».
     Ligne choisie : filet et dégradé de l'accent, qui glissent d'une ligne à l'autre (F4.SelectRow).
     À droite d'une ligne : « Actuel », « Complet », un cadenas (« Niveau requis : N », « Spé requise : N » en
     info-bulle) ou l'effectif. Le serveur reste seul juge : le menu ne fait que dire ce qu'il sait. ]]--

local F4 = LBDH.F4
local UI = Limule.UI
local S = function(v) return UI.S(v) end

local LIST_X, LIST_W, HEAD_Y, HEAD_H = 48, 420, 36, 64
local RES = 96
-- Cadrage du personnage de la fiche : marge autour de sa hauteur (1 = pile la hauteur du modèle), et de combien
-- (unités du modèle) le point visé monte au-dessus de son milieu : plus c'est grand, plus il descend à l'écran.
local CHAR_PADDING, CHAR_LIFT = 1.05, 2
-- Prise de poste : l'arrière-plan s'assombrit (et se floute) pendant l'appui long sur « Prendre ce poste » et
-- s'éclaircit en HOLD_RELEASE si on relâche trop tôt. Poste pris : le texte reste TAKE_HOLD secondes (entrée
-- comprise) et s'efface en TAKE_OUT ; le menu se ferme sous le voile, qui s'efface en dernier sur le jeu (TAKE_LIGHT).
-- TAKE_BLUR : flou de l'arrière-plan (si le flou d'arrière-plan est activé).
local TAKE_HOLD, TAKE_OUT, TAKE_LIGHT, TAKE_BLUR, HOLD_RELEASE = 1.0, 0.4, 0.6, 7, 0.25
-- Opacité du voile noir (sur 255), avec et sans flou.
local TAKE_DARK, TAKE_DARK_NOBLUR = 220, 235
local SHEET_W, SHEET_W_LITE, SHEET_R = 600, 500, 56

local TIER_LABEL = {
    [F4.Tiers.ENLISTED] = "Hommes du rang",
    [F4.Tiers.NCO] = "Sous-officiers",
    [F4.Tiers.OFFICER] = "Officiers",
}

local MODE_TITLE = { civil = "Métiers civils", event = "Événement", staff = "Postes staff" }
local MODE_ICON = { civil = "user", event = "calendar-star", staff = "shield-star" }

-- Icône d'une spécialité sans image, d'après son identifiant.
local SPEC_ICONS = {
    { "medic", "first-aid-kit" }, { "sante", "first-aid-kit" }, { "sanit", "first-aid-kit" },
    { "engineer", "wrench" }, { "genie", "wrench" }, { "pionn", "wrench" },
    { "recon", "binoculars" }, { "artil", "target" }, { "flame", "fire" }, { "flamm", "fire" },
    { "sniper", "crosshair" }, { "radio", "radio" }, { "tank", "tire" }, { "panzer", "tire" },
}
local function specIcon(id)
    local folded = F4.Fold(tostring(id or ""))
    for _, e in ipairs(SPEC_ICONS) do
        if string.find(folded, e[1], 1, true) then return e[2] end
    end
    return "star"
end

-- Image d'un poste (insigne de grade, icône de spécialité) et ses proportions, ou nil.
local function jobImage(path)
    local mat = F4.IconMaterial(path)
    if not mat then return nil end
    local w, h = mat:Width(), mat:Height()
    return mat, (w and h and h > 0) and (w / h) or 1
end

-- size : hauteur imposée de l'image (icônes rondes des spécialités et des rôles d'escouade, ROUND_ICON).
local function setRowIcon(row, path, icon, size)
    local mat, ratio = jobImage(path)
    if mat then row:SetImage(mat, ratio, true, size) else row:SetIcon(icon or "user") end
end

-- Icônes rondes (disque noir, dessin blanc) des paliers de spécialité et des rôles d'escouade, dans la zone d'insigne
-- des grades : un peu plus hautes que l'insigne carré (36 px), car l'image garde une marge transparente.
local ROUND_ICON = 40

local thousands = F4.Thousands

local function isMine(entry)
    local ply = LocalPlayer()
    return IsValid(ply) and ply:Team() == entry.teamID
end

local function isFull(entry)
    local max = tonumber(entry.job.max) or 0
    return max > 0 and (entry.playerCount or 0) >= max and not isMine(entry)
end

local function countText(entry)
    local max = tonumber(entry.job.max) or 0
    return (entry.playerCount or 0) .. " / " .. (max > 0 and max or "∞")
end

-- Ce que dit le bouton principal et la ligne : nil = libre.
local function lockReason(entry)
    if isMine(entry) then return nil end
    -- Poste d'escouade : donné par le chef dans le menu d'escouade (ww2_squads), plus par le F4 (05/12).
    if F4.IsSquadOnlyJob(entry.job, entry.teamID) then return F4.SQUAD_ONLY_LABEL end
    local ok, why = F4.GetJobAvailability(entry.job)
    if not ok then return why or "Poste indisponible" end
    if isFull(entry) then return "Complet" end
    return nil
end

-- Groupe du poste, en pastille dans la fiche.
local function groupName(entry, mode)
    local job = entry.job
    if job.specialityGroup then return F4.SpecialityTitle(tostring(job.specialityGroup), job.specialityTitle or entry.name) end
    if job.squadSpeciality and not job.f4InlineRole then return "Escouade" end
    if entry.tier and TIER_LABEL[entry.tier] then return TIER_LABEL[entry.tier] end
    if mode == "civil" then
        -- Groupe du menu (Clergé), sinon la catégorie DarkRP quand elle dit quelque chose (FFI, Job Perso).
        local info = F4.GetCivilGroupInfo(job.category)
        if info and info.title then return info.title end
        if job.category == "Citizens" or job.category == "Au spawn" or not isstring(job.category) then return "Civil" end
        return job.category
    end
    if mode == "staff" then return "Staff" end
    if mode == "event" then return "Événement" end
    return nil
end

-- Règlement d'une spécialité (lbdh_specialites).
local function rulesOf(entry)
    if not entry or not LBDH_SPEC then return nil end
    if isfunction(LBDH_SPEC.GetReglementForJob) then return LBDH_SPEC.GetReglementForJob(entry.job) end
    if isfunction(LBDH_SPEC.GetReglement) and entry.job.specialityGroup then return LBDH_SPEC.GetReglement(entry.job.specialityGroup) end
    return nil
end

function F4.ShowRules(entry)
    local data = rulesOf(entry)
    if not istable(data) then return end
    F4.PlayClick()
    UI.OpenDialog({
        title = "Règlement · " .. tostring(data.title or entry.name),
        desc = (data.ref and data.ref ~= "") and tostring(data.ref) or nil,
        width = 720,
        build = function(body)
            for _, block in ipairs(data.blocks or {}) do
                local bullet = block.bullet == true
                local t = vgui.Create("LimuleUIText", body)
                t:Dock(TOP)
                t:DockMargin(bullet and S(18) or 0, 0, S(8), bullet and S(6) or S(12))
                t:SetFontSpec(14, 500)
                if bullet then t:SetColor(UI.Colors.Text2) end
                t:SetText((bullet and "•  " or "") .. tostring(block.text or ""))
            end
        end,
    })
end

-- === Fiche ==========================================================================================================

local function sectionLabel(parent, text, top)
    local l = vgui.Create("Panel", parent)
    l:Dock(TOP)
    l:DockMargin(0, top or 0, 0, 0)
    l:SetTall(S(26))
    l:SetMouseInputEnabled(false)
    -- Text2 : lisible sur la photo, que les blocs en verre laissent passer.
    l.Paint = function() draw.SimpleText(text, F4.Font(13, 600), 0, 0, UI.Colors.Text2) end
    return l
end

--[[ Construit la fiche d'un poste dans sheet (panneau vide, largeur fixée). Renvoie { lite = bool }. Les blocs
     sont empilés dans sheet.body (défile si la fiche dépasse), les boutons dans sheet.actions. ]]--
local function buildSheet(screen, sheet, entry)
    local C = UI.Colors
    local job = entry.job
    local kit = F4.GetKit(entry.teamID, job)
    local spec = job.specialityGroup and F4.GetSpecialityInfo(job) or nil
    local weaponNames = (not kit and F4.Config.ShowWeapons) and F4.GetWeaponNames(job) or {}
    -- Fiche compacte : ni kit ni spécialité (la liste d'armes du job, au plus).
    local lite = not kit and not spec
    sheet.lite = lite

    local body = vgui.Create("LimuleUIScroll", sheet)
    body:Dock(TOP)
    sheet.body = body
    local canvas = body:GetCanvas()
    sheet.blocks = {}
    local function block(p) sheet.blocks[#sheet.blocks + 1] = p return p end

    -- Titre, groupe en pastille, régiment.
    local regInfo = job.regiment and F4.GetRegimentInfo(job.regiment)
    local regLine
    if job.regiment then
        regLine = F4.RegimentDisplayName(job.regiment) .. ((regInfo and regInfo.corps) and (" · " .. regInfo.corps) or "")
    end
    local group = groupName(entry, screen.mode)
    local head = block(vgui.Create("Panel", canvas))
    head:Dock(TOP)
    head:SetMouseInputEnabled(false)
    local titleFont = F4.Font(lite and 42 or 52, 800)
    head.PerformLayout = function(s, w)
        s.lines = UI.Wrap(entry.name, titleFont, w)
        s.lh = math.Round(UI.LineH(titleFont) * 1.05)
        local h = #s.lines * s.lh + S(10) + S(20)
        if s:GetTall() ~= h then s:SetTall(h) UI.Bubble(s) end
    end
    head.Paint = function(s, w, h)
        for i, line in ipairs(s.lines or {}) do draw.SimpleText(line, titleFont, 0, (i - 1) * s.lh, C.Text) end
        local y = h - S(10)
        local x = 0
        if group then x = UI.DrawPill(group, 0, y, C.AccentText, false, C.Bg) + S(10) end
        if regLine then UI.TextMid(regLine, F4.Font(13, 500), x, y, C.Text3) end
    end

    -- Description.
    if isstring(job.description) and job.description ~= "" then
        local desc = block(vgui.Create("LimuleUIText", canvas))
        desc:Dock(TOP)
        desc:DockMargin(0, S(16), 0, 0)
        desc:SetFontSpec(math.Round((lite and 15 or 16) * (tonumber(F4.Config.TextScale) or 1)), 500)
        desc:SetColor(C.Text2)
        desc:SetMaxLines(7)
        desc:SetText(string.Trim(job.description))
    end

    -- Kit : en-tête, puis par groupe une grille de vignettes (image de l'objet, nom, « Spé N », cadenas :
    -- client/25_kit_icons.lua). Sans kit, la liste d'armes du job en étiquettes.
    local groups = {}
    local general = F4.GetGeneralLevel()
    if kit then
        if #kit.pieces > 0 then groups[#groups + 1] = { "Pièces à construire", kit.pieces } end
        if #kit.armes > 0 then groups[#groups + 1] = { "Armes au choix", kit.armes } end
        if #kit.equipement > 0 then groups[#groups + 1] = { "Équipement", kit.equipement } end
    elseif #weaponNames > 0 then
        local list = {}
        for _, name in ipairs(weaponNames) do list[#list + 1] = { text = name } end
        groups[#groups + 1] = { "Armes", list, tags = true }
    end
    if #groups > 0 then
        local title = "Équipement"
        if kit then
            title = (kit.level > 0) and ("Kit du palier " .. kit.level .. ((kit.stage or "") ~= "" and (" · " .. kit.stage) or "")) or "Kit de base"
        end
        local hdr = block(UI.SectionHeader(canvas, title))
        hdr:DockMargin(0, S(lite and 24 or 30), 0, S(10))
        for i, g in ipairs(groups) do
            block(sectionLabel(canvas, g[1], i > 1 and S(14) or 0))
            if g.tags then
                local t = block(vgui.Create("LimuleUITags", canvas))
                t:Dock(TOP)
                t:SetLarge(true)
                t:SetTags(g[2])
            else
                block(F4.KitGrid(canvas, g[2], { general = general }))
            end
        end
    end

    -- Paliers suivants de la spécialité : ce que chacun AJOUTE (kit.paliers), en vignettes plus petites et atténuées.
    if kit and #kit.paliers > 0 then
        local hdr = block(UI.SectionHeader(canvas, "Paliers suivants"))
        hdr:DockMargin(0, S(26), 0, S(8))
        for i, p in ipairs(kit.paliers) do
            local label = "Niveau " .. p.level .. (((p.stage or "") ~= "") and (" · " .. p.stage) or "")
            block(sectionLabel(canvas, label, i > 1 and S(12) or 0))
            block(F4.KitGrid(canvas, p.items, { general = general, small = true, dim = true }))
        end
    end

    -- Niveau de spécialité : l'anneau de la page Santé.
    if spec then
        local tiers = {}
        for _, other in pairs(F4.GetJobs()) do
            if istable(other) and not other.f4Hidden and other.specialityGroup == job.specialityGroup and other.regiment == job.regiment then
                tiers[#tiers + 1] = other
            end
        end
        table.sort(tiers, function(a, b) return (tonumber(a.level) or 0) < (tonumber(b.level) or 0) end)
        local nextTier
        for _, other in ipairs(tiers) do
            if (tonumber(other.level) or 0) > spec.level then nextTier = other break end
        end
        local top = tiers[#tiers] and tonumber(tiers[#tiers].level) or 0
        local frac
        if (spec.needed or 0) > 0 then frac = math.Clamp(spec.xp / spec.needed, 0, 1)
        elseif top > 0 then frac = math.Clamp(spec.level / top, 0, 1)
        else frac = 1 end

        local ring = block(vgui.Create("LimuleUISurface", canvas))
        ring.Paint = F4.PaintGlassPanel
        ring:Dock(TOP)
        ring:DockMargin(0, S(#groups > 0 and 24 or 28), 0, 0)
        local row = vgui.Create("Panel", ring)
        row:Dock(TOP)
        row:SetTall(S(104))
        row:SetMouseInputEnabled(false)
        local t0 = RealTime()
        row.Paint = function(_, w, h)
            local r, th = S(36), S(8)
            local cx, cy = S(20) + r, h / 2
            local k = F4.Step(t0, F4.AnimTime(1.1), 0.3)
            local track = UI.Mix(C.Surface1, color_white, 0.07)
            UI.Ring(cx, cy, r, th, { { C.Accent, frac * k }, { track, 1 - frac * k } })
            UI.TextMid(tostring(spec.level), F4.Font(20, 800), cx, cy, C.Text, TEXT_ALIGN_CENTER)
            local x = cx + r + S(22)
            draw.SimpleText("Niveau de spécialité", F4.Font(15, 700), x, cy - S(24), C.Text)
            local line2 = (spec.needed or 0) > 0 and (thousands(spec.xp) .. " / " .. thousands(spec.needed) .. " XP") or ("Niveau " .. spec.level)
            draw.SimpleText(line2, F4.Font(13, 500), x, cy, C.Text2)
            local line3 = nextTier and ("Prochain palier : " .. F4.ShortJobName(nextTier.name)) or "Tous les paliers sont débloqués"
            draw.SimpleText(line3, F4.Font(13, 500), x, cy + S(20), C.Text3)
        end
    end

    -- Chiffres : surface à lignes. Une condition pas remplie est écrite en couleur d'avertissement.
    local facts = block(vgui.Create("LimuleUISurface", canvas))
    facts.Paint = F4.PaintGlassPanel
    facts:Dock(TOP)
    facts:DockMargin(0, S(12), 0, S(lite and 20 or 24))
    if not spec then facts:DockMargin(0, S(#groups > 0 and 24 or 28), 0, S(lite and 20 or 24)) end
    local function fact(label, value, warn)
        local row = vgui.Create("Panel", facts)
        row:Dock(TOP)
        row:SetTall(S(lite and 44 or 46))
        row:SetMouseInputEnabled(false)
        row.Paint = function(_, w, h)
            local v = isfunction(value) and value() or value
            local bad = isfunction(warn) and warn() or warn
            draw.SimpleText(label, F4.Font(14, 500), S(18), h / 2, C.Text2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(v, F4.Font(14, 700), w - S(18), h / 2, bad and C.Warn or C.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    fact("Solde", F4.Money(job.salary) .. " par paie")
    if F4.Config.ShowPlayerCounts then fact("Effectif", function() return countText(entry) end) end
    if job.props_limit then fact("Props", tostring(job.props_limit)) end
    local need = F4.GetRequiredLevel(job)
    if need > 0 then
        if job.specialityGroup then
            fact("Spé requise", tostring(need), function() local i = F4.GetSpecialityInfo(job) return (i and i.level or 0) < need end)
        else
            fact("Niveau requis", tostring(need), function() return F4.GetPlayerLevel() < need end)
        end
    end

    -- Boutons : prendre le poste (ou pourquoi pas), règlement de la spécialité.
    local actions = vgui.Create("Panel", sheet)
    actions:Dock(TOP)
    actions:SetTall(S(lite and 48 or 52))
    sheet.actions = actions
    block(actions)

    local take = vgui.Create("LimuleUIButton", actions)
    take:SetVariant("primary")
    take:Dock(FILL)
    take.noClickSound = true
    take.LabelFont = function() return F4.Font(lite and 15 or 16, 700) end
    -- Trois états (maquette v43) : à prendre (accent), occupé (Surface3, texte de l'accent, pleine opacité),
    -- impossible (accent à 45 %, la raison à la place du libellé).
    -- Appui long : on ne change pas de poste par un clic de trop.
    take:SetHold(F4.Config.TakeHoldTime or 0.6)
    sheet.takeButton = take
    take.Think = function(b)
        b:HoldTick()
        local mine, why = isMine(entry), lockReason(entry)
        local squad = why ~= nil and F4.IsSquadOnlyJob(entry.job, entry.teamID)
        local state = mine and "mine" or (squad and "squad") or (why or "free")
        if screen.taking and screen.taking.entry == entry then state = "taken" end
        local pal = UI.Colors
        if b.state ~= state or ((mine or squad) and b.accent ~= pal.AccentText) then
            b.state, b.accent = state, pal.AccentText
            b.colors = nil
            if state == "taken" then
                b:SetLabel("Poste pris") b:SetIcon("check-circle") b:SetEnabled(false)
                b:SetColors(pal.Accent, pal.Accent, pal.OnAccent)
            elseif mine then
                b:SetLabel("Tu occupes ce poste") b:SetIcon("check-circle") b:SetEnabled(false)
                b:SetColors(pal.Surface3, pal.Surface3, pal.AccentText)
            elseif squad then
                -- Pas un verrou : le poste se prend ailleurs (pas de cadenas, pas d'appui long, rien n'est envoyé).
                -- Lisible à pleine opacité, sur le fond neutre du poste occupé.
                b:SetLabel(why) b:SetIcon("users-three") b:SetEnabled(false)
                b:SetColors(pal.Surface3, pal.Surface3, pal.Text)
            elseif why then
                b:SetLabel(why) b:SetIcon("lock-simple") b:SetEnabled(false)
            else
                b:SetLabel("Prendre ce poste") b:SetIcon("check") b:SetEnabled(true)
            end
        end
        local a = UI.Anim(b, "en", (b:IsEnabled() or mine or squad or state == "taken") and 1 or 0.45, 12)
        if a ~= b._lastA then b._lastA = a b:SetAlpha(255 * a) end
    end
    take.DoClick = function() screen:TakeJob(entry) end
    -- Grisé : la raison, et le son « non » du menu.
    local press = take.OnMousePressed
    take.OnMousePressed = function(b, code)
        if not b:IsEnabled() then
            if code == MOUSE_LEFT then F4.PlayDenied() end
            return
        end
        return press(b, code)
    end

    if rulesOf(entry) then
        local rules = vgui.Create("LimuleUIButton", actions)
        rules:SetLabel("Règlement")
        rules:SetIcon("book-open")
        rules.noClickSound = true
        rules.LabelFont = function() return F4.Font(lite and 14 or 15, 600) end
        rules:SizeToFit()
        rules:SetWide(rules:GetWide() + S(16))
        rules:Dock(RIGHT)
        rules:DockMargin(S(12), 0, 0, 0)
        rules.DoClick = function() F4.ShowRules(entry) end
    end

    return { lite = lite }
end

-- === Écran ==========================================================================================================

local JOBS = {}

function JOBS:Init()
    self.tabSel = {}
    self.openGroups = {}
    self.rows = {}
    self.leavingSheets = {}
end

function JOBS:Setup(frame, params)
    self.frame = frame
    self.mode = params.mode or "regiment"
    self.sideID, self.regimentName = params.side, params.regiment

    if self.mode == "regiment" then
        self.regiment = F4.GetRegimentData(self.sideID, self.regimentName)
        local sideInfo = F4.GetSideInfo(self.sideID) or {}
        self.photo = self.regiment and F4.FirstPhoto(self.regiment.background, sideInfo.slides, sideInfo.background)
        self.opaque = self.photo ~= nil
        self.title = self.regiment and self.regiment.display or F4.RegimentDisplayName(self.regimentName)
    else
        self.title = MODE_TITLE[self.mode] or ""
        self.photo = F4.FirstPhoto(self.mode == "staff" and F4.Config.StaffBackground or F4.Config.CivilBackground)
        self.opaque = self.photo ~= nil
    end

    -- En-tête : « ‹ Régiments » (retour) et le nom du régiment, ou le titre de l'onglet.
    local head = vgui.Create("Panel", self)
    self.head = head
    head.Paint = function(_, w, h)
        draw.SimpleText(self.title, F4.Font(24, 700), 0, self.mode == "regiment" and S(20) or S(14), UI.Colors.Text)
    end
    if self.mode == "regiment" then
        local crumb = vgui.Create("DButton", head)
        crumb:SetText("")
        crumb:SetPos(0, 0)
        crumb:SetSize(S(110), S(18))
        crumb.Paint = function(b)
            local col = b:IsHovered() and UI.Colors.Text or UI.Colors.Text3
            UI.DrawIconText("caret-left", "Régiments", 0, S(9), col, { size = 12, weight = 600, iconSize = 12, gap = 4, style = "bold" })
            return true
        end
        crumb.DoClick = function() F4.PlayClick() frame:Back() end
    end

    -- Onglets du régiment.
    self.tabs = {}
    if self.regiment then
        local r = self.regiment
        if #r.jobs + #(r.roles or {}) + #r.others > 0 then self.tabs[#self.tabs + 1] = { value = "grades", label = "Grades" } end
        if #r.groupOrder > 0 then self.tabs[#self.tabs + 1] = { value = "specs", label = "Spécialités" } end
        if #r.squad > 0 then self.tabs[#self.tabs + 1] = { value = "squad", label = "Escouade" } end
    end

    local list = vgui.Create("LimuleUIScroll", self)
    self.list = list

    -- Personnage.
    local scene = vgui.Create("LimuleUIScene", self)
    scene:UsePreset("portrait")
    scene:SetBackground("none")
    scene:SetRadius(0)
    scene:SetOutline(false)
    scene:SetControls({ rotate = true, zoom = false, pan = false })
    self.scene = scene

    -- Poste de départ : celui du joueur s'il est sur cet écran, sinon le premier.
    local current = F4.GetCurrentEntry()
    local start = current and self:Contains(current) and current or nil
    self.tab = self:TabOf(start) or (self.tabs[1] and self.tabs[1].value)
    if #self.tabs > 1 then
        local seg = vgui.Create("LimuleUISeg", self)
        seg:SetOptions(self.tabs)
        seg:SetValue(self.tab)
        seg.OnSelect = function(_, v) self:SwitchTab(v) end
        self.seg = seg
    end

    start = start or self:FirstOf(self.tab)
    if start then self:OpenGroupOf(start) end
    self:BuildList()
    self:Select(start, { first = true })

    -- Entrée : la liste arrive en cascade depuis la gauche, le personnage en fondu.
    self:StaggerList(-1, 0.11)
end

-- === Contenu des onglets ============================================================================================

-- Grades : les rangs dans l'ordre (rôles en ligne compris), puis les postes sans rang.
function JOBS:GradeGroups()
    local r = self.regiment
    local byTier, other = {}, {}
    local function add(entry)
        local label = entry.tier and TIER_LABEL[entry.tier]
        if label then
            byTier[entry.tier] = byTier[entry.tier] or {}
            table.insert(byTier[entry.tier], entry)
        else
            other[#other + 1] = entry
        end
    end
    for _, e in ipairs(r.jobs) do add(e) end
    for _, e in ipairs(r.roles or {}) do add(e) end
    for _, e in ipairs(r.others) do other[#other + 1] = e end
    local out = {}
    for _, tier in ipairs(F4.TierList) do
        local list = byTier[tier]
        if list then
            table.sort(list, function(a, b)
                if a.order ~= b.order then return a.order < b.order end
                return a.name < b.name
            end)
            out[#out + 1] = { title = TIER_LABEL[tier], jobs = list }
        end
    end
    if #other > 0 then out[#out + 1] = { title = "Autres postes", jobs = other } end
    return out
end

-- Tous les postes d'un onglet, dans l'ordre de l'affichage.
function JOBS:EntriesOf(tab)
    local list = {}
    local data = F4.GetData()
    if self.mode == "regiment" then
        local r = self.regiment
        if not r then return list end
        if tab == "grades" then
            for _, g in ipairs(self:GradeGroups()) do for _, e in ipairs(g.jobs) do list[#list + 1] = e end end
        elseif tab == "specs" then
            for _, g in ipairs(r.groupOrder) do for _, e in ipairs(g.jobs) do list[#list + 1] = e end end
        elseif tab == "squad" then
            for _, e in ipairs(r.squad) do list[#list + 1] = e end
        end
    elseif self.mode == "civil" then
        for _, e in ipairs(data.civil) do list[#list + 1] = e end
        for _, g in ipairs(data.civilGroupOrder) do for _, e in ipairs(g.jobs) do list[#list + 1] = e end end
    else
        for _, e in ipairs(data[self.mode] or {}) do list[#list + 1] = e end
    end
    return list
end

function JOBS:TabOf(entry)
    if not entry or self.mode ~= "regiment" then return nil end
    for _, t in ipairs(self.tabs) do
        for _, e in ipairs(self:EntriesOf(t.value)) do
            if e.teamID == entry.teamID then return t.value end
        end
    end
    return nil
end

function JOBS:Contains(entry)
    if self.mode == "regiment" then return self:TabOf(entry) ~= nil end
    for _, e in ipairs(self:EntriesOf()) do
        if e.teamID == entry.teamID then return true end
    end
    return false
end

-- Premier poste d'un onglet (Grades : le poste du joueur s'il y est).
function JOBS:FirstOf(tab)
    local list = self:EntriesOf(tab)
    local current = F4.GetCurrentEntry()
    if current then
        for _, e in ipairs(list) do if e.teamID == current.teamID then return e end end
    end
    return list[1]
end

-- Spécialités et groupes civils : un seul bloc ouvert, celui du poste choisi.
function JOBS:OpenGroupOf(entry)
    if not entry then return end
    local groups = (self.mode == "regiment" and self.regiment) and self.regiment.groupOrder
        or (self.mode == "civil" and F4.GetData().civilGroupOrder) or {}
    for _, g in ipairs(groups) do
        for _, e in ipairs(g.jobs) do
            if e.teamID == entry.teamID then
                self.openGroups = { [g.id] = true }
                return
            end
        end
    end
end

-- === Liste ==========================================================================================================

function JOBS:ApplyState(row)
    local entry = row.entry
    local mine = isMine(entry)
    row:SetPill(nil):SetLocked(nil):SetValue(nil):SetSub(nil):SetCurrent(mine)
    -- Poste d'escouade (pris par le menu d'escouade) : pas de cadenas, l'effectif et où il se prend.
    if F4.IsSquadOnlyJob(entry.job, entry.teamID) then
        if F4.Config.ShowPlayerCounts then
            local max = tonumber(entry.job.max) or 0
            row:SetSub(max > 0 and (countText(entry) .. " en poste") or ((entry.playerCount or 0) .. " en poste"))
        end
        if mine and F4.Config.ShowCurrentJob then row:SetPill("Actuel", "accent")
        elseif isFull(entry) then row:SetPill("Complet", "bad")
        else row:SetValue("Menu F2") end
        return
    end
    -- Sous le nom : l'effectif, ou ce qu'il faut pour le poste (sans avoir à survoler le cadenas).
    local ok, why = F4.GetJobAvailability(entry.job)
    if not ok then row:SetSub(why)
    elseif F4.Config.ShowPlayerCounts then
        local max = tonumber(entry.job.max) or 0
        row:SetSub(max > 0 and (countText(entry) .. " en poste") or ((entry.playerCount or 0) .. " en poste"))
    end
    if mine and F4.Config.ShowCurrentJob then
        row:SetPill("Actuel", "accent")
    elseif isFull(entry) then
        row:SetPill("Complet", "bad")
    elseif not ok then
        row:SetLocked(why)
    end
end

-- Ligne d'un poste (client/68_job_rows.lua) : insigne du poste en grand (sans insigne : l'icône du poste), nom,
-- effectif ou raison du verrou, pastille à droite.
function JOBS:MakeRow(parent, entry, icon, size)
    local row = vgui.Create("LBDH_F4Row", parent)
    row.entry = entry
    row:SetLabel(entry.name)
    setRowIcon(row, entry.job.icon, icon, size)
    row:Dock(TOP)
    row.DoClick = function(r) self:Select(r.entry, { row = r }) end
    self:ApplyState(row)
    self.rows[#self.rows + 1] = row
    return row
end

-- Bloc dépliant. Spécialités (opts.flat) : en-tête dans le style des titres de groupe des Grades
-- (client/68_job_rows.lua, LBDH_F4FoldHead), sans boîte, paliers dessous alignés comme les grades.
-- Civil (le Clergé) : en-tête en verre léger (grande ligne de la lib), postes dessous un peu en retrait.
function JOBS:MakeFold(parent, group, opts)
    local surf = vgui.Create("LimuleUISurface", parent)
    surf:Dock(TOP)
    surf:DockMargin(0, 0, 0, S(opts.flat and 0 or 8))
    local open = self.openGroups[group.id] == true
    local firstJob = group.jobs[1] and group.jobs[1].job

    local head
    if opts.flat then
        head = vgui.Create("LBDH_F4FoldHead", surf)
        head:SetLabel(group.title):SetCaret(open)
        local mat = jobImage(group.icon or (firstJob and firstJob.icon))
        if mat then head:SetImage(mat) else head:SetIcon(opts.icon) end
        surf.Paint = function() end
        surf.PaintOver = function() end
    else
        head = vgui.Create("LimuleUIListRow", surf)
        F4.Quiet(head)
        head:SetLabel(group.title):SetBoxed(true):SetCaret(open)
        setRowIcon(head, group.icon or (firstJob and firstJob.icon), opts.icon)
        surf.Paint = function(_, w) F4.PaintGlass(0, 0, w, head:GetTall()) end
    end
    head.noSeparator = true
    if opts.progress then
        local f, tip = opts.progress(group)
        if f then head:SetProgress(f, tip) end
    end

    local col = vgui.Create("LimuleUICollapse", surf)
    col:Dock(TOP)
    if opts.flat then col.content:DockPadding(0, 0, 0, S(10)) else col.content:DockPadding(S(10), S(4), 0, S(4)) end
    local last
    for _, entry in ipairs(group.jobs) do last = self:MakeRow(col.content, entry, opts.icon, opts.size) end
    if last and not opts.flat then last:SetLine(false) end
    col:SetOpen(open, true)
    head.DoClick = function() self:ToggleGroup(group) end

    self.folds[group.id] = { head = head, collapse = col, group = group }
    return surf
end

-- Barre de niveau d'une spécialité : niveau du joueur sur le plus haut palier.
local function specProgress(group)
    local first = group.jobs[1]
    local info = first and F4.GetSpecialityInfo(first.job)
    if not info then return nil end
    local top = 0
    for _, e in ipairs(group.jobs) do top = math.max(top, e.level or 0) end
    if top <= 0 then top = 50 end
    return math.Clamp(info.level / top, 0, 1), "Niveau de spécialité : " .. info.level
end

function JOBS:BuildList()
    local list = self.list
    list:Clear()
    self.rows, self.folds = {}, {}
    local canvas = list:GetCanvas()
    local data = F4.GetData()

    if self.mode == "regiment" then
        local r = self.regiment
        if not r then return end
        if self.tab == "specs" then
            for _, g in ipairs(r.groupOrder) do
                self:MakeFold(canvas, g, { icon = specIcon(g.id), progress = specProgress, flat = true, size = ROUND_ICON })
            end
        elseif self.tab == "squad" then
            F4.RowGroupLabel(canvas, "Rôles d'escouade", true)
            for _, e in ipairs(r.squad) do self:MakeRow(canvas, e, "users", ROUND_ICON) end
        else
            for i, g in ipairs(self:GradeGroups()) do
                F4.RowGroupLabel(canvas, g.title, i == 1)
                for _, e in ipairs(g.jobs) do self:MakeRow(canvas, e, "user") end
            end
        end
    elseif self.mode == "civil" then
        for _, e in ipairs(data.civil) do self:MakeRow(canvas, e, "user") end
        for i, g in ipairs(data.civilGroupOrder) do
            local fold = self:MakeFold(canvas, g, { icon = "user" })
            if i == 1 and #data.civil > 0 then fold:DockMargin(0, S(14), 0, S(8)) end
        end
    else
        for _, e in ipairs(data[self.mode] or {}) do self:MakeRow(canvas, e, MODE_ICON[self.mode]) end
    end

    if #self.rows == 0 then
        local note = vgui.Create("Panel", canvas)
        note:Dock(TOP)
        note:SetTall(S(150))
        note:SetMouseInputEnabled(false)
        local title, text = "Aucun poste ici", "Les postes apparaissent dès que leurs jobs sont chargés."
        if self.mode == "event" then
            title, text = "Aucun événement en cours", "Les postes d'un événement se remplissent dans jobs.lua (TEAM_EVENT1 à 5)."
        end
        note.Paint = function(s, w, h)
            local C = UI.Colors
            F4.PaintGlass(0, 0, w, h)
            UI.DrawIcon(MODE_ICON[self.mode] or "info", w / 2, S(40), 26, C.Text3)
            draw.SimpleText(title, F4.Font(15, 700), w / 2, S(72), C.Text, TEXT_ALIGN_CENTER)
            s.lines = s.lines or UI.Wrap(text, F4.Font(13, 500), w - S(48))
            for i, line in ipairs(s.lines) do
                draw.SimpleText(line, F4.Font(13, 500), w / 2, S(98) + (i - 1) * S(18), C.Text3, TEXT_ALIGN_CENTER)
            end
        end
    end

    -- Le guide des nouveaux (lbdh_accueil/cl_f4.lua) suit la liste sous ce nom et par ce hook, comme dans l'ancien menu.
    self.lines = self.rows
    hook.Run("LBDH.F4.Liste", self)
end

-- Cascade d'entrée : chaque bloc de la liste en fondu, la liste glisse de 24 px (dir = -1 depuis la gauche).
function JOBS:StaggerList(dir, delay)
    if not F4.FullMotion() then return end
    self.listAnim = { t0 = RealTime(), dir = dir, delay = delay or 0 }
end

function JOBS:RowOf(entry)
    if not entry then return nil end
    for _, row in ipairs(self.rows) do
        if IsValid(row) and row.entry.teamID == entry.teamID then return row end
    end
end

function JOBS:ToggleGroup(group)
    local fold = self.folds[group.id]
    if not fold then return end
    F4.PlayClick()
    local wasOpen = self.openGroups[group.id] == true
    for id, f in pairs(self.folds) do
        local open = (id == group.id) and not wasOpen
        if (self.openGroups[id] == true) ~= open then
            f.collapse:SetOpen(open)
            f.head:SetCaret(open)
        end
    end
    self.openGroups = wasOpen and {} or { [group.id] = true }
    if not wasOpen and group.jobs[1] then
        local inGroup = false
        for _, e in ipairs(group.jobs) do
            if self.selected and e.teamID == self.selected.teamID then inGroup = true end
        end
        if not inGroup then self:Select(group.jobs[1], { row = self:RowOf(group.jobs[1]), quiet = true }) end
    end
end

function JOBS:SwitchTab(tab)
    if tab == self.tab or self.taking then return end
    local order = {}
    for i, t in ipairs(self.tabs) do order[t.value] = i end
    local dir = (order[tab] or 0) > (order[self.tab] or 0) and 1 or -1
    self.tabSel[self.tab] = self.selected
    self.tab = tab
    if IsValid(self.seg) and self.seg:GetValue() ~= tab then self.seg:SetValue(tab) end
    local entry = self.tabSel[tab] or self:FirstOf(tab)
    if tab == "specs" then
        self.openGroups = {}
        self:OpenGroupOf(entry)
    end
    self:BuildList()
    self.list:GetVBar():SetScroll(0)
    self:Select(entry, { quiet = true, noGlide = true })
    self:StaggerList(dir, 0)
end

-- === Sélection ======================================================================================================

function JOBS:Select(entry, opts)
    opts = opts or {}
    if not entry or self.taking then return end
    local same = self.selected and self.selected.teamID == entry.teamID
    if same and not opts.first then return end
    self.selected = entry

    local canvas = self.list:GetCanvas()
    local row = opts.row or self:RowOf(entry)
    if IsValid(row) then F4.SelectRow(canvas, row, { animate = not (opts.first or opts.noGlide) }) end

    self:ShowCharacter(entry, opts.first)
    self:ShowSheet(entry, opts.first)
end

-- Personnage : modèle du poste, arme de base en main (pose de sécurité), fondu à chaque changement.
function JOBS:ShowCharacter(entry, first)
    local scene = self.scene
    if not IsValid(scene) then return end
    local job = entry.job
    local o = scene:AddModel("perso", F4.FirstModel(job), { ang = Angle(0, 0, 0) })
    local class = F4.CharacterWeapon(job)
    if class then
        if o.f4Weapon ~= class then o:SetWeapon(class, F4.CharacterWeaponOpts(class)) end
    elseif o.f4Weapon ~= false then
        o:SetWeapon(false)
        o:SetStance("normal", "idle")
    end
    o.f4Weapon = class or false
    if first or not self.focused then
        scene:FocusOn("perso", { yaw = 200, pitch = 6, fit = "height", padding = CHAR_PADDING, offset = Vector(0, 0, CHAR_LIFT), instant = true })
        self.focused = true
    end
    self.figureT0 = RealTime()
    self.figureDur = F4.AnimTime(first and 0.82 or 0.56)
    self.figureDelay = first and 0.14 or 0.04
    o:SetAlpha(self.figureDur > 0 and 0 or 1)
end

function JOBS:ShowSheet(entry, first)
    local old = self.sheet
    if IsValid(old) then
        if F4.AnimTime(0.2) > 0 and not first then
            old:SetMouseInputEnabled(false)
            old.leaveT0 = RealTime()
            self.leavingSheets[#self.leavingSheets + 1] = old
        else
            old:Remove()
        end
    end

    local sheet = vgui.Create("Panel", self)
    self.sheet = sheet
    local info = buildSheet(self, sheet, entry)
    sheet.lite = info.lite
    -- Bouton « Prendre ce poste », sous le nom que lit le guide des nouveaux (lbdh_accueil/cl_f4.lua).
    self.actionMain = sheet.takeButton
    sheet.t0 = RealTime()
    sheet.delay = first and 0.18 or 0.05
    sheet.step = first and 0.042 or 0.026
    for _, b in ipairs(sheet.blocks) do if F4.AnimTime(0.5) > 0 then b:SetAlpha(0) end end
    self:InvalidateLayout()
end

function JOBS:TakeJob(entry)
    if not entry then F4.PlayDenied() return end
    if isMine(entry) then
        F4.PlayDenied()
        F4.Notify("Tu occupes déjà ce poste.")
        return
    end
    -- Poste d'escouade : le serveur le refuse aussi (server/20_jobs.lua).
    if F4.IsSquadOnlyJob(entry.job, entry.teamID) then
        F4.PlayDenied()
        F4.Notify(F4.SQUAD_ONLY_MSG, true)
        return
    end
    local ok, why = F4.GetJobAvailability(entry.job)
    if not ok then
        F4.PlayDenied()
        F4.Notify(why or "Poste indisponible.", true)
        return
    end
    -- Une demande par seconde au plus (le serveur ignore les autres).
    if self.sentAt and RealTime() - self.sentAt < 1 then return end
    self.sentAt = RealTime()
    F4.PlayConfirm()
    F4.Addon.Net.SendToServer("join", { team = entry.teamID })
    if F4.AnimTime(1) <= 0 then F4.Close() return end
    self:PlayTake(entry)
end

--[[ Prise de poste : l'arrière-plan, déjà sombre et flou à la fin de l'appui long, le reste ; un trait de l'accent
     s'ouvre au centre, le nom du poste se dévoile au-dessus et « Poste pris » apparaît dessous (JOBS:PaintOver) ;
     puis le texte s'efface, le trait se referme, le menu se ferme sous le voile et le voile s'efface en dernier
     (F4.FadeOutVeil). Plus de changement de poste d'ici là. ]]--
function JOBS:PlayTake(entry)
    local now = RealTime()
    local out0 = now + F4.AnimTime(TAKE_HOLD)
    self.taking = { entry = entry, t0 = now, out0 = out0, close = out0 + F4.AnimTime(TAKE_OUT),
        name = entry.name, veil0 = F4.EaseInOut(math.Clamp(self.holdVeil or 0, 0, 1)) }
    self:SetMouseInputEnabled(false)
end

--[[ Voile de l'appui long : suit la progression de l'appui sur le bouton du poste (ne redescend pas tant qu'on
     appuie), redescend en HOLD_RELEASE quand on relâche. Le bouton reste au-dessus du voile : il est peint à la
     main dans JOBS:PaintOver tant que le voile est là. ]]--
function JOBS:ThinkHoldVeil()
    local btn = IsValid(self.sheet) and self.sheet.takeButton or nil
    if not IsValid(btn) then btn = nil end
    local p = btn and btn:GetHoldProgress()
    if self.taking then
        self.holdVeil = 1
    elseif p then
        self.holdVeil = math.max(p, self.holdVeil or 0)
    else
        self.holdVeil = math.max((self.holdVeil or 0) - RealFrameTime() / HOLD_RELEASE, 0)
    end
    local want = (self.holdVeil > 0 or self.taking) and btn or nil
    if want ~= self.manualBtn then
        if IsValid(self.manualBtn) then self.manualBtn:SetPaintedManually(false) end
        if want then want:SetPaintedManually(true) end
        self.manualBtn = want
    end
end

-- === Mise en page et mouvements =====================================================================================

function JOBS:Geometry(w, h)
    local listRight = S(LIST_X + LIST_W)
    local sheetW = math.min(S((IsValid(self.sheet) and self.sheet.lite) and SHEET_W_LITE or SHEET_W), math.floor(w * 0.34))
    local sheetX = w - S(SHEET_R) - sheetW
    local sceneW = math.max(math.min(S(800), sheetX - listRight - S(16)), S(200))
    local cx = math.Clamp(S(820), listRight + sceneW / 2, sheetX - sceneW / 2)
    return { listRight = listRight, sheetW = sheetW, sheetX = sheetX, sceneX = math.Round(cx - sceneW / 2), sceneW = sceneW }
end

function JOBS:PerformLayout(w, h)
    local g = self:Geometry(w, h)
    self.head:SetPos(S(LIST_X), S(HEAD_Y))
    self.head:SetSize(S(LIST_W), S(HEAD_H))
    local listTop = S(HEAD_Y + HEAD_H + 18)
    if IsValid(self.seg) then
        self.seg:SetPos(S(LIST_X), S(HEAD_Y + HEAD_H + 14))
        listTop = S(HEAD_Y + HEAD_H + 14 + 34 + 18)
    end
    self.listBaseX = S(LIST_X)
    self.list:SetPos(self.listBaseX, listTop)
    self.list:SetSize(S(LIST_W), h - listTop - S(RES))
    self.scene:SetPos(g.sceneX, S(48))
    self.scene:SetSize(g.sceneW, h - S(48) - S(RES) + S(24))
    self.geo = g
end

local function placeSheet(screen, sheet, offset)
    local g = screen.geo
    if not g then return end
    local w, h = screen:GetWide(), screen:GetTall()
    local sheetW = math.min(S(sheet.lite and SHEET_W_LITE or SHEET_W), math.floor(w * 0.34))
    if sheet:GetWide() ~= sheetW then sheet:SetWide(sheetW) end
    local body = sheet.body
    local contentH = UI.VisibleHeight(body:GetCanvas())
    local maxBody = h - S(210) - (IsValid(sheet.actions) and sheet.actions:GetTall() or 0)
    local bodyH = math.max(math.min(contentH, maxBody), 0)
    if body:GetTall() ~= bodyH then body:SetTall(bodyH) end
    local total = bodyH + (IsValid(sheet.actions) and sheet.actions:GetTall() or 0)
    if sheet:GetTall() ~= total then sheet:SetTall(total) end
    sheet:SetPos(w - S(SHEET_R) - sheetW + math.Round(offset or 0), math.Round((h - total) / 2))
end

function JOBS:Think()
    local now = RealTime()
    if self.taking and now >= self.taking.close then
        self.taking = nil
        self.holdVeil = 0
        self:ThinkHoldVeil()
        F4.FadeOutVeil()
        F4.Close()
        return
    end
    self:ThinkHoldVeil()

    -- Effectifs : comptés une fois par seconde (F4.RefreshPlayerCounts), relus ici.
    if not self.statesAt or now - self.statesAt > 1 then
        self.statesAt = now
        F4.RefreshPlayerCounts()
        for _, row in ipairs(self.rows) do if IsValid(row) then self:ApplyState(row) end end
    end

    -- Liste : fondu bloc par bloc, glissement de l'ensemble.
    local la = self.listAnim
    if la then
        local kids = self.list:GetCanvas():GetChildren()
        local done = true
        for i, kid in ipairs(kids) do
            local k = F4.Step(la.t0, 0.44, la.delay + math.min(i - 1, 17) * 0.034)
            kid:SetAlpha(255 * k)
            if k < 1 then done = false end
        end
        local k = F4.Step(la.t0, 0.5, la.delay)
        local _, ly = self.list:GetPos()
        -- Avant la première mise en page, pas encore de position de base : on la prend où la liste est.
        local baseX = self.listBaseX or S(LIST_X)
        self.list:SetPos(baseX + math.Round(S(24) * la.dir * (1 - k)), ly)
        if done and k >= 1 then
            self.listAnim = nil
            self.list:SetPos(baseX, ly)
        end
    end

    -- Fiche : blocs en cascade, la fiche arrive de 18 px sur la droite ; l'ancienne part vers la gauche.
    local sheet = self.sheet
    if IsValid(sheet) and sheet.body then
        local slide = 0
        if sheet.t0 and F4.FullMotion() then slide = S(18) * (1 - F4.Step(sheet.t0, 0.38, sheet.delay)) end
        placeSheet(self, sheet, slide)
        if sheet.t0 then
            local done = true
            for i, b in ipairs(sheet.blocks) do
                if IsValid(b) then
                    local k = F4.Step(sheet.t0, F4.AnimTime(0.45), sheet.delay + (i - 1) * sheet.step)
                    b:SetAlpha(255 * k)
                    if k < 1 then done = false end
                end
            end
            if done then sheet.t0 = nil end
        end
    end
    for i = #self.leavingSheets, 1, -1 do
        local old = self.leavingSheets[i]
        if not IsValid(old) then
            table.remove(self.leavingSheets, i)
        else
            local k = math.Clamp((now - old.leaveT0) / 0.2, 0, 1)
            old:SetAlpha(255 * (1 - k))
            if old.body then placeSheet(self, old, -S(18) * k) end
            if k >= 1 then
                old:Remove()
                table.remove(self.leavingSheets, i)
            end
        end
    end

    -- Personnage : fondu d'entrée.
    local o = IsValid(self.scene) and self.scene:GetObject("perso")
    if o and self.figureT0 then
        local k = F4.Step(self.figureT0, self.figureDur, self.figureDelay)
        o:SetAlpha(k)
        if k >= 1 then self.figureT0 = nil end
    end
end

-- Halo de l'accent derrière le personnage (Limule.Paint ; rien sans lui).
local haloA, haloB, haloPair = Color(0, 0, 0), Color(0, 0, 0), {}
local function paintHalo(cx, cy, r, strength)
    local P = Limule.Paint
    if not P or not P.circles or F4.noHalo then return end
    local A = UI.Colors.Accent
    haloA.r, haloA.g, haloA.b, haloA.a = A.r, A.g, A.b, math.Round(255 * strength)
    haloB.r, haloB.g, haloB.b, haloB.a = A.r, A.g, A.b, 0
    haloPair[1], haloPair[2] = haloA, haloB
    P.startVGUI()
    local ok = pcall(P.circles.drawCircle, cx, cy, r, r, haloPair, 48)
    P.endVGUI()
    if not ok then F4.noHalo = true end
end

-- Voile de fin de prise de poste : le même flou sombre, posé par-dessus le menu qui se ferme, puis effacé sur le jeu.
local function paintVeil(pnl, w, h, veil)
    if veil <= 0 then return end
    if F4.Config.Blur ~= false then UI.DrawBlur(pnl, TAKE_BLUR * veil) end
    surface.SetDrawColor(0, 0, 0, (F4.Config.Blur ~= false and TAKE_DARK or TAKE_DARK_NOBLUR) * veil)
    surface.DrawRect(0, 0, w, h)
end

function F4.FadeOutVeil()
    if IsValid(F4.Veil) then F4.Veil:Remove() end
    local dur = F4.AnimTime(TAKE_LIGHT)
    if dur <= 0 then return end
    local veil = vgui.Create("DPanel")
    veil:SetSize(ScrW(), ScrH())
    veil:SetPos(0, 0)
    veil:SetDrawOnTop(true)
    veil:SetMouseInputEnabled(false)
    veil:SetKeyboardInputEnabled(false)
    veil.t0 = RealTime()
    veil.Paint = function(pnl, w, h)
        local k = F4.Step(pnl.t0, dur, 0, F4.EaseInOut)
        paintVeil(pnl, w, h, 1 - k)
    end
    veil.Think = function(pnl)
        if RealTime() - pnl.t0 >= dur then pnl:Remove() end
    end
    F4.Veil = veil
    return veil
end

-- Animation de prise de poste (voir JOBS:PlayTake), par-dessus tout l'écran.
function JOBS:PaintOver(w, h)
    local tk = self.taking
    -- Voile de l'arrière-plan : suit l'appui long, reste plein pendant « Poste pris », s'éclaircit à la fin.
    local veil
    if tk then
        veil = math.max(tk.veil0 or 0, F4.Step(tk.t0, F4.AnimTime(0.3)))
    else
        veil = F4.EaseInOut(math.Clamp(self.holdVeil or 0, 0, 1))
    end
    paintVeil(self, w, h, veil)
    -- Le bouton du poste, par-dessus le voile.
    if IsValid(self.manualBtn) then self.manualBtn:PaintManual() end
    if not tk then return end

    local C = UI.Colors
    -- Sortie : 0 -> 1 pendant que le texte s'efface.
    local out = F4.Step(tk.out0, F4.AnimTime(TAKE_OUT), 0, F4.EaseInOut)
    local cx, cy = w / 2, h / 2
    paintHalo(cx, cy, S(420) * (0.6 + 0.4 * veil), 0.22 * veil * (1 - out))

    -- Trait de l'accent qui s'ouvre depuis le centre, un reflet qui le parcourt, puis il se referme au centre.
    local line = F4.Step(tk.t0, F4.AnimTime(0.5), F4.AnimTime(0.1), F4.EaseInOut)
    local lw = math.Round(S(560) * line * (1 - out))
    if lw > 1 then UI.RoundRect(math.Round(cx - lw / 2), math.Round(cy - S(1.5)), lw, S(3), S(1.5), C.Accent) end
    local glint = F4.Step(tk.t0, F4.AnimTime(0.55), F4.AnimTime(0.55), F4.EaseInOut)
    if glint > 0 and glint < 1 and lw > 1 then
        local gx = cx - lw / 2 + lw * glint
        for k = 1, 3 do
            local gw = S(16) * k
            surface.SetDrawColor(255, 255, 255, 70 / k * math.sin(glint * math.pi))
            surface.DrawRect(math.Round(gx - gw / 2), math.Round(cy - S(1.5)), gw, S(3))
        end
    end

    -- Nom du poste : dévoilé du centre vers les bords en montant un peu ; à la sortie, il monte encore et s'efface.
    local up = F4.Step(tk.t0, F4.AnimTime(0.5), F4.AnimTime(0.18), F4.EaseInOut)
    local nameA = math.min(up * 1.6, 1) * (1 - out)
    if up > 0 and nameA > 0 then
        local font = F4.Font(60, 800)
        local name = tk.name or ""
        local tw = UI.TextW(name, font) + S(8)
        local y = cy - S(22) + S(14) * (1 - up) - S(12) * out
        local sx, sy = self:LocalToScreen(0, 0)
        local rw = tw * up
        render.SetScissorRect(sx + math.floor(cx - rw / 2), sy, sx + math.ceil(cx + rw / 2), sy + h, true)
        draw.SimpleText(name, font, cx, y, UI.Alpha(C.Text, 255 * nameA), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        render.SetScissorRect(0, 0, 0, 0, false)
    end

    -- « Poste pris » et sa coche, sous le trait ; à la sortie, il descend un peu et s'efface.
    local tag = F4.Step(tk.t0, F4.AnimTime(0.35), F4.AnimTime(0.42))
    local tagA = tag * (1 - out)
    if tagA > 0 then
        local font = F4.Font(16, 800)
        local label = "POSTE PRIS"
        local tw = UI.TextW(label, font)
        local iw = S(18)
        local x = cx - (tw + iw + S(8)) / 2
        local y = cy + S(26) - S(8) * (1 - tag) + S(8) * out
        local col = UI.Alpha(C.AccentText or C.Accent, 255 * tagA)
        UI.DrawIcon("check-circle", x + iw / 2, y, 18, col, "fill")
        UI.TextMid(label, font, x + iw + S(8), y, col)
    end
end

-- Voile sombre sur la photo floutée (0-1). Gardé à 0,45 avec les blocs en verre : plus bas, le texte posé à même la
-- photo (description, chiffres de la fiche) devenait difficile à lire sur les photos claires (41st, 29/11).
local PHOTO_DARKEN = 0.45
-- Lignes sans boîtes (piste A) : un voile sombre sans bord sous la colonne de la liste, qui s'efface après elle,
-- pour que noms, effectifs et titres de groupe restent lisibles sur une photo claire (41st).
local LIST_SHADE = { { 0, 0.42 }, { 0.72, 0.34 }, { 1, 0 } }

function JOBS:Paint(w, h)
    if self.photo then F4.PaintBlurredPhoto(self, self.photo, w, h, 6, PHOTO_DARKEN) end
    F4.PaintSideShades(w, h)
    F4.HShade(0, 0, S(LIST_X + LIST_W + 150), h, F4.SHADE, LIST_SHADE)
    F4.PaintBottomFade(w, h)
    local g = self.geo
    if g and self.selected then
        local strength = 0.1
        if self.figureT0 then strength = 0.1 + 0.08 * (1 - F4.Step(self.figureT0, 1, 0)) end
        paintHalo(g.sceneX + g.sceneW / 2, h * 0.52, S(340), strength)
    end
end

vgui.Register("LBDH_F4Jobs", JOBS, "Panel")


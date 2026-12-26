-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/80_entities.lua
--[[ Écran Entités (LBDH_F4Entities), maquette v43 : « Matériel de compagnie », le solde à droite, une grille de
     cartes de la lib (LimuleUIItemCard) sur la photo floutée du réglage « Fonds des écrans ».

     Une carte dit qui peut acheter, d'après la règle que le serveur applique vraiment (server/40_entities.lua) et le
     customCheck de l'entité : ce qui est hors de portée reste visible, cadenas et raison ; un prix au-dessus du solde
     dit ce qu'il manque au lieu du bouton. L'achat passe par « darkrp <cmd> », la commande que DarkRP.createEntity
     enregistre. ]]--

local F4 = LBDH.F4
local UI = Limule.UI
local S = function(v) return UI.S(v) end

local PAD_X, PAD_TOP, RES = 120, 32, 96
local GAP, CARD_MIN, COLS_MAX = 16, 300, 5

-- === Qui peut acheter ===============================================================================================

-- Joueur fictif : on essaie le customCheck poste par poste pour écrire qui a accès, sans texte à tenir à la main.
local PROBE = { team = 0 }
function PROBE:Team() return self.team end
function PROBE:IsValid() return true end
function PROBE:IsPlayer() return true end
function PROBE:GetUserGroup() return "user" end
function PROBE:IsAdmin() return false end
function PROBE:IsSuperAdmin() return false end
function PROBE:getDarkRPVar() return nil end

-- true / false, ou nil si le customCheck a planté (le serveur tranchera).
local function passesCustomCheck(data, ply)
    if not isfunction(data.customCheck) then return true end
    local ok, result = pcall(data.customCheck, ply)
    if not ok then return nil end
    return result ~= false
end

-- `allowed` : liste de teams DarkRP. Vide = pas de restriction (le serveur la retire, elle peut rester côté client).
local function passesAllowed(data, ply)
    if not istable(data.allowed) or table.IsEmpty(data.allowed) then return true end
    return table.HasValue(data.allowed, ply:Team())
end

function F4.CanBuyEntity(data, ply)
    if not IsValid(ply) then return true end
    local rule = F4.GetRule(data.cmd)
    if rule and not F4.PlayerCanUseEntity(ply, rule) then return false end
    if not passesAllowed(data, ply) then return false end
    if passesCustomCheck(data, ply) == false then return false end
    if isfunction(data.canSee) then
        local ok, visible = pcall(data.canSee, ply)
        if ok and visible == false then return false end
    end
    return true
end

-- Postes qu'aucun joueur ne peut prendre : on ne les compte pas.
local function playable(job)
    if job.isEvent and not job.eventActive then return false end
    if job.category == "Brevets" then return false end
    return true
end

local function joinNames(names)
    if #names == 1 then return names[1] end
    return table.concat(names, ", ", 1, #names - 1) .. " et " .. names[#names]
end

local MAX_LISTED = 4

function F4.EntityAccessText(data)
    local rule = F4.GetRule(data.cmd)
    if rule then return F4.DescribeAccess(rule) end

    local found, seen, total, passing, broken = {}, {}, 0, 0, false
    for teamID, job in pairs(F4.GetJobs()) do
        if istable(job) and job.name and playable(job) then
            total = total + 1
            PROBE.team = teamID
            local custom = passesCustomCheck(data, PROBE)
            if custom == nil then broken = true end
            if custom and passesAllowed(data, PROBE) then
                passing = passing + 1
                local name = F4.ShortJobName(job.name)
                if not seen[name] then
                    seen[name] = true
                    found[#found + 1] = { name = name, order = tonumber(job.sortOrder) or 0 }
                end
            end
        end
    end

    -- Dans l'ordre de la hiérarchie du job (Sacristain, Vicaire, Curé).
    table.sort(found, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.name < b.name
    end)
    local names = {}
    for _, item in ipairs(found) do names[#names + 1] = item.name end

    local fallback = isstring(data.CustomCheckFailMsg) and (string.gsub(data.CustomCheckFailMsg, "%.%s*$", "")) or nil
    if #names == 0 then return fallback or (broken and "" or "Personne") end
    -- Compté poste par poste : deux postes au même nom court (Enlisted Man de deux régiments) ne font qu'un nom.
    if total > 0 and passing >= total then return "Tout le monde" end
    if #names <= MAX_LISTED then return joinNames(names) end
    return fallback or (#names .. " postes")
end

local function balance()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply.getDarkRPVar then return nil end
    return tonumber(ply:getDarkRPVar("money"))
end

-- Entités du serveur rangées par catégorie DarkRP : celles où le joueur peut acheter d'abord, puis par nom ; dans une
-- catégorie, ce qui est à sa portée d'abord.
local function collect()
    local ply = LocalPlayer()
    local byCat, order = {}, {}
    for _, data in pairs(DarkRPEntities or {}) do
        if istable(data) and data.cmd then
            local cat = (isstring(data.category) and data.category ~= "") and data.category or "Autres"
            if not byCat[cat] then
                byCat[cat] = {}
                order[#order + 1] = cat
            end
            local list = byCat[cat]
            list[#list + 1] = { data = data, allowed = F4.CanBuyEntity(data, ply), access = F4.EntityAccessText(data) }
        end
    end

    local open = {}
    for cat, list in pairs(byCat) do
        for _, it in ipairs(list) do if it.allowed then open[cat] = true break end end
        table.sort(list, function(a, b)
            if a.allowed ~= b.allowed then return a.allowed end
            return tostring(a.data.name) < tostring(b.data.name)
        end)
    end
    table.sort(order, function(a, b)
        if (open[a] == true) ~= (open[b] == true) then return open[a] == true end
        return a < b
    end)

    local out = {}
    for _, cat in ipairs(order) do out[#out + 1] = { title = cat, items = byCat[cat] } end
    return out
end

-- === Écran ==========================================================================================================

local ENT = {}

function ENT:Setup(frame)
    self.frame = frame
    self.photo = F4.FirstPhoto(F4.Config.EntitiesBackground)
    self.opaque = self.photo ~= nil
    self.cards, self.blocks = {}, {}

    local scroll = vgui.Create("LimuleUIScroll", self)
    self.scroll = scroll
    local canvas = scroll:GetCanvas()

    local sections = collect()
    local labelled = #sections > 1
    for _, section in ipairs(sections) do
        if labelled then
            local l = vgui.Create("Panel", canvas)
            l:Dock(TOP)
            l:SetTall(S(34))
            l:SetMouseInputEnabled(false)
            local title = section.title
            l.Paint = function(_, _, h)
                draw.SimpleText(title, F4.Font(13, 600), S(2), h - S(10), UI.Colors.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            end
            self.blocks[#self.blocks + 1] = { pnl = l }
        end
        local grid = vgui.Create("LimuleUIGrid", canvas)
        grid:Dock(TOP)
        grid:DockMargin(0, 0, 0, S(GAP))
        grid.gap = S(GAP)
        self.blocks[#self.blocks + 1] = { pnl = grid, grid = true }
        for _, item in ipairs(section.items) do self:MakeCard(grid, item) end
    end
    self.empty = #self.cards == 0

    self:RefreshMoney(true)
    self.cascadeT0 = RealTime()
end

function ENT:MakeCard(grid, item)
    local data = item.data
    local card = vgui.Create("LimuleUIItemCard", grid)
    card.item = item
    card:SetTitle(data.name or "Entité")

    local sub = item.access ~= "" and item.access or nil
    local max = tonumber(data.max) or 0
    if max > 0 then sub = (sub and (sub .. " · ") or "") .. max .. " par joueur" end
    card:SetSubtitle(sub)

    if isstring(data.model) and data.model ~= "" then card:SetModel(data.model) else card:SetIcon("package") end
    card:SetPrice(F4.Money(data.price))
    if not item.allowed then card:SetLocked(item.access ~= "" and item.access or "Réservé") end
    card:SetActionOnHover(true)

    -- Le menu a ses propres sons : l'achat joue celui de la confirmation, pas celui de la lib.
    card.buy.DoClick = function() self:Buy(item) end
    card.DoClick = function()
        if item.allowed then return end
        F4.PlayDenied()
        F4.Notify(item.access ~= "" and ("Réservé à : " .. item.access .. ".") or "Ton poste ne donne pas accès à cette entité.", true)
    end
    card:SetTall(card:GetIdealTall())
    self.cards[#self.cards + 1] = card
    return card
end

-- Solde relu une fois par seconde : un prix au-dessus dit ce qu'il manque à la place du bouton.
function ENT:RefreshMoney(force)
    local money = balance()
    if money == self.money and not force then return end
    self.money = money
    for _, card in ipairs(self.cards) do
        local price = tonumber(card.item.data.price) or 0
        local short = card.item.allowed and money and money < price
        card:SetShort(short and ("Il te manque " .. F4.Money(price - money)) or nil)
    end
end

function ENT:Buy(item)
    if not item or not item.allowed then F4.PlayDenied() return end
    local money = balance()
    if money and money < (tonumber(item.data.price) or 0) then F4.PlayDenied() return end
    if self.sentAt and RealTime() - self.sentAt < 1 then return end
    self.sentAt = RealTime()
    F4.PlayConfirm()
    RunConsoleCommand("darkrp", tostring(item.data.cmd))
    F4.Close()
end

function ENT:Columns(w)
    local avail = w - S(PAD_X) * 2
    return math.Clamp(math.floor((avail + S(GAP)) / (S(CARD_MIN) + S(GAP))), 2, COLS_MAX)
end

-- Hauteur d'une grille en n colonnes (une rangée prend la hauteur de sa plus haute carte, comme LimuleUIGrid).
local function gridHeight(grid, cols)
    local kids = grid:GetChildren()
    local h, rowH = 0, 0
    for i, card in ipairs(kids) do
        rowH = math.max(rowH, card:GetIdealTall())
        if i % cols == 0 or i == #kids then
            h = h + rowH + (i < #kids and grid.gap or 0)
            rowH = 0
        end
    end
    return h
end

-- La page est centrée en hauteur (maquette : .page justify-content center) ; trop haute, la grille défile.
function ENT:PerformLayout(w, h)
    local cols = self:Columns(w)
    local innerW = w - S(PAD_X) * 2
    local headH = S(52) + S(28)
    local contentH = 0
    for _, b in ipairs(self.blocks) do
        if b.grid then
            if b.pnl.cols ~= cols then b.pnl:SetColumns(cols) end
            contentH = contentH + gridHeight(b.pnl, cols) + S(GAP)
        else
            contentH = contentH + b.pnl:GetTall()
        end
    end
    contentH = math.max(contentH - S(GAP), 0)

    local room = h - S(PAD_TOP) - S(RES) - headH
    local listH = math.min(contentH, room)
    self.headY = S(PAD_TOP) + math.max(math.floor((room - listH) / 2), 0)
    self.scrollY = self.headY + headH

    -- Trop haute : la barre de défilement passe à droite de la grille, hors des cartes.
    local scrolls = contentH > room
    local extra = scrolls and (self.scroll:GetVBar():GetWide() + S(8)) or 0
    for _, b in ipairs(self.blocks) do
        b.pnl:DockMargin(0, 0, scrolls and S(8) or 0, b.grid and S(GAP) or 0)
    end
    self.scroll:SetPos(S(PAD_X), self.scrollY + (self.lift or 0))
    self.scroll:SetSize(innerW + extra, math.max(listH, S(40)))
end

function ENT:Think()
    if not self.moneyAt or RealTime() - self.moneyAt > 1 then
        self.moneyAt = RealTime()
        self:RefreshMoney()
    end

    -- Entrée : les cartes apparaissent en cascade, la grille monte de 16 px (transitions complètes).
    if self.cascadeT0 then
        local done = true
        local dur = F4.AnimTime(0.4)
        for i, card in ipairs(self.cards) do
            local k = F4.Step(self.cascadeT0, dur, 0.08 + math.min(i - 1, 14) * 0.035)
            card:SetAlpha(255 * k)
            if k < 1 then done = false end
        end
        local k = F4.Step(self.cascadeT0, F4.AnimTime(0.5), 0.08)
        self.lift = F4.FullMotion() and math.Round(S(16) * (1 - k)) or 0
        if self.scrollY then self.scroll:SetPos(S(PAD_X), self.scrollY + self.lift) end
        if done and k >= 1 then
            self.cascadeT0, self.lift = nil, 0
        end
    end
end

function ENT:Paint(w, h)
    if self.photo then F4.PaintBlurredPhoto(self, self.photo, w, h, 6, 0.55) end
    F4.PaintBottomFade(w, h)
    local C = UI.Colors
    local x, y = S(PAD_X), self.headY or S(PAD_TOP)

    -- Titre et sous-titre alignés sur leur bas, comme la maquette.
    local tf, sf = F4.Font(40, 800), F4.Font(15, 600)
    local base = y + S(52)
    draw.SimpleText("Matériel de compagnie", tf, x, base, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText("Ce que ton poste peut poser", sf, x + UI.TextW("Matériel de compagnie", tf) + S(20), base - S(4),
        C.Text2, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

    -- Solde : pastille de 52 px à droite.
    if self.money then
        local lf, vf = F4.Font(14, 600), F4.Font(22, 800)
        local value = F4.Money(self.money)
        local bw = S(18) + UI.TextW("Solde", lf) + S(14) + UI.TextW(value, vf) + S(18)
        local bx = w - S(PAD_X) - bw
        UI.Box(bx, y, bw, S(52), C.Surface1, C.Line)
        UI.TextMid("Solde", lf, bx + S(18), y + S(26), C.Text3)
        UI.TextMid(value, vf, bx + bw - S(18) - UI.TextW(value, vf), y + S(26), C.AccentText)
    end

    if self.empty then
        draw.SimpleText("Aucune entité n'est déclarée sur le serveur.", F4.Font(16, 600), w / 2, h / 2, C.Text3,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("LBDH_F4Entities", ENT, "Panel")


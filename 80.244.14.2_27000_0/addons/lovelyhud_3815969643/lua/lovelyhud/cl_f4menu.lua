-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_f4menu.lua
--[[
    lovelyHud – F4 menu (DarkRP)

    Jobs and the shop in the look of the HUD. Job changes and purchases run DarkRP's own
    commands and use DarkRP's own checks, so prices, limits, votes and custom checks work
    exactly like in its menu. Tabs that other addons add to DarkRP's menu stay reachable
    through "Classic menu" at the bottom of the sidebar.
]]

local D = LovelyHud.Draw
local S = D.S
local K = LovelyHud.Kit
local L = LovelyHud.L

local cvEnabled = GetConVar("lovelyhud_enabled")

local window
local original = {}    -- DarkRP's own F4 menu
local lastTab = "jobs" -- opens where you left it

local function Active()
    return LovelyHud.Config.F4Menu ~= false and DarkRP ~= nil and LovelyHud.IsSupported() and cvEnabled:GetBool()
end

------------------------------------------------------------------------
-- DarkRP's checks: who may take a job or buy something (as in its own menu)
------------------------------------------------------------------------

local function FailMessage(item, ply)
    local message = item.CustomCheckFailMsg
    if isfunction(message) then message = message(ply, item) end
    return isstring(message) and message ~= "" and message or L"Not available"
end

-- can, whether it has to do with you at all (DarkRP may hide it otherwise), why not
local function CanGetJob(job)
    local ply = LocalPlayer()
    local from = job.NeedToChangeFrom
    if isnumber(from) and ply:Team() ~= from or istable(from) and not table.HasValue(from, ply:Team()) then
        return false, true, isnumber(from) and L("Be {1} first", team.GetName(from)) or L"Needs another job first"
    end
    if job.customCheck and not job.customCheck(ply) then return false, true, FailMessage(job, ply) end
    if ply:Team() == job.team then return false, true, L"Your current job" end

    local max, count = job.max or 0, team.NumPlayers(job.team)
    if max ~= 0 and (max % 1 == 0 and count >= max or max % 1 ~= 0 and (count + 1) / player.GetCount() > max) then
        return false, false, L"No free slot"
    end

    local admin = job.admin or 0
    if admin == 1 and not ply:IsAdmin() then return false, true, L"Admins only" end
    if admin > 1 and not ply:IsSuperAdmin() then return false, true, L"Superadmins only" end
    return true
end

local function Slots(job)
    local max = job.max or 0
    local most = max == 0 and "∞" or max % 1 == 0 and tostring(max) or tostring(math.floor(max * player.GetCount()))
    return team.NumPlayers(job.team) .. "/" .. most
end

local function NeedsVote(job)
    if job.RequiresVote ~= nil then return job.RequiresVote(LocalPlayer(), job.team) == true end
    return job.vote == true
end

-- the model you'd get: the one you picked, else the job's first
local function JobModel(job)
    local ply = LocalPlayer()
    if isfunction(job.PlayerSetModel) then
        local model = job.PlayerSetModel(ply)
        if model then return model end
    end
    if not istable(job.model) then return job.model end

    local preferred = DarkRP.getPreferredJobModel and DarkRP.getPreferredJobModel(job.team)
    return preferred and table.HasValue(job.model, preferred) and preferred or job.model[1]
end

local function HasValue(t, v)
    return istable(t) and table.HasValue(t, v)
end

-- The shop tabs: where DarkRP keeps their items, which price field and hook they use, how they're bought
-- (titles are translated where they're shown)
local SHOP = {
    {
        id = "entities", title = "Entities", category = "entities", price = "price", hook = "canBuyCustomEntity",
        locked = function(item, job) return istable(item.allowed) and not table.HasValue(item.allowed, job) end,
        buy = function(item) RunConsoleCommand("DarkRP", item.cmd) end,
        info = function(item) return (item.max or 0) > 0 and L("Max {1}", item.max) or "" end,
    },
    {
        id = "weapons", title = "Weapons", category = "weapons", price = "pricesep", hook = "canBuyPistol",
        show = function(item) return item.separate end,
        locked = function(item, job) return GAMEMODE.Config.restrictbuypistol and not HasValue(item.allowed, job) end,
        buy = function(item) RunConsoleCommand("DarkRP", "buy", item.name) end,
        info = function() return L"Single weapon" end,
    },
    {
        id = "shipments", title = "Shipments", category = "shipments", price = "price", hook = "canBuyShipment",
        show = function(item) return not item.noship end,
        locked = function(item, job) return not HasValue(item.allowed, job) end,
        buy = function(item) RunConsoleCommand("DarkRP", "buyshipment", item.name) end,
        info = function(item) return item.amount and L("{1} pieces", item.amount) or "" end,
    },
    {
        id = "ammo", title = "Ammo", category = "ammo", price = "price", hook = "canBuyAmmo",
        locked = function() return false end,
        buy = function(item) RunConsoleCommand("DarkRP", "buyammo", item.id) end,
        info = function(item) return item.amountGiven and L("{1} rounds", item.amountGiven) or "" end,
    },
    {
        id = "vehicles", title = "Vehicles", category = "vehicles", price = "price", hook = "canBuyVehicle",
        locked = function(item, job) return istable(item.allowed) and not table.HasValue(item.allowed, job) end,
        buy = function(item) RunConsoleCommand("DarkRP", "buyvehicle", item.command or item.name) end,
        info = function() return "" end,
    },
}

-- can, whether it has to do with you, why not, what it costs, whether it's only the money
local function CanBuy(item, shop)
    local ply = LocalPlayer()
    if shop.locked(item, ply:Team()) then return false, true, L"Not for your job" end
    if item.customCheck and not item.customCheck(ply) then return false, true, FailMessage(item, ply) end

    local can, suppress, message, price = hook.Call(shop.hook, nil, ply, item)
    local base = item[shop.price] or 0
    local cost = price or item.getPrice and item.getPrice(ply, base) or base

    if not ply:canAfford(cost) then return false, false, L"Too expensive", cost, true end
    if can == false then return false, suppress, isstring(message) and message or L"Not available", cost end
    return true, nil, nil, cost
end

-- DarkRP's settings can hide what you can't get
local function Hidden(can, important)
    local config = GAMEMODE.Config
    return not can and (config.hideNonBuyable or important and config.hideTeamUnbuyable) == true
end

-- DarkRP's categories of a tab, with the items you may see in them
local function Categories(name, show)
    local out = {}
    for _, category in ipairs(DarkRP.getCategories()[name] or {}) do
        if not isfunction(category.canSee) or category.canSee(LocalPlayer()) then
            local items = {}
            for _, item in ipairs(category.members or {}) do
                if not show or show(item) then items[#items + 1] = item end
            end
            if #items > 0 then out[#out + 1] = { name = category.name, color = category.color, items = items } end
        end
    end
    return out
end

local function WeaponNames(job)
    local names = {}
    for _, class in ipairs(job.weapons or {}) do
        local info = weapons.Get(class)
        -- scripted weapons have a PrintName, GMod's own ones a language entry under their class
        local name = info and info.PrintName or language.GetPhrase(class)
        if string.sub(name, 1, 1) == "#" then name = language.GetPhrase(string.sub(name, 2)) end
        names[#names + 1] = name
    end
    table.sort(names)
    return names
end

------------------------------------------------------------------------
-- Cards
------------------------------------------------------------------------

-- Fades in a moment after the cards before it, and dims while it's not for you
local function Appear(card, order)
    card.born = RealTime() + math.min(order, 20) * 0.025
    card:SetAlpha(0)
    card.Think = function(self)
        local t = math.Clamp((RealTime() - self.born) / 0.25, 0, 1)
        self:SetAlpha(math.Round(255 * t * (self.dim and 0.45 or 1)))
    end
end

-- A card's background: rounded, a bit lighter on hover, flashes when clicked, shakes when it can't
local function PaintCard(ctx, card, w, h, selected)
    local c = ctx.c
    card.hover = K.Approach(card.hover, card:IsHovered() and 1 or 0, 14)
    card.sel = K.Approach(card.sel, selected and 1 or 0, 14)
    card.flash = K.Approach(card.flash, 0, 5)
    card.shake = K.Approach(card.shake, 0, 8)

    local r = S(12)
    D.RoundedBox(r, 0, 0, w, h, c.Track)
    if card.sel > 0.01 then D.RoundedBox(r, 0, 0, w, h, K.Tint(c.Accent, 40 * card.sel)) end
    if card.hover > 0.01 then D.RoundedBox(r, 0, 0, w, h, K.Tint(c.Text, 10 * card.hover)) end
    if card.flash > 0.01 then D.RoundedBox(r, 0, 0, w, h, K.Tint(c.Accent, 90 * card.flash)) end
    if card:IsDown() then D.RoundedBox(r, 0, 0, w, h, K.Tint(K.BLACK, 25)) end

    return math.Round(math.sin(RealTime() * 45) * S(4) * card.shake) -- sideways wobble
end

local function JobCard(ctx, parent, job, order)
    local c = ctx.c
    local card = vgui.Create("DButton", parent)
    card:SetText("")
    card.item, card.name = job, job.label or job.name or ""
    card.hover, card.sel, card.flash, card.shake = 0, 0, 0, 0
    Appear(card, order)

    local iconSize = S(44)
    local icon = K.ModelIcon(card, JobModel(job), iconSize, S(10))

    function card:Refresh()
        self.can, self.important, self.reason = CanGetJob(job)
        self.hidden = Hidden(self.can, self.important)
        self.dim = not self.can and self.important
    end
    card:Refresh()

    card.PerformLayout = function(_, _, h)
        icon:SetPos(S(18), math.floor((h - iconSize) / 2))
    end

    card.Paint = function(self, w, h)
        local dx = PaintCard(ctx, self, w, h, ctx.selectedJob == job)

        -- the job's color as a small bar on the left
        D.RoundedBox(S(2), S(7) + dx, S(14), S(4), h - S(28), job.color or c.Accent)

        local x = S(18) + iconSize + S(12) + dx
        local right = w - S(14) + dx
        local slots = Slots(job)
        local full = self.can == false and self.important == false
        local pillFont = "LovelyHud_Caption"
        local pw, ph = D.TextWidth(slots, pillFont) + S(14), S(20)
        D.RoundedBox(math.floor(ph / 2), right - pw, math.floor((h - ph) / 2), pw, ph, K.Tint(full and K.DANGER or c.Text, full and 40 or 16))
        D.Text(slots, pillFont, right - pw / 2, h / 2, full and K.DANGER or c.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local nameFont, smallFont = "LovelyHud_Value", "LovelyHud_Small"
        local nameH = D.FontHeight(nameFont)
        local y = math.floor((h - nameH - D.FontHeight(smallFont)) / 2)
        local maxW = right - pw - S(10) - x
        D.Text(D.FitText(self.name, nameFont, maxW), nameFont, x, y, c.Text)
        local salary = L("{1} salary", DarkRP.formatMoney(job.salary or 0)) .. (NeedsVote(job) and "  ·  " .. L"Vote" or "")
        D.Text(D.FitText(salary, smallFont, maxW), smallFont, x, y + nameH, c.TextDim)
    end

    card.DoClick = function(self) ctx.SelectJob(job) end
    card.DoDoubleClick = function(self) ctx.BecomeJob(job, self) end
    return card
end

local function ShopCard(ctx, parent, item, shop, order)
    local c = ctx.c
    local card = vgui.Create("DButton", parent)
    card:SetText("")
    card.item, card.name = item, item.label or item.name or ""
    card.hover, card.sel, card.flash, card.shake = 0, 0, 0, 0
    Appear(card, order)

    local iconSize = S(44)
    local icon = K.ModelIcon(card, item.model, iconSize, S(10), item.skin)

    function card:Refresh()
        self.can, self.important, self.reason, self.cost, self.poor = CanBuy(item, shop)
        self.hidden = Hidden(self.can, self.important)
        self.dim = not self.can and self.important
    end
    card:Refresh()

    card.PerformLayout = function(_, _, h)
        icon:SetPos(S(12), math.floor((h - iconSize) / 2))
    end

    card.Paint = function(self, w, h)
        local dx = PaintCard(ctx, self, w, h, false)

        -- price, turns into "Buy" while you point at it
        local priceFont = "LovelyHud_Value"
        local price = self.cost and DarkRP.formatMoney(self.cost) or ""
        local poor = self.poor == true
        local pw = math.max(D.TextWidth(price, priceFont), D.TextWidth(L"Buy", priceFont)) + S(20)
        local ph = S(30)
        local px, py = w - S(12) - pw + dx, math.floor((h - ph) / 2)
        local buy = self.can and self.hover or 0
        D.RoundedBox(math.floor(ph / 2), px, py, pw, ph, K.Tint(poor and K.DANGER or c.Money, 34))
        if buy > 0.01 then D.RoundedBox(math.floor(ph / 2), px, py, pw, ph, K.Tint(c.Accent, 255 * buy)) end
        if buy < 0.99 then
            D.Text(price, priceFont, px + pw / 2, h / 2, K.Tint(poor and K.DANGER or c.Money, 255 * (1 - buy)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        if buy > 0.01 then
            D.Text(L"Buy", priceFont, px + pw / 2, h / 2, K.Tint(ctx.p.solid, 255 * buy), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local x = S(12) + iconSize + S(12) + dx
        local maxW = px - S(10) - x
        local nameFont, smallFont = "LovelyHud_Value", "LovelyHud_Small"
        local nameH = D.FontHeight(nameFont)
        local y = math.floor((h - nameH - D.FontHeight(smallFont)) / 2)
        D.Text(D.FitText(self.name, nameFont, maxW), nameFont, x, y, c.Text)
        local note = self.can == false and not poor and self.reason or shop.info(item)
        D.Text(D.FitText(note or "", smallFont, maxW), smallFont, x, y + nameH, self.can == false and self.important and K.DANGER or c.TextDim)
    end

    card.DoClick = function(self)
        self:Refresh()
        if not self.can then
            self.shake = 1
            surface.PlaySound("buttons/button10.wav")
            return
        end
        self.flash = 1
        shop.buy(item)
        timer.Simple(0.6, function() if IsValid(ctx.frame) then ctx.RefreshPage() end end)
    end
    return card
end

------------------------------------------------------------------------
-- Pages: categories with a grid of cards
------------------------------------------------------------------------

local function Section(ctx, scroll, category, columns, cardH, makeCard, order)
    local c = ctx.c
    local caption = vgui.Create("EditablePanel", scroll)
    caption:Dock(TOP)
    caption:SetTall(S(28))
    caption.Paint = function(_, _, h)
        local dot = S(8)
        D.RoundedBox(math.floor(dot / 2), S(2), math.floor((h - dot) / 2), dot, dot, category.color or c.Accent)
        D.Text(D.Upper(category.name or ""), "LovelyHud_Caption", S(2) + dot + S(8), h / 2, c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local grid = vgui.Create("EditablePanel", scroll)
    grid:Dock(TOP)
    grid:DockMargin(0, 0, 0, S(14))
    local gap = S(8)
    local cards = {}
    for i, item in ipairs(category.items) do cards[i] = makeCard(grid, item, order + i) end
    grid.cards = cards

    -- only the cards that show, row by row
    function grid:Refit()
        local shown = 0
        for _, card in ipairs(cards) do
            if card:IsVisible() then shown = shown + 1 end
        end
        local lines = math.ceil(shown / columns)
        self:SetTall(math.max(lines * cardH + (lines - 1) * gap, 1))
        self:SetVisible(shown > 0)
        caption:SetVisible(shown > 0)
        self:InvalidateLayout()
        return shown
    end

    grid.PerformLayout = function(_, w)
        local cw = math.floor((w - gap * (columns - 1)) / columns)
        local i = 0
        for _, card in ipairs(cards) do
            if card:IsVisible() then
                card:SetPos((i % columns) * (cw + gap), math.floor(i / columns) * (cardH + gap))
                card:SetSize(cw, cardH)
                i = i + 1
            end
        end
    end

    return grid, #cards
end

-- A scrolling page of categories. page:Apply(query) hides cards (search, DarkRP's rules).
local function Page(ctx, parent, categories, columns, cardH, makeCard)
    local scroll = vgui.Create("DScrollPanel", parent)
    K.ThinScrollbar(scroll, ctx.c.Track)

    local grids, order = {}, 0
    for _, category in ipairs(categories) do
        local grid, count = Section(ctx, scroll, category, columns, cardH, makeCard, order)
        grids[#grids + 1] = grid
        order = order + count
    end

    function scroll:Apply(query)
        local total = 0
        for _, grid in ipairs(grids) do
            for _, card in ipairs(grid.cards) do
                local match = query == "" or string.find(string.lower(card.name), query, 1, true) ~= nil
                card:SetVisible(match and not card.hidden)
            end
            total = total + grid:Refit()
        end
        self.empty = total == 0
        self:GetCanvas():InvalidateLayout()
        self:InvalidateLayout()
    end

    -- new prices, free slots, money: cards check again, the page re-sorts when some (dis)appear
    function scroll:Refresh(query)
        local changed = false
        for _, grid in ipairs(grids) do
            for _, card in ipairs(grid.cards) do
                local was = card.hidden
                card:Refresh()
                changed = changed or was ~= card.hidden
            end
        end
        if changed then self:Apply(query) end
    end

    scroll.Paint = function(self, w)
        if not self.empty then return end
        D.Text(L"Nothing here for you right now", "LovelyHud_Value", w / 2, S(40), ctx.c.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    return scroll
end

------------------------------------------------------------------------
-- The job page on the right: model, description, weapons, become
------------------------------------------------------------------------

-- whole body in view with some room around it, turning slowly, standing idle.
-- w, h: size of the view
local function ShowModel(view, model, w, h)
    view:SetModel(model or "models/player/kleiner.mdl")
    local ent = view.Entity
    if not IsValid(ent) then return end

    local idle = ent:LookupSequence("idle_all_01")
    if idle and idle > 0 then ent:ResetSequence(idle) end
    view:SetAnimated(true)

    local mins, maxs = ent:GetRenderBounds()
    local center = (mins + maxs) * 0.5
    local height = math.max(maxs.z - mins.z, 1)

    -- the FOV goes from left to right: in a wide view less fits from top to bottom
    local fov = 30
    local halfHeight = math.atan(math.tan(math.rad(fov / 2)) * h / math.max(w, 1))
    view:SetFOV(fov)
    view:SetLookAt(center)
    view:SetCamPos(center + Vector(height * 1.35 / 2 / math.tan(halfHeight), 0, 0))
end

local function JobDetail(ctx, parent, w, h)
    local c = ctx.c
    local detail = vgui.Create("EditablePanel", parent)
    detail:SetSize(w, h)
    local stageH = math.min(S(240), math.floor(h * 0.4)) -- height of the model view
    local content, view

    detail.Paint = function(_, pw, ph)
        if IsValid(content) then return end
        D.Text(L"Pick a job", "LovelyHud_Value", pw / 2, ph / 2, c.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    function detail:Show(job)
        if IsValid(content) then content:Remove() end
        content, view = nil, nil
        if not job then return end

        -- slides in a little from the right while it fades in
        content = vgui.Create("EditablePanel", detail)
        content:SetSize(w, h)
        content:SetAlpha(0)
        content.anim = 0
        content.Think = function(self)
            self.anim = K.Approach(self.anim, 1, 10)
            if self.anim > 0.995 then self.anim = 1 end
            self:SetPos(math.Round((1 - self.anim) * S(16)), 0)
            self:SetAlpha(math.Round(255 * self.anim))
            -- 3D models don't fade with their parents (whole numbers: GMod cuts 254.9 to 254)
            if IsValid(view) then view:SetAlpha(math.Round(ctx.frame:GetAlpha() * self.anim)) end
        end

        -- the button at the bottom: become the job, start a vote, or why not
        local button = K.Button(ctx.p, content, "", "accent", function() ctx.BecomeJob(job) end)
        button:Dock(BOTTOM)
        button:SetTall(S(44))
        button.Think = function(self)
            local can, _, reason = CanGetJob(job)
            self.disabled = not can
            self.label = can and (NeedsVote(job) and L"Start vote" or L("Become {1}", job.label or job.name)) or reason
        end
        button:Think()

        -- the model, turning on a soft tile
        local stage = vgui.Create("EditablePanel", content)
        stage:Dock(TOP)
        stage:SetTall(stageH)
        stage.Paint = function(_, sw, sh) D.RoundedBox(S(14), 0, 0, sw, sh, c.Track) end
        view = K.ModelView(stage)
        view:Dock(FILL)
        ShowModel(view, JobModel(job), w, stageH)

        -- everything else scrolls together, so long texts and many models never get squeezed
        local body = vgui.Create("DScrollPanel", content)
        body:Dock(FILL)
        body:DockMargin(0, S(12), 0, S(12))
        K.ThinScrollbar(body, c.Track)
        local bodyW = w - S(16) -- room for the scrollbar

        -- name in the job's color, salary and slots below
        local title = vgui.Create("EditablePanel", body)
        title:Dock(TOP)
        title:SetTall(D.FontHeight("LovelyHud_Big") + D.FontHeight("LovelyHud_Small") + S(4))
        title.Paint = function(_, tw)
            local dot = S(10)
            local nameH = D.FontHeight("LovelyHud_Big")
            D.RoundedBox(math.floor(dot / 2), 0, math.floor((nameH - dot) / 2), dot, dot, job.color or c.Accent)
            D.Text(D.FitText(job.label or job.name or "", "LovelyHud_Big", tw - dot - S(10)), "LovelyHud_Big", dot + S(10), 0, c.Text)
            local line = L("{1} salary  ·  {2} players", DarkRP.formatMoney(job.salary or 0), Slots(job)) .. (NeedsVote(job) and "  ·  " .. L"Vote" or "")
            D.Text(line, "LovelyHud_Small", dot + S(10), nameH + S(2), c.TextDim)
        end

        local function Label(str, font, color, top)
            local label = vgui.Create("DLabel", body)
            label:Dock(TOP)
            label:DockMargin(0, top or 0, S(12), 0)
            label:SetFont(font)
            label:SetTextColor(color)
            label:SetWrap(true)
            label:SetAutoStretchVertical(true)
            label:SetText(str)
            return label
        end

        local description = string.Trim((string.gsub(DarkRP.deLocalise and DarkRP.deLocalise(job.description or "") or job.description or "", "\t", "")))
        if description ~= "" then Label(description, "LovelyHud_Small", c.TextDim, S(10)) end

        local guns = WeaponNames(job)
        if #guns > 0 then
            Label(D.Upper(L"Weapons"), "LovelyHud_Caption", c.TextDim, S(16))
            Label(table.concat(guns, ", "), "LovelyHud_Small", c.Text, S(4))
        end

        -- more than one model: pick yours
        if istable(job.model) and #job.model > 1 and not (isfunction(job.PlayerSetModel) and job.PlayerSetModel(LocalPlayer())) then
            Label(D.Upper(L"Model"), "LovelyHud_Caption", c.TextDim, S(16))

            local picker = vgui.Create("EditablePanel", body)
            picker:Dock(TOP)
            picker:DockMargin(0, S(8), 0, 0)

            local tiles = {}
            for _, model in ipairs(job.model) do
                local tile = vgui.Create("DButton", picker)
                tile:SetText("")
                tile:SetSize(S(46), S(46))
                tile.hover = 0
                local icon = K.ModelIcon(tile, model, S(40), S(9))
                icon:SetPos(S(3), S(3))
                tile.Paint = function(self, tw, th)
                    self.hover = K.Approach(self.hover, self:IsHovered() and 1 or 0, 14)
                    local picked = JobModel(job) == model
                    D.RoundedBox(S(12), 0, 0, tw, th, picked and c.Accent or K.Tint(c.Text, 14 + 20 * self.hover))
                end
                tile.DoClick = function()
                    DarkRP.setPreferredJobModel(job.team, model)
                    if IsValid(view) then ShowModel(view, model, w, stageH) end
                end
                tiles[#tiles + 1] = tile
            end
            picker:SetTall(K.Flow(tiles, 0, 0, bodyW, S(6)))
        end
    end

    return detail
end

------------------------------------------------------------------------
-- The window
------------------------------------------------------------------------

local function Build()
    local p = K.Palette()
    local c = p.c
    local W, H = math.min(S(1100), ScrW() - S(40)), math.min(S(700), ScrH() - S(40))
    local pad, headH, sideW = S(K.PAD), S(K.HEAD), S(200)
    local x0 = pad + sideW + S(34)
    local contentW, contentH = W - x0 - pad, H - headH - pad
    local ctx = { p = p, c = c }

    -- which tabs have something in them
    local tabs = {}
    local jobs = Categories("jobs")
    if #jobs > 0 then tabs[#tabs + 1] = { id = "jobs", title = "Jobs", categories = jobs } end
    for _, shop in ipairs(SHOP) do
        local categories = Categories(shop.category, shop.show)
        if #categories > 0 then tabs[#tabs + 1] = { id = shop.id, title = shop.title, categories = categories, shop = shop } end
    end
    -- how many things in a tab you get to see (DarkRP's rules may hide some)
    local function Count(tab)
        tab.count = 0
        for _, category in ipairs(tab.categories) do
            for _, item in ipairs(category.items) do
                local can, important
                if tab.shop then can, important = CanBuy(item, tab.shop) else can, important = CanGetJob(item) end
                if not Hidden(can, important) then tab.count = tab.count + 1 end
            end
        end
    end
    for _, tab in ipairs(tabs) do Count(tab) end

    local page, current, query = nil, nil, ""
    local nextRefresh = 0

    local frame = K.Window(p, {
        w = W, h = H,
        title = GetHostName(),
        subtitle = function()
            local ply = LocalPlayer()
            local job = ply.getDarkRPVar and ply:getDarkRPVar("job") or team.GetName(ply:Team())
            local money = ply.getDarkRPVar and ply:getDarkRPVar("money") or 0
            local salary = ply.getDarkRPVar and ply:getDarkRPVar("salary") or 0
            return L("{1}  ·  {2}  ·  {3} salary", tostring(job), DarkRP.formatMoney(money), DarkRP.formatMoney(salary))
        end,
        -- line between the tabs and the page
        paint = function(_, h)
            surface.SetDrawColor(p.line)
            surface.DrawRect(pad + sideW + S(17), headH, 1, h - headH - pad)
        end,
        toggleBind = "gm_showspare2",
        -- money, free slots and prices change: the page checks again twice a second
        think = function()
            if RealTime() < nextRefresh then return end
            nextRefresh = RealTime() + 0.5
            ctx.RefreshPage()
        end,
    })
    window = frame
    ctx.frame = frame

    function ctx.RefreshPage()
        if IsValid(page) then page.Refresh(query) end
        for _, tab in ipairs(tabs) do Count(tab) end
    end

    function ctx.BecomeJob(job, card)
        local can = CanGetJob(job)
        if not can then
            if card then card.shake = 1 end
            surface.PlaySound("buttons/button10.wav")
            return
        end
        RunConsoleCommand("darkrp", (NeedsVote(job) and "vote" or "") .. job.command)
        frame.Close()
    end

    --------------------------------------------------------------------
    -- Sidebar: the tabs, the selected one gets a gliding highlight

    local side = vgui.Create("EditablePanel", frame)
    side:SetPos(pad, headH)
    side:SetSize(sideW, contentH)

    local tabH, markY = S(44), nil
    local rows = {}
    side.Paint = function(_, w)
        local row = current and rows[current.id]
        if not IsValid(row) then return end
        local _, y = row:GetPos()
        markY = markY and K.Approach(markY, y, 16) or y
        D.RoundedBox(S(10), 0, markY, w, tabH, p.marked)
        D.RoundedBox(S(2), 0, markY + S(12), S(3), tabH - S(24), c.Accent)
    end

    local ShowTab
    local TAB_ICONS = { jobs = "job", weapons = "guns" } -- the others are named like their tab
    for i, tab in ipairs(tabs) do
        local icon = D.Icons[TAB_ICONS[tab.id] or tab.id]
        local row = vgui.Create("DButton", side)
        row:SetText("")
        row:SetPos(0, (i - 1) * (tabH + S(4)))
        row:SetSize(sideW, tabH)
        row.hover = 0
        row.Paint = function(self, w, h)
            self.hover = K.Approach(self.hover, self:IsHovered() and current ~= tab and 1 or 0, 14)
            if self.hover > 0.01 then D.RoundedBox(S(10), 0, 0, w, h, K.Tint(c.Text, 10 * self.hover)) end
            local size = S(18)
            D.Icon(icon, S(16) + size / 2, h / 2, size, current == tab and c.Accent or c.TextDim)
            local countText = tostring(tab.count)
            local titleX = S(16) + size + S(10)
            local titleW = w - titleX - S(14) - D.TextWidth(countText, "LovelyHud_Small") - S(8)
            D.Text(D.FitText(L(tab.title), "LovelyHud_Value", titleW), "LovelyHud_Value", titleX, h / 2, tab.count > 0 and c.Text or c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            D.Text(countText, "LovelyHud_Small", w - S(14), h / 2, c.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        row.DoClick = function() ShowTab(tab) end
        rows[tab.id] = row
    end

    -- DarkRP's own menu, for tabs other addons put there
    local classic = vgui.Create("DButton", side)
    classic:SetText("")
    classic:SetSize(sideW, S(30))
    classic:SetPos(0, contentH - S(30))
    classic.hover = 0
    classic.Paint = function(self, w, h)
        self.hover = K.Approach(self.hover, self:IsHovered() and 1 or 0, 14)
        D.Text(L"Classic menu", "LovelyHud_Small", S(16), h / 2, K.Mix(self.hover, c.TextDim, c.Text), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    classic.DoClick = function()
        frame.Close()
        if original.open then original.open() end
    end

    --------------------------------------------------------------------
    -- Search over the page

    local searchBox, search = K.Field(p, frame, L"Search")
    searchBox:SetPos(x0, headH)
    searchBox:SetSize(contentW, S(38))
    search.OnChange = function(self)
        query = string.lower(string.Trim(self:GetText()))
        if IsValid(page) then page.Apply(query) end
    end

    --------------------------------------------------------------------
    -- The page of the selected tab

    local area = vgui.Create("EditablePanel", frame)
    area:SetPos(x0, headH + S(50))
    area:SetSize(contentW, contentH - S(50))
    local areaW, areaH = contentW, contentH - S(50)

    ShowTab = function(tab)
        if current == tab then return end
        current, lastTab = tab, tab.id
        ctx.selectedJob = nil
        if IsValid(page) then page:Remove() end

        -- slides in a little from the right while it fades in
        page = vgui.Create("EditablePanel", area)
        page:SetSize(areaW, areaH)
        page:SetAlpha(0)
        page.anim = 0
        page.Think = function(self)
            self.anim = K.Approach(self.anim, 1, 10)
            if self.anim > 0.995 then self.anim = 1 end
            self:SetPos(math.Round((1 - self.anim) * S(16)), 0)
            self:SetAlpha(math.Round(255 * self.anim))
        end

        local list
        if tab.id == "jobs" then
            -- jobs: cards on the left, the selected job on the right
            local detailW = math.min(S(330), math.floor(areaW * 0.4))
            local detail = JobDetail(ctx, page, detailW, areaH)
            detail:SetPos(areaW - detailW, 0)

            list = Page(ctx, page, tab.categories, 2, S(66), function(grid, job, order) return JobCard(ctx, grid, job, order) end)
            list:SetPos(0, 0)
            list:SetSize(areaW - detailW - S(16), areaH)

            function ctx.SelectJob(job)
                if ctx.selectedJob == job then return end
                ctx.selectedJob = job
                detail:Show(job)
            end

            -- start with your own job, else the first one you can take
            local mine
            for _, category in ipairs(tab.categories) do
                for _, job in ipairs(category.items) do
                    if job.team == LocalPlayer():Team() then mine = job end
                end
            end
            ctx.SelectJob(mine or tab.categories[1].items[1])
        else
            local shop = tab.shop
            list = Page(ctx, page, tab.categories, 3, S(66), function(grid, item, order) return ShopCard(ctx, grid, item, shop, order) end)
            list:SetPos(0, 0)
            list:SetSize(areaW, areaH)
        end

        function page.Apply(q) list:Apply(q) end
        function page.Refresh(q) list:Refresh(q) end
        list:Apply(query)
    end

    -- open on the tab you used last
    local start = tabs[1]
    for _, tab in ipairs(tabs) do
        if tab.id == lastTab then start = tab end
    end
    if start then ShowTab(start) end
end

------------------------------------------------------------------------
-- Taking over from DarkRP
------------------------------------------------------------------------

local function Open()
    if IsValid(window) and not window.closing then
        window:MoveToFront()
        return
    end
    if IsValid(window) then window:Remove() end
    Build()
end

local function TakeOver()
    if not DarkRP or not DarkRP.openF4Menu or original.open then return end
    original.open, original.close, original.toggle = DarkRP.openF4Menu, DarkRP.closeF4Menu, DarkRP.toggleF4Menu

    function DarkRP.openF4Menu()
        if Active() then Open() else original.open() end
    end

    function DarkRP.closeF4Menu()
        if IsValid(window) then window.Close() end
        original.close()
    end

    function DarkRP.toggleF4Menu()
        if not Active() then return original.toggle() end
        if IsValid(window) and not window.closing then window.Close() else Open() end
    end
end

hook.Add("Initialize", "LovelyHud_F4", TakeOver)
hook.Add("InitPostEntity", "LovelyHud_F4", TakeOver)
if GAMEMODE then TakeOver() end -- this file was reloaded while playing


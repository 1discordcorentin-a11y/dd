-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/classes/cl_classes.lua
-- Class menu: HTML page (cl_classes_markup.lua) over the 3D stage shared with the F4 menu (!lib/cl_stage.lua).
-- Shows the classes of the side the player is on, and its rebirths (JailBreak.Rebirth, sh_classes.lua). Opened by the F4 menu once a side is
-- picked, and by itself once per side for a player who has no class there yet.
--   JailBreak:OpenClassMenu() -> true if the server was asked    JailBreak:CloseClassMenu() -> true if it was open
-- Between this menu and F4 the dark veil of the stage hides the map (Stage.Cover, !lib/cl_stage.lua).
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)

local panel, page, ready, stage, destroy, state
local selected, hovered = nil, nil
local side -- side of the open menu: "prisoner" or "guard"
local WANTED = 0 -- the menu waits for the answer of the server until this time

---------------------------------------------------------------------------
-- 3D characters: the model of the side, one pose and one tool per class
---------------------------------------------------------------------------
local PICKAXE = "models/weapons/w_mgs_pickaxe.mdl"
local LOOK = { -- pose fields: !lib/cl_stage.lua. Left arm at rest unless said otherwise.
    mineur = { pose = { R_UpperArm = { -.45, -.15, -.85 }, R_Forearm = { .02, -.8, .12 }, R_Hand = { .02, -.8, .22 }, roll = 32, curl = 60, head = -8 },
        model = PICKAXE },
    crocheteur = { pose = { R_UpperArm = { -.45, -.3, -.85 }, R_Forearm = { .05, -.7, .7 }, R_Hand = { .05, -.6, .8 }, curl = 50, head = -8 },
        tool = { shape = "lockpicks", rot = { 90, -8, 0 }, off = { -1, -2.5, 2 }, scale = 1.5 } },
    artificier = { pose = { R_UpperArm = { -.4, -.25, -.9 }, R_Forearm = { .45, -.8, .05 }, R_Hand = { .55, -.8, .05 }, curl = 25,
            L_UpperArm = { .4, -.25, -.9 }, L_Forearm = { -.45, -.8, .05 }, L_Hand = { -.55, -.8, .05 }, curlL = 25 },
        tool = { shape = "bomb", rot = { 70, 0, 0 }, off = { 1.4, -3, 1 }, scale = 1.35 } },
    medecin = { pose = { R_UpperArm = { -.4, -.2, -.9 }, R_Forearm = { -.1, -.8, -.25 }, R_Hand = { -.1, -.8, -.45 }, curl = 60, head = -8 },
        tool = { shape = "medkit", rot = { 90, 0, -12 }, off = { 0, -.5, -5.2 } } },
    bricoleur = { pose = { R_UpperArm = { -.5, -.2, -.85 }, R_Forearm = { -.1, -.75, .55 }, R_Hand = { -.1, -.65, .7 }, curl = 60, head = -8 },
        tool = { shape = "hammer", rot = { 90, 14, 0 }, off = { 0, -.6, 0 }, scale = 1.15 } },
    contrebandier = { pose = { R_UpperArm = { -.4, -.25, -.9 }, R_Forearm = { .3, -.9, -.05 }, R_Hand = { .35, -.9, 0 }, curl = 25,
            L_UpperArm = { .4, -.25, -.9 }, L_Forearm = { -.3, -.9, -.05 }, L_Hand = { -.35, -.9, 0 }, curlL = 25 },
        tool = { shape = "guncase", rot = { 78, 0, 0 }, off = { 3.6, -3.4, 1.2 } } },
    pickpocket = { pose = { R_UpperArm = { -.5, -.2, -.85 }, R_Forearm = { -.1, -.8, .42 }, R_Hand = { -.05, -.6, .7 }, curl = 38, head = -8 },
        tool = { shape = "keycard", rot = { 90, -10, 0 }, off = { .4, -1.4, 3.6 }, scale = 1.25 } },
    technicien = { pose = { R_UpperArm = { -.5, -.2, -.85 }, R_Forearm = { -.1, -.75, .55 }, R_Hand = { -.1, -.65, .7 }, curl = 60, head = -8 },
        tool = { shape = "wrench", rot = { 90, 16, 0 }, off = { 0, -.6, 0 }, scale = 1.15 } },
    geolier = { pose = { R_UpperArm = { -.45, -.3, -.85 }, R_Forearm = { .05, -.7, .7 }, R_Hand = { .05, -.6, .8 }, curl = 55, head = -8 },
        tool = { shape = "handcuffs", rot = { 90, 0, 0 }, off = { 0, -1.6, 0 }, scale = 1.35 } },
    electricien = { pose = { R_UpperArm = { -.22, -.62, -.62 }, R_Forearm = { .22, -.85, .3 }, R_Hand = { .12, -1, .12 }, curl = 55, head = -4 },
        model = "models/weapons/cg_ocrp2/w_taser.mdl" },
}
LOOK.secouriste = LOOK.medecin
LOOK.antiemeute = { pose = { R_UpperArm = { -.4, -.35, -.85 }, R_Forearm = { .35, -.9, .1 }, R_Hand = { .3, -.9, .2 }, curl = 60, head = -4 },
    tool = { shape = "shield", rot = { 90, 0, 0 }, off = { 5, -3, -4 } } }
LOOK.douanier = { pose = LOOK.pickpocket.pose, tool = { shape = "detector", rot = { 90, 14, 0 }, off = { 0, -.6, 0 }, scale = 1.15 } }
LOOK.intervention = { pose = LOOK.contrebandier.pose, tool = { shape = "ram", rot = { 78, 0, 0 }, off = { 3.6, -3.4, 1.2 } } }
LOOK.armurier = { pose = LOOK.crocheteur.pose, tool = { shape = "magazine", rot = { 90, -8, 0 }, off = { 0, -1.6, 2 }, scale = 1.35 } }
LOOK.docker = { pose = LOOK.contrebandier.pose, tool = { shape = "crate", rot = { 78, 0, 0 }, off = { 3.6, -4.6, 1.4 } } }
LOOK.meneur = { pose = LOOK.crocheteur.pose, tool = { shape = "megaphone", rot = { 90, 0, 24 }, off = { 0, -1, 3 }, scale = 1.15 } }

local function FullPose(fields)
    local p = { L_UpperArm = { .35, .1, -.95 }, L_Forearm = { .15, -.35, -.9 }, L_Hand = { .1, -.35, -.95 }, curlL = 25 }
    for k, v in pairs(fields) do p[k] = v end
    return JailBreak.Stage.Pose(p)
end

-- Layout of the page (cl_classes_markup.lua, fit()): a 1080p screen zoomed by z. The characters are placed with the same numbers.
local UNIT = 10.27               -- page pixels for one game unit
local COLUMN = 500               -- page pixels for each class: the line is wider than the screen and slides (mouse wheel, arrows)
local MARGIN = 96                -- left and right margins of the page
local HEAD_Y, HEAD_Z = 205, 75   -- the top of the heads (75 units) sits at 205 px
local function Zoom(w, h) return math.min(w / 1600, h / 1080) end

-- Page pixels: left edge of the first column, and how far the line can slide (0 = everybody fits, the line is centered)
local function Line(w, h, count)
    local width, line = w / Zoom(w, h), count * COLUMN
    local slide = math.max(0, line + 2 * MARGIN - width)
    return slide > 0 and MARGIN or (width - line) / 2, slide
end

local function SideModel()
    local m = team.GetModels(side == "guard" and TEAM_GUARD or TEAM_PRISONER)
    return istable(m) and m[1] or m
end

local function BuildActors(w, h)
    local classes = JailBreak.ClassSides[side]
    local left = Line(w, h, #classes) - w / Zoom(w, h) / 2 -- from the middle of the screen
    local model = SideModel()
    local bodygroups = JailBreak:BodygroupLook(model, JailBreak:SpawnLook(side == "guard" and TEAM_GUARD or TEAM_PRISONER)) -- as he spawns, like in F4
    local actors = {}
    destroy = {}
    for i, c in ipairs(classes) do
        local look = LOOK[c.id]
        local pose = FullPose(look.pose)
        local held = { model = look.model }
        if look.tool then
            local draw, free = JailBreak:ClassToolDraw(look.tool, pose)
            held = { draw = draw }
            destroy[#destroy + 1] = free
        end
        actors[i] = {
            id = c.id, model = model, color = JailBreak:ThemeColor(side), bodygroups = bodygroups,
            x = (left + (i - .5) * COLUMN) / UNIT, yaw = 10, yawReady = 6, step = 12,
            rest = pose, held = held,
        }
    end
    return actors
end

-- Mugshot wall behind the characters: one line every 10 cm, a brighter one with its number every 20 cm
surface.CreateFont("JB_ClassWall", { font = "Barlow Condensed", size = math.max(12, math.Round(ScrH() / 1080 * 24)), weight = 700, extended = true })
local function Wall(w, h, k)
    local z = Zoom(w, h)
    surface.SetDrawColor(44, 55, 64, 150 * k)
    surface.DrawRect(0, 0, w, 800 * z)
    for i = 0, 20 do
        local top = HEAD_Y - 29 + i * 39 -- the 180 cm line crosses the foreheads
        if top > 790 then break end
        local y = math.Round(top * z)
        local main = i % 2 == 0
        surface.SetDrawColor(232, 237, 242, (main and 34 or 14) * k)
        surface.DrawRect(0, y, w, main and math.max(1, math.Round(2 * z)) or 1)
        if main then
            draw.SimpleText(tostring(200 - i * 10), "JB_ClassWall", 26 * z, y - 4 * z, Color(232, 237, 242, 107 * k), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        end
    end
end

-- Camera that puts one unit on UNIT page pixels and the heads at HEAD_Y
local function StageOptions(w, h)
    local px = UNIT * Zoom(w, h)
    local look = HEAD_Z - (h / 2 - HEAD_Y * Zoom(w, h)) / px
    return { width = 0, height = h / 2 / px, lookZ = look, eyeZ = look + 6, backdrop = Wall }
end

---------------------------------------------------------------------------
-- Data for the page
---------------------------------------------------------------------------
local function Seconds(n) return (string.gsub(tostring(n), "%.", ",")) .. " s" end
local function Money(n) return (string.gsub(string.Comma(n), ",", " ")) .. " $" end

-- Is this class in the open menu? (ids come from the page)
local function Listed(id)
    local c = JailBreak.ClassById[id]
    return c ~= nil and c.side == side
end

-- a = without the class, b = at his level in this class, full = at level 10 when it still grows
local function Perks()
    local cfg, esc, pol = JailBreak.ClassConfig, JailBreak.EscapeConfig, JailBreak.PoliceConfig
    local crate, run = JailBreak.Warehouse.value, JailBreak.Movement.run
    local uses = weapons.Get("weapon_jb_crowbar").MaxUses
    local at = function(id, key) return JailBreak:ClassPerkAt(key, JailBreak:ClassLevel(id, state.counts[id] or 0)) end
    local function Percent(n) return math.Round(n * 100) .. " %" end
    local function HP(n) return "+" .. n .. " PV" end
    return {
        mineur = { perk = "Argent par roche", a = Money(state.rock), b = Money(math.max(state.rock, cfg.minerRock)),
            txt = "Le lingot d'or reste à " .. Money(state.gold) .. " pour tout le monde." },
        crocheteur = { perk = "Crocheter une porte rouge", a = Seconds(esc.lockpickTime), b = Seconds(at("crocheteur", "lockpickTime")), full = Seconds(cfg.lockpickTime),
            txt = "Chaque crochet ouvre " .. cfg.lockpickDoors .. " portes avant de casser, au lieu d'une." },
        artificier = { perk = "Poser une bombe seul", a = Seconds(esc.bombPlantTime), b = Seconds(at("artificier", "bombPlantTime")), full = Seconds(cfg.bombPlantTime),
            txt = "À l'établi avec un allié à côté de toi, tu reçois 2 bombes au lieu d'une." },
        medecin = { perk = "Soigner un allié", a = "Impossible", b = HP(at("medecin", "healOther")), full = HP(cfg.healOther),
            txt = "Trousse gratuite dès le spawn : 1 soin toutes les " .. Seconds(cfg.medkitWait) .. ". Ou tes antidouleurs." },
        bricoleur = { perk = "Obstacles par outil", a = tostring(uses), b = tostring(uses + cfg.handymanUses),
            txt = "Seulement le premier outil de chaque vie : pied-de-biche, pince ou marteau." },
        contrebandier = { perk = "Arme principale à l'établi", a = state.kits.primary .. " kits", b = (state.kits.primary - cfg.smugglerKits) .. " kits",
            txt = "Le pistolet passe de " .. state.kits.pistol .. " à " .. (state.kits.pistol - cfg.smugglerKits) .. " kits." },
        pickpocket = { perk = "Voler la carte d'un gardien", a = "Impossible", b = Percent(at("pickpocket", "pickpocketChance")), full = Percent(cfg.pickpocketChance),
            txt = "Maintiens E " .. Seconds(cfg.pickpocketTime) .. " dans son dos. Un essai par gardien toutes les " .. math.Round(cfg.pickpocketWait / 60) .. " min." },
        technicien = { perk = "Obstacles par clé", a = tostring(esc.repairObstacles), b = tostring(at("technicien", "repairObstacles")), full = tostring(cfg.repairObstacles),
            txt = "Il répare aussi plus vite : " .. Seconds(at("technicien", "repairTime")) .. " au lieu de " .. Seconds(esc.repairTime) .. ", " .. Seconds(cfg.repairTime) .. " au niveau 10." },
        geolier = { perk = "Menotter un détenu", a = Seconds(pol.cuffTime), b = "Immédiat",
            txt = at("geolier", "cuffStreak") .. " détenus d'affilée, puis " .. Seconds(cfg.cuffRecharge) .. " de recharge."
                .. (at("geolier", "cuffStreak") < cfg.cuffStreak and " " .. cfg.cuffStreak .. " d'affilée au niveau 10." or "") },
        electricien = { perk = "Recharger le taser", a = Seconds(pol.taserRecharge), b = Seconds(at("electricien", "taserRecharge")), full = Seconds(cfg.taserRecharge),
            txt = "Le détenu reste au sol " .. Seconds(at("electricien", "stunTime")) .. " au lieu de " .. Seconds(pol.stunTime) .. ", " .. Seconds(cfg.stunTime) .. " au niveau 10." },
        secouriste = { perk = "Soigner un gardien", a = "Impossible", b = HP(at("secouriste", "healGuard")), full = HP(cfg.healGuard),
            txt = "Trousse gratuite dès le spawn : 1 soin toutes les " .. Seconds(cfg.medkitWait) .. ". Ou tes antidouleurs." },
        antiemeute = { perk = "Deagle dans la tête", a = "Mortel", b = cfg.riotDamage .. " dégâts",
            txt = "Son casque encaisse " .. at("antiemeute", "riotBullets") .. " balles au lieu d'une"
                .. (at("antiemeute", "riotBullets") < cfg.riotBullets[2][2] and ", " .. cfg.riotBullets[2][2] .. " au niveau " .. cfg.riotBullets[2][1] or "") .. ". Chacune fait " .. cfg.riotDamage .. " dégâts." },
        douanier = { perk = "Par outil confisqué", a = Money(0), b = Money(at("douanier", "customsPay")), full = Money(cfg.customsPay),
            txt = "Menotte un détenu qui porte des outils. Le même détenu paie une fois toutes les 3 min." },
        intervention = { perk = "Vitesse de course", a = "Normale", b = "+" .. Percent(at("intervention", "runBonus")), full = "+" .. Percent(cfg.runBonus[3][2]), fullAt = cfg.runBonus[3][1],
            txt = "Tout le temps, sans condition. +" .. Percent(cfg.runBonus[2][2]) .. " au niveau " .. cfg.runBonus[2][1] .. ", +" .. Percent(cfg.runBonus[3][2]) .. " au niveau " .. cfg.runBonus[3][1] .. "." },
        armurier = { perk = "Vitesse de recharge", a = "Normale", b = "+" .. Percent(at("armurier", "reloadSpeed")), full = "+" .. Percent(cfg.reloadSpeed),
            txt = "Avec toutes les armes à feu. À +50 %, une recharge de 3 s n'en dure plus que 2." },
        docker = { perk = "Argent par caisse livrée", a = Money(crate), b = Money(math.Round(crate * (1 + at("docker", "crateBonus")))), full = Money(math.Round(crate * (1 + cfg.crateBonus))),
            txt = "Les caisses scellées aussi. Les caisses se livrent au quai, une fois évadé." },
        meneur = { perk = "Vitesse des alliés proches", a = "Normale", b = "+" .. Percent(at("meneur", "leadRun")), full = "+" .. Percent(cfg.leadRun),
            txt = "À moins de " .. math.Round(cfg.leadRange * 0.01905) .. " m de toi. Plusieurs Meneurs ne s'additionnent pas." },
    }
end

-- Rewards of the class levels, in order (JailBreak.ClassLevels). icon = the class icon is drawn before the text
local function Rewards(c)
    local L = JailBreak.ClassLevels
    local list = {
        { n = L.steps[1], t = "Titre « " .. c.titles[1] .. " »" },
        { n = L.steps[2], t = "Icône dans le TAB", icon = true },
        { n = L.steps[3], t = "Titre « " .. c.titles[2] .. " »" },
    }
    for n, coins in SortedPairs(L.coins) do list[#list + 1] = { n = n, t = coins .. " coins" } end
    list[#list + 1] = { n = L.max, t = "Badge « Légende »" }
    return list
end

-- Rebirths of the side: groups to open, and what each class of the present group still asks for. nil = system off
local function RebirthData()
    if not JailBreak:RebirthOn() then return nil end
    local R, n = JailBreak.Rebirth, JailBreak:Rebirths(LocalPlayer(), side)
    local out = { n = n, max = R.max, level = R.level, groups = {}, todo = {} }
    for g = 0, R.max do out.groups[g + 1] = {} end
    for _, c in ipairs(JailBreak.ClassSides[side]) do
        table.insert(out.groups[c.group + 1], { id = c.id, name = c.name })
        if c.group == n and n < R.max then
            local count, progress, quests = state.counts[c.id] or 0, state.quests[c.id] or {}, {}
            for i, q in ipairs(JailBreak.ClassQuests[c.id] or {}) do
                local div = q.event == "time" and 60 or 1
                quests[i] = { name = q.name, p = math.floor((progress[q.event] or 0) / div), t = q.target / div }
            end
            out.todo[#out.todo + 1] = { id = c.id, name = c.name, unit = c.unit, count = count, need = JailBreak.ClassNeeds[c.id][R.level], level = JailBreak:ClassLevel(c.id, count),
                quests = quests, ready = JailBreak:RebirthReady(c.id, count, progress, n) }
        end
    end
    return out
end

local function PlayersPerClass()
    local n = {}
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= LocalPlayer() then
            local id = JailBreak:GetClass(ply)
            n[id] = (n[id] or 0) + 1
        end
    end
    return n
end

local waited -- what the page says now: a class picked waits for the next life (JailBreak:ClassPickWaits)
local function Push()
    if not ready or not state or not IsValid(page) then return end
    local perks, players, list = Perks(), PlayersPerClass(), {}
    for i, c in ipairs(JailBreak.ClassSides[side]) do
        local p, count = perks[c.id], state.counts[c.id] or 0
        local level, needs = JailBreak:ClassLevel(c.id, count), JailBreak.ClassNeeds[c.id]
        list[i] = { id = c.id, name = c.name, short = c.short, unit = c.unit, level = level, from = needs[level], to = needs[level + 1], rewards = Rewards(c),
            count = count, players = players[c.id] or 0, perk = p.perk, a = p.a, b = p.b, full = p.full ~= p.b and p.full or nil, fullAt = p.fullAt or JailBreak.ClassLevels.full,
            locked = JailBreak:ClassLocked(LocalPlayer(), c.id), best = JailBreak:ClassLevel(c.id, state.best[c.id] or 0), txt = p.txt }
        if stage then stage:SetOff(c.id, list[i].locked ~= nil) end -- in the dark
    end
    local left, slide = Line(ScrW(), ScrH(), #list)
    waited = JailBreak:ClassPickWaits(LocalPlayer())
    JailBreak.UI:Push(page, "classes", { side = side, column = COLUMN, left = left, slide = slide, list = list, cur = state.cur, next = state.next, reb = RebirthData(),
        wait = waited })
end

local function Send(id)
    net.Start("JailBreak:ClassPick")
    net.WriteString(id)
    net.SendToServer()
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------
function JailBreak:CloseClassMenu()
    WANTED = 0
    if not IsValid(panel) then return false end
    if stage then stage:Remove() end
    for _, free in ipairs(destroy or {}) do free() end
    panel:Remove()
    panel, page, ready, stage, destroy, selected, hovered, side = nil, nil, false, nil, nil, nil, nil, nil
    return true
end

local function Refocus()
    if stage then stage:Focus(hovered or selected) end
end

-- After "Jouer": the scene goes dark, then the game comes out of the dark. The dark veil of the stage does it, because a
-- character drawn half transparent loses his neck and his hands (cl_stage.lua).
local LEAVE_WAIT, LEAVE_DARK, LEAVE_SHOW = .25, .3, .7 -- seconds: the chosen character lights up, dark, the game appears
local leaving
local function Leave(id)
    if leaving == panel then return end -- several clicks
    local opened = panel
    leaving = opened
    local name = JailBreak.ClassById[id].name
    local now = JailBreak:GetClass(LocalPlayer())
    local text = now == id and "Tu restes " .. name
        or JailBreak:ClassPickWaits(LocalPlayer()) and "Tu seras " .. name .. " à ta prochaine vie"
        or "Tu es maintenant " .. name
    timer.Simple(LEAVE_WAIT, function()
        if not IsValid(opened) or opened ~= panel then return end -- closed meanwhile (F4, Escape, shot at)
        JailBreak.Stage.Cover(LEAVE_DARK)
        JailBreak.Stage.Covered(function()
            if IsValid(opened) and opened == panel then
                JailBreak:CloseClassMenu()
                notification.AddLegacy(text, NOTIFY_GENERIC, 6)
            end
            JailBreak.Stage.Uncover(0, LEAVE_SHOW)
        end)
    end)
end

local function Show()
    JailBreak:CloseClassMenu()
    side = JailBreak:ClassSide(LocalPlayer())
    if not side then return JailBreak.Stage.Uncover() end
    JailBreak.ClassAsked[side] = true
    local w, h = ScrW(), ScrH()
    selected = state.next ~= "" and state.next or state.cur ~= "" and state.cur or JailBreak.ClassSides[side][1].id

    panel = vgui.Create("EditablePanel")
    JailBreak.UI:Track("classes", panel, function() JailBreak:CloseClassMenu() end)
    panel:SetPos(0, 0)
    panel:SetSize(w, h)
    panel:MakePopup()
    panel:SetKeyboardInputEnabled(false)

    stage = JailBreak.Stage:New(StageOptions(w, h))
    stage:SetActors(BuildActors(w, h))
    Refocus()
    panel.Paint = function(_, pw, ph) if stage then stage:Paint(pw, ph) end end

    page = vgui.Create("DHTML", panel)
    JailBreak.UI:Track("classes_page", page)
    page:SetPos(0, 0)
    page:SetSize(w, h)
    page:SetAllowLua(false)
    page.OnDocumentReady = function(self)
        self:AddFunction("jb", "hover", function(id) hovered = JailBreak.ClassById[id] and id or nil Refocus() end)
        -- The page decides where the line goes, in page pixels; both sides then slide with the same formula
        self:AddFunction("jb", "scroll", function(px, now)
            px = tonumber(px)
            if stage and px then stage:ScrollTo(px / UNIT, now == true) end
        end)
        self:AddFunction("jb", "select", function(id) if Listed(id) then selected = id Refocus() end end)
        self:AddFunction("jb", "pick", function(id)
            if not Listed(id) or JailBreak:ClassLocked(LocalPlayer(), id) then return end
            Send(id)
            if stage then stage:Flash(id) end
            surface.PlaySound("buttons/button9.wav")
            Leave(id)
        end)
        self:AddFunction("jb", "rebirth", function(id) -- already confirmed in the page; the server checks everything again
            if not Listed(id) then return end
            net.Start("JailBreak:ClassRebirth")
            net.WriteString(id)
            net.SendToServer()
        end)
        -- One frame later: a page is never removed while its JavaScript is still running
        self:AddFunction("jb", "back", function()
            timer.Simple(0, function()
                if not JailBreak.OpenTeamMenu then return end
                JailBreak.Stage.Cover()
                JailBreak.Stage.Covered(function()
                    if not IsValid(panel) then return end -- closed meanwhile
                    JailBreak:OpenTeamMenu()
                    JailBreak:CloseClassMenu()
                end)
            end)
        end)
        self:AddFunction("jb", "close", function() timer.Simple(0, function() JailBreak:CloseClassMenu() end) end)
        ready = true
        Push()
        JailBreak.Stage.Uncover(.15) -- when coming from F4
    end
    local m = JailBreak.ClassMarkup
    page:SetHTML(JailBreak.UI:Document(m.body, m.css, (JailBreak.ClassIconJS or "") .. m.js))

    if JailBreak.CloseTeamMenu then JailBreak:CloseTeamMenu() end -- F4 waited under this window
end

function JailBreak:OpenClassMenu()
    local ply = LocalPlayer()
    if IsValid(panel) or not IsValid(ply) or ply:GetNW2Bool("jb_editing") then return end
    if not self:ClassSide(ply) then return end
    WANTED = RealTime() + 3
    Send("") -- asks for the state, the window opens with the answer
    return true
end

net.Receive("JailBreak:ClassState", function()
    local s = { cur = net.ReadString(), next = net.ReadString(), counts = {}, best = {}, quests = {} }
    for _, c in ipairs(JailBreak.Classes) do
        s.counts[c.id], s.best[c.id], s.quests[c.id] = net.ReadUInt(32), net.ReadUInt(32), {}
        for _, q in ipairs(JailBreak.ClassQuests[c.id] or {}) do s.quests[c.id][q.event] = net.ReadUInt(24) end
    end
    s.rock, s.gold = net.ReadUInt(16), net.ReadUInt(16)
    s.kits = { primary = net.ReadUInt(8), pistol = net.ReadUInt(8) }
    state = s
    if IsValid(panel) then
        if JailBreak:ClassSide(LocalPlayer()) == side then Push() end -- else: closed by the watch below
    elseif RealTime() < WANTED then
        JailBreak.Stage.Covered(function() if RealTime() < WANTED then Show() end end)
    end
end)

-- Escape closes the window instead of opening the game menu
JailBreak.AddHook("OnPauseMenuShow", function(self)
    if self:CloseClassMenu() then return false end
end, "Classes_Escape")
JailBreak.AddHook("OnScreenSizeChanged", function(self) self:CloseClassMenu() end, "Classes_Resize")

-- Shot at while choosing, or on another side: back to the game at once
local lastHealth = 0
timer.Create("JailBreak:Classes_Watch", .2, 0, function()
    local ply = LocalPlayer()
    if not IsValid(panel) or not IsValid(ply) then lastHealth = 0 return end
    local total = ply:Health() + ply:Armor()
    if total < lastHealth or JailBreak:ClassSide(ply) ~= side then JailBreak:CloseClassMenu()
    elseif JailBreak:ClassPickWaits(ply) ~= waited then Push() end -- the seconds after the spawn are over
    lastHealth = total
end)

---------------------------------------------------------------------------
-- No class on this side yet: the menu opens by itself, once per side and per connection, after the join menu
---------------------------------------------------------------------------
JailBreak.ClassAsked = istable(JailBreak.ClassAsked) and JailBreak.ClassAsked or {} -- side -> already shown
local joined = RealTime()
timer.Create("JailBreak:Classes_First", 1, 0, function()
    local ply = LocalPlayer()
    if not IsValid(ply) then joined = RealTime() return end
    if ply:GetNW2Bool("jb_intro") then JailBreak.ClassSawIntro = true return end
    if not JailBreak.ClassSawIntro and RealTime() - joined < 15 then return end -- the join menu is not there yet
    local mine = JailBreak:ClassSide(ply)
    if not mine or JailBreak.ClassAsked[mine] or JailBreak:GetClass(ply) ~= "" or not ply:Alive() or vgui.CursorVisible() or gui.IsGameUIVisible() then return end
    if ply:GetNW2Bool("jb_editing") or (JailBreak.OnDuty and JailBreak:OnDuty(ply)) then return end
    JailBreak.ClassAsked[mine] = true
    JailBreak:OpenClassMenu()
end)

concommand.Add("jb_classes", function() JailBreak:OpenClassMenu() end) -- test: opens the menu by hand


-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/dealer/cl_dealer_ui.lua
-- Weapon dealer window in HTML. Opened by the server (net "JailBreak:Dealer_Open") when the player talks to a dealer.
-- cl_ files load before sh_dealer.lua: share the table now, sh_dealer.lua fills it
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
JailBreak.Dealer = JailBreak.Dealer or {}
local D = JailBreak.Dealer
local panel, ready, current = nil, false, nil
local lastMoney

-- Weapon stats from 1 to 10, relative to the best weapon of the catalogue (ArcCW values)
local statCache
local function RawStats(class)
    local w = weapons.GetStored(class)
    if not w then return nil end
    local dmg = (tonumber(w.Damage) or 0) * math.max(1, tonumber(w.Num) or 1)
    local rate = (tonumber(w.Delay) or 0) > 0 and 60 / w.Delay or 0
    local range = tonumber(w.Range) or 0
    local acc = 1 / math.max(0.2, tonumber(w.AccuracyMOA) or 10)
    return { dmg, rate, range, acc }
end
local function Stats()
    if statCache then return statCache end
    local raw, max = {}, { 0.001, 0.001, 0.001, 0.001 }
    for _, it in ipairs(D.Items) do
        if it.cat == "weapons" and not it.stats then
            local r = RawStats(it.id)
            if r then
                raw[it.id] = r
                for i = 1, 4 do max[i] = math.max(max[i], r[i]) end
            end
        end
    end
    statCache = {}
    for _, it in ipairs(D.Items) do
        if it.stats then
            statCache[it.id] = it.stats
        elseif raw[it.id] then
            local s = {}
            for i = 1, 4 do s[i] = math.Clamp(math.Round(10 * raw[it.id][i] / max[i]), 1, 10) end
            statCache[it.id] = s
        end
    end
    return statCache
end

local function Items()
    local stats = Stats()
    local out = {}
    for _, e in ipairs(current.offer or {}) do
        local it = D.ById[e.id]
        if it then
            local row = {
                id = it.id, cat = it.cat, grp = it.grp, pic = it.pic, name = D:ItemName(it), desc = it.desc or "",
                price = e.price, left = e.left, uses = it.uses,
            }
            if it.cat == "weapons" then
                row.kind = JailBreak:WeaponKind(it.id)
                row.stats = stats[it.id]
            elseif it.cat == "atts" then
                row.fits = {}
                for _, class in ipairs(D:AttachmentFits(it.id)) do
                    local w = D.ById[class]
                    row.fits[#row.fits + 1] = { class = class, name = w and D:ItemName(w) or ((weapons.GetStored(class) or {}).PrintName or class) }
                end
            end
            out[#out + 1] = row
        end
    end
    return out
end

local function Carry(ply)
    local guns = {}
    for _, wep in ipairs(ply:GetWeapons()) do guns[#guns + 1] = wep:GetClass() end
    return {
        heavy = JailBreak:CountWeaponKind(ply, "heavy"), pistol = JailBreak:CountWeaponKind(ply, "pistol"),
        tools = JailBreak:ToolCount(ply), maxTools = JailBreak.MaxTools,
        maxHeavy = JailBreak.WeaponLimits.heavy, maxPistol = JailBreak.WeaponLimits.pistol, guns = guns,
    }
end

local function Data()
    local ply = LocalPlayer()
    local who = {}
    for _, key in ipairs({ "escaped", "prisoner", "guard" }) do
        if current.teams and current.teams[key] then who[#who + 1] = key end
    end
    return {
        role = JailBreak:TeamThemeKey(ply:Team()),
        name = IsValid(current.ent) and current.ent:GetNW2String("jb_name", D.Name) or D.Name,
        money = ply:GetNW2Int("jb_money", 0),
        cats = D.Categories,
        items = current.items,
        blocked = current.blocked or {},
        owned = ply.ArcCW_AttInv or {},
        carry = Carry(ply),
        teams = who,
        restock = current.restock or 0,
    }
end

local function Push()
    if not ready or not IsValid(panel) or not current then return end
    JailBreak.UI:Push(panel, "dealer", Data())
end

function JailBreak:CloseDealer()
    if IsValid(panel) then panel:Remove() end
    panel, ready, current = nil, false, nil
end

local function SetState(state)
    current.offer = state.offer
    current.blocked = state.blocked
    current.teams = state.teams
    current.restock = state.restock
    current.items = Items()
end

function JailBreak:OpenDealer(ent, state)
    self:CloseDealer()
    current = { ent = ent }
    SetState(state)
    lastMoney = nil

    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("dealer", panel, function() JailBreak:CloseDealer() end)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    panel:MakePopup()
    panel:SetKeyboardInputEnabled(false)
    panel.OnDocumentReady = function(self)
        self:AddFunction("jb", "buy", function(id)
            if not current or not IsValid(current.ent) then return end
            net.Start("JailBreak:Dealer_Buy")
            net.WriteEntity(current.ent)
            net.WriteString(tostring(id))
            net.SendToServer()
        end)
        self:AddFunction("jb", "close", function() JailBreak:CloseDealer() end)
        ready = true
        Push()
    end
    -- Keep DHTML's own Think: it runs the queued JavaScript
    local baseThink = panel.Think
    panel.Think = function(s)
        if baseThink then baseThink(s) end
        local money = LocalPlayer():GetNW2Int("jb_money", 0)
        if money ~= lastMoney then lastMoney = money; Push() end
    end
    local m = self.DealerMarkup
    panel:SetHTML(self.UI:Document(m.body, m.css, m.js))
end

JailBreak.AddHook("OnPauseMenuShow", function(self)
    if IsValid(panel) then
        self:CloseDealer()
        return false
    end
end, "Dealer_Escape")

JailBreak.AddHook("PlayerBindPress", function(self, ply, bind, pressed)
    if pressed and IsValid(panel) and string.find(bind, "+use", 1, true) then
        self:CloseDealer()
        return true
    end
end, "Dealer_UseCloses")

timer.Create("JailBreak:Dealer_Distance", 0.5, 0, function()
    if not IsValid(panel) or not current then return end
    local ply = LocalPlayer()
    if not IsValid(current.ent) or not ply:Alive() or ply:GetPos():Distance(current.ent:GetPos()) > D.USE_DISTANCE + 20 then
        JailBreak:CloseDealer()
    end
end)

net.Receive("JailBreak:Dealer_Open", function()
    local ent = net.ReadEntity()
    local state = net.ReadTable()
    JailBreak:OpenDealer(ent, state)
end)

net.Receive("JailBreak:Dealer_Result", function()
    local ok = net.ReadBool()
    local message = net.ReadString()
    local state = net.ReadTable()
    surface.PlaySound(ok and "buttons/button14.wav" or "buttons/button10.wav")
    if not current then return end
    SetState(state)
    Push()
    timer.Simple(0.2, Push) -- the weapon arrives a tick later: refresh "Sur toi"
    if IsValid(panel) then JailBreak.UI:Push(panel, "result", { ok = ok, text = message }) end
end)


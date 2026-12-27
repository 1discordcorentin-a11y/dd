-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/squad/cl_ping.lua
-- Squad pings, client side: marker on screen (kept on the screen edge when out of view), outline on pinged objects.
-- Key: jb_ping_key (button code, mouse wheel click by default). Also bindable: bind <key> jb_ping
CreateClientConVar("jb_ping_key", tostring(MOUSE_MIDDLE), true, true, "Button code used to ping (default: mouse wheel click)")

local function Cfg() return JailBreak.GameplayConfig.ping end

local KIND_PLACE, KIND_OBJECT = 0, 1
local UNIT_TO_M = 0.01905
local pings = {}

net.Receive("JailBreak:Ping", function()
    local by = net.ReadUInt(8)
    local pos = net.ReadVector()
    local entIndex = net.ReadUInt(13)
    local label = net.ReadString()
    local kind = net.ReadUInt(2)

    -- A player keeps perPlayer pings at most: the oldest one goes
    local mine = {}
    for i, p in ipairs(pings) do if p.by == by then mine[#mine + 1] = i end end
    while #mine >= Cfg().perPlayer do table.remove(pings, table.remove(mine, 1)) end

    local who = Entity(by)
    pings[#pings + 1] = {
        by = by, pos = pos, entIndex = entIndex, label = label, kind = kind,
        born = CurTime(), die = CurTime() + Cfg().life,
        slot = IsValid(who) and math.Clamp(who:GetNW2Int("jb_squad_slot", 1), 1, 3) or 1,
        name = IsValid(who) and who:Nick() or "",
    }
    surface.PlaySound(Cfg().sound)
end)

-- Pings are cleared when the map is reset (new round)
JailBreak.AddHook("PostCleanupMap", function() pings = {} end, "Ping_Clear")

-- The pinged object may not exist on this client yet (far away): the server position is used until it does.
-- Once seen, if it disappears (picked up, broken), the ping goes away.
local function PingEnt(p)
    if p.kind ~= KIND_OBJECT or p.entIndex == 0 then return nil end
    local ent = Entity(p.entIndex)
    if IsValid(ent) then p.seen = true return ent end
    if p.seen then p.gone = true end
end

local function PingPos(p)
    local ent = PingEnt(p)
    if ent and not ent:IsDormant() then p.pos = ent:WorldSpaceCenter() end
    return p.pos
end

-- Screen position; out of view = pushed onto the screen edge, in the direction of the target
local MARGIN = 56
local function ScreenPos(wpos)
    local w, h = ScrW(), ScrH()
    local sp = wpos:ToScreen()
    local behind = (wpos - EyePos()):Dot(EyeAngles():Forward()) <= 0
    local x, y = sp.x, sp.y
    if not behind and x >= MARGIN and x <= w - MARGIN and y >= MARGIN and y <= h - MARGIN then
        return x, y, false
    end
    local cx, cy = w / 2, h / 2
    local dx, dy = x - cx, y - cy
    if behind then dx, dy = -dx, -dy end
    if math.abs(dx) < 1 and math.abs(dy) < 1 then dy = 1 end
    local s = math.min((cx - MARGIN) / math.max(math.abs(dx), 0.001), (cy - MARGIN) / math.max(math.abs(dy), 0.001))
    return cx + dx * s, cy + dy * s, true
end

local SHADOW = Color(0, 0, 0, 170)
local INK = Color(232, 237, 242)

local function WithAlpha(c, a) return Color(c.r, c.g, c.b, (c.a or 255) * a) end

JailBreak.AddHook("HUDPaint", function(self)
    if #pings == 0 then return end
    local now, me = CurTime(), LocalPlayer()
    local fontName = self:Font("Barlow Condensed", 22)
    local fontDist = self:Font("Barlow Condensed", 18)

    for i = #pings, 1, -1 do
        local p = pings[i]
        local pos = PingPos(p)
        if now > p.die or p.gone then
            table.remove(pings, i)
            continue
        end
        local x, y, edge = ScreenPos(pos)
        x, y = math.Round(x), math.Round(y) -- whole pixels: every circle shares the exact same center
        -- fade at the end of its life, and when the crosshair is on it (it must not hide a player)
        local cfg = Cfg()
        local fromCenter = math.Distance(x, y, ScrW() / 2, ScrH() / 2)
        local near = math.Clamp((fromCenter - cfg.fadeNear) / (cfg.fadeFar - cfg.fadeNear), 0, 1)
        local alpha = math.Clamp((p.die - now) / 0.4, 0, 1) * Lerp(near, cfg.fadeMin, 1)
        local pop = math.Clamp((now - p.born) / 0.18, 0, 1)
        local col = self.SquadColor and self.SquadColor(p.slot) or color_white

        local r = 9 * (1.6 - 0.6 * pop)
        -- pulse ring during the first second
        local pulse = (now - p.born) % 1.2 / 1.2
        if now - p.born < 2.4 then
            self:DrawRing(x, y, r + 16 * pulse, WithAlpha(col, (1 - pulse) * alpha))
        end
        self:DrawCircle(x, y, r + 2, WithAlpha(SHADOW, alpha))
        self:DrawCircle(x, y, r, WithAlpha(col, alpha))
        self:DrawCircle(x, y, r * 0.38, WithAlpha(INK, alpha))

        local dist = math.floor(me:GetPos():Distance(pos) * UNIT_TO_M) .. " m"
        local title = p.label ~= "" and p.label or p.name
        if not edge or p.kind ~= KIND_PLACE then -- off-screen spot pings: distance only
            draw.SimpleTextOutlined(title, fontName, x, y - r - 4, WithAlpha(INK, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, WithAlpha(SHADOW, alpha))
        end
        draw.SimpleTextOutlined(dist, fontDist, x, y + r + 3, WithAlpha(col, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, WithAlpha(SHADOW, alpha))
    end
end, "Ping_Draw")

-- Pinged objects are outlined in the pinger's squad color, through walls
JailBreak.AddHook("PreDrawHalos", function(self)
    if #pings == 0 then return end
    local bySlot = {}
    for _, p in ipairs(pings) do
        local ent = PingEnt(p)
        if ent and not ent:IsDormant() then
            bySlot[p.slot] = bySlot[p.slot] or {}
            table.insert(bySlot[p.slot], ent)
        end
    end
    for slot, list in pairs(bySlot) do
        halo.Add(list, self.SquadColor and self.SquadColor(slot) or color_white, 3, 3, 2, true, true)
    end
end, "Ping_Halo")


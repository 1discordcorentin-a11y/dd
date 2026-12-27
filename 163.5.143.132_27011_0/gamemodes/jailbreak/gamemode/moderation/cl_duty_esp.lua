-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/moderation/cl_duty_esp.lua
-- Staff duty mode, what is drawn in the world: labels of every player, chams, team kill lines, watching.
-- Drawn in Lua (exception to the HTML rule, like the squad markers): it follows 3D positions every frame.
--
-- Cost: texts, colors and distances are prepared 5 times per second; each frame only projects one point per
-- player and draws a few rectangles. Chams only for the closest players the engine sends us (not dormant).
JailBreak.DutyC = JailBreak.DutyC or { on = false, tickets = {}, waiting = 0, far = {}, lines = {} }
local D = JailBreak.DutyC
local UNIT_TO_M = 0.01905
local TEAM_KEY = { [0] = "prisoner", "guard", "escaped" }

local function Active() return JailBreak.DutyActive ~= nil and JailBreak.DutyActive() end

---------------------------------------------------------------------------
-- Players far away (dormant): positions sent by the server, smoothed between two updates
---------------------------------------------------------------------------
net.Receive("JailBreak:DutyPos", function()
    local now = RealTime()
    for _ = 1, net.ReadUInt(8) do
        local id = net.ReadUInt(8)
        local pos = Vector(net.ReadInt(16), net.ReadInt(16), net.ReadInt(16))
        local f = D.far[id] or {}
        f.from = f.pos and f.pos:DistToSqr(pos) < 90000 and f.pos or pos -- teleported: no slide
        f.pos, f.at = pos, now
        f.hp, f.ar, f.role, f.alive = net.ReadUInt(10), net.ReadUInt(8), TEAM_KEY[net.ReadUInt(2)] or "prisoner", net.ReadBool()
        D.far[id] = f
    end
end)

local function FarPos(f)
    local k = math.Clamp((RealTime() - f.at) / 0.25, 0, 1)
    return LerpVector(k, f.from, f.pos)
end

-- Feet position, nil when we know nothing about him yet
local function Feet(ply)
    if not ply:IsDormant() then return ply:GetPos() end
    local f = D.far[ply:EntIndex()]
    return f and FarPos(f) or nil
end

function JailBreak:DutyStateOf(ply)
    local f = ply:IsDormant() and D.far[ply:EntIndex()] or nil
    local pos = Feet(ply)
    return {
        hp = f and f.hp or math.max(0, ply:Health()), ar = f and f.ar or ply:Armor(),
        role = f and f.role or self:TeamThemeKey(ply:Team()),
        alive = f and f.alive or (not f and ply:Alive()) or false,
        dist = pos and math.floor(EyePos():Distance(pos) * UNIT_TO_M) or 0,
    }
end

---------------------------------------------------------------------------
-- Prepared 5 times per second
---------------------------------------------------------------------------
local list = {} -- { ply, name, sub, color, hp, ar, alive, big, reason, d2 }

local function Prepare()
    local me, out = LocalPlayer(), {}
    local far2 = 2600 * 2600
    for _, p in ipairs(player.GetAll()) do
        if p ~= me and p:Team() ~= TEAM_SPECTATOR and p:Team() ~= TEAM_UNASSIGNED and not (p:GetNoDraw() and not p:IsDormant()) then
            local pos = Feet(p)
            if pos then
                local s = JailBreak:DutyStateOf(p)
                local wep = s.alive and not p:IsDormant() and p:GetActiveWeapon() or nil
                local weapon = IsValid(wep) and wep:GetClass() ~= "weapon_jb_hands"
                    and language.GetPhrase(((wep:GetPrintName() or ""):gsub("^#", ""))) or ""
                local d2 = EyePos():DistToSqr(pos)
                local reason = D.reported and D.reported[p:UserID()]
                out[#out + 1] = {
                    ply = p, name = p:Nick(), color = JailBreak:ThemeColor(s.role), d2 = d2, alive = s.alive,
                    hp = math.Clamp(s.hp / math.max(1, p:GetMaxHealth()), 0, 1), ar = math.Clamp(s.ar / 100, 0, 1),
                    sub = s.dist .. " m" .. (not s.alive and " · mort" or weapon ~= "" and " · " .. weapon or ""),
                    big = d2 < far2 or reason ~= nil, reason = reason,
                }
            end
        end
    end
    table.sort(out, function(a, b) return a.d2 > b.d2 end) -- far first: the close ones are drawn over them
    list = out
end

timer.Create("JailBreak:Duty_Prepare", 0.2, 0, function()
    if Active() then Prepare() elseif #list > 0 then list = {} end
end)

---------------------------------------------------------------------------
-- Labels
---------------------------------------------------------------------------
local HEAD_UP = Vector(0, 0, 10)

local function Head(ply, feet)
    if not ply:IsDormant() then
        local bone = ply:LookupBone("ValveBiped.Bip01_Head1")
        local pos = bone and ply:GetBonePosition(bone)
        if pos and pos ~= ply:GetPos() then return pos + HEAD_UP end
    end
    return feet + Vector(0, 0, 76)
end

local function Text(text, font, x, y, color)
    draw.SimpleText(text, font, x + 1, y + 1, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(text, font, x, y, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end

local function Corners(x, y, w, h, color)
    surface.SetDrawColor(color)
    local l = math.max(6, math.floor(math.min(w, h) * 0.25))
    for _, c in ipairs({ { x, y, 1, 1 }, { x + w, y, -1, 1 }, { x, y + h, 1, -1 }, { x + w, y + h, -1, -1 } }) do
        surface.DrawRect(c[3] > 0 and c[1] or c[1] - l, c[4] > 0 and c[2] or c[2] - 2, l, 2)
        surface.DrawRect(c[3] > 0 and c[1] or c[1] - 2, c[4] > 0 and c[2] or c[2] - l, 2, l)
    end
end

-- Screen position of a label: head and feet in pixels. Frozen while the mouse is out.
local function Screen(r)
    local id = r.ply:EntIndex()
    local s = D.frozen and D.frozen[id]
    if s then return s end
    local feet = Feet(r.ply)
    if not feet then return end
    local a, b = Head(r.ply, feet):ToScreen(), feet:ToScreen()
    s = { x = math.floor(a.x), y = math.floor(a.y), y2 = math.max(math.floor(b.y), math.floor(a.y) + 6), vis = a.visible }
    if D.frozen then D.frozen[id] = s end
    return s
end

-- Distance in pixels from a point to a player on the screen (head to feet, or his label)
local function Reach(s, x, y)
    local cy = math.Clamp(y, s.y - 34, s.y2)
    return math.sqrt((x - s.x) ^ 2 + (y - cy) ^ 2)
end

local function Closest(x, y, max)
    local best, bestDist
    for _, r in ipairs(list) do
        if IsValid(r.ply) then
            local s = Screen(r)
            if s and s.vis then
                local d = Reach(s, x, y)
                if d <= max and (not bestDist or d <= bestDist) then best, bestDist = r.ply, d end -- <= : the closest one wins
            end
        end
    end
    return best
end

-- Player under the mouse (called when the page is clicked)
function JailBreak:DutyPlayerAt(x, y) return Closest(x, y, ScrH() * 0.05) end

local function DrawLabel(self, r, s, hot)
    local x, y = s.x, s.y - 4
    local muted = self:ThemeColor("ink-muted")
    if not r.big and not hot then -- far: one small line
        local c = r.alive and r.color or muted
        Text(r.name, self:Font("Barlow Condensed", 17), x, y, c)
        return
    end
    local w = math.floor(ScrH() * 0.055)
    if r.alive then
        surface.SetDrawColor(0, 0, 0, 170)
        surface.DrawRect(x - w / 2 - 1, y - 5, w + 2, 6)
        surface.SetDrawColor(self:ThemeColor("success"))
        surface.DrawRect(x - w / 2, y - 4, w * r.hp, 4)
        if r.ar > 0 then
            surface.SetDrawColor(0, 0, 0, 170)
            surface.DrawRect(x - w / 2 - 1, y - 9, w + 2, 4)
            surface.SetDrawColor(self:ThemeColor("armor"))
            surface.DrawRect(x - w / 2, y - 8, w * r.ar, 2)
        end
        y = y - (r.ar > 0 and 11 or 7)
    end
    local small, font = self:Font("Barlow Condensed", 17), self:Font("Barlow Condensed", 23)
    Text(r.sub, small, x, y, muted)
    y = y - draw.GetFontHeight(small) + 2
    Text(r.name, font, x, y, r.alive and r.color or muted)
    if r.reason then
        y = y - draw.GetFontHeight(font) + 1
        -- blinks, so a reported player is found at once
        local a = 150 + 105 * math.abs(math.sin(RealTime() * 3))
        Text("! " .. r.reason, small, x, y, self:ThemeColor("warning", math.floor(a / 15) * 15))
    end
end

JailBreak.AddHook("HUDPaint", function(self)
    if not Active() then return end
    local now = RealTime()

    -- Team kills: line from the killer to the victim
    for i = #D.lines, 1, -1 do
        local l = D.lines[i]
        if now > l.till then
            table.remove(D.lines, i)
        else
            local a, v = l.a:ToScreen(), l.v:ToScreen()
            if a.visible and v.visible then
                local alpha = math.floor(math.Clamp((l.till - now) / 2, 0, 1) * 10) * 25
                surface.SetDrawColor(self:ThemeColor("alert", alpha))
                for o = -1, 1 do surface.DrawLine(a.x + o, a.y, v.x + o, v.y) surface.DrawLine(a.x, a.y + o, v.x, v.y + o) end
                self:DrawCircle(v.x, v.y, 6, self:ThemeColor("alert", alpha))
                Text(l.an .. " > " .. l.vn, self:Font("Barlow Condensed", 19), (a.x + v.x) / 2, (a.y + v.y) / 2 - 6, self:ThemeColor("alert", alpha))
            end
        end
    end

    -- Target: under the mouse, or closest to the crosshair
    local mx, my = ScrW() / 2, ScrH() / 2
    if D.cursor then mx, my = input.GetCursorPos() end
    -- physgun in hand: nothing is selected, the left click grabs
    D.aim = (D.cursor or D.watch or not self:DutyPhysgun(LocalPlayer())) and Closest(mx, my, ScrH() * 0.05) or nil

    for _, r in ipairs(list) do
        if IsValid(r.ply) and not (D.watch == r.ply:UserID() and not D.third) then
            local s = Screen(r)
            if s and s.vis then
                local selected = D.menu == r.ply:UserID()
                local hot = selected or r.ply == D.aim
                DrawLabel(self, r, s, hot)
                if hot then
                    local h = s.y2 - s.y
                    local w = math.max(16, h * 0.55)
                    Corners(math.floor(s.x - w / 2), s.y, math.floor(w), h, selected and color_white or r.color)
                end
            end
        end
    end
end, "Duty_Labels")

---------------------------------------------------------------------------
-- Chams: flat color, only on the pixels hidden by a wall. The visible part of the body stays normal.
-- 1) the body is drawn invisible with the depth test: the stencil marks what the admin really sees
-- 2) it is drawn again without the depth test, only where the stencil is empty; each pixel once
---------------------------------------------------------------------------
local FLAT = CreateMaterial("jb_duty_chams", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$model"] = "1", ["$translucent"] = "1" })
local chams = GetConVar("jb_chams")

JailBreak.AddHook("PostDrawOpaqueRenderables", function(self, depth, skybox, sky3d)
    if depth or skybox or sky3d or not Active() then return end
    chams = chams or GetConVar("jb_chams")
    if not chams or not chams:GetBool() then return end

    local cfg = self.DutyConfig
    local max2, near = cfg.chamsDistance * cfg.chamsDistance, {}
    for i = #list, 1, -1 do -- sorted far first
        local r = list[i]
        if r.d2 > max2 or #near >= cfg.chamsMax then break end
        local p = r.ply
        if IsValid(p) and r.alive and p:Alive() and not p:IsDormant() and not p:GetNoDraw()
            and not (D.watch == p:UserID() and not D.third) then near[#near + 1] = r end
    end
    if #near == 0 then return end

    self.DrawingChams = true
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilReferenceValue(1)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.SetStencilPassOperation(STENCIL_REPLACE)

    render.SuppressEngineLighting(true)
    render.MaterialOverride(FLAT)

    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetBlend(0.004) -- not 0: the engine may skip a fully transparent model, and its stencil with it
    render.OverrideDepthEnable(true, false) -- test the depth, never write it
    for _, r in ipairs(near) do r.ply:DrawModel() end

    render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
    render.SetBlend(0.55)
    cam.IgnoreZ(true)
    for _, r in ipairs(near) do
        render.SetColorModulation(r.color.r / 255, r.color.g / 255, r.color.b / 255)
        r.ply:DrawModel()
    end
    cam.IgnoreZ(false)

    render.OverrideDepthEnable(false, false)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    render.MaterialOverride(nil)
    render.SuppressEngineLighting(false)
    render.SetStencilEnable(false)
    self.DrawingChams = false
end, "Duty_Chams")

---------------------------------------------------------------------------
-- Watching a player: his eyes, or behind him (right click). The admin's body stays where it is.
---------------------------------------------------------------------------
local function Watched()
    if not D.watch or not Active() then return end
    local p = Player(D.watch)
    if IsValid(p) and not p:IsDormant() then return p end
end

JailBreak.AddHook("CalcView", function(self, ply, origin, angles, fov)
    local p = Watched()
    if not p then return end
    if not D.third and p:Alive() then
        return { origin = p:EyePos(), angles = p:EyeAngles(), fov = fov, drawviewer = false }
    end
    local eye = p:EyePos()
    local tr = util.TraceHull({ start = eye, endpos = eye - angles:Forward() * 110, filter = p,
        mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6), mask = MASK_SOLID_BRUSHONLY })
    return { origin = tr.HitPos, angles = angles, fov = fov, drawviewer = false }
end, "Duty_Watch")

-- His own body would fill the screen
JailBreak.AddHook("PrePlayerDraw", function(self, ply)
    if D.watch and not D.third and ply:Alive() and ply == Watched() then return true end
end, "Duty_WatchHide")


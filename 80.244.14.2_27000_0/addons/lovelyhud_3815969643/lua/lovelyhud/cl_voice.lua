-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_voice.lua
--[[
    lovelyHud – Voice

    Who's talking, in the look of the HUD: a small pill per player in the middle of the right edge
    with their avatar, name and a level meter that moves with their voice. Yours sits at the bottom,
    tinted in the accent color. Replaces GMod's green boxes and DarkRP's turning red speaker.
]]

local D = LovelyHud.Draw
local S = D.S
local K = LovelyHud.Kit

local cvEnabled = GetConVar("lovelyhud_enabled")

local GRACE = 0.3 -- seconds a pill stays after someone stops, so short pauses don't make it blink
local BARS = 4    -- bars in the level meter

local pills = {} -- in the order people started talking
local holder     -- the panel the pills live in (part of the HUD)

local function Active()
    return LovelyHud.Config.Voice ~= false and LovelyHud.IsSupported() and cvEnabled:GetBool()
end

local function Find(ply)
    for _, pill in ipairs(pills) do
        if pill.ply == ply then return pill end
    end
end

------------------------------------------------------------------------
-- A pill
------------------------------------------------------------------------

local function MeterWidth()
    return BARS * S(3) + (BARS - 1) * S(3)
end

local function PaintPill(self, w, h)
    local c, size = self.colors, self.size
    if not c or not self.text then return end -- not laid out yet

    -- flat, without the HUD boxes' shadow (it would show through the see-through background)
    D.Panel(0, 0, w, h, self.radius, c.Background, nil, true)
    if self.isLocal then D.Panel(0, 0, w, h, self.radius, K.Tint(c.Accent, 28), nil, true) end

    -- a ring around the avatar that lights up with the voice
    if not self.muted and self.level > 0.02 then
        local ring, a = S(2), size.avatar
        local ay = math.floor((h - a) / 2)
        D.RoundedBox(self.avatar.radius + ring, size.pad - ring, ay - ring, a + ring * 2, a + ring * 2, K.Tint(c.Accent, 255 * math.Clamp(self.level * 1.3, 0, 1)))
    end

    D.Text(self.text, size.font, size.pad + size.avatar + S(10), h / 2, c.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- at the right: the level meter, or a crossed out speaker if you muted them
    local right = w - S(14)
    if self.muted then
        D.Icon(D.Mat.Muted, right - S(8), h / 2, S(16), c.TextDim)
        return
    end

    local barW, maxH, minH = S(3), S(16), S(4)
    local now = RealTime()
    for i = 1, BARS do
        local x = right - MeterWidth() + (i - 1) * barW * 2
        local wave = 0.5 + 0.5 * math.sin(now * 9 + i * 1.7) -- keeps the bars moving while someone talks
        local bh = math.Round(minH + (maxH - minH) * math.Clamp(self.level * (0.55 + 0.45 * wave), 0, 1))
        D.Badge(x, math.floor((h - bh) / 2), barW, bh, c.Accent)
    end
end

local function NewPill(ply)
    local pill = vgui.Create("EditablePanel", holder)
    pill:SetMouseInputEnabled(false)
    pill.ply, pill.isLocal = ply, ply == LocalPlayer()
    pill.anim, pill.level, pill.speaking, pill.lastTalk = 0, 0, true, RealTime()
    pill.avatar = K.Avatar(pill, ply, S(28), S(8))
    pill.Paint = PaintPill

    pills[#pills + 1] = pill
    return pill
end

------------------------------------------------------------------------
-- The stack
------------------------------------------------------------------------

local function Think(self)
    local active = Active()

    -- GMod's green boxes stay hidden while lovelyHud shows who's talking (the flag survives a Lua refresh)
    local gmod = g_VoicePanelList
    if IsValid(gmod) then
        if active and gmod:IsVisible() then
            gmod:SetVisible(false)
            gmod.LovelyHudHidden = true
        elseif not active and gmod.LovelyHudHidden then
            gmod:SetVisible(true)
            gmod.LovelyHudHidden = nil
        end
    end

    if self:GetWide() ~= ScrW() or self:GetTall() ~= ScrH() then self:SetSize(ScrW(), ScrH()) end
    if #pills == 0 then return end

    -- fades with the HUD (spawn menu, context menu) and hides for the camera like the rest
    local shown = active and hook.Run("HUDShouldDraw", "LovelyHud_Voice") ~= false
    self:SetAlpha(shown and math.Round(255 * LovelyHud.Fade() * LovelyHud.VehicleFade("voice")) or 0)

    local now = RealTime()

    -- in when someone starts, out a moment after they stop (or leave)
    for i = #pills, 1, -1 do
        local pill = pills[i]
        if not IsValid(pill.ply) then pill.speaking = false end
        if pill.speaking then pill.lastTalk = now end

        local leaving = not active or not pill.speaking and now - pill.lastTalk > GRACE
        pill.leaving = leaving
        pill.anim = K.Approach(pill.anim, leaving and 0 or 1, leaving and 10 or 12)
        if leaving and pill.anim < 0.02 then
            pill:Remove()
            table.remove(pills, i)
        end
    end

    local settings = LovelyHud.GetSettings()
    local theme = LovelyHud.GetTheme(settings)
    local minimal = settings.minimal == true
    local size = {
        h = S(minimal and 34 or 40), avatar = S(minimal and 24 or 28), pad = S(minimal and 5 or 6),
        gap = S(minimal and 6 or 8), font = D.Font("LovelyHud_Small", minimal),
    }
    local radius = S(math.min(theme.Radius, minimal and 10 or 12))

    -- top to bottom: the others in the order they started, yours last
    local order = {}
    for _, pill in ipairs(pills) do
        if not pill.isLocal then order[#order + 1] = pill end
    end
    for _, pill in ipairs(pills) do
        if pill.isLocal then order[#order + 1] = pill end
    end

    -- the stack stays centered on the right edge: a new pill takes its place right away (the
    -- others glide aside), a leaving one gives its place back while it fades
    local total = 0
    for _, pill in ipairs(order) do
        pill.slot = (size.h + size.gap) * (pill.leaving and math.min(pill.anim * 1.5, 1) or 1)
        total = total + pill.slot
    end
    local right = ScrW() - S(24)
    local y = math.Round((ScrH() - math.max(total - size.gap, 0)) / 2)

    for _, pill in ipairs(order) do
        local ply = pill.ply
        if IsValid(ply) then
            pill.name = ply:Nick()
            pill.muted = not pill.isLocal and ply:IsMuted()
            -- your own volume is only known with voice_loopback on: a calm wave instead
            local volume = ply:VoiceVolume()
            local level = volume > 0.01 and math.sqrt(volume) or pill.isLocal and 0.6 or 0
            pill.level = K.Approach(pill.level, pill.speaking and level or 0, 16)
        end

        -- the name fitted once, again when it or the size changes
        local key = (pill.name or "") .. "/" .. size.font .. "/" .. D.GetScale()
        if pill.key ~= key then
            pill.key = key
            pill.text = D.FitText(pill.name or "", size.font, S(170))
            pill.textW = D.TextWidth(pill.text, size.font)
        end

        pill.colors, pill.size, pill.radius = theme.Colors, size, radius
        local w = size.pad + size.avatar + S(10) + pill.textW + S(14) + MeterWidth() + S(14)
        if pill:GetWide() ~= w or pill:GetTall() ~= size.h then pill:SetSize(w, size.h) end

        local avatar = pill.avatar
        if avatar:GetWide() ~= size.avatar then
            avatar:SetSize(size.avatar, size.avatar)
            avatar.radius = math.floor(size.avatar * 0.3)
        end
        avatar:SetPos(size.pad, math.floor((size.h - size.avatar) / 2))

        -- glides to its place when others come and go, slides in from the right
        -- (posY, not y: panel.y is the panel's own position in GMod)
        pill.posY = pill.posY and K.Approach(pill.posY, y, 14) or y
        pill:SetPos(right - w + math.Round((1 - pill.anim) * S(40)), math.Round(pill.posY))
        pill:SetAlpha(math.Round(255 * pill.anim))

        y = y + pill.slot
    end
end

local function Build()
    holder = vgui.Create("EditablePanel")
    holder:ParentToHUD()
    holder:SetMouseInputEnabled(false)
    holder:SetKeyboardInputEnabled(false)
    holder.Think = Think
    LovelyHud.VoiceHolder = holder
end

-- after a Lua refresh the old stack goes away and a new one takes its place
if IsValid(LovelyHud.VoiceHolder) then LovelyHud.VoiceHolder:Remove() end
local function Ensure()
    if not IsValid(holder) then Build() end
end
if IsValid(LocalPlayer()) then Ensure() end
hook.Add("InitPostEntity", "LovelyHud_Voice", Ensure)

------------------------------------------------------------------------
-- Who's talking
------------------------------------------------------------------------

-- The engine says when someone starts and stops (you too). Nothing is returned here, so the
-- gamemode still gets these calls (DarkRP shows who can hear you from them).
hook.Add("PlayerStartVoice", "LovelyHud_Voice", function(ply)
    if not IsValid(ply) or not Active() then return end
    Ensure()
    local pill = Find(ply) or NewPill(ply)
    pill.speaking = true
end)

hook.Add("PlayerEndVoice", "LovelyHud_Voice", function(ply)
    local pill = Find(ply)
    if pill then pill.speaking = false end
end)

-- DarkRP's turning red speaker
hook.Add("HUDShouldDraw", "LovelyHud_Voice", function(name)
    if name == "DarkRP_VoiceChat" and Active() then return false end
end)


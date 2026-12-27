-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/hud/cl_overhead.lua
-- 3D2D drawn in Lua with the charter: name plate above players, panel above craft tables.
-- 3D2D text is drawn big and scaled down (SCALE) to stay sharp.
local SCALE = 0.06

surface.CreateFont("JB.3D.Label", { font = "Barlow Condensed", size = 34, weight = 600, extended = true, antialias = true })
surface.CreateFont("JB.3D.Name",  { font = "Barlow Condensed", size = 60, weight = 700, extended = true, antialias = true })
surface.CreateFont("JB.3D.Title", { font = "Barlow Condensed", size = 72, weight = 700, extended = true, antialias = true })
surface.CreateFont("JB.3D.Badge", { font = "Barlow Condensed", size = 34, weight = 700, extended = true, antialias = true })
surface.CreateFont("JB.3D.Hint",  { font = "Barlow", size = 32, weight = 500, extended = true, antialias = true })

local ROLE_LABEL = { prisoner = "PRISONNIER", guard = "GARDIEN", escaped = "ÉVADÉ" }

local function TextSize(font, text)
    surface.SetFont(font)
    return surface.GetTextSize(text)
end

local function WithAlpha(c, a)
    return Color(c.r, c.g, c.b, c.a * a)
end

-- Angle that makes a 3D2D panel face the camera
local function Billboard()
    return Angle(0, EyeAngles().y - 90, 90)
end
JailBreak.Billboard = Billboard

-- Fade between full (near) and nothing (far)
local function Fade(dist, near, far)
    if dist <= near then return 1 end
    if dist >= far then return 0 end
    return 1 - (dist - near) / (far - near)
end
JailBreak.Fade3D = Fade

---------------------------------------------------------------------------
-- Player name plates
---------------------------------------------------------------------------
local NEAR, FAR = 350, 600

-- talk (0..1) and wave: he is talking (cl_voice.lua). A small wave hangs from the color line, outside the plate:
-- the plate never changes size or scale because of the voice (user 2026-12-23)
local WAVE_H = 16

-- Class title (JailBreak:TitleOf, classes/sh_classes.lua) under the name: only up close, for the player you are looking at
-- (user 2026-12-23). A master title is gold.
local TITLE_NEAR, TITLE_FAR = 220, 300
local TITLE_AIM = 34 -- units between your aim and the middle of his body

local function LooksAt(me, ply, eye)
    local d = (JailBreak:BodyOf(ply) or ply):WorldSpaceCenter() - eye
    local along = d:Dot(me:GetAimVector())
    return along > 0 and d:LengthSqr() - along * along < TITLE_AIM * TITLE_AIM
end

-- Title and how much of it is shown (0..1). The plate opens and closes smoothly: ply.JBTitleShow
local function PlateTitle(me, ply, eye, dist)
    local title, gold = JailBreak:TitleOf(ply)
    local now = RealTime()
    local dt = math.min(0.1, now - (ply.JBTitleAt or now))
    ply.JBTitleAt = now
    local goal = title and LooksAt(me, ply, eye) and Fade(dist, TITLE_NEAR, TITLE_FAR) or 0
    ply.JBTitleShow = math.Approach(ply.JBTitleShow or 0, goal, dt * 6)
    return title, title and ply.JBTitleShow or 0, gold
end

local function DrawPlate(ply, alpha, talk, wave, title, show, master)
    local role = JailBreak:TeamThemeKey(ply:Team())
    local roleColor = JailBreak:ThemeColor(role)
    local name = ply:Nick()
    local label = ROLE_LABEL[role]

    local nw, nh = TextSize("JB.3D.Name", name)
    local lw, lh = TextSize("JB.3D.Label", label)
    local padX, padY = 22, 12
    local w = math.max(nw, lw) + padX * 2
    local h = lh + nh + padY * 2 - 6
    if show > 0 then
        local tw, th = TextSize("JB.3D.Label", title)
        w = Lerp(show, w, math.max(w, tw + padX * 2))
        h = h + (th + 2) * show
    end
    local x, y = -w / 2, -h

    draw.RoundedBox(2, x, y, w, h, WithAlpha(JailBreak:ThemeColor("hud-scrim"), alpha))
    surface.SetDrawColor(WithAlpha(roleColor, alpha))
    surface.DrawRect(x, y + h - 4, w, 4)
    if talk > 0 then JailBreak:DrawVoiceWave(wave, x, y + h, w, WAVE_H * talk, 25, WithAlpha(roleColor, alpha)) end

    draw.SimpleText(label, "JB.3D.Label", 0, y + padY, WithAlpha(JailBreak:ThemeColor("ink-muted"), alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(name, "JB.3D.Name", 0, y + padY + lh - 6, WithAlpha(roleColor, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    if show > 0 then
        local color = JailBreak:ThemeColor(master and "warning" or "ink")
        draw.SimpleText(title, "JB.3D.Label", 0, y + padY + lh + nh - 8, WithAlpha(color, alpha * show * show), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
end

local function CanSee(me, ply, pos)
    local tr = util.TraceLine({
        start = me:EyePos(),
        endpos = pos,
        filter = { me, ply, JailBreak:BodyOf(ply) },
        mask = MASK_VISIBLE_AND_NPCS,
    })
    return not tr.Hit
end

JailBreak.AddHook("PostDrawTranslucentRenderables", function(self, depth, skybox)
    if skybox then return end
    local me = LocalPlayer()
    if not IsValid(me) then return end
    local eye = me:EyePos()
    local ang = Billboard()

    for _, ply in ipairs(player.GetAll()) do
        if ply == me or not ply:Alive() or ply:IsDormant() or ply:GetNoDraw() then continue end
        if ply:Team() == TEAM_SPECTATOR or ply:Team() == TEAM_UNASSIGNED then continue end

        local pos = (JailBreak:FallenHead(ply) or ply:EyePos()) + Vector(0, 0, 14) -- tased: the plate and the voice wave stay on the body
        local dist = eye:Distance(pos)
        local alpha = Fade(dist, NEAR, FAR)
        local talk, wave = 0, nil
        if JailBreak.VoiceTalk then talk, wave = JailBreak:VoiceTalk(ply) end
        if talk > 0 then alpha = math.max(alpha, talk * math.max(0.45, JailBreak:VoiceNear(dist))) end
        if alpha <= 0 or not CanSee(me, ply, pos) then continue end

        cam.Start3D2D(pos, ang, SCALE)
            DrawPlate(ply, alpha, talk, wave, PlateTitle(me, ply, eye, dist))
        cam.End3D2D()
    end
end, "Overhead_Names")

-- Craft table panel, called from the entity's Draw (entities/craft_table/cl_init.lua)
function JailBreak:DrawCraftTable3D2D(ent)
    local mins, maxs = ent:GetModelBounds()
    local pos = ent:GetPos() + Vector(0, 0, maxs.z + 22 + math.sin(CurTime() * 1.5) * 1.5)
    local alpha = Fade(EyePos():Distance(pos), 200, 380)
    if alpha <= 0 then return end

    local illegal = ent:GetNW2String("type", "legal") == "illegal"
    local title = "ÉTABLI"
    local badge = illegal and "ILLÉGAL" or "LÉGAL"
    local hint = "E · Ouvrir"
    local badgeColor = illegal and self:ThemeColor("alert") or self:ThemeColor("ink-muted")

    local tw, th = TextSize("JB.3D.Title", title)
    local bw, bh = TextSize("JB.3D.Badge", badge)
    local hw, hh = TextSize("JB.3D.Hint", hint)
    local pad = 22
    local w = math.max(tw + 16 + bw + 20, hw) + pad * 2
    local h = th + hh + pad * 2 - 4
    local x, y = -w / 2, -h

    cam.Start3D2D(pos, Billboard(), SCALE)
        draw.RoundedBox(2, x, y, w, h, WithAlpha(self:ThemeColor("hud-scrim"), alpha))
        surface.SetDrawColor(WithAlpha(self:ThemeColor(illegal and "alert" or "line"), alpha))
        surface.DrawRect(x, y + h - 4, w, 4)

        draw.SimpleText(title, "JB.3D.Title", x + pad, y + pad - 6, WithAlpha(self:ThemeColor("ink"), alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        -- badge: outlined, like in the HTML menus
        local bx, by = x + pad + tw + 16, y + pad + (th - bh) / 2 - 8
        surface.SetDrawColor(WithAlpha(badgeColor, alpha))
        surface.DrawOutlinedRect(bx, by, bw + 20, bh + 6, 2)
        draw.SimpleText(badge, "JB.3D.Badge", bx + 10, by + 3, WithAlpha(badgeColor, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        draw.SimpleText(hint, "JB.3D.Hint", x + pad, y + pad + th - 10, WithAlpha(self:ThemeColor("ink-muted"), alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    cam.End3D2D()
end

-- Vending machine panel, called from the entity's Draw (entities/jb_vending/cl_init.lua)
function JailBreak:DrawVending3D2D(ent)
    local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
    local pos = ent:GetPos() + Vector(0, 0, maxs.z + 14 + math.sin(CurTime() * 1.5) * 1.5)
    local alpha = Fade(EyePos():Distance(pos), 200, 380)
    if alpha <= 0 then return end

    local title = "DISTRIBUTEUR"
    local hint = "E · Acheter"
    local tw, th = TextSize("JB.3D.Title", title)
    local hw, hh = TextSize("JB.3D.Hint", hint)
    local pad = 22
    local w = math.max(tw, hw) + pad * 2
    local h = th + hh + pad * 2 - 4
    local x, y = -w / 2, -h

    cam.Start3D2D(pos, Billboard(), SCALE)
        draw.RoundedBox(2, x, y, w, h, WithAlpha(self:ThemeColor("hud-scrim"), alpha))
        surface.SetDrawColor(WithAlpha(self:ThemeColor("success"), alpha))
        surface.DrawRect(x, y + h - 4, w, 4)
        draw.SimpleText(title, "JB.3D.Title", x + pad, y + pad - 6, WithAlpha(self:ThemeColor("ink"), alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(hint, "JB.3D.Hint", x + pad, y + pad + th - 10, WithAlpha(self:ThemeColor("ink-muted"), alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    cam.End3D2D()
end


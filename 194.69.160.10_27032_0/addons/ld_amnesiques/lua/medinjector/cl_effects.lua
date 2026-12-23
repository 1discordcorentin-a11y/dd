-- oink.industries
-- lua source: addons/ld_amnesiques/lua/medinjector/cl_effects.lua
--[[---------------------------------------------------------------------------
    medinjector — Effect rendering (CLIENT)

    The server announces "effect X, duration D". All the feel is produced here:
    fullscreen filters, overlays, camera shakes, control alteration and the
    ringing.

    Hook points:
      RenderScreenspaceEffects   post-processing filters
      HUDPaint                   2D overlays
      CalcView                   camera
      CreateMove                 controls
      Pre/PostDrawOpaqueRenderables   lighting (night vision)
-----------------------------------------------------------------------------]]

MedInjector = MedInjector or {}
MedInjector.ClientActive = MedInjector.ClientActive or {}   -- [id] = {start, dur}

local C = MedInjector.Config

---------------------------------------------------------------------------
-- State
--
-- Two readings of the same effect:
--   progress()   its PROGRESS, from 0 to 1 (an eyelid falling)
--   intensity()  its PRESENCE, with smooth fade-in and fade-out
--
-- In permanent mode, both rise then stay at maximum.
---------------------------------------------------------------------------

--- Time elapsed since the injection, or nil if the effect is inactive.
local function since(id)
    local e = MedInjector.ClientActive[id]
    if not e then return nil, nil end
    return CurTime() - e.start, e
end

local function isPermanent(e)
    return e ~= nil and e.dur ~= nil and e.dur < 0
end

--- Reference duration of a permanent effect for the visual progress.
local PERM_PROGRESS = 12

local function progress(id)
    local t, e = since(id)
    if not t then return nil end

    if isPermanent(e) then return math.Clamp(t / PERM_PROGRESS, 0, 1) end
    if e.dur <= 0 then return 0 end
    return math.Clamp(t / e.dur, 0, 1)
end

--- Is this effect running in permanent mode?
-- Effects that have a fade-out phase must skip it, otherwise they would lift
-- on their own.
local function perm(id)
    return isPermanent(MedInjector.ClientActive[id])
end

local function envelope(p)
    if not p then return 0 end
    if p < 0.1 then return p / 0.1 end
    if p > 0.85 then return (1 - p) / 0.15 end
    return 1
end

local function intensity(id)
    local t, e = since(id)
    if not t then return 0 end

    if isPermanent(e) then return math.Clamp(t / (C.PermanentRamp or 3), 0, 1) end
    return envelope(progress(id))
end

---------------------------------------------------------------------------
-- Network reception
---------------------------------------------------------------------------

net.Receive("MedInjector.Begin", function()
    local idx = net.ReadUInt(8)
    local dur = net.ReadFloat()
    local sub = MedInjector.GetByIndex(idx)
    if not sub then return end

    MedInjector.ClientActive[sub.id] = { start = CurTime(), dur = dur }
    MedInjector.Flash = { start = CurTime(), col = sub.color }
end)

net.Receive("MedInjector.End", function()
    local sub = MedInjector.GetByIndex(net.ReadUInt(8))
    if sub then MedInjector.ClientActive[sub.id] = nil end
end)

net.Receive("MedInjector.Purge", function()
    MedInjector.ClientActive = {}
    MedInjector.Flash = nil
end)

---------------------------------------------------------------------------
-- Fullscreen post-processing
---------------------------------------------------------------------------

local tab = {}

local function colorMod(brightness, contrast, colour, addr, addg, addb)
    tab["$pp_colour_addr"]       = addr or 0
    tab["$pp_colour_addg"]       = addg or 0
    tab["$pp_colour_addb"]       = addb or 0
    tab["$pp_colour_brightness"] = brightness or 0
    tab["$pp_colour_contrast"]   = contrast or 1
    tab["$pp_colour_colour"]     = colour or 1
    tab["$pp_colour_mulr"]       = 0
    tab["$pp_colour_mulg"]       = 0
    tab["$pp_colour_mulb"]       = 0
    DrawColorModify(tab)
end

hook.Add("RenderScreenspaceEffects", "MedInjector.Screen", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end

    local t = CurTime()
    local i, p

    -- Hallucinogen: drifting colours, strong saturation, trails.
    i = intensity("hallucino")
    if i > 0 then
        colorMod(0.02 * i, 1 + 0.5 * i, 1 + 1.6 * i,
                 math.sin(t * 0.7) * 0.12 * i,
                 math.sin(t * 0.9 + 2) * 0.12 * i,
                 math.sin(t * 1.1 + 4) * 0.12 * i)
        DrawMotionBlur(0.18, 0.75 * i, 0.008)
        DrawBloom(0.55, 1.4 * i, 6, 6, 3, 1, 1, 1, 1)
        DrawToyTown(1, ScrH() * (1.6 + 0.4 * math.sin(t * 0.5)) * i)
    end

    -- Vertigo: visual nausea. The tipping is handled in CalcView.
    i = intensity("vertigo")
    if i > 0 then
        colorMod(-0.02 * i, 1 + 0.15 * i, 1 - 0.2 * i, 0, 0.04 * i, -0.02 * i)
        DrawMotionBlur(0.35, 0.6 * i, 0.012)
        DrawToyTown(1, ScrH() * (2.2 + 0.8 * math.sin(t * 1.3)) * i)
    end

    -- Disorienting agent: the image doubles and drifts, so the control
    -- reversal is SEEN.
    i = intensity("confusion")
    if i > 0 then
        local swing = math.sin(t * 0.9)
        colorMod(0, 1 + 0.2 * i, 1 + 0.3 * i,
                 -0.06 * i * swing, 0.05 * i, 0.06 * i * swing)
        DrawMotionBlur(0.42, 0.55 * i, 0.01)
        DrawSharpen(1 + 1.5 * i, 1.6)
    end

    -- Photophobia: contrast rises, only the highlights overflow. Shadow stays
    -- readable: you flee the light instead of enduring a white screen.
    i = intensity("photophobia")
    if i > 0 then
        local throb = 0.8 + 0.2 * math.sin(t * 1.7)
        colorMod(0.16 * i * throb, 1 + 1.1 * i, 1 - 0.15 * i,
                 0.07 * i, 0.04 * i, -0.03 * i)
        DrawBloom(0.62, 2.6 * i, 12, 12, 3, 1, 1, 0.96, 0.88)
    end

    -- Tinnitus: slight throb. The bulk of the effect is audio.
    i = intensity("tinnitus")
    if i > 0 then
        local beat = 0.5 + 0.5 * math.sin(t * 1.4)
        colorMod(-0.03 * i * beat, 1 + 0.08 * i, 1 - 0.12 * i)
    end

    -- Convulsions: the image clenches at the same time as the body.
    i = intensity("convulsion")
    if i > 0 then
        local spasm = math.max(0, math.sin(t * 7.3)) * i
        colorMod(-0.04 * spasm, 1 + 0.5 * spasm, 1 - 0.3 * spasm)
        DrawSharpen(1 + 3 * spasm, 1.2)
    end

    -- Adrenaline: orange tint. Vision in the dark is achieved by the lighting
    -- mode, further below.
    i = intensity("adrenal")
    if i > 0 then
        local warm = 0.94 + 0.06 * math.sin(t * 1.1)
        colorMod(0.03 * i * warm, 1 + 0.10 * i, 1 + 0.15 * i,
                 0.10 * i, 0.045 * i, -0.07 * i)
        DrawBloom(0.72, 0.8 * i, 8, 8, 2, 1, 1, 0.82, 0.55)
    end

    -- Neurotoxin: painful pulsing, sickly green.
    i = intensity("neurotoxin")
    if i > 0 then
        local pulse = (math.sin(t * 6) * 0.5 + 0.5) * i
        colorMod(-0.06 * i, 1 + 0.35 * i, 1 - 0.45 * i, -0.05 * pulse, 0.08 * i, -0.05 * pulse)
        DrawSharpen(1 + 2 * pulse, 1.5)
    end

    -- Caustic: burn, screen turning red.
    i = intensity("caustic")
    if i > 0 then
        colorMod(-0.05 * i, 1 + 0.6 * i, 1 - 0.7 * i, 0.22 * i, -0.05 * i, -0.05 * i)
        DrawMotionBlur(0.3, 0.5 * i, 0.01)
    end

    -- Sedative: the light goes away.
    p = progress("sedative")
    if p then
        colorMod(-0.35 * p, 1 - 0.3 * p, 1 - 0.8 * p)
        DrawMotionBlur(0.5 + 0.3 * p, 0.9, 0.02)
    end

    -- Paralytic: anaesthetised, desaturated image.
    i = intensity("paralytic")
    if i > 0 then
        colorMod(-0.05 * i, 1 + 0.1 * i, 1 - 0.85 * i)
    end

    -- Anticoagulant: the image drains of colour as the bleeding progresses.
    p = progress("hemorrhage")
    if p then
        colorMod(0.08 * p, 1 - 0.25 * p, 1 - 0.9 * p, 0.05 * p, -0.02 * p, -0.02 * p)
        DrawMotionBlur(0.4 + 0.2 * p, 0.5 + 0.4 * p, 0.015)
    end

    -- Lethal: colour leaves the world before the light does.
    p = progress("lethal")
    if p then
        local desat = math.min(1, p * 1.6)
        local dark  = math.max(0, (p - 0.35) / 0.65)
        colorMod(-0.55 * dark, 1 - 0.35 * dark, 1 - desat)
        DrawMotionBlur(0.55 + 0.3 * p, 0.6 + 0.3 * p, 0.02)
    end
end)

---------------------------------------------------------------------------
-- 2D overlays
---------------------------------------------------------------------------

--- Eyelid opening, from 1 (wide open) to 0 (asleep).
--
-- The rhythm is that of a real drift into sleep: a long phase of fighting it,
-- with blinks getting heavier and reopenings getting lower. Past
-- `SedativeSleepAfter`, the player sleeps: the eyes are closed and no longer
-- reopen.
local function eyelids()
    local t = since("sedative")
    if not t then return 1 end

    local sleepAt = C.SedativeSleepAfter or 8
    if t >= sleepAt then return 0 end

    local q = t / sleepAt

    -- Baseline fall: slow at first, sharp toward the end.
    local smooth = q * q * (3 - 2 * q)
    local fall   = smooth * smooth

    -- Blinks getting longer and longer.
    local rhythm = math.sin(CurTime() * (1.5 - 0.9 * q))

    -- Resistance weakens as sleep takes over.
    local strength = math.max(0, 1 - q * q)
    local fight    = math.max(0, rhythm) * strength * 0.7
    local tremble  = math.sin(CurTime() * 9) * 0.014 * strength

    return math.Clamp(1 - fall + fight + tremble, 0, 1)
end

hook.Add("HUDPaint", "MedInjector.Overlay", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local w, h = ScrW(), ScrH()
    local t = CurTime()
    local p, i

    -- Confirmation flash on injection.
    if MedInjector.Flash then
        local a = 1 - (t - MedInjector.Flash.start) / 0.35
        if a <= 0 then
            MedInjector.Flash = nil
        else
            local c = MedInjector.Flash.col
            surface.SetDrawColor(c.r, c.g, c.b, 90 * a)
            surface.DrawRect(0, 0, w, h)
        end
    end

    -- Sedative: the eyelids fall, lift again, then close for good.
    if MedInjector.ClientActive.sedative then
        local close = h * 0.5 * (1 - eyelids())

        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, w, close)
        surface.DrawRect(0, h - close, w, close)

        -- Short gradient on the edge: without it, the band looks like a "black bar".
        for k = 1, 8 do
            surface.SetDrawColor(0, 0, 0, math.max(0, 200 - k * 24))
            surface.DrawRect(0, close + k, w, 1)
            surface.DrawRect(0, h - close - k, w, 1)
        end
    end

    -- Blinding agent: gradual fade-out, then black. Sight only returns for a
    -- short-lived effect.
    p = progress("blind")
    if p then
        local a
        if p < 0.22 then
            a = p / 0.22
        elseif not perm("blind") and p > 0.93 then
            a = (1 - p) / 0.07
        else
            a = 1
        end
        surface.SetDrawColor(0, 0, 0, 255 * a)
        surface.DrawRect(0, 0, w, h)
    end

    -- Caustic: red pulsing.
    i = intensity("caustic")
    if i > 0 then
        local puls = i * (0.6 + 0.4 * math.sin(t * 9))
        surface.SetDrawColor(180, 20, 20, 70 * puls)
        surface.DrawRect(0, 0, w, h)
    end

    -- Anticoagulant: the red spreads as the blood drains away.
    p = progress("hemorrhage")
    if p then
        local puls = 0.5 + 0.5 * math.sin(t * 3)
        surface.SetDrawColor(110, 10, 20, (40 + 60 * p) * (0.6 + 0.4 * puls))
        surface.DrawRect(0, 0, w, h)
    end

    -- Lethal: the field closes into a tunnel, to the beat of a slowing heart.
    p = progress("lethal")
    if p then
        local bpm   = 2.6 - 2.1 * p
        local beat  = math.max(0, math.sin(CurTime() * bpm * math.pi))
        local pulse = beat * (1 - p) * 0.10
        local free  = (1 - math.pow(p, 1.5)) * 0.85 + pulse

        local steps = 26
        local maxR  = math.sqrt(w * w + h * h) * 0.5
        for k = steps, 1, -1 do
            local frac = k / steps
            if frac > free then
                local a = math.Clamp((frac - free) / math.max(0.001, 1 - free), 0, 1)
                local r = maxR * frac
                local inner = maxR * (k - 1) / steps
                local band = math.max(0, r - inner) + 2

                surface.SetDrawColor(0, 0, 0, 255 * a * a)
                surface.DrawRect(0, h * 0.5 - r, w, band)
                surface.DrawRect(0, h * 0.5 + inner, w, band)
                surface.DrawRect(w * 0.5 - r, 0, band, h)
                surface.DrawRect(w * 0.5 + inner, 0, band, h)
            end
        end

        if p > 0.9 then
            surface.SetDrawColor(0, 0, 0, 255 * ((p - 0.9) / 0.1))
            surface.DrawRect(0, 0, w, h)
        end
    end
end)

---------------------------------------------------------------------------
-- Camera
---------------------------------------------------------------------------

hook.Add("CalcView", "MedInjector.Shake", function(ply, pos, ang, fov)
    local t = CurTime()
    local shake, fovAdd, roll, drop = 0, 0, 0, 0
    local i, p

    i = intensity("neurotoxin")
    if i > 0 then shake = shake + 1.4 * i end

    i = intensity("caustic")
    if i > 0 then shake = shake + 0.9 * i end

    p = progress("hemorrhage")
    if p then shake = shake + 0.7 * p end

    i = intensity("hallucino")
    if i > 0 then fovAdd = fovAdd + math.sin(t * 0.8) * 8 * i end

    -- Vertigo: the horizon tips from one side to the other.
    i = intensity("vertigo")
    if i > 0 then
        roll   = roll + math.sin(t * 0.6) * 22 * i
        fovAdd = fovAdd + math.sin(t * 1.7) * 5 * i
        shake  = shake + 0.3 * i
    end

    -- Disorienting agent: slow drift of the view.
    i = intensity("confusion")
    if i > 0 then
        roll   = roll + math.sin(t * 0.45) * 7 * i
        fovAdd = fovAdd + math.cos(t * 0.7) * 3 * i
    end

    -- Convulsions: jolts, not a continuous tremor. The wave only crosses the
    -- threshold in fits and starts.
    i = intensity("convulsion")
    if i > 0 then
        local wave  = math.sin(t * 3.1) + math.sin(t * 5.7) * 0.6
        local spasm = math.max(0, wave - 0.9)
        shake = shake + spasm * 7 * i
        roll  = roll + math.sin(t * 11) * spasm * 9 * i
    end

    i = intensity("adrenal")
    if i > 0 and (C.AdrenalShake or 0) > 0 then
        shake = shake + C.AdrenalShake * i
    end

    -- Lethal: faintness, then collapse, then stillness on the ground.
    p = progress("lethal")
    if p then
        if p < 0.70 then
            local m = p / 0.70
            roll  = roll + math.sin(t * 1.2) * 9 * m
            drop  = drop + 5 * m
            shake = shake + 0.35 * m
        elseif p < 0.78 then
            local f = (p - 0.70) / 0.08
            local crash = f * f
            drop   = drop + 5 + 52 * crash
            roll   = roll + 9 + 76 * crash
            fovAdd = fovAdd + 18 * crash
            if f > 0.85 then shake = shake + (f - 0.85) / 0.15 * 9 end
        else
            local f = (p - 0.78) / 0.22
            drop   = drop + 57
            roll   = roll + 85
            fovAdd = fovAdd + 18 - 6 * f
            shake  = shake + math.max(0, 1.2 - f * 4) * 1.5
        end
    end

    if shake == 0 and fovAdd == 0 and roll == 0 and drop == 0 then return end

    local a = Angle(ang.p, ang.y, ang.r)
    if shake > 0 then
        a.p = a.p + math.sin(t * 27) * shake
        a.y = a.y + math.cos(t * 31) * shake
        a.r = a.r + math.sin(t * 19) * shake * 0.7
    end
    a.r = a.r + roll

    local origin = pos
    if drop > 0 then
        -- Lower the viewpoint AND tilt toward the ground: one without the
        -- other feels like an elevator.
        origin = pos - Vector(0, 0, drop)
        a.p = a.p + drop * 0.55
    end

    return { origin = origin, angles = a, fov = fov + fovAdd, drawviewer = false }
end)

---------------------------------------------------------------------------
-- Tinnitus: continuous ringing
---------------------------------------------------------------------------

local ringing = nil

local function stopRinging()
    if ringing then
        ringing:Stop()
        ringing = nil
    end
end

hook.Add("Think", "MedInjector.Tinnitus", function()
    local ply = LocalPlayer()

    -- Checked here and not in PlayerDeath: that hook only fires on the server,
    -- so the sound loop would run forever after death.
    if not IsValid(ply) or not ply:Alive() then
        stopRinging()
        return
    end

    local i = intensity("tinnitus")

    if i > 0 then
        if not ringing then
            ringing = CreateSound(ply, C.TinnitusSound)
            ringing:PlayEx(0, C.TinnitusPitch)
        end
        ringing:ChangeVolume(C.TinnitusVolume * i, 0.2)
    else
        stopRinging()
    end
end)

---------------------------------------------------------------------------
-- Adrenaline: vision in the dark
--
-- A fullscreen filter cannot reveal what was never rendered: in a cellar with
-- no lamp, the pixels are black and brightening them only yields grey. So we
-- act on the lighting mode: the world is drawn without attenuation, the
-- textures stay sharp and nothing is washed out.
--
-- The mode is reset to zero after every pass, unconditionally.
---------------------------------------------------------------------------

local function lightOn()
    if intensity("adrenal") > 0 then
        render.SetLightingMode(1)
    end
end

local function lightOff()
    render.SetLightingMode(0)
end

hook.Add("PreDrawOpaqueRenderables",       "MedInjector.NightOn",   lightOn)
hook.Add("PostDrawOpaqueRenderables",      "MedInjector.NightOff",  lightOff)
hook.Add("PreDrawTranslucentRenderables",  "MedInjector.NightOn2",  lightOn)
hook.Add("PostDrawTranslucentRenderables", "MedInjector.NightOff2", lightOff)

---------------------------------------------------------------------------
-- Amnesia: loss of bearings
--
-- Nothing is restricted: the player runs, shoots and talks as before. They
-- simply no longer know who they are or who they face.
--
-- Whitelist rather than blacklist: hiding element by element always lets an
-- addon's HUD slip through. Here we hide everything, except the essentials.
---------------------------------------------------------------------------

local KEPT = {
    ["CHudChat"]            = true,
    ["CHudGMod"]            = true,
    ["CHudMenu"]            = true,
    ["CHudCloseCaption"]    = true,
    ["CHudWeaponSelection"] = true,
}

hook.Add("HUDShouldDraw", "MedInjector.Amnesia", function(name)
    if MedInjector.ClientActive.amnesia and not KEPT[name] then
        return false
    end
end)

hook.Add("HUDDrawTargetID", "MedInjector.Amnesia", function()
    if MedInjector.ClientActive.amnesia then return false end
end)

-- Without this, Tab alone would be enough to recover every name.
hook.Add("ScoreboardShow", "MedInjector.Amnesia", function()
    if MedInjector.ClientActive.amnesia then return false end
end)

---------------------------------------------------------------------------
-- Control alteration
--
-- Applied in CreateMove: the command already leaves altered toward the
-- server, so no desync between prediction and server state.
---------------------------------------------------------------------------

hook.Add("CreateMove", "MedInjector.Movement", function(cmd)
    -- Disorienting agent: walking goes backwards.
    if progress("confusion") then
        cmd:SetForwardMove(-cmd:GetForwardMove())
        cmd:SetSideMove(-cmd:GetSideMove())
    end

    -- Vertigo: the player staggers, even while standing still. Three
    -- oscillations of mutually prime periods, so the drift can't be predicted.
    local i = intensity("vertigo")
    if i > 0 and C.VertigoDrift > 0 then
        local t = CurTime()
        local amp = 55 * i * C.VertigoDrift

        local swayX = (math.sin(t * 0.83) * 0.6
                     + math.sin(t * 1.97) * 0.3
                     + math.sin(t * 3.41) * 0.1) * amp

        local swayY = (math.cos(t * 0.61) * 0.6
                     + math.cos(t * 2.29) * 0.4) * amp * 0.7

        cmd:SetSideMove(cmd:GetSideMove() + swayX)
        cmd:SetForwardMove(cmd:GetForwardMove() + swayY)
    end
end)


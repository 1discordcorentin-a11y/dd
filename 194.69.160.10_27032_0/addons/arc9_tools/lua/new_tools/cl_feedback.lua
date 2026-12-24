-- oink.industries
-- lua source: addons/arc9_tools/lua/new_tools/cl_feedback.lua
local foley = "new_tools/foley/"
local resolvedSounds = {}
local beam = Material("sprites/physbeam")
local glow = Material("sprites/light_glow02_add")
local wet = Material("effects/splashwake1")
local smoke = "particle/particle_smokegrenade"
local spark = "effects/spark"
local droplet = "particle/water/waterdrop_001a"
local contactFX = {
    drill = {kind = "drill", delay = 0.075, reach = 2.45},
    screwdriver = {kind = "scrape", delay = 0.23, reach = 1.75, workGain = 0.42},
    power_screwdriver = {kind = "drive", delay = 0.18, reach = 2.25},
    impact_wrench = {kind = "hammer", delay = 0.14, reach = 2.35},
    angle_grinder = {kind = "grinder", delay = 0.060, reach = 2.25},
    lubricant = {kind = "mist", delay = 0.105, touchGain = 0.16},
    gluegun = {kind = "glue", delay = 0.088, workGain = 0.36},
    soldering_iron = {kind = "solder", delay = 0.16, reach = 1.78,
        dwell = 0.14, touchGain = 0.31},
    welder = {kind = "flame", delay = 0.125, dwell = 0.16, touchGain = 0.24},
    mop = {kind = "water", delay = 0.058, workGain = 0.53}
}

local surfaceColors = {
    [MAT_WOOD] = Color(189, 147, 97),
    [MAT_METAL] = Color(212, 213, 206),
    [MAT_GRATE] = Color(185, 192, 196),
    [MAT_VENT] = Color(185, 192, 196),
    [MAT_CONCRETE] = Color(163, 158, 150),
    [MAT_TILE] = Color(196, 193, 181),
    [MAT_DIRT] = Color(146, 117, 87)
}

local function soundPath(tool, event)
    local take = foley .. tool.ToolProfile .. "/" .. event .. ".wav"
    if resolvedSounds[take] == nil then resolvedSounds[take] = file.Exists("sound/" .. take, "GAME") end
    return resolvedSounds[take] and take
end

local function retire(track, slot, now, fade)
    local voice = track.voices[slot]
    if not voice then return end
    track.voices[slot] = nil
    voice.patch:FadeOut(fade)
    track.fading[voice.path] = {patch = voice.patch, deadline = now + fade}
end

local function newVoice(owner, track, slot, path, level, gain, pitch)
    local old = track.fading[path]
    if old then
        old.patch:Stop()
        track.fading[path] = nil
    end
    local patch = CreateSound(owner, path)
    if not patch then return end
    patch:SetSoundLevel(level)
    patch:PlayEx(gain, pitch)
    local voice = {path = path, patch = patch, gain = gain, pitch = pitch}
    track.voices[slot] = voice
    return voice
end

local function stopAudio(track)
    for _, voice in pairs(track.voices) do voice.patch:Stop() end
    for _, voice in pairs(track.fading) do voice.patch:Stop() end
end

local function trimAudio(track, now)
    for path, voice in pairs(track.fading) do
        if now >= voice.deadline then
            voice.patch:Stop()
            track.fading[path] = nil
        end
    end
    for slot, voice in pairs(track.voices) do
        if voice.deadline and now >= voice.deadline then retire(track, slot, now, 0.06) end
    end
end

local function cue(owner, track, slot, event, now, gain, time)
    local path = soundPath(track.tool, event)
    if not path then return end
    retire(track, slot, now, 0.075)
    local voice = newVoice(owner, track, slot, path, slot == "contact" and 64 or 61,
        gain, math.random(98, 102))
    if voice then
        local length = SoundDuration(path)
        voice.deadline = now + (length > 0 and math.min(time, length * 103 / voice.pitch) or time)
    end
end

local function loop(owner, track, slot, path, level, now, target, pitch, ramp)
    if not path then return end
    local voice = track.voices[slot]
    if voice and voice.path ~= path then
        retire(track, slot, now, ramp)
        voice = nil
    end
    if not voice then
        voice = newVoice(owner, track, slot, path, level, 0.02, pitch)
        if not voice then return end
        voice.retry = now + 0.25
    end
    if now >= voice.retry and not voice.patch:IsPlaying() then
        voice.patch:PlayEx(target, pitch)
        voice.retry = now + 0.25
    end
    if math.abs(target - voice.gain) > 0.025 then
        voice.patch:ChangeVolume(target, ramp)
        voice.gain = target
    end
    if math.abs(pitch - voice.pitch) > 2 then
        voice.patch:ChangePitch(pitch, ramp)
        voice.pitch = pitch
    end
end

local metal = {[MAT_METAL] = true, [MAT_GRATE] = true, [MAT_VENT] = true}
local jetRange = {welder = 10.6, lubricant = 20, gluegun = 2.85}

local function motor(owner, track, profile, surface, weight, speed, now)
    local tool = track.tool
    if not profile.loop then return end
    local elapsed = now - (track.motorTime or now)
    track.motorTime = now
    local kind = tool.ToolProfile
    local load = surface and profile.loadLoop and (kind ~= "impact_wrench" or metal[surface])
    local blend = 1 - math.exp(-elapsed * (load and 12 or 8))
    track.load = Lerp(blend, track.load or 0, load and 1 or 0)
    local gas = kind == "welder" or profile.spray
    local motorSpeed = gas and weight or speed
    local pitch = gas and 100 or Lerp(motorSpeed, 75, Lerp(track.load, 100, 91))
    local motorGain = Lerp(track.load, gas and 0.37 or 0.50, 0.23)
    local attack = math.Clamp((now - (track.started or 0) - 0.035) / 0.14, 0, 1)
    loop(owner, track, "motor", soundPath(tool, "motor"), gas and 63 or 68, now,
        motorGain * motorSpeed ^ 0.85 * attack, math.floor(pitch), 0.068)
    if load then
        local event, gain = "load", 0.53
        if kind == "drill" then
            if metal[surface] then
                event = "load_metal"
            elseif surface == MAT_CONCRETE or surface == MAT_TILE then
                event = "load_concrete"
            elseif surface == MAT_WOOD then
                event = "load_wood"
            end
        elseif kind == "angle_grinder" and not metal[surface] then
            local wood = surface == MAT_WOOD
            event = wood and "load_wood" or "load_concrete"
            gain = wood and 0.34 or 0.52
        elseif kind == "impact_wrench" then
            gain = 0.68
        end
        local path = soundPath(tool, event) or soundPath(tool, "load")
        loop(owner, track, "load", path, 67, now, gain * track.load * weight, 100, 0.095)
    elseif track.voices.load then
        local voice = track.voices.load
        if track.load < 0.035 then
            retire(track, "load", now, 0.09)
        else
            loop(owner, track, "load", voice.path, 67, now, track.load * 0.42, 100, 0.14)
        end
    end
end

local function addParticle(emitter, mat, point, color, life, alpha, size, finalSize, velocity, gravity)
    local p = emitter:Add(mat, point)
    if not p then return end
    p:SetColor(color.r, color.g, color.b)
    p:SetDieTime(life)
    p:SetStartAlpha(alpha)
    p:SetEndAlpha(0)
    p:SetStartSize(size)
    p:SetEndSize(finalSize)
    p:SetVelocity(velocity)
    p:SetGravity(gravity)
    p:SetAirResistance(mat == smoke and 18 or 8)
    p:SetRoll(math.Rand(-math.pi, math.pi))
    p:SetRollDelta(math.Rand(-1.3, 1.3))
    return p
end

local amber = Color(255, 159, 73)
local pale = Color(235, 224, 192)
local hot = Color(255, 235, 186)
local mistColor = Color(205, 220, 224)
local waterColor = Color(192, 216, 225)
local adhesive = Color(220, 210, 185)
local fume = Color(193, 199, 200)
local drift = Vector(0, 0, 15)
local fall = Vector(0, 0, -134)
local rise = Vector(0, 0, 25)

local function sprayContact(kind, point, normal, mat, aim, load)
    local origin = point + normal * 0.36
    local emitter = ParticleEmitter(origin, false)
    if not emitter then return end
    local tangent = aim - normal * aim:Dot(normal)
    if tangent:LengthSqr() < 0.04 then tangent = normal:Angle():Right() end
    tangent:Normalize()
    local lateral = normal:Cross(tangent)
    local metallic = metal[mat]
    local grinding = kind == "grinder"
    local cuttingMetal = grinding and metallic

    if cuttingMetal then
        local count = math.floor(10 + load * 7)
        for i = 1, count do
            local chip = i % 4 == 0
            local speed = chip and math.Rand(57, 129) or math.Rand(170, 328)
            local width = chip and 0.36 or 0.14
            local spread = lateral * math.Rand(-width, width) + normal * math.Rand(0.055, chip and 0.49 or 0.24)
            local p = addParticle(emitter, spark, origin, chip and amber or hot,
                math.Rand(0.12, 0.32), 247, chip and 0.32 or 0.19, 0.025, (tangent + spread) * speed, fall)
            if p then
                p:SetStartLength(chip and math.Rand(0.6, 2.0) or math.Rand(3.8, 8.6))
                p:SetEndLength(0.08)
                if chip then
                    p:SetCollide(true)
                    p:SetBounce(0.29)
                end
            end
        end
    end

    if kind == "drill" or kind == "drive" or kind == "scrape" or (grinding and not metallic) then
        local color = surfaceColors[mat] or pale
        local wood = mat == MAT_WOOD
        local count = grinding and 7 or kind == "drill" and 5 or kind == "scrape" and 1 or 2
        for _ = 1, count do
            local velocity = normal * math.Rand(12, 34) + tangent * math.Rand(1, grinding and 88 or 17)
                + lateral * math.Rand(-16, 16)
            local p = addParticle(emitter, spark, origin, color, math.Rand(0.16, 0.34), metallic and 170 or 206,
                math.Rand(0.16, wood and 0.45 or 0.29), 0.045, velocity, fall)
            if p then
                p:SetStartLength(wood and math.Rand(0.5, 1.25) or 0.24)
                p:SetEndLength(0.08)
            end
        end
        if not metallic and kind ~= "scrape" then
            addParticle(emitter, smoke, origin, color, grinding and 0.64 or 0.43, grinding and 122 or 108,
                0.58, grinding and 6.3 or 3.9, normal * 13 + tangent * (grinding and 26 or 0) + VectorRand() * 8, drift)
            if grinding then
                addParticle(emitter, smoke, origin + normal * 0.48, color, 0.48, 94, 0.92, 4.8,
                    normal * 18 + tangent * math.Rand(29, 52), drift)
            end
        end
    elseif kind == "solder" then
        local curl = math.sin(CurTime() * 11)
        local p = addParticle(emitter, smoke, origin, fume, math.Rand(0.62, 0.82), 128, 0.32, 2.9,
            normal * 2.7 + lateral * (curl * 3) + rise * 0.39, rise + lateral * (-curl * 8))
        if p then p:SetRollDelta(1.6 * curl) end
        addParticle(emitter, smoke, origin + Vector(0, 0, 0.7), fume, 0.46, 72, 0.48, 2.2,
            normal * 5 + lateral * (-curl * 3.2) + rise * 0.55, drift)
    elseif kind == "flame" or cuttingMetal then
        addParticle(emitter, smoke, origin, fume, 0.36, kind == "flame" and 37 or 58, 0.45, 3.05,
            normal * 4 + tangent * (cuttingMetal and 23 or 8) + rise * 0.44, drift)
    elseif kind == "hammer" then
        for side = -1, 1, 2 do
            addParticle(emitter, spark, origin, Color(198, 195, 183), 0.12, 125, 0.22, 0.04,
                normal * 14 + lateral * (side * 14), fall)
        end
    elseif kind == "water" then
        for _ = 1, math.floor(1 + load * 4) do
            local p = addParticle(emitter, droplet, origin + lateral * math.Rand(-4.3, 4.3), waterColor,
                0.21, 145, 0.26, 0.085, tangent * math.Rand(11, 25) + normal * math.Rand(7, 16) + VectorRand() * 6, fall)
            if p then
                p:SetCollide(true)
                p:SetBounce(0.05)
            end
        end
    elseif kind == "mist" then
        addParticle(emitter, smoke, origin, mistColor, 0.27, 76, 0.54, 3.65,
            normal * 6 + tangent * 13 + VectorRand() * 6, drift * 0.4)
    end
    emitter:Finish()
end

local function sprayNozzle(endPose)
    local point, direction, span = endPose.point, endPose.direction, endPose.span
    if span < 0.45 then return end
    local emitter = ParticleEmitter(point, false)
    if not emitter then return end
    local side, up = direction:Angle():Right(), endPose.up
    for i = 1, 6 do
        local core = i <= 2
        local velocity = core and math.Rand(140, 195) or math.Rand(83, 128)
        -- Hold a short spray long enough to draw when the nozzle is almost against a surface.
        local life = math.Clamp(span / velocity, 0.065, 0.19)
        velocity = math.min(velocity, span * 0.90 / life)
        local spread = core and 0.045 or 0.15
        local ray = direction + side * math.Rand(-spread, spread) + up * math.Rand(-spread, spread)
        addParticle(emitter, smoke, point, mistColor, life, core and 132 or 82, core and 0.20 or 0.28,
            math.Clamp(span * 0.17, 0.38, core and 1.2 or 3.1), ray * velocity, Vector(0, 0, -9))
    end
    emitter:Finish()
end

local function contactLight(tool, kind, surface, point, now, pressure)
    if (kind ~= "grinder" or not metal[surface]) and kind ~= "flame" then return end
    local light = DynamicLight(tool:EntIndex())
    if not light then return end
    light.pos = point
    if kind == "grinder" then
        light.r, light.g, light.b = 255, 169, 81
        light.brightness, light.size, light.decay = 0.55 + 0.48 * pressure, 46, 475
        light.dietime = now + 0.08
    else
        light.r, light.g, light.b = 106, 164, 255
        light.brightness, light.size, light.decay = 0.23, 25, 85
        light.dietime = now + 0.17
    end
end

local function solidSurface(trace)
    local entity = trace.Entity
    return trace.Hit and not trace.StartSolid and not trace.HitSky
        and not (IsValid(entity) and (entity:IsPlayer() or entity:IsNPC() or entity:IsNextBot()))
end

local function findContact(tool, owner, profile, fx, weight, cycle, now)
    if profile.contact == "floor" then
        local pose = tool:GetMopPose(owner, profile, weight, cycle, 0, 0)
        return pose.contact, pose.velocity
    end

    local endPose = tool.ToolWorkingEnd
    if not endPose or now - endPose.time > 0.12 then return end
    if jetRange[tool.ToolProfile] then return endPose.jetHit, endPose.direction, endPose end
    if not endPose.normal then return end

    local ray = -endPose.normal
    local trace = util.TraceLine({
        start = endPose.point - ray * 2.25, endpos = endPose.point + ray * fx.reach,
        filter = {owner, tool}, mask = MASK_SOLID
    })
    if not solidSurface(trace) then return end

    local aim = endPose.direction
    if profile.wheelCenter then
        local tangent = trace.HitNormal:Cross(endPose.up)
        if tangent:LengthSqr() > 0.05 then aim = tangent:GetNormalized() end
    end
    return trace, aim
end

local function crossedBeat(previous, current, beats)
    for i, beat in ipairs(beats) do
        if math.floor(current - beat) > math.floor(previous - beat) then return i end
    end
end

local surfaceMarks = {
    water = {length = 11.5, width = 8.8, alpha = 39, life = 1.18, color = waterColor, spacing = 1.8},
    mist = {length = 3.75, width = 3.4, alpha = 47, life = 0.94, color = mistColor, spacing = 0.70},
    glue = {width = 0.61, alpha = 207, life = 2.25, color = adhesive, spacing = 0.38}
}

return function(SWEP, phase)
    local tracks = {}
    local marks = {}
    local nextUpdate = 0

    function SWEP:StopToolFeedback()
        for owner, track in pairs(tracks) do
            if track.tool == self then
                stopAudio(track)
                tracks[owner] = nil
            end
        end
    end

    hook.Add("PostDrawTranslucentRenderables", "NewTools.FloorStreaks", function(depth, skybox)
        if depth or skybox or #marks == 0 then return end
        local now = CurTime()
        for i = #marks, 1, -1 do
            local mark = marks[i]
            local style = mark.style
            local fade = 1 - (now - mark.time) / style.life
            if fade <= 0 then
                table.remove(marks, i)
            else
                local color = style.color
                local alpha = math.floor(style.alpha * fade ^ 0.65)
                if style == surfaceMarks.glue then
                    render.SetColorMaterial()
                    render.DrawSphere(mark.pos, style.width * 0.31, 8, 5, Color(color.r, color.g, color.b, alpha))
                else
                    local along, across = mark.tangent * (style.length * 0.5), mark.across * (style.width * 0.5)
                    local point = mark.pos
                    render.SetMaterial(wet)
                    render.DrawQuad(point - along + across, point + along + across,
                        point + along - across, point - along - across, Color(color.r, color.g, color.b, alpha))
                end
            end
        end
    end)

    hook.Add("Think", "NewTools.ClientFeedback", function()
        local now = CurTime()
        if now < nextUpdate then return end
        nextUpdate = now + 0.025
        local viewer = LocalPlayer()
        if not IsValid(viewer) then return end
        local eye = EyePos()

        -- A dedicated server only has to replicate tool state. The samples live in the content pack.
        for _, owner in player.Iterator() do
            local tool = owner:GetActiveWeapon()
            local track = tracks[owner]
            if IsValid(tool) and tool.IsNewTool and not tool:IsDormant() then
                local distanceSqr = owner:GetPos():DistToSqr(eye)
                if owner ~= viewer and distanceSqr >= 850 ^ 2 then continue end
                if not tool:CanOperate(owner) then continue end
                local profile = tool:GetToolProfile()
                if profile then
                    if not track or track.tool ~= tool then
                        if track then stopAudio(track) end
                        track = {tool = tool, voices = {}, fading = {}}
                        tracks[owner] = track
                    end
                    track.seen = now
                    local state, _, weight, _, _, speed = tool:GetToolMotion(now)
                    local cycle, strokes, press = tool:GetToolStroke(now, profile)
                    local fx = contactFX[tool.ToolProfile]
                    local trace, direction, endPose
                    local running = state == phase.start or state == phase.work
                    local close = distanceSqr < 650 ^ 2
                    if state == phase.work then
                        trace, direction, endPose = findContact(tool, owner, profile, fx, weight, cycle, now)
                    elseif state == phase.start and profile.spray then
                        endPose = tool.ToolWorkingEnd
                    end
                    trimAudio(track, now)

                    if track.state ~= state then
                        local wasRunning = track.state == phase.start or track.state == phase.work
                        track.state = state
                        if state == phase.draw then
                            cue(owner, track, "handling", "draw", now, 0.34, 0.46)
                        elseif state == phase.start then
                            if profile.loop and not wasRunning then
                                cue(owner, track, "power", "start", now, 0.60, 0.4)
                                track.started = now
                            end
                            track.nextParticle, track.nextJet = now, now
                            track.stroke = 0
                            track.markPoint = nil
                        elseif state == phase.holster then
                            cue(owner, track, "handling", "stow", now, 0.34, 0.42)
                        end
                        if not running then
                            if profile.loop and wasRunning then cue(owner, track, "power", "stop", now, 0.46, 0.54) end
                            retire(track, "load", now, 0.09)
                            retire(track, "contact", now, 0.08)
                            retire(track, "touch", now, 0.12)
                            track.surface, track.contactSince = nil, nil
                        end
                    end

                    if running then
                        if trace then
                            track.contactSince = track.contactSince or now
                            track.surface, track.touched = trace.MatType, now
                        elseif track.surface and now - track.touched > 0.09 then
                            track.surface, track.contactSince = nil, nil
                        end
                        local surface = track.surface
                        if owner ~= viewer and not surface and tool:GetToolContactNormal():LengthSqr() > 0.5 then
                            surface = tool:GetToolContactMaterial()
                        end
                        motor(owner, track, profile, surface, weight, speed, now)
                    elseif profile.spin and speed > 0.04 then
                        motor(owner, track, profile, nil, weight, speed, now)
                    else
                        retire(track, "motor", now, 0.085)
                        track.load, track.motorTime = 0, nil
                    end
                    if profile.spray and endPose and endPose.span and running and close
                        and now - endPose.time < 0.12 and now >= (track.nextJet or 0) then
                        sprayNozzle(endPose)
                        track.nextJet = now + 0.037
                    end
                    if trace then
                        local dwell = now - track.contactSince
                        local previous = math.min(track.stroke or 0, strokes)
                        local beat = profile.beats and crossedBeat(previous, strokes, profile.beats)
                        if beat then
                            cue(owner, track, "contact", beat == 2 and "return" or "work", now, fx.workGain, 0.57)
                        end
                        if fx.touchGain and dwell >= (fx.dwell or 0.065) and track.lastTouch ~= track.contactSince then
                            track.lastTouch = track.contactSince
                            if now >= (track.nextTouch or 0) then
                                cue(owner, track, "touch", "touch", now, fx.touchGain, 0.38)
                                track.nextTouch = now + 0.48
                            end
                        end
                        local moving = fx.kind ~= "water" or direction:LengthSqr() > 2.8
                        local pressing = (fx.kind ~= "scrape" and fx.kind ~= "glue") or press > 0.33
                        local seated = fx.kind ~= "hammer" or (metal[trace.MatType] and dwell < 0.09)
                        if close and moving and pressing and seated and fx.delay and dwell >= (fx.dwell or 0)
                            and now >= (track.nextParticle or 0) then
                            local point, normal = trace.HitPos, trace.HitNormal
                            if fx.kind ~= "glue" then
                                local intensity = fx.kind == "grinder" and track.load or press
                                sprayContact(fx.kind, point, normal, trace.MatType, direction, intensity)
                                contactLight(tool, fx.kind, trace.MatType, point + normal * 1.1, now, intensity)
                            end
                            local mark = surfaceMarks[fx.kind]
                            if mark and (not track.markPoint or track.markPoint:DistToSqr(point) >= mark.spacing ^ 2
                                or now - track.markTime > mark.life * 0.55) then
                                local tangent = direction - normal * direction:Dot(normal)
                                if tangent:LengthSqr() < 0.01 then tangent = normal:Angle():Right() end
                                tangent:Normalize()
                                if #marks >= 48 then table.remove(marks, 1) end
                                marks[#marks + 1] = {pos = point + normal * 0.1, time = now, tangent = tangent,
                                    across = normal:Cross(tangent), style = mark}
                                track.markPoint, track.markTime = point, now
                            end
                            track.nextParticle = now + fx.delay
                        end
                    elseif not track.surface then
                        retire(track, "contact", now, 0.12)
                    end
                    track.stroke = strokes
                end
            end
        end

        for owner, track in pairs(tracks) do
            if track.seen ~= now then
                stopAudio(track)
                tracks[owner] = nil
            end
        end
    end)

    function SWEP:DrawToolTip(point, pose, tip)
        local profile = self:GetToolProfile()
        local state, angle = pose.state, pose.ang
        if state ~= phase.work and not (state == phase.start and pose.weight > 0.5 and profile.freeAir) then
            self.ToolWorkingEnd = nil
            return
        end
        local kind = self.ToolProfile
        if profile.contact == "floor" then return end
        local direction = (profile.aimAxis or (profile.tip - profile.right.center):GetNormalized()) * 1
        direction:Rotate(angle)
        local nozzle = self:GetRenderedToolTip(point, pose, tip)
        local endPose = {point = nozzle, direction = direction, up = angle:Up(),
            time = CurTime(), normal = pose.normal}
        if not render.GetRenderTarget() then self.ToolWorkingEnd = endPose end
        local length = jetRange[kind]
        if not length then return end
        if pose.contact then
            local aimed = (pose.contact - nozzle):GetNormalized()
            if aimed:Dot(direction) > 0.87 then
                direction = LerpVector(kind == "gluegun" and 0.90 or 0.62, direction, aimed):GetNormalized()
                endPose.direction = direction
            end
        end
        if kind == "welder" then
            length = length * (Lerp(pose.weight, 0.57, 1) + math.sin(CurTime() * 37) * 0.028)
        elseif kind == "lubricant" then
            length = Lerp(pose.weight, 9, length)
        end
        local obstruction = util.TraceLine({start = nozzle, endpos = nozzle + direction * length,
            filter = {self:GetOwner(), self}, mask = MASK_SOLID})
        if obstruction.StartSolid then return end
        if obstruction.Hit then
            length = length * obstruction.Fraction
            if solidSurface(obstruction) then endPose.jetHit = obstruction end
        end
        endPose.span = length
        if length < 0.05 or kind == "lubricant" then return end

        if kind == "welder" then
            local scale = Lerp(pose.weight, 0.53, 1) * (1 + math.sin(CurTime() * 53) * 0.095)
            local focus = nozzle + direction * (length * 0.24)
            local tail = nozzle + direction * (length * 0.65)
            render.SetMaterial(beam)
            render.StartBeam(5)
            render.AddBeam(nozzle, 0.34, 0, Color(104, 170, 250, 164))
            render.AddBeam(focus, 1.32 * scale, 0.24, Color(54, 112, 255, 189))
            render.AddBeam(tail, 0.79 * scale, 0.65, Color(86, 151, 252, 128))
            render.AddBeam(nozzle + direction * (length * 0.88), 0.39 * scale, 0.88, Color(110, 157, 249, 62))
            render.AddBeam(nozzle + direction * length, 0.045, 1, Color(143, 192, 255, 0))
            render.EndBeam()
            render.StartBeam(3)
            render.AddBeam(nozzle, 0.30, 0, Color(170, 215, 255, 180))
            render.AddBeam(nozzle + direction * (length * 0.16), 0.49 * scale, 0.34, Color(218, 239, 255, 239))
            render.AddBeam(nozzle + direction * (length * 0.47), 0.035, 1, Color(130, 194, 255, 7))
            render.EndBeam()
            render.SetMaterial(glow)
            render.DrawSprite(focus, 2.55 * scale, 2.55 * scale, Color(80, 149, 255, 108))
        elseif endPose.jetHit and pose.pressure > 0.25 then
            local sag = Vector(0, 0, length * length * 0.030)
            local thickness = Lerp(pose.pressure, 0.075, 0.21)
            render.SetColorMaterial()
            render.StartBeam(4)
            render.AddBeam(nozzle, thickness, 0, Color(237, 228, 209, 198))
            render.AddBeam(nozzle + direction * (length * 0.38) - sag * 0.75, thickness * 0.70, 0.38, Color(233, 221, 197, 164))
            render.AddBeam(nozzle + direction * (length * 0.76) - sag, thickness * 0.62, 0.76, Color(226, 209, 184, 159))
            render.AddBeam(endPose.jetHit.HitPos, thickness * 1.38, 1, Color(218, 202, 175, 192))
            render.EndBeam()
        end
    end
end


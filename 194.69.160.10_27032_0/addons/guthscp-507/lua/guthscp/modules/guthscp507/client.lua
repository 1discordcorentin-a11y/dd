-- oink.industries
-- lua source: addons/guthscp-507/lua/guthscp/modules/guthscp507/client.lua
local guthscp = _G.guthscp
local M = guthscp.modules.guthscp507
local R = guthscp.ld_sweps

if not R.client_ready then
    R.client_ready = true
    local visuals = CreateClientConVar("ld_scp_visual_effects", "1", true, false, "Enable optional SCP screen effects.", 0, 1)
    local hud = CreateClientConVar("ld_scp_hud", "1", true, false, "Show SCP ability status.", 0, 1)
    local orange = Color(196, 168, 140)
    local backgroundMatrix = Matrix()
    local backgroundOrigin = Vector()

    -- HUD compact des capacites et cooldowns, adapte a la resolution (Weapon -> nil).
    function R.draw_hud(weapon)
        local LDUI = rawget(_G, "LDUI")
        if not hud:GetBool() or not LDUI or not LDUI.C then return end
        local module = R.module(weapon)
        if not module then return end
        local S, C = LDUI.S, LDUI.C
        local width, row, pad = math.Clamp(S(320), 240, 420), S(27), S(12)
        local count = #module.spec.controls
        local height = S(48) + count * row + pad
        local x, y = ScrW() - width - S(28), ScrH() - height - S(96)
        backgroundOrigin:SetUnpacked(x, y, 0)
        backgroundMatrix:SetTranslation(backgroundOrigin)
        cam.PushModelMatrix(backgroundMatrix)
        LDUI.PaintScpBg(width, height)
        cam.PopModelMatrix()
        draw.SimpleText(module.name, "LD.Subhead", x + pad, y + S(13), C.text)
        local now = CurTime()
        for index, control in ipairs(module.spec.controls) do
            local yy = y + S(42) + (index - 1) * row
            local ready = math.max(weapon:GetNW2Float("LD.SCP.Ready." .. control.slot, 0), weapon:GetNW2Float("LD.SCP.SequenceUntil", 0), weapon:GetOwner():GetNW2Float("LD.SCP.Down", 0))
            local remaining = math.max(0, ready - now)
            draw.SimpleText(control.key, "LD.Mono", x + pad, yy, C.muted)
            local label = control.label
            if module.spec.id == "846" and control.slot == "primary" then label = ({"Révolver", "Fusil", "Roquette", "Gaz", "Explosif"})[weapon:GetNW2Int("LD.SCP.Mode", 1)] or label end
            draw.SimpleText(label, "LD.Body", x + S(60), yy, C.text)
            draw.SimpleText(remaining > 0 and string.format("%.1f s", remaining) or "PRÊT", "LD.Caption", x + width - pad, yy, remaining > 0 and orange or C.muted, TEXT_ALIGN_RIGHT)
        end
        local finish = weapon:GetNW2Float("LD.SCP.CastEnd", 0)
        if finish > now then
            local start = weapon:GetNW2Float("LD.SCP.CastStart", now)
            surface.SetDrawColor(orange)
            surface.DrawRect(x, y + height - S(3), width * math.Clamp((now - start) / math.max(0.01, finish - start), 0, 1), S(3))
        end
        local info
        if module.spec.id == "008a" then info = string.format("Stade %d · %.0f", weapon:GetNW2Int("LD.SCP.ZombieStage", 1), weapon:GetNW2Float("LD.SCP.ZombieReserve", 90)) end
        if module.spec.id == "034" then info = string.format("Peau : %d", weapon:GetNW2Int("LD.SCP.Samples", 0)) end
        if module.spec.id == "1499" and weapon:GetNW2Bool("LD.SCP.MaskOn", false) then info = "MASQUE ENFILÉ" end
        if module.spec.id == "682" then info = string.format("Taille %.2f", weapon:GetNW2Float("LD.SCP.Size", weapon:GetOwner():GetModelScale())) end
        if weapon:GetNW2Bool("LD.SCP.Disguised", false) then info = string.format("Intégrité %.0f", weapon:GetNW2Float("LD.SCP.Integrity", R.option(module, "disguise_health"))) end
        local down = weapon:GetOwner():GetNW2Float("LD.SCP.Down", 0) - now
        if down > 0 then info = string.format("Régénération %.0f s", down) end
        if weapon:GetNW2Bool("LD.SCP.Vanished", false) then info = "DISPARU" end
        if info then draw.SimpleText(info, "LD.Caption", x + width - pad, y + S(14), orange, TEXT_ALIGN_RIGHT) end
        local cx, cy, gap, length = ScrW() * 0.5, ScrH() * 0.5, S(3), S(4)
        surface.SetDrawColor(weapon:GetNW2Float("LD.SCP.HitFlash", 0) > now and orange or C.muted)
        surface.DrawLine(cx - gap - length, cy, cx - gap, cy)
        surface.DrawLine(cx + gap, cy, cx + gap + length, cy)
        surface.DrawLine(cx, cy - gap - length, cx, cy - gap)
        surface.DrawLine(cx, cy + gap, cx, cy + gap + length)
    end

    -- Voile SCP-966 : compatible avec les lunettes du serveur et la lampe torche (Player -> boolean|nil).
    hook.Add("PrePlayerDraw", "LD.SCP.Cloak", function(ply)
        local viewer = LocalPlayer()
        if not IsValid(viewer) or viewer == ply then return end
        local weapon = ply:GetWeapon("guthscp_966")
        local module = R.module(weapon)
        if not module or weapon:GetNW2Float("LD.SCP.Cloak", 0) <= CurTime() then return end
        if viewer:GetNWBool("SCP_HasNightvision", false) or viewer:GetNW2Bool("LD.SCP.NightVision", false) then return end
        if viewer:GetPos():DistToSqr(ply:GetPos()) < R.option(module, "reveal_distance") ^ 2 then return end
        if R.option(module, "flashlight_reveal") and viewer:FlashlightIsOn() and viewer:GetAimVector():Dot((ply:WorldSpaceCenter() - viewer:EyePos()):GetNormalized()) > 0.8 then return end
        return true
    end)

    -- Vue du deguisement ou du corps en regeneration, avec collision camera (Player, Vector, Angle, number -> table|nil).
    hook.Add("CalcView", "LD.SCP.View", function(ply, origin, angles, fov)
        local weapon = ply:GetActiveWeapon()
        local module = R.module(weapon)
        if not module then return end
        local down = ply:GetNW2Float("LD.SCP.Down", 0) > CurTime()
        if not down and not weapon:GetNW2Bool("LD.SCP.Disguised", false) then return end
        local body = ply:GetNW2Entity("LD.SCP.Body")
        local center = down and IsValid(body) and body:WorldSpaceCenter() or ply:WorldSpaceCenter()
        local tr = util.TraceHull({start = center, endpos = center - angles:Forward() * 110 + Vector(0, 0, 35), mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4), filter = {ply, body}, mask = MASK_SOLID})
        return {origin = tr.HitPos, angles = (center - tr.HitPos):Angle(), fov = fov, drawviewer = true}
    end)

    -- Effet de vertige doux, optionnel ; aucune modification forcee des angles (Player, Vector, Angle, number -> table|nil).
    hook.Add("CalcView", "LD.SCP.Daze", function(ply, origin, angles, fov)
        if not visuals:GetBool() or ply:GetNW2Float("LD.SCP.Daze", 0) <= CurTime() then return end
        local roll = math.sin(CurTime() * 2) * 1.5
        return {origin = origin, angles = Angle(angles.p, angles.y, angles.r + roll), fov = fov}
    end)

    -- Surdite temporaire : attenuation locale seulement, sans DSP persistant (EmitSoundInfo -> boolean|nil).
    hook.Add("EntityEmitSound", "LD.SCP.DeafSound", function(data)
        local ply = LocalPlayer()
        if not IsValid(ply) or ply:GetNW2Float("LD.SCP.Deaf", 0) <= CurTime() then return end
        data.Volume = data.Volume * 0.15
        return true
    end)

    -- Reperage infrarouge de 966, limite aux sujets visibles (aucun retour).
    hook.Add("PreDrawHalos", "LD.SCP.NightVision", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:GetNWBool("SCP_HasNightvision", false) then return end
        local targets = {}
        for _, target in ipairs(player.GetAll()) do
            if target:Alive() and IsValid(target:GetWeapon("guthscp_966")) and ply:IsLineOfSightClear(target) then targets[#targets + 1] = target end
        end
        if #targets > 0 then halo.Add(targets, orange, 1, 1, 1, true, false) end
    end)
    hook.Add("PreDrawHalos", "LD.SCP.Mark", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local weapon = ply:GetActiveWeapon()
        if not R.module(weapon) or weapon:GetNW2Float("LD.SCP.MarkUntil", 0) <= CurTime() then return end
        local target = weapon:GetNW2Entity("LD.SCP.Mark")
        if IsValid(target) and ply:IsLineOfSightClear(target) then halo.Add({target}, orange, 1, 1, 1, true, false) end
    end)
end

-- Guide et preecoute locaux dans la page native GuthSCP (DForm -> nil).
M.menu.pages = {function(form)
    local LDUI = rawget(_G, "LDUI")
    form:SetName("Utilisation et préécoute")
    form:Help(M.description)
    for _, control in ipairs(M.spec.controls) do form:Help(control.key .. " : " .. control.label) end
    form:Help("La configuration ci-dessous est appliquée avec le bouton GuthSCP. Les listes de sons acceptent plusieurs chemins relatifs à sound/. Une liste vide coupe ce son.")
    if not LDUI or not LDUI.Button then return end
    for _, meta in ipairs(M.spec.options) do
        if meta.key:EndsWith("_sounds") then
            local button = LDUI.Button(form, "Écouter : " .. meta.name, "secondary", function()
                local choices = R.option(M, meta.key)
                local parent = form:GetParent()
                if parent.form then choices = guthscp.config.serialize_form(parent.form)[meta.key] or choices end
                if R.previewSound then R.previewSound:Stop() R.previewSound = nil end
                if not istable(choices) or #choices == 0 or not IsValid(LocalPlayer()) then return end
                local path = choices[1]
                if not isstring(path) or #path > 200 or path:find(":", 1, true) or path:find("..", 1, true) then return end
                path = M.resolve_phase_sound(path, meta.key)
                local patch = CreateSound(LocalPlayer(), path)
                if not patch then return end
                R.previewSound = patch
                patch:PlayEx(R.option(M, "sound_volume"), R.option(M, "sound_pitch"))
                timer.Simple(8, function() if R.previewSound == patch then patch:Stop() R.previewSound = nil end end)
            end)
            button:Dock(TOP) button:SetTall(LDUI.S(28)) button:DockMargin(6, 3, 6, 3)
        end
    end
    local stop = LDUI.Button(form, "Arrêter la préécoute", "secondary", function()
        if R.previewSound then R.previewSound:Stop() R.previewSound = nil end
    end)
    stop:Dock(TOP) stop:SetTall(LDUI.S(28)) stop:DockMargin(6, 3, 6, 3)
end}

-- Remplace le son historique si le contenu audio n'est pas monté (string, string -> string).
function M.resolve_phase_sound(path, key)
    if key == "phase_sounds" and path == "scp-049_tension.mp3" and not file.Exists("sound/" .. path, "GAME") then
        return "ambient/levels/citadel/portal_beam_shoot5.wav"
    end
    return path
end

local phase_key = "LD.SCP.507PhaseUntil"
local previous_phase = 0
local vision_amount = 0
local monochrome = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0
}

-- Retire le masquage de l'ancienne version lors d'un rechargement Lua.
hook.Remove("PrePlayerDraw", "LD.SCP.507Phase")

-- Joue le signal sonore uniquement au début d'une phase du joueur local (aucun retour).
hook.Add("Think", "LD.SCP.507PhaseSound", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local phase = ply:GetNW2Float(phase_key, 0)
    if phase == previous_phase then return end
    previous_phase = phase
    if phase <= CurTime() or not R.option(M, "sounds_enabled") then return end

    local choices = R.option(M, "phase_sounds")
    if not istable(choices) or #choices == 0 then return end
    local path = choices[math.random(#choices)]
    if not isstring(path) or path == "" or #path > 200 or path:find(":", 1, true) or path:find("..", 1, true) then return end
    ply:EmitSound(M.resolve_phase_sound(path, "phase_sounds"), R.option(M, "sound_level"), R.option(M, "sound_pitch"), R.option(M, "sound_volume"))
end)

-- Désature progressivement la vue autour du téléport selon les préférences visuelles (aucun retour).
hook.Add("RenderScreenspaceEffects", "LD.SCP.507PhaseView", function()
    local ply = LocalPlayer()
    local visuals = GetConVar("ld_scp_visual_effects")
    if not IsValid(ply) or not ply:Alive() or not R.option(M, "effects_enabled") or (visuals and not visuals:GetBool()) then
        vision_amount = 0
        return
    end
    local left = ply:GetNW2Float("LD.SCP.507VisionUntil", 0) - CurTime()
    if left <= 0 then
        vision_amount = 0
        return
    end

    vision_amount = math.Approach(vision_amount, math.min(1, left / 0.6), FrameTime() * 3)
    monochrome["$pp_colour_colour"] = 1 - vision_amount
    DrawColorModify(monochrome)
end)


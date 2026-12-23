-- oink.industries
-- lua source: addons/guthscp-181/lua/guthscp/modules/guthscp181/client.lua
local guthscp = _G.guthscp
local M = guthscp.modules.guthscp181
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

-- Supprime le substitut visuel de l'ancienne version lors d'un rechargement Lua.
hook.Remove("PrePlayerDraw", "LD.SCP181.DrawBin")
hook.Remove("ShutDown", "LD.SCP181.DrawBin")
if IsValid(R.scp181Visual) then R.scp181Visual:Remove() end
R.scp181Visual = nil

-- Empêche GMod Legs 3 de dessiner le dernier corps humain en vue subjective (aucun paramètre -> boolean?).
hook.Add("ShouldDisableLegs", "LD.SCP181.HideLegs", function()
    local ply = LocalPlayer()
    if IsValid(ply) and ply:Team() == _G[M.spec.team] then return true end
end)

local previewHook = "LD.SCP181.Preview"
local demo = {"idle", "ambush", "move", "windup", "charge", "absorb_charge", "escape", "absorb", "windup", "charge", "recover"}
local attack = {"windup", "charge", "absorb_charge"}

-- Interpolation douce entre deux instants (number, number, number -> number).
local function ease(t, a, b)
    local u = math.Clamp((t - a) / (b - a), 0, 1)
    return u * u * (3 - 2 * u)
end

-- Applique les flexions dans le repère du corps en conservant la longueur des membres (Entity, number -> nil).
local function bend_limbs(body, count)
    local t = body.absorbTime
    if not t then return end
    local fold = ease(t, 0.34, 0.85) * (1 - ease(t, 0.9, 1.4))
    local reach = ease(t, 0.14, 0.45) * (1 - ease(t, 0.55, 1.1))
    local lag = ease(t, 0.62, 1.08) * (1 - ease(t, 1.1, 1.46))
    local duck = body.absorbDuck or 0
    fold = fold * (1 - duck)
    local bends = {
        Spine = 14 * fold + 16 * duck, Neck1 = 12 * fold - 10 * duck,
        L_Thigh = -45 * fold - 60 * duck, R_Thigh = -29 * fold - 60 * duck,
        L_Calf = 59 * fold + 11 * lag + 120 * duck, R_Calf = 43 * fold + 23 * lag + 120 * duck,
        L_UpperArm = -48 * reach + 57 * lag, R_UpperArm = -40 * reach + 44 * lag,
        L_Forearm = -65 * reach - 22 * lag, R_Forearm = -72 * reach - 30 * lag
    }
    local transforms = {}
    local axis = body:GetRight()
    for i = 0, count - 1 do
        local transform = transforms[body:GetBoneParent(i)]
        local angle = bends[body.absorbBones[i]]
        if transform or (angle and angle ~= 0) then
            local matrix = body:GetBoneMatrix(i)
            if matrix then
                if angle and angle ~= 0 then
                    local pivot = matrix:GetTranslation()
                    local rotation = Angle()
                    rotation:RotateAroundAxis(axis, -angle)
                    local joint = Matrix()
                    joint:SetAngles(rotation)
                    joint:SetTranslation(pivot - joint * pivot)
                    transform = transform and transform * joint or joint
                end
                body:SetBoneMatrix(i, transform * matrix)
            end
            transforms[i] = transform
        end
    end
end

-- Masque seulement la partie passée sous la lèvre, sans transparence (Entity -> nil).
local function draw_body(body)
    if not body.absorbPlane then body:DrawModel() return end
    local previous = render.EnableClipping(true)
    render.PushCustomClipPlane(Vector(0, 0, 1), body.absorbPlane)
    body:DrawModel()
    render.PopCustomClipPlane()
    render.EnableClipping(previous)
end

-- Crée une doublure locale sans collision et sans entité médicale (table -> Entity?).
local function make_body(info)
    if not util.IsValidModel(info.path) then return end
    local body = ClientsideModel(info.path, RENDERGROUP_OPAQUE)
    if not IsValid(body) then return end
    body:SetNoDraw(true)
    body:SetModelScale(info.scale, 0)
    info.spine = body:LookupBone("ValveBiped.Bip01_Spine2")
    body:SetSkin(info.skin)
    for id, value in pairs(info.groups) do body:SetBodygroup(id, value) end
    local idle = body:LookupSequence("idle_all_01")
    if idle < 0 then idle = body:LookupSequence("idle_subtle") end
    if idle >= 0 then body:ResetSequence(idle) end
    body:SetPlaybackRate(0)
    body.absorbBones = {}
    for _, suffix in ipairs({"Spine","Neck1","L_Thigh","R_Thigh","L_Calf","R_Calf",
        "L_UpperArm","R_UpperArm","L_Forearm","R_Forearm"}) do
        local index = body:LookupBone("ValveBiped.Bip01_" .. suffix)
        if index then body.absorbBones[index] = suffix end
    end
    body:AddCallback("BuildBonePositions", bend_limbs)
    body.RenderOverride = draw_body
    return body
end

-- Guide les trois derniers os en coordonnées monde. La racine de la langue reste dans la cuve (Entity, table -> nil).
local function guide_tongue(bin, info)
    local joints = {}
    for i = 2, 4 do
        joints[i] = bin:LookupBone("tongue" .. i)
        if not joints[i] then return end
    end
    info.callback = bin:AddCallback("BuildBonePositions", function(ent)
        local weight = info.weight
        if not weight or weight <= 0 or not info.contact then return end
        local base, radial, contact = ent:GetPos(), info.radial, info.contact
        local rise = math.max(0, contact.z - base.z - 49)
        local lip = base + radial * 9 + Vector(0, 0, 50 + rise * 0.35)
        local arch = lip + (contact - lip) * 0.51
        arch.z = math.max(lip.z, contact.z) + 4
        local points = {[2]=lip, [3]=arch, [4]=contact}
        for i = 2, 4 do
            local matrix = ent:GetBoneMatrix(joints[i])
            if matrix then
                local pos = matrix:GetTranslation()
                matrix:SetTranslation(pos + (points[i] - pos) * weight)
                ent:SetBoneMatrix(joints[i], matrix)
            end
        end
    end)
end

-- Retire la déformation et le modèle temporaire, y compris entre deux essais (Entity, table? -> nil).
local function clear_capture(bin, info)
    if not info then return end
    if IsValid(bin) and info.callback then
        bin:RemoveCallback("BuildBonePositions", info.callback)
        info.callback = nil
        bin:InvalidateBoneCache()
    end
    if IsValid(info.body) then info.body:Remove() end
end

-- Conserve le côté d'arrivée quand la cuve pivote pendant le happement (Entity, table -> nil).
local function start_capture(bin, info)
    info.body = make_body(info)
    if not IsValid(info.body) then return end
    local delta = info.pos - bin:GetPos()
    delta.z = 0
    info.radial = delta:LengthSqr() > 1 and delta:GetNormalized() or Angle(0, bin:GetAngles().y, 0):Forward()
    info.distance = delta:Length()
    info.inward = (-info.radial):Angle().y
    guide_tongue(bin, info)
end

-- Place le bassin au-dessus du bord, fait basculer le buste puis rentre les pieds (Entity, table, number -> nil).
local function pose_body(bin, info, t)
    local body = info.body
    if not IsValid(body) then return end
    if t >= 1.8 then clear_capture(bin, info) return end
    local base = bin:GetPos()
    local scale = info.scale
    local grip = ease(t, 0.33, 0.62)
    local lift = ease(t, 0.38, 0.94)
    local flip = ease(t, 0.84, 1.39)
    local sink = ease(t, 1.16, 1.8)
    local pitch = 9 * grip + 62 * lift + 109 * flip
    -- Incliner le corps vers la bouche sans forcer une victime de dos à faire demi-tour.
    local angles = Angle(pitch, info.inward, 0)
    local twist = math.AngleDifference(info.yaw, info.inward)
    angles:RotateAroundAxis(angles:Up(), twist * (1 - 0.28 * lift))
    local hip = 36 * scale
    local startHip = info.pos + Vector(0, 0, info.crouched and hip * 0.5 or hip)
    local rim = base.z + 43
    local peak = math.max(rim + 27 * scale, startHip.z + 8)
    local radius = math.min(info.distance, 14 + 14 * scale)
    local arc = base + info.radial * radius
    local pelvis = startHip + (arc - startHip) * lift
    pelvis = pelvis + (base - pelvis) * (flip * flip)
    pelvis.z = startHip.z + (peak - startHip.z) * lift + (rim - hip - 12 - peak) * sink
    body.absorbTime = t
    body.absorbDuck = info.crouched and (1 - ease(t, 0.4, 0.83)) or 0
    body.absorbPlane = t > 1.04 and rim - 2 or nil
    body:SetPos(pelvis - angles:Up() * hip)
    body:SetAngles(angles)
    body:SetNoDraw(false)
    info.weight = ease(t, 0.24, 0.34) * (1 - ease(t, 0.85, 1.13))
    if info.weight > 0 then
        local chest = pelvis + angles:Up() * (14 * scale)
        if info.spine then
            body:SetupBones()
            local matrix = body:GetBoneMatrix(info.spine)
            if matrix then chest = matrix:GetTranslation() end
        end
        info.contact = info.chest + (chest - info.chest) * grip - info.radial * (4 * scale)
    end
end

local absorption = "LD.SCP181.Absorb"
local bodies = R.scp181Bodies or {}
R.scp181Bodies = bodies

-- Libère une doublure lors d'une interruption ou d'un rechargement (Player -> nil).
local function release_body(bin)
    local info = bodies[bin]
    clear_capture(bin, info)
    bodies[bin] = nil
end
for bin in pairs(bodies) do release_body(bin) end
hook.Add("ShutDown", absorption, function()
    for bin in pairs(bodies) do release_body(bin) end
end)

net.Receive(absorption, function()
    local bin, start = net.ReadEntity(), net.ReadFloat()
    if not IsValid(bin) or bin:GetModel() ~= M.binModel or CurTime() - start >= 1.8 then return end
    local info = {start=start, path=net.ReadString(), pos=net.ReadVector(), yaw=net.ReadFloat(),
        chest=net.ReadVector(), scale=net.ReadFloat(), crouched=net.ReadBool(), skin=net.ReadUInt(16), groups={}}
    for i = 1, net.ReadUInt(7) do
        local id = net.ReadUInt(8)
        info.groups[id] = net.ReadUInt(16)
    end
    release_body(bin)
    start_capture(bin, info)
    if IsValid(info.body) then bodies[bin] = info end
end)

hook.Add("Think", absorption, function()
    for bin, info in pairs(bodies) do
        local t = CurTime() - info.start
        local phase = IsValid(bin) and bin:GetNW2String("LD.SCP181.Phase", "")
        if not IsValid(bin) or not bin:Alive() or bin:IsDormant() or bin:GetModel() ~= M.binModel
            or t >= 1.8 or (t > 0.35 and phase ~= "absorb" and phase ~= "absorb_charge") then
            release_body(bin)
        else
            pose_body(bin, info, t)
        end
    end
end)

-- Supprime la copie locale, y compris au rechargement du module (aucun paramètre ni retour).
local function stop_preview()
    hook.Remove("Think", previewHook)
    if R.scp181Audio then M.stop_bin_audio(R.scp181Audio) end
    R.scp181Audio = nil
    clear_capture(R.scp181Preview, R.scp181PreviewInfo)
    R.scp181Dummy, R.scp181PreviewInfo = nil, nil
    if IsValid(R.scp181Preview) then R.scp181Preview:Remove() end
    R.scp181Preview = nil
end
stop_preview()
hook.Add("ShutDown", previewHook, stop_preview)

-- Joue des séquences sur place sans toucher au joueur ni aux capacités (aucun paramètre ni retour).
net.Receive(previewHook, function()
    local mode, speed, placement = net.ReadString(), net.ReadFloat(), net.ReadString()
    stop_preview()
    local ply = LocalPlayer()
    if mode == "stop" or not IsValid(ply) then return end
    local path = M.binModel
    if not file.Exists(path, "GAME") or not util.IsValidModel(path) then
        ply:ChatPrint("SCP-181-FR absent du client. Installez le modèle et les matériaux puis relancez GMod.")
        return
    end
    local start = ply:EyePos()
    local tr = util.TraceLine({start=start, endpos=start + ply:GetAimVector() * 400, filter=ply, mask=MASK_SOLID_BRUSHONLY})
    if not tr.Hit or tr.HitSky or tr.HitNormal.z < 0.8 then
        ply:ChatPrint("Visez un sol dégagé à moins de 400 unités puis relancez le test.")
        return
    end
    local model = ClientsideModel(path, RENDERGROUP_OPAQUE)
    if not IsValid(model) then ply:ChatPrint("Impossible de charger le modèle SCP-181-FR.") return end
    R.scp181Preview = model
    model:SetPos(tr.HitPos)
    model:SetAngles(Angle(0, ply:EyeAngles().y + 180, 0))
    local clips = mode == "all" and demo or mode == "attack" and attack or {mode}
    local dummy, burping
    local audio = {}
    R.scp181Audio = audio
    local started, index, clipStart, duration, offset = CurTime(), 0, 0, 0, 0
    ply:ChatPrint("Test SCP-181-FR · " .. mode .. " · arrêt automatique après 60 s ou scp181_test stop")
    hook.Add("Think", previewHook, function()
        local elapsed = CurTime() - started
        if elapsed >= 60 or not IsValid(model) or not IsValid(ply) then stop_preview() return end
        local t = elapsed * speed
        if t >= clipStart + duration then
            clipStart = clipStart + duration
            index = index % #clips + 1
            local name = clips[index]
            clear_capture(model, dummy)
            dummy, R.scp181Dummy, R.scp181PreviewInfo = nil, nil, nil
            offset = name == "absorb_charge" and M.absorbSkip or 0
            if name == "absorb" or name == "absorb_charge" then
                local distance = ({near=32, far=63, side=37, slope=58})[placement] or 42
                local pos = model:GetPos() + model:GetForward() * distance
                if placement == "side" then pos = pos + model:GetRight() * 24 end
                local ground = util.TraceLine({start=pos + Vector(0,0,36), endpos=pos - Vector(0,0,54),
                    mask=MASK_SOLID_BRUSHONLY, filter=ply})
                if ground.Hit and not ground.StartSolid then pos = ground.HitPos end
                local turn = ({side=90, back=0})[placement] or 180
                dummy = {path=ply:GetModel(), skin=ply:GetSkin(), groups={}, yaw=model:GetAngles().y + turn,
                    pos=pos, crouched=placement=="crouch", scale=1,
                    chest=pos + Vector(0,0,placement=="crouch" and 32 or 50)}
                if not ply:LookupBone("ValveBiped.Bip01_Pelvis") then
                    dummy.path, dummy.skin = "models/player/group01/male_07.mdl", 0
                end
                start_capture(model, dummy)
                R.scp181PreviewInfo = dummy
                R.scp181Dummy = dummy.body
            end
            burping = name == "burp"
            local seq, length = model:LookupSequence(burping and "windup" or dummy and "swallow" or name)
            if seq < 0 or not length or length <= 0 then
                ply:ChatPrint("Séquence indisponible sur ce modèle · " .. name)
                stop_preview()
                return
            end
            duration = burping and 1.6 or dummy and (M.absorbDuration - offset) or (name == "ambush" and 1 or length)
            model:ResetSequence(seq)
            model:SetPlaybackRate(0)
        end
        local localTime = t - clipStart + offset
        if dummy then pose_body(model, dummy, localTime) end
        local name = clips[index]
        local mealTime = dummy and localTime or (name == "burp" and M.burpAt + localTime or nil)
        if dummy and localTime >= M.burpAt and not burping then
            burping = true
            local seq = model:LookupSequence("windup")
            if seq < 0 then stop_preview() return end
            model:ResetSequence(seq)
            model:SetPlaybackRate(0)
        end
        local fast = name == "escape" or name == "charge"
        M.bin_audio(audio, ply, name == "move" or fast, fast, mealTime, speed)
        if burping then
            model:SetCycle(M.burp_cycle(mealTime - M.burpAt))
        else
            model:SetCycle(dummy and M.absorb_cycle(localTime) or math.Clamp(localTime / duration, 0, 1))
        end
    end)
end)

local freeLookRenderAngles = {}

-- Applique l'orientation du conteneur au rendu local et distant (Player -> nil).
hook.Add("PrePlayerDraw", "LD.SCP181.FreeLook", function(ply)
    local weapon = ply:GetActiveWeapon()
    if not IsValid(weapon) or weapon:GetClass() ~= M.spec.weapon or R.module(weapon) ~= M then return end
    local yaw
    if ply == LocalPlayer() and not game.SinglePlayer() then
        yaw = ply.LDSCP181LookYaw
    elseif ply:GetNW2Bool("LD.SCP181.FreeLook", false) then
        yaw = ply:GetNW2Float("LD.SCP181.LookYaw", 0)
    end
    if yaw == nil then return end
    freeLookRenderAngles[ply] = ply:GetRenderAngles()
    ply:SetRenderAngles(Angle(0, yaw, 0))
    ply:InvalidateBoneCache()
end)

-- Restitue les angles natifs une fois le modèle dessiné (Player -> nil).
local function restore_free_look(ply)
    local angles = freeLookRenderAngles[ply]
    if not angles then return end
    freeLookRenderAngles[ply] = nil
    if not IsValid(ply) then return end
    ply:SetRenderAngles(angles)
    ply:InvalidateBoneCache()
end
hook.Add("PostPlayerDraw", "LD.SCP181.FreeLook", restore_free_look)
hook.Add("PostRender", "LD.SCP181.FreeLook", function()
    for ply in pairs(freeLookRenderAngles) do restore_free_look(ply) end
end)

local legacyBinModel = "models/props_junk/refusebin.mdl"
local binMatrix = Matrix()
local alignedPlayers = {}
-- Le pivot du MDL se trouve à 22,276 unités au-dessus de la base du conteneur.
binMatrix:SetTranslation(Vector(0, 0, 22.276))

-- Rehausse seulement le dessin natif du modèle du métier (Player -> nil).
hook.Add("PrePlayerDraw", "LD.SCP181.AlignModel", function(ply)
    if ply:Team() ~= _G[M.spec.team] or ply:GetModel() ~= legacyBinModel then return end
    ply:EnableMatrix("RenderMultiply", binMatrix)
    alignedPlayers[ply] = true
end)

-- Retire le décalage après le dessin du joueur (Player -> nil).
local function restore_model(ply)
    if not alignedPlayers[ply] then return end
    alignedPlayers[ply] = nil
    if IsValid(ply) then ply:DisableMatrix("RenderMultiply") end
end
hook.Add("PostPlayerDraw", "LD.SCP181.AlignModel", restore_model)
hook.Add("PostRender", "LD.SCP181.AlignModel", function()
    for ply in pairs(alignedPlayers) do restore_model(ply) end
end)

-- Affiche l'état actif près du viseur, uniquement pour le porteur de l'arme (aucun paramètre ni retour).
hook.Add("HUDPaint", "LD.SCP181.Status", function()
    local ply, ui = LocalPlayer(), rawget(_G, "LDUI")
    if not IsValid(ply) or not ui or not ui.C or not GetConVar("ld_scp_hud"):GetBool() then return end
    local weapon = ply:GetActiveWeapon()
    if R.module(weapon) ~= M then return end

    local remaining = ply:GetNW2Float("LD.SCP181.EscapeUntil", 0) - CurTime()
    local text
    if remaining > 0 then
        text = string.format("FUITE · %.1f s", remaining)
    elseif ply:GetNW2Bool("LD.SCP181.Ambush", false) then
        text = "À L’AFFÛT"
    end
    if not text then return end
    draw.SimpleTextOutlined(text, "LD.Subhead", ScrW() / 2, ScrH() / 2 + ui.S(22), ui.C.gold,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, ui.C.bg)
end)


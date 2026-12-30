-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_kakuzu_monstre_suiton.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

local JID      = "sub_kakuzu_monstre_suiton"
local MDL_MASK = "models/fire_model/arkaia/ninjustu/kakuzu/masques_suiton.mdl"

-- Mask center relative to player feet (negative = below)
-- Same pattern as bakuton bird MOUNT_Z = -45
local MASK_LOCAL_Z = -45
-- Fake player feet above mask center (match bird RIDER_UP_FROM_ANCHOR = 58)
local RIDER_UP     = 58

local SEQ_START  = "start"
local SEQ_IDLE   = "idle"
local SEQ_FLY    = "fly"
local SEQ_ATTACK = "attack"
local SEQ_END    = "end"

local PFX_SPAWN   = "arkaia_5_blackexplosion4"
local PFX_AURA    = "arkaia_aura_tenebreux_noir_deux_bis"
local PFX_DESPAWN = "arkaia_9_water_trap"
local PFX_HIT_1   = "arkaia_17_hitpack_4"
local PFX_HIT_2   = "arkaia_18_hitpack_4"
local PFX_HIT_3   = "arkaia_17_hitpack_3"

local SND_KUCHIYOSE = "arkaia/jutsu/kuchiyose.wav"
local SND_BUBBLE    = "slayn/arkaia/arkaia_ab_battle/water_splash_02.wav"

-- ─────────────────────────────────────────────────────────────
-- Network
-- ─────────────────────────────────────────────────────────────
if SERVER then
    util.AddNetworkString("Ark_SuitonMask_HitFX")
end

-- ─────────────────────────────────────────────────────────────
-- SetupMove — SHARED (client prediction + server authority)
-- Matches bakuton bird: immediate velocity, WASD flat, SPACE/CTRL vertical
-- ─────────────────────────────────────────────────────────────
hook.Add("SetupMove", "Ark_SuitonMask_Move", function(ply, mv, cmd)
    if not ply:GetNWBool("Ark_OnSuitonMask", false) then return end

    local speed = ply:GetNWFloat("Ark_SuitonMoveSpeed", 800)

    -- Flat yaw-only directions (no pitch)
    local eye      = ply:EyeAngles()
    local flatAng  = Angle(0, eye.y, 0)
    local fwd      = flatAng:Forward()
    local right    = flatAng:Right()

    local wish = Vector(0, 0, 0)
    if mv:KeyDown(IN_FORWARD)   then wish = wish + fwd   end
    if mv:KeyDown(IN_BACK)      then wish = wish - fwd   end
    if mv:KeyDown(IN_MOVERIGHT) then wish = wish + right end
    if mv:KeyDown(IN_MOVELEFT)  then wish = wish - right end
    if mv:KeyDown(IN_JUMP)      then wish.z = wish.z + 1 end
    if mv:KeyDown(IN_DUCK)      then wish.z = wish.z - 1 end

    -- Strip JUMP/DUCK from engine
    local btns = mv:GetButtons()
    btns = bit.band(btns, bit.bnot(IN_JUMP))
    btns = bit.band(btns, bit.bnot(IN_DUCK))
    mv:SetButtons(btns)

    if wish:LengthSqr() > 0 then
        wish:Normalize()
        mv:SetVelocity(wish * speed)
    else
        mv:SetVelocity(vector_origin)
    end

    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetMaxClientSpeed(speed)
end)

-- ─────────────────────────────────────────────────────────────
-- CLIENT
-- ─────────────────────────────────────────────────────────────
if CLIENT then

    local FP_Suiton     = nil
    local FP_riderLerp  = nil

    local function CleanupFP()
        if FP_Suiton then
            ARK_RemoveFakePlayer(FP_Suiton)
            FP_Suiton    = nil
            FP_riderLerp = nil
        end
    end

    net.Receive("Ark_SuitonMask_HitFX", function()
        local pos = net.ReadVector()
        local pfx = net.ReadString()
        if pfx ~= "" then ParticleEffect(pfx, pos, Angle(0, 0, 0)) end
    end)

    -- PreDraw: snap mask render to prediction-accurate player pos
    hook.Add("PreDrawOpaqueRenderables", "Ark_SuitonMask_RenderOrigin", function()
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:GetNWBool("Ark_OnSuitonMask", false) then return end
        local mount = lp:GetNWEntity("Ark_SuitonMaskEnt")
        if not IsValid(mount) then return end

        local vel    = lp:GetVelocity()
        local vel2D  = Vector(vel.x, vel.y, 0)
        local yaw    = (vel2D:LengthSqr() > 100) and vel2D:Angle().y or lp:EyeAngles().y

        mount:SetRenderOrigin(lp:GetPos() + Vector(0, 0, MASK_LOCAL_Z))
        mount:SetRenderAngles(Angle(0, yaw, 0))
    end)

    -- PostDraw: clear RenderOrigin, then draw fake player on the mask
    hook.Add("PostDrawOpaqueRenderables", "Ark_SuitonMask_DrawRider", function()
        local lp = LocalPlayer()

        if not IsValid(lp) or not lp:GetNWBool("Ark_OnSuitonMask", false) then
            CleanupFP()
            return
        end

        local mount = lp:GetNWEntity("Ark_SuitonMaskEnt")
        if not IsValid(mount) then
            CleanupFP()
            return
        end

        -- Clear override so next frame starts fresh
        mount:SetRenderOrigin(nil)
        mount:SetRenderAngles(nil)

        -- Create/refresh fake player handle
        if not ARK_IsFakePlayerValid(FP_Suiton) or FP_Suiton.modelName ~= lp:GetModel() then
            CleanupFP()
            FP_Suiton = ARK_CreateFakePlayer(lp)
        end
        if not ARK_IsFakePlayerValid(FP_Suiton) then return end

        -- Seat position: mask render anchor + RIDER_UP (same math as bakuton bird)
        local maskPos = lp:GetPos() + Vector(0, 0, MASK_LOCAL_Z)
        local seatPos = maskPos + Vector(0, 0, RIDER_UP)

        -- Face movement direction (velocity yaw), fallback to eye yaw
        local vel    = lp:GetVelocity()
        local vel2D  = Vector(vel.x, vel.y, 0)
        local targetYaw = (vel2D:LengthSqr() > 100) and vel2D:Angle().y or lp:EyeAngles().y
        local targetAng = Angle(0, math.NormalizeAngle(targetYaw + 180), 0)

        FP_riderLerp = LerpAngle(FrameTime() * 12, FP_riderLerp or targetAng, targetAng)

        ARK_DrawFakePlayer(FP_Suiton, seatPos, FP_riderLerp, "auto_sit")
    end)

    -- Third-person camera
    hook.Add("CalcView", "Ark_SuitonMask_Camera", function(ply, pos, angles, fov)
        if ply ~= LocalPlayer() then return end
        if not ply:GetNWBool("Ark_OnSuitonMask", false) then return end

        local view  = {}
        view.origin = pos - angles:Forward() * 280 + Vector(0, 0, 90)
        view.angles = angles
        view.fov    = (ARK_CamFov and ARK_CamFov(fov) or fov)

        local tr = util.TraceLine({
            start  = pos + Vector(0, 0, 50),
            endpos = view.origin,
            filter = ply,
        })
        if tr.Hit then view.origin = tr.HitPos + tr.HitNormal * 8 end

        return view
    end)

end

-- ─────────────────────────────────────────────────────────────
-- SERVER
-- ─────────────────────────────────────────────────────────────
if not SERVER then return end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

util.PrecacheModel(MDL_MASK)

local M1_PFX = { PFX_HIT_1, PFX_HIT_2, PFX_HIT_3 }
local COMBO_RESET_DELAY = 1.8
local SWING_SOUNDS = {
    "slayn/arkaia/arkaia_taijutsu/swing1.wav",
    "slayn/arkaia/arkaia_taijutsu/swing2.wav",
    "slayn/arkaia/arkaia_taijutsu/swing3.wav",
    "slayn/arkaia/arkaia_taijutsu/swing4.wav",
}

-- ─── helpers ─────────────────────────────────────────────────

local function PlayMaskSeq(mask, seqName)
    if not IsValid(mask) then return 0 end
    local id = mask:LookupSequence(seqName)
    if id and id >= 0 then
        mask:ResetSequence(id)
        mask:SetCycle(0)
        mask:SetPlaybackRate(1)
        mask._SuitonSeq = seqName
        return mask:SequenceDuration(id) or 1
    end
    return 0
end

local function SpawnWorldFX(pfxName, pos)
    local e = ents.Create("info_particle_system")
    if not IsValid(e) then ParticleEffect(pfxName, pos, Angle(0, 0, 0)) return end
    e:SetPos(pos)
    e:SetKeyValue("effect_name", pfxName)
    e:Spawn()
    e:Activate()
    e:Fire("Start")
    e:Fire("Stop", "", 2)
    e:Fire("Kill", "", 2.5)
end

local function GetTargetsInBox(ply, range, halfW, halfH)
    local out = {}
    if not IsValid(ply) then return out end
    local fwd = ply:GetAimVector() fwd.z = 0
    if fwd:LengthSqr() < 0.01 then fwd = ply:GetForward() fwd.z = 0 end
    fwd:Normalize()
    local origin = ply:WorldSpaceCenter()
    local ang    = Angle(0, fwd:Angle().y, 0)
    for _, e in ipairs(ents.FindInSphere(origin, range + halfW + 32)) do
        -- Joueur ou mannequin d'entrainement.
        if ARK_EstCibleCombat(e) and e ~= ply and e:Alive() then
            local lp = WorldToLocal(e:WorldSpaceCenter(), angle_zero, origin, ang)
            if lp.x >= -32 and lp.x <= range and math.abs(lp.y) <= halfW and math.abs(lp.z) <= halfH then
                out[#out + 1] = e
            end
        end
    end
    return out
end

local function ApplyHit(ply, target, damage)
    if not IsValid(target) or not target:Alive() then return end
    if CombatDamage and CombatDamage.ApplyJutsu then
        CombatDamage:ApplyJutsu(ply, target, damage)
    else
        local d = DamageInfo()
        d:SetDamage(damage) d:SetAttacker(ply) d:SetInflictor(ply)
        target:TakeDamageInfo(d)
    end
end

local function BroadcastHitFX(target, pfx)
    if not IsValid(target) then return end
    local pos = target:WorldSpaceCenter()
    net.Start("Ark_SuitonMask_HitFX")
        net.WriteVector(pos)
        net.WriteString(pfx or "")
    net.SendPVS(pos)
end

-- ─── M1 combo ────────────────────────────────────────────────

local function RunM1(ply, cfg)
    if not IsValid(ply) or not ply:Alive() or not ply.Ark_SuitonMaskActive then return end
    local now = CurTime()
    if ply.Ark_SuitonM1Next and now < ply.Ark_SuitonM1Next then return end

    local step = ((ply.Ark_SuitonM1Step or 0) % 3) + 1
    ply.Ark_SuitonM1Step = step

    local nextAllowed = math.max(cfg.m1_interval or 0.45, cfg.m1_min_delay or 0.30)
    ply.Ark_SuitonM1Next    = now + nextAllowed
    ply.Ark_MeleeNextAttack = now + nextAllowed

    local mask = ply.Ark_SuitonMask
    if IsValid(mask) then
        local d = PlayMaskSeq(mask, SEQ_ATTACK)
        mask._SuitonBusyUntil = now + math.max(d, 0.5)
    end

    local pfx     = M1_PFX[step] or PFX_HIT_1
    local victims = GetTargetsInBox(ply, cfg.m1_range or 220, cfg.m1_half_width or 160, cfg.m1_half_height or 140)
    local hitAny  = false

    for _, vic in ipairs(victims) do
        ApplyHit(ply, vic, cfg.m1_damage or 18)
        BroadcastHitFX(vic, pfx)
        hitAny = true
    end

    if hitAny then
        ply:EmitSound("eljaunito/solve/taijutsu/hit" .. math.random(3, 6) .. ".wav", 72, 100)
    else
        ply:EmitSound(SWING_SOUNDS[math.random(1, #SWING_SOUNDS)], 65, 100)
    end

    local sid = ply:SteamID64()
    timer.Remove("Ark_SuitonMask_M1Reset_" .. sid)
    timer.Create("Ark_SuitonMask_M1Reset_" .. sid, COMBO_RESET_DELAY, 1, function()
        if IsValid(ply) then ply.Ark_SuitonM1Step = 0 end
    end)
end

-- ─── E : bulle aqueuse ───────────────────────────────────────

local function FireBubble(ply, cfg)
    if not IsValid(ply) or not ply:Alive() or not ply.Ark_SuitonMaskActive then return end

    local now = CurTime()
    if ply.Ark_SuitonBubbleNext and now < ply.Ark_SuitonBubbleNext then return end
    ply.Ark_SuitonBubbleNext = now + (cfg.bubble_cooldown or 4)

    local mask = ply.Ark_SuitonMask
    if IsValid(mask) then
        local d = PlayMaskSeq(mask, SEQ_ATTACK)
        mask._SuitonBusyUntil = now + math.max(d, 0.5)
    end

    local dir    = ply:GetAimVector()
    local bubble = ents.Create("jutsu_suiton_bulle")
    if not IsValid(bubble) then return end
    bubble:SetPos(ply:GetShootPos() + dir * 80)
    bubble:SetAngles(dir:Angle())
    bubble:SetOwner(ply)
    bubble.Direction      = dir
    bubble.Speed          = cfg.bubble_speed or 1100
    bubble.Lifetime       = cfg.bubble_lifetime or 4
    bubble.HitRadius      = cfg.bubble_radius or 55
    bubble.PrisonDuration = cfg.prison_duration or 3
    bubble.PrisonDamage   = cfg.prison_damage_on_hit or 10
    bubble:Spawn()
    bubble:Activate()

    ply:EmitSound(SND_BUBBLE, 80, 100)
end

-- ─── dismount & cleanup ───────────────────────────────────────

local function StopMount(ply)
    if not IsValid(ply) or not ply.Ark_SuitonMaskActive then return end

    ply.Ark_SuitonMaskActive = nil
    ply:SetNWBool("Ark_OnSuitonMask",    false)
    ply:SetNWFloat("Ark_SuitonHoverH",   0)
    ply:SetNWFloat("Ark_SuitonMoveSpeed", 0)
    ply:SetNWEntity("Ark_SuitonMaskEnt", NULL)

    local sid = ply:SteamID64()
    hook.Remove("Think",    "Ark_SuitonMask_Follow_"  .. sid)
    timer.Remove("Ark_SuitonMask_Dur_"      .. sid)
    timer.Remove("Ark_SuitonMask_M1Reset_"  .. sid)
    hook.Remove("KeyPress", "Ark_SuitonMask_M1_" .. sid)
    hook.Remove("KeyPress", "Ark_SuitonMask_E_"  .. sid)

    -- Show player again (was hidden during mount)
    ply:SetNoDraw(false)

    ply:SetCollisionGroup(ply.Ark_SuitonOldCollision or COLLISION_GROUP_PLAYER)
    ply.Ark_SuitonOldCollision = nil
    ply:SetMoveType(MOVETYPE_WALK)
    ply:SetGravity(1)

    local mask = ply.Ark_SuitonMask
    if IsValid(mask) then
        -- Detach: mask stays at its current world position for end anim
        local endPos = mask:GetPos()
        local endAng = mask:GetAngles()
        mask:SetPos(endPos)
        mask:SetAngles(endAng)

        SpawnWorldFX(PFX_DESPAWN, endPos)
        local endDur = PlayMaskSeq(mask, SEQ_END)
        local aura = mask._SuitonAura
        if IsValid(aura) then aura:Fire("Stop","",0) aura:Fire("Kill","",0.2) end
        timer.Simple(math.max(0.5, endDur), function()
            if IsValid(mask) then mask:Remove() end
        end)
    end

    ply.Ark_SuitonMask       = nil
    ply.Ark_SuitonM1Step     = nil
    ply.Ark_SuitonM1Next     = nil
    ply.Ark_SuitonBubbleNext = nil

    if ARK_StopDuration then ARK_StopDuration(ply, JID) end
end

-- (MaskFollowTick removed — logic merged into per-frame Think hook in StartMount)

-- ─── activate mount ───────────────────────────────────────────

local function StartMount(ply, mask, cfg)
    if not IsValid(ply) or not IsValid(mask) then return end

    ply.Ark_SuitonMaskActive = true
    ply.Ark_SuitonMask       = mask
    ply.Ark_SuitonM1Step     = 0
    ply.Ark_SuitonM1Next     = 0
    ply.Ark_SuitonBubbleNext = 0

    local speed = cfg.move_speed or 800
    ply:SetNWBool("Ark_OnSuitonMask",     true)
    ply:SetNWFloat("Ark_SuitonMoveSpeed", speed)
    ply:SetNWEntity("Ark_SuitonMaskEnt",  mask)

    -- Hide real player; fake player drawn on mask by client
    ply:SetNoDraw(true)

    ply.Ark_SuitonOldCollision = ply:GetCollisionGroup()
    ply:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)

    -- Clear existing CCs on mount
    if ARK_CC then
        ARK_CC.Clear(ply, "stun")
        ARK_CC.Clear(ply, "sleep")
        ARK_CC.Clear(ply, "root")
    end

    ply:SetMoveType(MOVETYPE_FLY)
    ply:SetGravity(0)

    -- Snap to starting height (same as bird: ply:GetPos() + Vector(0,0,50))
    local minH = cfg.float_height or 60
    local tr = util.TraceLine({
        start  = ply:GetPos() + Vector(0, 0, 5),
        endpos = ply:GetPos() - Vector(0, 0, 800),
        filter = ply, mask = MASK_SOLID_BRUSHONLY,
    })
    local groundZ = tr.Hit and tr.HitPos.z or ply:GetPos().z
    ply:SetPos(Vector(ply:GetPos().x, ply:GetPos().y, groundZ + minH + 40))
    ply:SetLocalVelocity(vector_origin)

    -- Snap mask under player immediately
    mask:SetPos(ply:GetPos() + Vector(0, 0, MASK_LOCAL_Z))
    mask:SetAngles(Angle(0, ply:EyeAngles().y, 0))

    PlayMaskSeq(mask, SEQ_IDLE)

    local sid = ply:SteamID64()

    hook.Add("KeyPress", "Ark_SuitonMask_M1_" .. sid, function(p, key)
        if p ~= ply or key ~= IN_ATTACK then return end
        if not ply.Ark_SuitonMaskActive then return end
        if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "attack") then return end
        if ply:GetNWBool("IsStunned", false) or ply:GetNWBool("Ark_KO", false) then return end
        local lvl2 = ARK_GetSubJutsuLevel(ply, JID) or 1
        local cfg2 = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig and ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl2)
        if cfg2 then RunM1(ply, cfg2) end
    end)

    hook.Add("KeyPress", "Ark_SuitonMask_E_" .. sid, function(p, key)
        if p ~= ply or key ~= IN_USE then return end
        if not ply.Ark_SuitonMaskActive then return end
        -- Memes gardes que le M1 juste au-dessus : le blocage des touches sous
        -- controle n'existe que chez le client.
        if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "attack") then return end
        if ply:GetNWBool("IsStunned", false) or ply:GetNWBool("Ark_KO", false) then return end
        local lvl2 = ARK_GetSubJutsuLevel(ply, JID) or 1
        local cfg2 = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig and ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl2)
        if cfg2 then FireBubble(ply, cfg2) end
    end)

    -- Per-frame Think hook: mask follows player every server frame (smooth, no 20Hz jitter)
    local _lastAnimTick = 0
    hook.Add("Think", "Ark_SuitonMask_Follow_" .. sid, function()
        if not IsValid(ply) or not IsValid(mask) or not ply.Ark_SuitonMaskActive then
            hook.Remove("Think", "Ark_SuitonMask_Follow_" .. sid)
            return
        end

        local now = CurTime()
        local dt  = FrameTime()

        -- Position: every server frame (like bakuton bird Think)
        mask:SetPos(ply:GetPos() + Vector(0, 0, MASK_LOCAL_Z))

        -- Velocity-based yaw
        local vel   = ply:GetVelocity()
        local vel2D = Vector(vel.x, vel.y, 0)
        if vel2D:LengthSqr() > 100 then
            mask._SuitonTargetYaw = vel2D:Angle().y
        end
        local targetYaw = mask._SuitonTargetYaw or ply:EyeAngles().y
        local curYaw    = mask:GetAngles().y
        local newYaw    = LerpAngle(math.Clamp(dt * 8, 0, 1), Angle(0, curYaw, 0), Angle(0, targetYaw, 0)).y
        mask:SetAngles(Angle(0, newYaw, 0))

        mask:FrameAdvance(dt)

        -- Animation switching at ~20Hz
        if now - _lastAnimTick >= 0.05 then
            _lastAnimTick = now
            if not (mask._SuitonBusyUntil and now < mask._SuitonBusyUntil) then
                local nextSeq = vel:Length2D() > 30 and SEQ_FLY or SEQ_IDLE
                if mask._SuitonSeq ~= nextSeq then PlayMaskSeq(mask, nextSeq) end
            end
        end
    end)

    local dur = cfg.duration or 25
    if ARK_StartDuration then
        ARK_StartDuration(ply, JID, "Masque Suiton Actif", dur, { 30, 60, 110 })
    end
    timer.Create("Ark_SuitonMask_Dur_" .. sid, dur, 1, function()
        if IsValid(ply) and ply.Ark_SuitonMaskActive then StopMount(ply) end
    end)
end

-- ─── create mask entity (during mudras) ──────────────────────

local function CreateMask(ply, cfg)
    local frontPos = ply:GetPos() + ply:GetForward() * 60
    local trDown = util.TraceLine({
        start  = frontPos + Vector(0, 0, 20),
        endpos = frontPos - Vector(0, 0, 5000),
        filter = ply, mask = MASK_SOLID_BRUSHONLY,
    })
    local groundPos = trDown.HitPos
    local maskPos   = groundPos + Vector(0, 0, (cfg.float_height or 60) + 5)

    SpawnWorldFX(PFX_SPAWN, groundPos)

    local mask = ents.Create("prop_dynamic")
    if not IsValid(mask) then return nil end
    mask:SetModel(MDL_MASK)
    mask:SetPos(maskPos)
    mask:SetAngles(Angle(0, ply:EyeAngles().y, 0))
    mask:SetMoveType(MOVETYPE_NONE)
    mask:SetSolid(SOLID_NONE)
    mask:SetNotSolid(true)
    mask:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
    mask:Spawn()
    mask:Activate()

    local aura = ents.Create("info_particle_system")
    if IsValid(aura) then
        aura:SetKeyValue("effect_name", PFX_AURA)
        aura:SetPos(maskPos)
        aura:SetParent(mask)
        aura:Spawn()
        aura:Activate()
        aura:Fire("Start")
        mask._SuitonAura = aura
    end

    ply:EmitSound(SND_KUCHIYOSE, 90, 100, 1, CHAN_AUTO)
    PlayMaskSeq(mask, SEQ_START)

    return mask
end

-- ─── main handler ─────────────────────────────────────────────

ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JID) or 1
    local cfg = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig and ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
    if not cfg then return end

    if ply.Ark_SuitonMaskActive then return end  -- bulle = touche E uniquement

    if ARK_IsOnCooldown(ply, JID) then return end
    if not ARK_TryConsumeChakra(ply, cfg.chakra_cost or 200) then return end
    ARK_SetJutsuCooldown(ply, JID, cfg.cooldown or 60)

    local castTime = 1.5
    ply:SetNWBool("IsMudrasActive", true)
    ply.Ark_CombatFrozen = true
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, "ark_kakuzu_invoke") end
    ply:EmitSound("ark_sound/ark_fast_mudras.wav", 75, 100, 1, CHAN_AUTO)

    if ARK_StartDuration then
        ARK_StartDuration(ply, JID, "Préparation du Masque Suiton", castTime, { 30, 60, 110 })
    end

    local mask = CreateMask(ply, cfg)

    timer.Simple(castTime, function()
        if not IsValid(ply) or not ply:Alive() then
            if IsValid(mask) then mask:Remove() end
            if ARK_StopDuration then ARK_StopDuration(ply, JID) end
            return
        end
        ply:SetNWBool("IsMudrasActive", false)
        ply.Ark_CombatFrozen = false
        if ARK_MudrasCoupees and ARK_MudrasCoupees(ply) then
            -- 19/12 : signes coupes -> le masque pose pendant les signes part aussi, aura eteinte (avant : il restait
            -- sur la carte jusqu'au redemarrage, son aura de particules allumee chez tous les joueurs)
            if IsValid(mask) then
                local aura = mask._SuitonAura
                if IsValid(aura) then aura:Fire("Stop", "", 0) aura:Fire("Kill", "", 0.2) end
                mask:Remove()
            end
            if ARK_StopDuration then ARK_StopDuration(ply, JID) end
            return
        end
        if not IsValid(mask) then return end
        StartMount(ply, mask, cfg)
    end)
end

-- ─── cleanup hooks ────────────────────────────────────────────

hook.Add("PlayerDeath",        "Ark_SuitonMask_Death",      function(ply) if ply.Ark_SuitonMaskActive then StopMount(ply) end end)
hook.Add("PlayerDisconnected", "Ark_SuitonMask_Disconnect",  function(ply) if ply.Ark_SuitonMaskActive then StopMount(ply) end end)

print("[ARK SUBJUTSU] Monstre Suiton loaded")


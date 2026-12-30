-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_kakuzu_bras.lua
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

if SERVER then
    util.AddNetworkString("Ark_KakuzuBras_Hit")
    util.AddNetworkString("Ark_KakuzuBras_Slam")
end

local PFX_HIT_1     = "arkaia_17_hitpack_4"
local PFX_HIT_2     = "arkaia_18_hitpack_4"
local PFX_HIT_3     = "arkaia_17_hitpack_3"
-- LA CORDE NOIRE DES MAINS. Elle avait perdu sa declaration en mai (son ancien
-- nom portait un token d'auteur et a saute avec lui), mais ses deux usages
-- etaient restes : `ParticleEffectAttach` recevait nil, et le timer de
-- l'invocation cassait a chaque lancer.
local PFX_BLACK_ROPE = "arkaia_bone_hand_black_rope"
AddCSLuaFile()

local JID = "sub_kakuzu_bras"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local COMBO_PARTICLES = {
    [1] = PFX_HIT_1,
    [2] = PFX_HIT_2,
    [3] = PFX_HIT_3,
    [4] = PFX_HIT_3,
}

local COMBO_RIGHT_STEPS = { 1, 2, 3, 5 }
local COMBO_LEFT_STEPS  = { nil, nil, 3, 4 }

local COMBO_RESET_DELAY = 1.8

local function GetTargetsInBox(ply, range, halfW, halfH)
    local out = {}
    if not IsValid(ply) then return out end
    local fwd = ply:GetAimVector()
    fwd.z = 0
    if fwd:LengthSqr() < 0.01 then fwd = ply:GetForward() fwd.z = 0 end
    fwd:Normalize()
    local origin = ply:WorldSpaceCenter()
    local ang = Angle(0, fwd:Angle().y, 0)
    local scanRad = range + halfW + 32
    for _, e in ipairs(ents.FindInSphere(origin, scanRad)) do
        -- Joueur ou mannequin d'entrainement.
        if ARK_EstCibleCombat(e) and e ~= ply and e:Alive() then
            local lp = WorldToLocal(e:WorldSpaceCenter(), angle_zero, origin, ang)
            if lp.x >= -32 and lp.x <= range
                and math.abs(lp.y) <= halfW
                and math.abs(lp.z) <= halfH then
                out[#out + 1] = e
            end
        end
    end
    return out
end

local function ApplyHit(ply, target, damage)
    if not IsValid(target) or not target:Alive() then return end
    if CombatDamage and CombatDamage.ApplyPhysical then
        CombatDamage:ApplyPhysical(ply, target, damage)
    elseif CombatDamage and CombatDamage.ApplyTaijutsu then
        CombatDamage:ApplyTaijutsu(ply, target, damage)
    else
        local d = DamageInfo()
        d:SetDamage(damage)
        d:SetAttacker(ply)
        d:SetInflictor(ply)
        target:TakeDamageInfo(d)
    end
end

local function BroadcastHitFX(target, pfx)
    if not IsValid(target) then return end
    local pos = target:WorldSpaceCenter()
    net.Start("Ark_KakuzuBras_Hit")
        net.WriteVector(pos)
        net.WriteString(pfx or "")
    net.SendPVS(pos)
end

local function BroadcastSlamFX(pos)
    net.Start("Ark_KakuzuBras_Slam")
        net.WriteVector(pos)
    net.SendPVS(pos)
end

local function StopAuraParticles(ply)
    if not IsValid(ply) then return end
    if ply.StopParticlesNamed then
        ply:StopParticlesNamed(PFX_BLACK_ROPE)
    else
        ply:StopParticles()
    end
end

local function Deactivate(ply)
    if not IsValid(ply) then return end
    if not ply.Ark_KakuzuBras_Active then return end

    ply.Ark_KakuzuBras_Active = false
    ply:SetNWBool("Ark_KakuzuBrasActive", false)
    ply.Ark_KakuzuBras_Step = nil

    if IsValid(ply._ArkKakuzuBrasEnt) then
        ply._ArkKakuzuBrasEnt:Remove()
        ply._ArkKakuzuBrasEnt = nil
    end

    local sid = ply:SteamID64()
    hook.Remove("KeyPress", "Ark_KakuzuBras_M1_" .. sid)
    timer.Remove("Ark_KakuzuBras_End_" .. sid)
    timer.Remove("Ark_KakuzuBras_ComboReset_" .. sid)

    if ARK_StopDuration then ARK_StopDuration(ply, JID) end

    StopAuraParticles(ply)

    ply:EmitSound("slayn/arkaia/arkaia_x/kakuzu_4_mode_fade.wav", 70, 110, 0.4)
end

local function DoFinisher(ply, cfg)
    local damage = cfg.finisher_damage or 60
    local liftHeight = cfg.lift_height or 110
    local stunDuration = cfg.stun_duration or 0.35
    local range = cfg.hit_range or 220
    local halfW = cfg.hit_half_width or 180
    local halfH = cfg.hit_half_height or 140

    local victims = GetTargetsInBox(ply, range, halfW, halfH)

    for _, vic in ipairs(victims) do
        -- 19/12 : son camp (escouade, lien, joueur interdit) n'est ni fige ni souleve ; un etourdissement
        -- refuse (immunite, mode staff) ne souleve rien non plus, le coup seul tombe.
        if ARK_AlliesProteges and ARK_AlliesProteges(ply, vic) then continue end
        local pris = ARK_CC and ARK_CC.Add and ARK_CC.Add(vic, "stun", "kakuzu_bras_finisher", stunDuration, ply)

        -- Mannequin d'entrainement : etourdi par le core ci-dessus, pas
        -- souleve (son type de mouvement est le sien, on n'y touche pas) ; il
        -- prend le coup au moment ou un joueur retombe.
        if not vic:IsPlayer() or not pris then
            timer.Simple(0.55 + 4 * 0.035 + 0.05, function()
                if not IsValid(vic) or not vic:Alive() or not IsValid(ply) then return end
                ApplyHit(ply, vic, damage)
                BroadcastSlamFX(vic:GetPos())
            end)
            continue
        end

        local basePos = vic:GetPos()
        vic:SetMoveType(MOVETYPE_NONE)
        vic:SetLocalVelocity(vector_origin)

        local liftSteps = 6
        for i = 1, liftSteps do
            timer.Simple(i * 0.04, function()
                if not IsValid(vic) or not vic:Alive() then return end
                vic:SetPos(basePos + Vector(0, 0, liftHeight * (i / liftSteps)))
            end)
        end

        timer.Simple(0.55, function()
            if not IsValid(vic) or not vic:Alive() then return end

            local topPos = basePos + Vector(0, 0, liftHeight)
            local dnSteps = 4
            for i = 1, dnSteps do
                timer.Simple(i * 0.035, function()
                    if not IsValid(vic) or not vic:Alive() then return end
                    vic:SetPos(topPos - Vector(0, 0, liftHeight * (i / dnSteps)))
                end)
            end

            timer.Simple(dnSteps * 0.035 + 0.05, function()
                if not IsValid(vic) or not vic:Alive() then return end
                vic:SetMoveType(MOVETYPE_WALK)
                vic:SetPos(basePos)
                ApplyHit(ply, vic, damage)
                BroadcastSlamFX(vic:GetPos())
            end)
        end)
    end
end

local SWING_SOUNDS = {
    "slayn/arkaia/arkaia_taijutsu/swing1.wav",
    "slayn/arkaia/arkaia_taijutsu/swing2.wav",
    "slayn/arkaia/arkaia_taijutsu/swing3.wav",
    "slayn/arkaia/arkaia_taijutsu/swing4.wav",
}

local function RunComboStep(ply, cfg)
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply.Ark_KakuzuBras_Active then return end

    local now = CurTime()
    if ply.Ark_KakuzuBras_NextHit and now < ply.Ark_KakuzuBras_NextHit then return end

    local step = (ply.Ark_KakuzuBras_Step or 0) + 1
    if step > 4 then step = 1 end
    ply.Ark_KakuzuBras_Step = step

    local minDelay = cfg.combo_min_delay or 0.25
    local interval = cfg.combo_interval or 0.45
    local nextAllowed = math.max(minDelay, interval)
    ply.Ark_KakuzuBras_NextHit = now + nextAllowed
    ply.Ark_MeleeNextAttack = now + nextAllowed

    local ent = ply._ArkKakuzuBrasEnt
    if IsValid(ent) then
        local rs = COMBO_RIGHT_STEPS[step]
        local ls = COMBO_LEFT_STEPS[step]
        if rs then ent:PlayRightAttack(rs, interval + 0.1) end
        if ls then ent:PlayLeftAttack(ls, interval + 0.1) end
    end

    local pfx = COMBO_PARTICLES[step] or COMBO_PARTICLES[1]

    local stepDamage = cfg.combo_damage or 18
    if step == 4 then
        stepDamage = cfg.finisher_pre_damage or 12
    end

    local range = cfg.hit_range or 220
    local halfW = cfg.hit_half_width or 180
    local halfH = cfg.hit_half_height or 140

    local victims = GetTargetsInBox(ply, range, halfW, halfH)
    local hitSomething = false
    for _, vic in ipairs(victims) do
        ApplyHit(ply, vic, stepDamage)
        BroadcastHitFX(vic, pfx)
        hitSomething = true
    end

    if hitSomething then
        ply:EmitSound("eljaunito/solve/taijutsu/hit" .. math.random(3, 6) .. ".wav", 72, 100)
    else
        ply:EmitSound(SWING_SOUNDS[math.random(1, #SWING_SOUNDS)], 65, 100)
    end

    local sid = ply:SteamID64()
    timer.Remove("Ark_KakuzuBras_ComboReset_" .. sid)
    timer.Create("Ark_KakuzuBras_ComboReset_" .. sid, COMBO_RESET_DELAY, 1, function()
        if IsValid(ply) then ply.Ark_KakuzuBras_Step = 0 end
    end)

    if step == 4 and hitSomething then
        timer.Simple(0.18, function()
            if IsValid(ply) and ply.Ark_KakuzuBras_Active then
                DoFinisher(ply, cfg)
            end
        end)
    end
end

ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end

    if ply.Ark_KakuzuBras_Active then
        Deactivate(ply)
        return
    end

    local lvl = ARK_GetSubJutsuLevel(ply, JID) or 1
    local cfg = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
    if not cfg then return end

    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JID) then return end
    if not ARK_TryConsumeChakra(ply, cfg.chakra_cost) then return end
    ARK_SetJutsuCooldown(ply, JID, cfg.cooldown)

    local duration = cfg.duration or 20

    if ARK_ANIM then ARK_ANIM:Play(ply, "ark_kakuzu_invoke") end

    timer.Simple(0.3, function()
        if not IsValid(ply) or not ply:Alive() then return end

        ply.Ark_KakuzuBras_Active = true
        ply:SetNWBool("Ark_KakuzuBrasActive", true)
        ply.Ark_KakuzuBras_Step = 0
        ply.Ark_KakuzuBras_NextHit = 0

        local ent = ents.Create("ark_kakuzu_bras")
        if IsValid(ent) then
            ent:SetPos(ply:GetPos())
            ent:Setup(ply, duration)
            ent:Spawn()
            ply._ArkKakuzuBrasEnt = ent
        end

        ply:EmitSound("slayn/arkaia/arkaia_x/kakuzu_2_spawning_2.wav", 80, 100, 1)

        local lhID = ply:LookupAttachment("anim_attachment_LH")
        local rhID = ply:LookupAttachment("anim_attachment_RH")
        if lhID and lhID > 0 then ParticleEffectAttach(PFX_BLACK_ROPE, PATTACH_POINT_FOLLOW, ply, lhID) end
        if rhID and rhID > 0 then ParticleEffectAttach(PFX_BLACK_ROPE, PATTACH_POINT_FOLLOW, ply, rhID) end

        local sid = ply:SteamID64()
        hook.Add("KeyPress", "Ark_KakuzuBras_M1_" .. sid, function(p, key)
            if p ~= ply then return end
            if key ~= IN_ATTACK then return end
            if not ply.Ark_KakuzuBras_Active then return end
            if not ply:GetNWBool("InCombatMode", false) then return end
            if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "attack") then return end
            if ply:GetNWBool("IsStunned", false) then return end
            local lvl2 = ARK_GetSubJutsuLevel(ply, JID) or 1
            local cfg2 = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl2)
            if not cfg2 then return end
            RunComboStep(ply, cfg2)
        end)

        if ARK_StartDuration then
            ARK_StartDuration(ply, JID, "Bras de Kakuzu", duration, {80, 0, 80})
        end

        timer.Create("Ark_KakuzuBras_End_" .. sid, duration, 1, function()
            if IsValid(ply) and ply.Ark_KakuzuBras_Active then
                Deactivate(ply)
            end
        end)
    end)
end

hook.Add("PlayerDeath", "KakuzuBras_CleanupOnDeath", function(ply)
    if ply.Ark_KakuzuBras_Active then Deactivate(ply) end
end)

hook.Add("PlayerDisconnected", "KakuzuBras_CleanupOnDisconnect", function(ply)
    if ply.Ark_KakuzuBras_Active then Deactivate(ply) end
end)

print("[ARK SUBJUTSU] Bras de Kakuzu loaded")


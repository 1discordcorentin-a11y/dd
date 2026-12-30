-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_chinoike_golem_sang.lua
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

if SERVER then AddCSLuaFile() end

local JID         = "sub_chinoike_golem_sang"
local GOLEM_MODEL = "models/arkaia/slayn/83/golemlave_fix.mdl"

GOLEM_CHINOIKE_ANIMS = {
    spawn   = 11,
    idle    = 0,
    jump    = 8,
    run     = 13,
    attack1 = 1,
    attack2 = 2,
    attack3 = 4,
    attack4 = 3,
}
local A = GOLEM_CHINOIKE_ANIMS

local DOTON_APPARITION_SOUNDS = {
    "slayn/arkaia/arkaia_jutsu_doton/golem_doton.wav",
    "slayn/arkaia/arkaia_jutsu_doton/golem_doton4.wav",
    "slayn/arkaia/arkaia_jutsu_doton/golem_doton5.wav",
}

if SERVER then
    util.AddNetworkString("ARK_ChinoikeGolem_Toggle")
    util.AddNetworkString("ARK_ChinoikeGolem_Anim")
end

if SERVER then

local ARK_ChinoikeGolemActive = {}

-- 19/12 : l'aura de sang est sur un porteur : la fin n'eteint qu'elle (avant, un StopParticles() general coupait
-- toutes les auras du joueur, aussi a l'annulation de la charge, ou rien n'est pose) ; la garde la retire aussi si la
-- forme est coupee par une autre voie.
local AURA_CLE = "Ark_GolemSangPorteur"
local function AuraTient(p) return p.Ark_ChinoikeGolem_Active == true end

local function FireBloodFX(name, pos, ang, lifetime)
    if not pos then return end
    local p = ents.Create("info_particle_system")
    if not IsValid(p) then return end
    p:SetKeyValue("effect_name", name)
    p:SetKeyValue("start_active", "1")
    p:SetPos(pos)
    p:SetAngles(ang or Angle())
    p:Spawn()
    p:Activate()

    timer.Simple(lifetime or 1.5, function()
        if not IsValid(p) then return end
        p:Fire("Stop")
        timer.Simple(0.4, function()
            if IsValid(p) then p:Remove() end
        end)
    end)
end

local function ClearAttackTimers(ply)
    if not IsValid(ply) then return end
    local id = ply:EntIndex()
    timer.Remove("ARK_ChinoikeGolem_End_" .. id)
    timer.Remove("ARK_ChinoikeGolem_ChargeEnd_" .. id)
    timer.Remove("ARK_ChinoikeGolem_ChargeLoop_" .. id)
end

local function PlayGolemAnim(ply, action)
    net.Start("ARK_ChinoikeGolem_Anim")
        net.WriteEntity(ply)
        net.WriteString(action)
    net.SendPVS(ply:GetPos())
end

local function CancelCharge(ply)
    if not IsValid(ply) then return end
    if not ply.Ark_ChinoikeGolem_Charging then return end

    ply.Ark_ChinoikeGolem_Charging = false
    ply.Ark_CombatFrozen = false
    ply:SetNWBool("IsMudrasActive", false)

    timer.Remove("ARK_ChinoikeGolem_ChargeEnd_" .. ply:EntIndex())
    timer.Remove("ARK_ChinoikeGolem_ChargeLoop_" .. ply:EntIndex())

    if ARK_StopDuration then ARK_StopDuration(ply, JID .. "_charge") end
end

local function RestoreGolem(ply, didBreak)
    if not IsValid(ply) then return end
    if not ply.Ark_ChinoikeGolem_Active then return end

    ply.Ark_ChinoikeGolem_Active = false
    ARK_ChinoikeGolemActive[ply] = nil

    ply:SetNWBool("Ark_IsChinoikeGolem", false)
    ply:SetNWBool("Ark_IsGolem", false)
    ply:SetNWString("ArkCameraMode", "")

    if ARK_StopDuration then ARK_StopDuration(ply, JID) end

    if ply.Ark_Runtime and ply.Ark_Runtime.ResistanceLayers then
        if ply.Ark_Runtime.ResistanceLayers.physical then
            ply.Ark_Runtime.ResistanceLayers.physical.chinoike_golem_sang = nil
        end
        if ply.Ark_Runtime.ResistanceLayers.jutsu then
            ply.Ark_Runtime.ResistanceLayers.jutsu.chinoike_golem_sang = nil
        end
        if ARK_RecalculateFinalResistance then ARK_RecalculateFinalResistance(ply) end
    end

    if ply.Ark_ChinoikeGolem_WalkSound then
        ply.Ark_ChinoikeGolem_WalkSound:Stop()
        ply.Ark_ChinoikeGolem_WalkSound = nil
    end

    ARK_PorteurRetirer(ply, AURA_CLE)
    ply:StopSound("slayn/arkaia/arkaia_uchiha/susanoo_walk.wav")

    ClearAttackTimers(ply)

    net.Start("ARK_ChinoikeGolem_Toggle")
        net.WriteEntity(ply)
        net.WriteBool(false)
    net.SendPVS(ply:GetPos())

    if didBreak and ply:Alive() then
        local pos = ply:GetPos()
        local cfg = ply.Ark_ChinoikeGolem_Cfg
        local radius = (cfg and cfg.armor_break_radius) or 280
        local dmg    = (cfg and cfg.armor_break_damage) or 220

        FireBloodFX("arkaia_asplode_hoodoo_shockwave", pos, Angle(), 1.5)
        FireBloodFX("arkaia_eho_blood",                pos, Angle(), 2.0)

        ply:EmitSound("ambient/explosions/explode_4.wav", 90, 80, 1)
        util.ScreenShake(pos, 8, 10, 0.7, radius * 2)

        for _, v in ipairs(ents.FindInSphere(pos, radius)) do
            if v == ply or not IsValid(v) then continue end
            if not (ARK_EstCibleCombat(v) and v:Alive()) then continue end

            local dist = v:GetPos():Distance(pos)
            local falloff = math.Clamp(1 - (dist / radius), 0.35, 1)
            local applied = math.floor(dmg * falloff)

            CombatDamage:ApplyJutsu(ply, v, applied, nil, { jutsu_id = "chinoike_golem_break" })

            -- 19/12 : l'eclatement ne projette plus son camp (escouade, lien, interdits) ; la poussee passe par le point
            -- commun (immunite, autre monde, refus des autres systemes), meme vecteur.
            if not (ARK_AlliesProteges and ARK_AlliesProteges(ply, v)) then
                local dir = (v:GetPos() - pos):GetNormalized()
                dir.z = 0.4
                local pousse = dir * 700
                if ARK_ApplyKnockback then ARK_ApplyKnockback(v, pousse, ply) else v:SetVelocity(pousse) end
            end
        end
    end

    -- La recharge du E ne survit pas a la forme : on efface son compteur.
    if (ply.Ark_ChinoikeGolem_NextE or 0) > CurTime() and ARK_SendMovementCD then
        ARK_SendMovementCD(ply, "golem_sang_e", "Marées de sang [E]", 0)
    end

    ply.Ark_ChinoikeGolem_Cfg = nil
    ply.Ark_ChinoikeGolem_NextM1 = nil
    ply.Ark_ChinoikeGolem_NextM2 = nil
    ply.Ark_ChinoikeGolem_NextE  = nil
end

local function SpawnGolem(ply, cfg)
    if not IsValid(ply) then return end

    ply.Ark_ChinoikeGolem_Active = true
    ply.Ark_ChinoikeGolem_Cfg    = cfg
    ply.Ark_ChinoikeGolem_NextM1 = 0
    ply.Ark_ChinoikeGolem_NextM2 = 0
    ply.Ark_ChinoikeGolem_NextE  = 0
    ARK_ChinoikeGolemActive[ply] = true

    ply:SetNWBool("Ark_IsChinoikeGolem", true)
    ply:SetNWBool("Ark_IsGolem", true)
    ply:SetNWString("ArkCameraMode", "golem")

    if ply:GetNWBool("InCombatMode", false) then
        ply:SetNWBool("InCombatMode", false)
        net.Start("ARK_UpdateCombatMode")
        net.WriteBool(false)
        net.Send(ply)
        if hook.Run then hook.Run("ARK_OnCombatModeDisabled", ply) end
    end

    ply.Ark_Runtime = ply.Ark_Runtime or {}
    if ARK_InitResistanceLayers then ARK_InitResistanceLayers(ply) end
    ply.Ark_Runtime.ResistanceLayers.physical.chinoike_golem_sang = cfg.resistance_physical or 0.30
    ply.Ark_Runtime.ResistanceLayers.jutsu.chinoike_golem_sang    = cfg.resistance_jutsu    or 0.30
    if ARK_RecalculateFinalResistance then ARK_RecalculateFinalResistance(ply) end

    net.Start("ARK_ChinoikeGolem_Toggle")
        net.WriteEntity(ply)
        net.WriteBool(true)
        net.WriteString(cfg.model or GOLEM_MODEL)
    net.SendPVS(ply:GetPos())

    local doton = DOTON_APPARITION_SOUNDS[math.random(#DOTON_APPARITION_SOUNDS)]
    ply:EmitSound(doton, 100, 95, 1)
    ply:EmitSound("slayn/arkaia/arkaia_jutsu_doton/golem_roar.wav", 95, 95, 1)

    util.ScreenShake(ply:GetPos(), 7, 9, 0.7, 800)

    FireBloodFX("arkaia_asplode_hoodoo_shockwave", ply:GetPos(), Angle(), 1.5)
    FireBloodFX("arkaia_eho_blood",                ply:GetPos(), Angle(), 2.0)

    ARK_PorteurParticule(ply, AURA_CLE, "arkaia_chinoike_genjutsu_blood", AuraTient)

    timer.Simple(0.1, function()
        if IsValid(ply) and ply.Ark_ChinoikeGolem_Active then
            PlayGolemAnim(ply, "spawn")
        end
    end)

    ARK_StartDuration(ply, JID, "Golem de Sang", cfg.duration or 25, {160, 20, 30})

    timer.Create("ARK_ChinoikeGolem_End_" .. ply:EntIndex(), cfg.duration or 25, 1, function()
        if IsValid(ply) and ply.Ark_ChinoikeGolem_Active then
            RestoreGolem(ply, true)
        end
    end)
end

local function StartCharge(ply, cfg)
    if not IsValid(ply) then return end

    ply.Ark_ChinoikeGolem_Charging = true
    ply.Ark_CombatFrozen = true
    ply:SetNWBool("IsMudrasActive", true)

    local function PlayGateLoop()
        if not IsValid(ply) or not ply.Ark_ChinoikeGolem_Charging then return end
        local d = (ARK_ANIM and ARK_ANIM:Play(ply, "ark_gate_open")) or 1.0
        ply.Ark_AnimLocked = CurTime() + d + 0.1
        timer.Create("ARK_ChinoikeGolem_ChargeLoop_" .. ply:EntIndex(), d * 0.95, 1, PlayGateLoop)
    end

    local animDur = (ARK_ANIM and ARK_ANIM:Play(ply, "ark_gate_open")) or 1.0
    ply.Ark_AnimLocked = CurTime() + animDur + 0.1
    ply:EmitSound("ark_sound/ark_fast_mudras.wav", 75, 100, 1)

    local chargeDur = math.max(cfg.charge_duration or 2.5, animDur)
    ARK_StartDuration(ply, JID .. "_charge", "Préparation Golem", chargeDur, {120, 0, 0})

    timer.Create("ARK_ChinoikeGolem_ChargeLoop_" .. ply:EntIndex(), animDur * 0.95, 1, PlayGateLoop)

    timer.Create("ARK_ChinoikeGolem_ChargeEnd_" .. ply:EntIndex(), chargeDur, 1, function()
        if not IsValid(ply) or not ply.Ark_ChinoikeGolem_Charging then return end

        ply.Ark_ChinoikeGolem_Charging = false
        ply.Ark_CombatFrozen = false
        ply:SetNWBool("IsMudrasActive", false)
        timer.Remove("ARK_ChinoikeGolem_ChargeLoop_" .. ply:EntIndex())

        if ARK_StopDuration then ARK_StopDuration(ply, JID .. "_charge") end

        if not ply:Alive() then return end
        if ARK_MudrasCoupees and ARK_MudrasCoupees(ply) then return end
        SpawnGolem(ply, cfg)
    end)
end

local function PerformM1(ply)
    local cfg = ply.Ark_ChinoikeGolem_Cfg
    if not cfg then return end
    if CurTime() < (ply.Ark_ChinoikeGolem_NextM1 or 0) then return end

    local attackCD = cfg.m1_attack_cd or 1.1
    ply.Ark_ChinoikeGolem_NextM1 = CurTime() + attackCD

    PlayGolemAnim(ply, "m1")
    ply:EmitSound("ark_sound/ark_swordswing.wav", 85, 90, 1)

    local range       = cfg.m1_range or 320
    local radius      = cfg.m1_hitbox_radius or 220
    local damage      = cfg.m1_damage or 180
    local lifesteal   = cfg.m1_lifesteal_pct or 0.35
    local dotDmg      = cfg.m1_progressive_damage or 18
    local dotTicks    = cfg.m1_progressive_ticks or 3
    local dotInterval = cfg.m1_progressive_interval or 1.0

    timer.Simple(attackCD * 0.45, function()
        if not IsValid(ply) or not ply.Ark_ChinoikeGolem_Active then return end

        local forward = Angle(0, ply:EyeAngles().y, 0):Forward()
        local center  = ply:GetPos() + forward * (range * 0.55) + Vector(0, 0, 30)

        for _, v in ipairs(ents.FindInSphere(center, radius)) do
            if v == ply or not IsValid(v) then continue end
            if not (ARK_EstCibleCombat(v) and v:Alive()) then continue end

            local toTarget = (v:GetPos() - ply:GetPos())
            toTarget.z = 0
            if toTarget:GetNormalized():Dot(forward) < 0.2 then continue end

            local applied = CombatDamage:ApplyPhysical(ply, v, damage, { jutsu_id = "chinoike_golem_blade" }) or 0
            ply:EmitSound("physics/flesh/flesh_impact_hard" .. math.random(1, 3) .. ".wav", 80, 90, 1)

            if applied > 0 and lifesteal > 0 then
                local healAmt = math.floor(applied * lifesteal)
                if healAmt > 0 then
                    timer.Simple(0, function()
                        if IsValid(ply) and ply:Alive() then
                            ARK_AddHP(ply, healAmt, ply)
                        end
                    end)
                end
            end

            if dotDmg > 0 and dotTicks > 0 then
                local bleedID = "ARK_ChinoikeGolem_Bleed_" .. v:EntIndex() .. "_" .. ply:EntIndex()
                timer.Create(bleedID, dotInterval, dotTicks, function()
                    if not IsValid(v) or not v:Alive() then return end
                    if not IsValid(ply) then return end
                    CombatDamage:ApplyPhysical(ply, v, dotDmg, { jutsu_id = "chinoike_golem_bleed" })
                end)
            end
        end
    end)
end

local function PerformM2(ply)
    local cfg = ply.Ark_ChinoikeGolem_Cfg
    if not cfg then return end
    if CurTime() < (ply.Ark_ChinoikeGolem_NextM2 or 0) then return end

    local attackCD = cfg.m2_attack_cd or 2.2
    ply.Ark_ChinoikeGolem_NextM2 = CurTime() + attackCD

    PlayGolemAnim(ply, "m2")
    ply:EmitSound("eljaunito/solve/jutsu/doton/earth" .. math.random(1, 20) .. ".wav", 90, 90, 1)

    local range     = cfg.m2_range or 220
    local radius    = cfg.m2_radius or 280
    local damage    = cfg.m2_damage or 280
    local hitDelay  = cfg.m2_hit_delay or 0.45

    timer.Simple(hitDelay, function()
        if not IsValid(ply) or not ply.Ark_ChinoikeGolem_Active then return end

        local forward = Angle(0, ply:EyeAngles().y, 0):Forward()
        local center  = ply:GetPos() + forward * range

        local tr = util.TraceLine({
            start  = center + Vector(0, 0, 60),
            endpos = center - Vector(0, 0, 400),
            filter = ply,
            mask   = MASK_SOLID_BRUSHONLY,
        })
        local impactPos = (tr.Hit and tr.HitPos or center) + Vector(0, 0, 2)

        FireBloodFX("arkaia_boulegeante_explosion_2", impactPos, Angle(), 2.5)
        FireBloodFX("arkaia_asplode_hoodoo_shockwave",    impactPos, Angle(), 1.5)

        ply:EmitSound("slayn/arkaia/arkaia_sub_fuinjutsu_singe/impact_sol_end.wav", 100, 95, 1)
        util.ScreenShake(impactPos, 10, 10, 0.7, radius * 2)

        for _, v in ipairs(ents.FindInSphere(impactPos, radius)) do
            if v == ply or not IsValid(v) then continue end
            if not (ARK_EstCibleCombat(v) and v:Alive()) then continue end

            local dist = v:GetPos():Distance(impactPos)
            local falloff = math.Clamp(1 - (dist / radius), 0.35, 1)
            local applied = math.floor(damage * falloff)

            CombatDamage:ApplyJutsu(ply, v, applied, nil, { jutsu_id = "chinoike_golem_stomp" })

            -- 19/12 : le pietinement ne projette plus son camp ; poussee par le point commun, meme vecteur.
            if not (ARK_AlliesProteges and ARK_AlliesProteges(ply, v)) then
                local dir = (v:GetPos() - impactPos):GetNormalized()
                dir.z = 0.5
                local pousse = dir * 800
                if ARK_ApplyKnockback then ARK_ApplyKnockback(v, pousse, ply) else v:SetVelocity(pousse) end
            end
        end
    end)
end

local function SpawnMare(ply, pos, cfg)
    if not IsValid(ply) then return end

    local tr = util.TraceLine({
        start  = pos + Vector(0, 0, 80),
        endpos = pos - Vector(0, 0, 600),
        filter = ply,
        mask   = MASK_SOLID_BRUSHONLY,
    })
    local ground = (tr.Hit and tr.HitPos or pos) + Vector(0, 0, 2)

    local ent = ents.Create("jutsu_chinoike_marre")
    if not IsValid(ent) then return end

    ent:SetOwner(ply)
    ent:SetPos(ground)
    ent.Duration = cfg.mare_duration or 6
    ent.Slow     = cfg.mare_slow or 25
    ent.Pull     = cfg.mare_pull or 35
    ent.Bleed    = cfg.mare_bleed or 14
    ent.Heal     = cfg.mare_heal or 4
    ent.Radius   = tonumber(cfg.mare_radius) or 450
    ent:Spawn()
end

local function PerformE(ply)
    local cfg = ply.Ark_ChinoikeGolem_Cfg
    if not cfg then return end
    if CurTime() < (ply.Ark_ChinoikeGolem_NextE or 0) then return end

    local specCD = cfg.e_cooldown or 22
    ply.Ark_ChinoikeGolem_NextE = CurTime() + specCD
    -- Le joueur voit quand le E revient (HUD des recharges, comme le Taureau).
    if ARK_SendMovementCD then
        ARK_SendMovementCD(ply, "golem_sang_e", "Marées de sang [E]", specCD)
    end

    PlayGolemAnim(ply, "e")
    ply:EmitSound("slayn/arkaia/arkaia_mugen/mugen_eclosion_start.wav", 90, 95, 1)

    local count   = cfg.mare_count or 3
    local spread  = cfg.mare_spread or 240
    local baseYaw = ply:EyeAngles().y

    for i = 1, count do
        local yaw = baseYaw + ((i - 1) * (360 / count))
        local dir = Angle(0, yaw, 0):Forward()
        local pos = ply:GetPos() + dir * spread

        timer.Simple(0.25 + (i - 1) * 0.18, function()
            if not IsValid(ply) or not ply.Ark_ChinoikeGolem_Active then return end
            SpawnMare(ply, pos, cfg)
            ply:EmitSound("ambient/water/water_splash" .. math.random(1, 3) .. ".wav", 80, 90, 1)
        end)
    end
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if ply.Ark_ChinoikeGolem_Active or ply.Ark_ChinoikeGolem_Charging then return end

    if ply:GetNWBool("IsMudrasActive", false) then return end
    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JID) then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JID) or 1
    local cfg = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
    if not cfg then return end

    if not ARK_TryConsumeChakra(ply, cfg.chakra_cost) then return end
    ARK_SetJutsuCooldown(ply, JID, cfg.cooldown)

    StartCharge(ply, cfg)
end

-- Garde serveur des actions de la forme : le blocage des touches sous
-- etourdissement, controle ou KO n'existe que chez le client.
local function FormePeutAgir(ply)
    if not ply:Alive() or ply:GetNWBool("Ark_KO", false) or ply:GetNWBool("IsStunned", false) then return false end
    if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "attack") then return false end
    return true
end

hook.Add("KeyPress", "ARK_ChinoikeGolem_Input", function(ply, key)
    if not ply.Ark_ChinoikeGolem_Active then return end
    if not FormePeutAgir(ply) then return end

    if key == IN_ATTACK then
        PerformM1(ply)
    elseif key == IN_ATTACK2 then
        PerformM2(ply)
    elseif key == IN_USE then
        PerformE(ply)
    end
end)

local nextWalkScan = 0
hook.Add("Think", "ARK_ChinoikeGolem_Walk", function()
    local now = CurTime()
    if now < nextWalkScan then return end
    nextWalkScan = now + 0.2

    for ply in pairs(ARK_ChinoikeGolemActive) do
        if not IsValid(ply) or not ply.Ark_ChinoikeGolem_Active then
            ARK_ChinoikeGolemActive[ply] = nil
            if ply and ply.Ark_ChinoikeGolem_WalkSound then
                ply.Ark_ChinoikeGolem_WalkSound:Stop()
                ply.Ark_ChinoikeGolem_WalkSound = nil
            end
            continue
        end

        if not ply.Ark_ChinoikeGolem_WalkSound then
            ply.Ark_ChinoikeGolem_WalkSound = CreateSound(ply, "slayn/arkaia/arkaia_uchiha/susanoo_walk.wav")
        end

        local speed = ply:GetVelocity():Length2D()
        local onGround = ply:IsOnGround()

        if speed > 50 and onGround then
            if now > (ply.Ark_ChinoikeGolem_NextWalkTime or 0) then
                ply.Ark_ChinoikeGolem_WalkSound:Stop()
                ply.Ark_ChinoikeGolem_WalkSound:Play()
                ply.Ark_ChinoikeGolem_NextWalkTime = now + 0.9
            end
        elseif ply.Ark_ChinoikeGolem_WalkSound:IsPlaying() then
            ply.Ark_ChinoikeGolem_WalkSound:Stop()
        end
    end
end)

hook.Add("PlayerDeath", "ARK_ChinoikeGolem_Death", function(ply)
    if ply.Ark_ChinoikeGolem_Charging then CancelCharge(ply) end
    if ply.Ark_ChinoikeGolem_Active then RestoreGolem(ply, true) end
end)

hook.Add("PlayerDisconnected", "ARK_ChinoikeGolem_Disconnect", function(ply)
    if ply.Ark_ChinoikeGolem_Charging then CancelCharge(ply) end
    if ply.Ark_ChinoikeGolem_Active then RestoreGolem(ply, false) end
end)

return end

if CLIENT then

local seqCache = setmetatable({}, {__mode = "k"})

local function ResolveSeq(cs, action)
    if not IsValid(cs) then return -1 end
    seqCache[cs] = seqCache[cs] or {}
    if seqCache[cs][action] ~= nil then return seqCache[cs][action] end

    local seq = -1
    if action == "spawn" then
        seq = A.spawn
    elseif action == "m1" then
        seq = A.attack1
    elseif action == "m2" then
        seq = cs:LookupSequence("3hsvawsatk02 (3hsvbod1)")
        if seq == -1 then seq = cs:LookupSequence("3hsvawsatk02") end
    elseif action == "e" then
        seq = A.attack4
    end

    seqCache[cs][action] = seq
    return seq
end

local function GetGolemModel(ply)
    if not IsValid(ply) then return nil end
    local mdl = ply.Ark_ChinoikeGolem_ModelName or GOLEM_MODEL

    if not IsValid(ply.Ark_CSModel_ChinoikeGolem) then
        local cs = ClientsideModel(mdl)
        if IsValid(cs) then
            cs:SetNoDraw(true)
            cs:SetIK(false)
            ply.Ark_CSModel_ChinoikeGolem = cs
        end
    end

    return ply.Ark_CSModel_ChinoikeGolem
end

local function ReleaseGolemModel(ply)
    if IsValid(ply.Ark_CSModel_ChinoikeGolem) then
        ply.Ark_CSModel_ChinoikeGolem:Remove()
    end
    ply.Ark_CSModel_ChinoikeGolem = nil
    ply.Ark_ChinoikeGolem_OverrideSeq = nil
end

net.Receive("ARK_ChinoikeGolem_Toggle", function()
    local ply    = net.ReadEntity()
    local enable = net.ReadBool()
    local model  = enable and net.ReadString() or nil

    if not IsValid(ply) then return end
    ply.Ark_ChinoikeGolem_ClientActive = enable
    ply.Ark_ChinoikeGolem_ModelName    = model

    if not enable then
        ReleaseGolemModel(ply)
    end
end)

net.Receive("ARK_ChinoikeGolem_Anim", function()
    local ply    = net.ReadEntity()
    local action = net.ReadString()

    if not IsValid(ply) then return end
    local cs = ply.Ark_CSModel_ChinoikeGolem
    if not IsValid(cs) then return end

    local seq = ResolveSeq(cs, action)
    if seq == -1 then return end

    cs:SetCycle(0)
    cs:ResetSequence(seq)
    ply.Ark_ChinoikeGolem_OverrideSeq = seq

    local seqDur = cs:SequenceDuration(seq)
    if not seqDur or seqDur <= 0 then seqDur = 1 end

    timer.Create("ARK_ChinoikeGolem_OverrideEnd_" .. ply:EntIndex(), seqDur, 1, function()
        if IsValid(ply) then
            ply.Ark_ChinoikeGolem_OverrideSeq = nil
        end
    end)
end)

hook.Add("PrePlayerDraw", "ARK_ChinoikeGolem_Draw", function(ply)
    if not ply:GetNWBool("Ark_IsChinoikeGolem", false) then
        if IsValid(ply.Ark_CSModel_ChinoikeGolem) then ReleaseGolemModel(ply) end
        return
    end

    local cs = GetGolemModel(ply)
    if not IsValid(cs) then return end

    local velocity = ply:GetVelocity()
    local speed2D  = velocity:Length2D()

    if not ply.Ark_ChinoikeGolem_OverrideSeq then
        local onGround = ply:IsOnGround()
        local seq

        if not onGround then
            seq = A.jump
            cs:SetPlaybackRate(1)
        elseif speed2D > 10 then
            seq = A.run
            cs:SetPlaybackRate(speed2D / 300)
        else
            seq = A.idle
            cs:SetPlaybackRate(1)
        end

        if cs:GetSequence() ~= seq then
            cs:ResetSequence(seq)
            cs:SetCycle(0)
        end
    else
        cs:SetPlaybackRate(1)
    end

    local ang
    if speed2D > 10 then
        ang = Angle(0, velocity:Angle().y, 0)
    else
        ang = Angle(0, ply:EyeAngles().y, 0)
    end

    cs:SetPos(ply:GetPos())
    cs:SetAngles(ang)
    if ARK_AvancerAnim then ARK_AvancerAnim(cs) else cs:FrameAdvance(FrameTime()) end

    if not ply.Ark_ChinoikeGolem_OverrideSeq and cs:GetCycle() > 0.95 then
        cs:SetCycle(0)
    end

    cs:DrawModel()

    return true
end)

hook.Add("PostCleanupMap", "ARK_ChinoikeGolem_Cleanup", function()
    for _, ply in ipairs(player.GetAll()) do
        ReleaseGolemModel(ply)
    end
end)

end


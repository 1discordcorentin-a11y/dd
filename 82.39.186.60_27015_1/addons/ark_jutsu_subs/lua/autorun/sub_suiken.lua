-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_suiken.lua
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
    util.AddNetworkString("Ark_Suiken_Toggle")
    util.PrecacheSound("ark_subjutsu/ark_suiken.mp3")
end

local JUTSU_ID = "sub_suiken"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local function EndSuiken(ply)
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_IsSuiken") then return end

    local sid64 = ply:SteamID64()

    ARK_StopDuration(ply, JUTSU_ID)
    ply:SetNWBool("Ark_IsSuiken", false)
    ply:SetNWFloat("Ark_SuikenDodge", 0)

    hook.Remove("ARK_PreDamageAbsorb", "Suiken_Dodge_" .. sid64)

    if ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
        ply.Ark_Runtime.SpeedLayers.suiken = nil
        if ARK_RecalculateFinalSpeed then
            ARK_RecalculateFinalSpeed(ply)
        end
    end

    if IsValid(ply.Ark_SuikenAura) then
        ply.Ark_SuikenAura:Remove()
        ply.Ark_SuikenAura = nil
    end

    net.Start("Ark_Suiken_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(false)
    net.SendPVS(ply:GetPos())
end

local function ActivateSuiken(ply, stats)
    if not IsValid(ply) then return end

    local dodgeChance = math.Clamp((stats.dodge_chance or 60) / 100, 0, 1)
    local speedBonus  = stats.move_speed_bonus or 0.15
    local duration    = stats.duration or 15
    local sid64       = ply:SteamID64()

    if ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
        ply.Ark_Runtime.SpeedLayers.suiken = 1 + speedBonus
        if ARK_RecalculateFinalSpeed then
            ARK_RecalculateFinalSpeed(ply)
        end
    end

    ply:SetNWBool("Ark_IsSuiken", true)
    ply:SetNWFloat("Ark_SuikenDodge", dodgeChance)

    hook.Add("ARK_PreDamageAbsorb", "Suiken_Dodge_" .. sid64, function(target, damage, attacker, dmginfo, dmgType)
        if not IsValid(ply) or not ply:GetNWBool("Ark_IsSuiken") then
            hook.Remove("ARK_PreDamageAbsorb", "Suiken_Dodge_" .. sid64)
            return
        end
        if target ~= ply then return end

        if dmgType == "kenjutsu" or dmgType == "jutsu" then return end

        -- Un tick de degats sur la duree ne s'esquive pas : la brulure est deja
        -- posee, il n'y a plus de coup a eviter. Sans ca l'ivresse annulait la
        -- majorite des ticks d'un Katon — precisement la categorie que la ligne
        -- au-dessus refuse de laisser esquiver.
        if dmgType == "burn" then return end
        if ARK_IsDoTTick and ARK_IsDoTTick() then return end

        if math.random() < dodgeChance then
            if IsValid(attacker) and attacker:IsPlayer() then
                net.Start("ARK_ShowDamageNumber")
                    net.WriteFloat(0)
                    net.WriteString("suiken_dodge")
                    net.WriteVector(target:GetPos() + Vector(0, 0, 40))
                    net.WriteBool(false)
                    net.WriteBool(false)
                net.Send(attacker)
            end
            return true
        end
    end)

    ply:EmitSound("ark_suiken.mp3", 75, 110, 1, CHAN_WEAPON)

    local aura = ents.Create("info_particle_system")
    if IsValid(aura) then
        aura:SetKeyValue("effect_name", "arkaia_stun_ground_02_2")
        aura:SetKeyValue("start_active", "1")
        aura:SetPos(ply:GetPos())
        aura:SetParent(ply)
        aura:Spawn()
        aura:Activate()
        ply.Ark_SuikenAura = aura
    end

    net.Start("Ark_Suiken_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(true)
    net.WriteFloat(duration)
    net.SendPVS(ply:GetPos())

    ARK_StartDuration(ply, JUTSU_ID, "Suiken", duration, {80, 200, 100})

    timer.Create("Ark_Suiken_" .. sid64, duration, 1, function()
        EndSuiken(ply)
    end)
end

hook.Add("PlayerDeath", "Ark_Suiken_RestoreOnDeath", function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_IsSuiken") then
        timer.Remove("Ark_Suiken_" .. ply:SteamID64())
        EndSuiken(ply)
    end
end)

hook.Add("PlayerDisconnected", "Ark_Suiken_RestoreOnDC", function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_IsSuiken") then
        timer.Remove("Ark_Suiken_" .. ply:SteamID64())
        EndSuiken(ply)
    end
end)

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end

    local lvl   = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return end

    if ply:GetNWBool("Ark_IsSuiken") then return end
    if ARK_IsOnCooldown(ply, JUTSU_ID) then return end
    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then return end

    ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)

    if ARK_ANIM then ARK_ANIM:Play(ply, "ark_suiken_idle") end

    ActivateSuiken(ply, stats)
end

if SERVER then return end

local _suikenIdleSeqCache = {}
hook.Add("UpdateAnimation", "Ark_Suiken_IdleAnim", function(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:GetNWBool("Ark_IsSuiken") then return end
    if not ply:OnGround() then return end
    if ply:GetVelocity():Length2D() > 30 then return end

    local idx = ply:EntIndex()
    local idleSeq = _suikenIdleSeqCache[idx]
    if not idleSeq then
        idleSeq = ply:LookupSequence("arkaia_lobby_orochimaru_etc_team_type1_wait_loop")
        if idleSeq < 0 then return end
        _suikenIdleSeqCache[idx] = idleSeq
    end

    if ply:GetSequence() ~= idleSeq then
        ply:SetSequence(idleSeq)
        ply:SetCycle(0)
        ply:SetPlaybackRate(1)
        ply:ResetSequenceInfo()
    elseif ply:GetCycle() >= 0.99 then
        ply:SetCycle(0)
    end
end)

local _suikenOn = {}

local function StopSuikenFX(sid64)
    _suikenOn[sid64] = nil
    hook.Remove("RenderScreenspaceEffects", "Suiken_DrunkBlur_" .. sid64)
end

-- table reutilisee (zero alloc par frame)
local suikenColorTab = {
    ["$pp_colour_addr"]       = 0,
    ["$pp_colour_addg"]       = 0,
    ["$pp_colour_addb"]       = 0,
    ["$pp_colour_brightness"] = 0.03,
    ["$pp_colour_contrast"]   = 1.12,
    ["$pp_colour_colour"]     = 0.75,
    ["$pp_colour_mulr"]       = 1,
    ["$pp_colour_mulg"]       = 0.95,
    ["$pp_colour_mulb"]       = 0.88,
}

net.Receive("Ark_Suiken_Toggle", function()
    local ply      = net.ReadEntity()
    local enable   = net.ReadBool()
    local duration = enable and net.ReadFloat() or nil

    if not IsValid(ply) then return end

    if enable then

        if ply == LocalPlayer() then
            local sid64 = LocalPlayer():SteamID64()
            _suikenOn[sid64] = true

            local blurHook = "Suiken_DrunkBlur_" .. sid64
            hook.Add("RenderScreenspaceEffects", blurHook, function()
                if not _suikenOn[sid64] or not IsValid(ply) then
                    hook.Remove("RenderScreenspaceEffects", blurHook)
                    return
                end
                local t    = CurTime()
                local sway = math.abs(math.sin(t * 2.0)) * 0.12 + 0.07
                DrawMotionBlur(sway, 0.72, 0.012)
                DrawColorModify(suikenColorTab)
                DrawSharpen(1.4, 1.4)
                if DrawSobel then DrawSobel(0.9) end
            end)

            if duration then
                timer.Simple(duration, function()
                    StopSuikenFX(sid64)
                end)
            end

        end

    else

        ply:EmitSound("player/pl_pain5.wav", 65, 90, 0.5)

        if ply == LocalPlayer() then
            StopSuikenFX(LocalPlayer():SteamID64())
        end

    end
end)


-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_poing_abime.lua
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
    util.AddNetworkString("Ark_PoingAbime_Toggle")
end

local JUTSU_ID = "sub_poing_abime"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local function EndPoingAbime(ply)
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_PoingAbime") then return end

    ARK_StopDuration(ply, JUTSU_ID)
    ply:SetNWBool("Ark_PoingAbime", false)

    local sid64 = ply:SteamID64()

    if ply.Ark_Runtime and ply.Ark_Runtime.DamageLayers then
        if ply.Ark_Runtime.DamageLayers.physical then
            ply.Ark_Runtime.DamageLayers.physical["poing_abime"] = nil
        end
    end

    ply.Ark_PoingAbimeOutgoingResistPen = nil

    hook.Remove("ARK_CombatDamageAfterHP", "PoingAbime_OnHit_" .. sid64)
    timer.Remove("Ark_PoingAbime_ChakraDrain_" .. sid64)
    timer.Remove("Ark_PoingAbime_End_" .. sid64)

    net.Start("Ark_PoingAbime_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(false)
    net.SendPVS(ply:GetPos())

end

local function ActivatePoingAbime(ply, stats)
    if not IsValid(ply) then return end

    local dmgPhys     = stats.damage_bonus_physical or 0.20
    local lifestealPct = (stats.lifesteal_percent or 15) / 100
    local burnStacks  = stats.burn_stacks_per_hit or 1
    local burnDmg     = stats.burn_dot_damage or 6
    local burnDur     = stats.burn_dot_duration or 4
    local resPen      = stats.resist_penetration or 0.20
    local chakraDrain = stats.chakra_drain_per_sec or 4
    local duration    = stats.duration or 20

    local sid64 = ply:SteamID64()

    ARK_InitDamageLayers(ply)
    ply.Ark_Runtime.DamageLayers.physical = ply.Ark_Runtime.DamageLayers.physical or {}
    ply.Ark_Runtime.DamageLayers.physical["poing_abime"] = dmgPhys

    ply.Ark_PoingAbimeOutgoingResistPen = resPen

    ply:SetNWBool("Ark_PoingAbime", true)

    hook.Add("ARK_CombatDamageAfterHP", "PoingAbime_OnHit_" .. sid64, function(target, attacker, damage, dmgType, noReflect)
        if not IsValid(ply) or not ply:GetNWBool("Ark_PoingAbime") then
            hook.Remove("ARK_CombatDamageAfterHP", "PoingAbime_OnHit_" .. sid64)
            return
        end
        if attacker ~= ply then return end
        if not IsValid(target) or target == ply then return end
        if dmgType ~= "taijutsu" and dmgType ~= "physical" then return end
        if not damage or damage <= 0 then return end

        local healAmount = math.floor(damage * lifestealPct)
        if healAmount > 0 and ARK_AddHP then
            ARK_AddHP(ply, healAmount)
        end

        if target:IsPlayer() and target:Alive() then
            local currentStacks = target:GetNWInt("Ark_PoingAbime_Brulure", 0)
            local newStacks = math.min(20, currentStacks + burnStacks)
            target:SetNWInt("Ark_PoingAbime_Brulure", newStacks)

            local burnTimerId = "Ark_PoingAbime_Burn_" .. target:EntIndex()
            timer.Remove(burnTimerId)

            local ticksLeft = burnDur
            timer.Create(burnTimerId, 1, burnDur, function()
                if not IsValid(target) or not target:Alive() then
                    timer.Remove(burnTimerId)
                    if IsValid(target) then target:SetNWInt("Ark_PoingAbime_Brulure", 0) end
                    return
                end
                if not IsValid(ply) then
                    timer.Remove(burnTimerId)
                    return
                end

                local stacks = target:GetNWInt("Ark_PoingAbime_Brulure", 0)
                if stacks <= 0 then
                    timer.Remove(burnTimerId)
                    return
                end

                local tickDmg = burnDmg * stacks
                if CombatDamage and CombatDamage.ApplyJutsu then
                    CombatDamage:ApplyJutsu(ply, target, tickDmg)
                end

                ticksLeft = ticksLeft - 1
                if ticksLeft <= 0 then
                    target:SetNWInt("Ark_PoingAbime_Brulure", 0)
                end
            end)

        end
    end)

    timer.Create("Ark_PoingAbime_ChakraDrain_" .. sid64, 1, 0, function()
        if not IsValid(ply) or not ply:GetNWBool("Ark_PoingAbime") then
            timer.Remove("Ark_PoingAbime_ChakraDrain_" .. sid64)
            return
        end

        local cur = (ARK_GetChakra and ARK_GetChakra(ply)) or 0
        if cur < chakraDrain then
            EndPoingAbime(ply)
            return
        end

        if ARK_CHAKRA_SV and ARK_CHAKRA_SV.DrainChakra then
            ARK_CHAKRA_SV.DrainChakra(ply, chakraDrain, "PoingAbime")
        elseif ARK_AddChakra then
            if ARK_ConsumeChakraUpkeep then ARK_ConsumeChakraUpkeep(ply, chakraDrain)
        else ARK_AddChakra(ply, -chakraDrain) end
        end
    end)

    net.Start("Ark_PoingAbime_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(true)
    net.WriteFloat(duration)
    net.SendPVS(ply:GetPos())

    ARK_StartDuration(ply, JUTSU_ID, "Poing de l'Abîme", duration, {40, 10, 60})

    timer.Create("Ark_PoingAbime_End_" .. sid64, duration, 1, function()
        EndPoingAbime(ply)
    end)
end

hook.Add("PlayerDeath", "Ark_PoingAbime_RestoreOnDeath", function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_PoingAbime") then
        EndPoingAbime(ply)
    end
end)

hook.Add("PlayerDisconnected", "Ark_PoingAbime_RestoreOnDC", function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_PoingAbime") then
        EndPoingAbime(ply)
    end
end)

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return end

    if ply:GetNWBool("Ark_PoingAbime") then
        return
    end

    if ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end

    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then return end

    ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)

    local dur = 1
    if ARK_ANIM then
        dur = ARK_ANIM:Play(ply, "ark_senju") or 1
    end

    ply.Ark_AnimLocked = CurTime() + dur

    timer.Simple(dur, function()
        if IsValid(ply) then
            ActivatePoingAbime(ply, stats)
        end
    end)
end

if SERVER then return end

net.Receive("Ark_PoingAbime_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    local duration = enable and net.ReadFloat() or nil

    if not IsValid(ply) then return end

    if enable then

        ParticleEffectAttach("arkaia_amaterasugros_2_2", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

        local lhID = ply:LookupAttachment("anim_attachment_LH")
        if lhID and lhID > 0 then
            ParticleEffectAttach("arkaia_1_rengoku_effet", PATTACH_POINT_FOLLOW, ply, lhID)
            ParticleEffectAttach("arkaia_fire_medium_burst_2", PATTACH_POINT_FOLLOW, ply, lhID)
        end
        local rhID = ply:LookupAttachment("anim_attachment_RH")
        if rhID and rhID > 0 then
            ParticleEffectAttach("arkaia_1_rengoku_effet", PATTACH_POINT_FOLLOW, ply, rhID)
            ParticleEffectAttach("arkaia_fire_medium_burst_2", PATTACH_POINT_FOLLOW, ply, rhID)
        end

        ply:EmitSound("ambient/fire/ignite.wav", 75, 85, 0.9)
        ply:EmitSound("npc/antlion_guard/angry1.wav", 70, 60, 0.6)

        if ply == LocalPlayer() then
            local flash = vgui.Create("DPanel")
            flash:SetSize(ScrW(), ScrH())
            flash:SetPos(0, 0)
            flash.StartTime = CurTime()
            flash.Paint = function(self, w, h)
                local alpha = math.max(0, 180 - (CurTime() - self.StartTime) * 400)
                draw.RoundedBox(0, 0, 0, w, h, Color(60, 0, 80, alpha))
            end
            timer.Simple(0.5, function()
                if IsValid(flash) then flash:Remove() end
            end)

            local vignette = vgui.Create("DPanel")
            vignette:SetSize(ScrW(), ScrH())
            vignette:SetPos(0, 0)
            vignette.Paint = function(self, w, h)
                if not IsValid(ply) or not ply:GetNWBool("Ark_PoingAbime") then
                    if IsValid(self) then self:Remove() end
                    return
                end
                local pulse = math.sin(CurTime() * 3) * 0.3 + 0.5
                local alpha = 15 + (pulse * 18)
                surface.SetDrawColor(40, 0, 60, alpha)
                surface.DrawRect(0, 0, w, h * 0.10)
                surface.DrawRect(0, h * 0.90, w, h * 0.10)
                surface.DrawRect(0, 0, w * 0.06, h)
                surface.DrawRect(w * 0.94, 0, w * 0.06, h)
            end

            if duration then
                timer.Simple(duration, function()
                    if IsValid(vignette) then vignette:Remove() end
                end)
            end
        end

    else
        -- 19/12 : seulement les particules posees plus haut (un StopParticles() general effacait chez ce client toutes
        -- les auras du joueur)
        ply:StopParticlesNamed("arkaia_amaterasugros_2_2")
        ply:StopParticlesNamed("arkaia_1_rengoku_effet")
        ply:StopParticlesNamed("arkaia_fire_medium_burst_2")
        ply:EmitSound("ambient/fire/mtov_flame2.wav", 70, 90, 0.5)
    end
end)


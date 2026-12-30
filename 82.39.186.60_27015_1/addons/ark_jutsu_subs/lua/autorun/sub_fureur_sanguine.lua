-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_fureur_sanguine.lua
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
    util.AddNetworkString("Ark_FureurSanguine_Toggle")
end

local JUTSU_ID = "sub_fureur_sanguine"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local function EndFureurSanguine(ply)
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_FureurSanguine") then return end

    ARK_StopDuration(ply, JUTSU_ID)
    ply:SetNWBool("Ark_FureurSanguine", false)

    local sid64 = ply:SteamID64()

    if ply.Ark_Runtime then
        if ply.Ark_Runtime.DamageLayers then
            if ply.Ark_Runtime.DamageLayers.physical then
                ply.Ark_Runtime.DamageLayers.physical["fureur_sanguine"] = nil
            end
            if ply.Ark_Runtime.DamageLayers.jutsu then
                ply.Ark_Runtime.DamageLayers.jutsu["fureur_sanguine"] = nil
            end
        end

        if ply.Ark_Runtime.ResistanceLayers then
            if ply.Ark_Runtime.ResistanceLayers.physical then
                ply.Ark_Runtime.ResistanceLayers.physical.fureur_sanguine = nil
            end
            if ply.Ark_Runtime.ResistanceLayers.jutsu then
                ply.Ark_Runtime.ResistanceLayers.jutsu.fureur_sanguine = nil
            end
            if ARK_RecalculateFinalResistance then
                ARK_RecalculateFinalResistance(ply)
            end
        end
    end

    hook.Remove("ARK_OnPlayerDamaged", "FureurSanguine_Lifesteal_" .. sid64)

    timer.Remove("Ark_FureurSanguine_Drain_" .. sid64)

    net.Start("Ark_FureurSanguine_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(false)
    net.SendPVS(ply:GetPos())

end

local function ActivateFureurSanguine(ply, stats)
    if not IsValid(ply) then return end

    local dmgPhys = stats.damage_bonus_physical or 0.15
    local dmgJutsu = stats.damage_bonus_jutsu or 0.15
    local resFactor = (stats.damage_resistance or 15) / 100
    local lifestealPct = (stats.lifesteal_percent or 10) / 100
    local hpDrainPct = (stats.hp_drain_percent or 2) / 100
    local duration = stats.duration or 25

    local sid64 = ply:SteamID64()

    ARK_InitDamageLayers(ply)
    ARK_InitResistanceLayers(ply)

    ply.Ark_Runtime.DamageLayers.physical = ply.Ark_Runtime.DamageLayers.physical or {}
    ply.Ark_Runtime.DamageLayers.physical["fureur_sanguine"] = dmgPhys

    ply.Ark_Runtime.DamageLayers.jutsu = ply.Ark_Runtime.DamageLayers.jutsu or {}
    ply.Ark_Runtime.DamageLayers.jutsu["fureur_sanguine"] = dmgJutsu

    ply.Ark_Runtime.ResistanceLayers.physical.fureur_sanguine = resFactor
    ply.Ark_Runtime.ResistanceLayers.jutsu.fureur_sanguine = resFactor
    ARK_RecalculateFinalResistance(ply)

    ply:SetNWBool("Ark_FureurSanguine", true)

    hook.Add("ARK_OnPlayerDamaged", "FureurSanguine_Lifesteal_" .. sid64, function(target, damage, attacker)
        if not IsValid(ply) or not ply:GetNWBool("Ark_FureurSanguine") then
            hook.Remove("ARK_OnPlayerDamaged", "FureurSanguine_Lifesteal_" .. sid64)
            return
        end
        if attacker ~= ply then return end
        if not IsValid(target) or target == ply then return end

        local healAmount = math.floor(damage * lifestealPct)
        if healAmount > 0 then
            ARK_AddHP(ply, healAmount)
        end
    end)

    local tickInterval = 2
    timer.Create("Ark_FureurSanguine_Drain_" .. sid64, tickInterval, 0, function()
        if not IsValid(ply) or not ply:GetNWBool("Ark_FureurSanguine") then
            timer.Remove("Ark_FureurSanguine_Drain_" .. sid64)
            return
        end

        local maxHP = ply:GetNWInt("Ark_MaxHP", 100)
        local drainAmount = math.ceil(maxHP * hpDrainPct)
        local currentHP = ARK_GetHP(ply)
        local newHP = currentHP - drainAmount

        if newHP <= 0 then
            ARK_SetHP(ply, 0)
            EndFureurSanguine(ply)

            return
        end

        ARK_SetHP(ply, newHP)
    end)

    net.Start("Ark_FureurSanguine_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(true)
    net.WriteFloat(duration)
    net.SendPVS(ply:GetPos())

    ARK_StartDuration(ply, JUTSU_ID, "Fureur Sanguine", duration, {180, 20, 20})

    timer.Create("Ark_FureurSanguine_" .. sid64, duration, 1, function()
        EndFureurSanguine(ply)
    end)
end

hook.Add("PlayerDeath", "Ark_FureurSanguine_RestoreOnDeath", function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_FureurSanguine") then
        timer.Remove("Ark_FureurSanguine_" .. ply:SteamID64())
        EndFureurSanguine(ply)
    end
end)

hook.Add("PlayerDisconnected", "Ark_FureurSanguine_RestoreOnDC", function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_FureurSanguine") then
        timer.Remove("Ark_FureurSanguine_" .. ply:SteamID64())
        EndFureurSanguine(ply)
    end
end)

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return end

    if ply:GetNWBool("Ark_FureurSanguine") then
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
            ActivateFureurSanguine(ply, stats)
        end
    end)
end

if SERVER then return end

net.Receive("Ark_FureurSanguine_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    local duration = enable and net.ReadFloat() or nil

    if not IsValid(ply) then return end

    if enable then

        local ed = EffectData()
        ed:SetOrigin(ply:GetPos())
        util.Effect("BloodImpact", ed)

        ParticleEffectAttach("arkaia_winbrice_aura_sanglante_trois", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

        ply:EmitSound("npc/antlion_guard/angry1.wav", 75, 70, 0.8)

        if ply == LocalPlayer() then

            local flash = vgui.Create("DPanel")
            flash:SetSize(ScrW(), ScrH())
            flash:SetPos(0, 0)
            flash.StartTime = CurTime()
            flash.Paint = function(self, w, h)
                local alpha = math.max(0, 200 - (CurTime() - self.StartTime) * 400)
                draw.RoundedBox(0, 0, 0, w, h, Color(120, 0, 0, alpha))
            end
            timer.Simple(0.5, function()
                if IsValid(flash) then flash:Remove() end
            end)

            local vignette = vgui.Create("DPanel")
            vignette:SetSize(ScrW(), ScrH())
            vignette:SetPos(0, 0)
            vignette.Paint = function(self, w, h)
                if not IsValid(ply) or not ply:GetNWBool("Ark_FureurSanguine") then
                    if IsValid(self) then self:Remove() end
                    return
                end
                local pulse = math.sin(CurTime() * 3) * 0.3 + 0.5
                local alpha = 15 + (pulse * 20)
                surface.SetDrawColor(120, 0, 0, alpha)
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

            timer.Simple(0.2, function()
                if IsValid(ply) then
                    ply:EmitSound("player/heartbeat1.wav", 60, 80, 0.6)
                end
            end)
        end

    else

        -- 19/12 : seulement l'aura posee plus haut (un StopParticles() general effacait chez ce client toutes les
        -- auras du joueur)
        ply:StopParticlesNamed("arkaia_winbrice_aura_sanglante_trois")
        ply:EmitSound("player/pl_pain7.wav", 70, 80, 0.4)
        if ply == LocalPlayer() then
            ply:StopSound("player/heartbeat1.wav")
        end
    end
end)


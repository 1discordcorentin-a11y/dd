-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_aura_soin.lua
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
    util.AddNetworkString("Ark_AuraSoin_Toggle")
end

local JUTSU_ID = "sub_aura_soin"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local function DeactivateAuraSoin(ply)
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_AuraSoin_Active") then return end

    ply:SetNWBool("Ark_AuraSoin_Active", false)
    ARK_StopDuration(ply, JUTSU_ID)

    if ply.Ark_Runtime and ply.Ark_Runtime.ResistanceLayers then
        if ply.Ark_Runtime.ResistanceLayers.physical then
            ply.Ark_Runtime.ResistanceLayers.physical.aura_soin = nil
        end
        if ply.Ark_Runtime.ResistanceLayers.jutsu then
            ply.Ark_Runtime.ResistanceLayers.jutsu.aura_soin = nil
        end
        ARK_RecalculateFinalResistance(ply)
    end

    if ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
        ply.Ark_Runtime.SpeedLayers.aura_soin = nil
        if ARK_RecalculateFinalSpeed then
            ARK_RecalculateFinalSpeed(ply)
        end
    end

    timer.Remove("AuraSoin_Heal_" .. ply:SteamID64())
    timer.Remove("AuraSoin_Drain_" .. ply:SteamID64())
    timer.Remove("AuraSoin_Duration_" .. ply:SteamID64())

    -- PAS DE COOLDOWN ICI : il part au lancement (handler plus bas). Le poser a
    -- l'extinction le faisait demarrer a un moment different a chaque fois
    -- (arret a la main, chakra epuise, fin de duree, mort) — jamais au lancer.

    net.Start("Ark_AuraSoin_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(false)
    net.SendPVS(ply:GetPos())

end

local function ActivateAuraSoin(ply, stats)
    if not IsValid(ply) then return end

    ply:SetNWBool("Ark_AuraSoin_Active", true)

    ARK_InitResistanceLayers(ply)
    local resFactor = (stats.damage_resistance or 10) / 100
    ply.Ark_Runtime.ResistanceLayers.physical.aura_soin = resFactor
    ply.Ark_Runtime.ResistanceLayers.jutsu.aura_soin = resFactor
    ARK_RecalculateFinalResistance(ply)

    if ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
        ply.Ark_Runtime.SpeedLayers.aura_soin = 1 + (stats.move_speed_bonus or 0.05)
        if ARK_RecalculateFinalSpeed then
            ARK_RecalculateFinalSpeed(ply)
        end
    end

    ply:EmitSound("ambient/levels/citadel/citadel_ambient_loop1.wav", 75, 150, 0.5)

    -- LA MEMOIRE DE CETTE OASIS. Elle bat chaque seconde : sans registre, se
    -- tenir dedans rendrait litteralement inempoisonnable. Une nouvelle oasis
    -- apportera un registre neuf, et pourra purifier de nouveau.
    local purifie = {}

    timer.Create("AuraSoin_Heal_" .. ply:SteamID64(), 1, 0, function()
        if not IsValid(ply) or not ply:GetNWBool("Ark_AuraSoin_Active") then
            timer.Remove("AuraSoin_Heal_" .. ply:SteamID64())
            return
        end

        local liveStats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1)
        local healPercent = (liveStats and liveStats.heal_percent) or (stats.heal_percent or 3)
        local radius = (liveStats and liveStats.radius) or (stats.radius or 300)
        local pos = ply:GetPos()

        for _, target in ipairs(player.GetAll()) do
            if IsValid(target) and target:Alive() then
                local dist = target:GetPos():Distance(pos)
                if dist <= radius then
                    local maxHP = target:GetNWInt("Ark_MaxHP", target:GetMaxHealth())
                    local currentHP = (ARK_GetHP and ARK_GetHP(target)) or target:GetNWInt("Ark_HP", target:Health())
                    local healAmount = math.floor(maxHP * healPercent / 100)

                    if currentHP < maxHP and ARK_AddHP then
                        ARK_AddHP(target, healAmount, ply)
                    end

                    -- HORS DU TEST DE VIE, ET C'EST VOLONTAIRE. L'oasis a
                    -- vraiment atteint cet allie ; qu'il soit deja a pleine
                    -- vie ne rend pas le soin moins reussi.
                    if ARK_MEDICAL_PHARMA and ARK_MEDICAL_PHARMA.PurifierSoin then
                        ARK_MEDICAL_PHARMA.PurifierSoin(target, purifie)
                    end

                    if currentHP < maxHP then
                        if not target._NextAuraSoinFX or target._NextAuraSoinFX <= CurTime() then
                            if ARK_PlayHealSound then ARK_PlayHealSound(target, 78, nil, 0.85) end
                            target._NextAuraSoinFX = CurTime() + 1
                        end
                    end
                end
            end
        end
    end)

    local drainAmount = stats.chakra_drain or 10

    timer.Create("AuraSoin_Drain_" .. ply:SteamID64(), 1, 0, function()
        if not IsValid(ply) or not ply:GetNWBool("Ark_AuraSoin_Active") then
            timer.Remove("AuraSoin_Drain_" .. ply:SteamID64())
            return
        end

        local currentChakra = ARK_GetChakra(ply)

        if currentChakra < drainAmount then
            DeactivateAuraSoin(ply)
            return
        end

        if ARK_ConsumeChakraUpkeep then ARK_ConsumeChakraUpkeep(ply, drainAmount)
            else ARK_SetChakra(ply, currentChakra - drainAmount) end
    end)

    local maxDuration = tonumber(stats.duration) or 45
    timer.Create("AuraSoin_Duration_" .. ply:SteamID64(), maxDuration, 1, function()
        if IsValid(ply) and ply:GetNWBool("Ark_AuraSoin_Active") then
            DeactivateAuraSoin(ply)
        end
    end)

    if ARK_StartDuration then
        ARK_StartDuration(ply, JUTSU_ID, "Oasis du Désert", maxDuration, {60, 200, 120})
    end

    net.Start("Ark_AuraSoin_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(true)
    net.SendPVS(ply:GetPos())

end

hook.Add("PlayerDeath", "Ark_AuraSoin_Death_" .. JUTSU_ID, function(ply)
    if IsValid(ply) and ply:GetNWBool("Ark_AuraSoin_Active") then
        DeactivateAuraSoin(ply)
    end
end)

hook.Add("PlayerDisconnected", "Ark_AuraSoin_DC_" .. JUTSU_ID, function(ply)
    if IsValid(ply) and ply:GetNWBool("Ark_AuraSoin_Active") then
        DeactivateAuraSoin(ply)
    end
end)

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return end

    if ply:GetNWBool("Ark_AuraSoin_Active") then
        DeactivateAuraSoin(ply)
        return
    end

    if ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end

    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then
        return
    end

    -- LE COOLDOWN PART AU LANCEMENT, comme pour toute technique. Il ferme aussi
    -- la fenetre des mudras : un second appui pendant les 2 s de preparation
    -- relancait une preparation complete (chakra paye deux fois, aura lancee
    -- deux fois). L'aura allumee s'eteint toujours a la touche : le
    -- declenchement la laisse passer malgre le cooldown (sv_combat_menu.lua).
    ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)

    ply:SetNWBool("IsMudrasActive", true)
    local mudraDur = 1.5

    if ARK_ANIM and ARK_ANIM.Play then
        mudraDur = ARK_ANIM:Play(ply, "ark_jutsus_mudras") or 1.5
    end

    ply:EmitSound("ark_sound/ark_fast_mudras.wav", 75, 100, 1)
    ply.Ark_AnimLocked = CurTime() + mudraDur

    timer.Simple(mudraDur, function()
        if not IsValid(ply) then return end
        ply:SetNWBool("IsMudrasActive", false)
        -- mort pendant les mudras : l'aura ne s'allume pas sur le respawn
        if not ply:Alive() then return end
        if ARK_MudrasCoupees and ARK_MudrasCoupees(ply) then return end

        local castDur = 1
        if ARK_ANIM and ARK_ANIM.Play then
            castDur = ARK_ANIM:Play(ply, "ark_aura_soin") or 1
        end

        ply.Ark_AnimLocked = CurTime() + castDur

        timer.Simple(castDur * 0.5, function()
            if not IsValid(ply) or not ply:Alive() then return end
            ActivateAuraSoin(ply, stats)
        end)
    end)
end

if SERVER then return end

net.Receive("Ark_AuraSoin_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()

    if not IsValid(ply) then return end

    if enable then

        ParticleEffectAttach("arkaia_marcha_health1_2", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

        ParticleEffectAttach("arkaia_heal_02_2", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

        local lhID = ply:LookupAttachment("anim_attachment_LH")
        if lhID and lhID > 0 then
            ParticleEffectAttach("arkaia_heal_hand_start_2", PATTACH_POINT_FOLLOW, ply, lhID)
        end

        local rhID = ply:LookupAttachment("anim_attachment_RH")
        if rhID and rhID > 0 then
            ParticleEffectAttach("arkaia_heal_hand_start_2", PATTACH_POINT_FOLLOW, ply, rhID)
        end

        ply:EmitSound("ambient/levels/citadel/citadel_ambient_loop1.wav", 75, 150, 0.5)

        if ply == LocalPlayer() then
            local flash = vgui.Create("DPanel")
            flash:SetSize(ScrW(), ScrH())
            flash:SetPos(0, 0)
            flash.StartTime = CurTime()
            flash.Paint = function(self, w, h)
                local alpha = math.max(0, 150 - (CurTime() - self.StartTime) * 300)
                draw.RoundedBox(0, 0, 0, w, h, Color(60, 200, 120, alpha))
            end
            timer.Simple(0.5, function()
                if IsValid(flash) then flash:Remove() end
            end)
        end

    else

        ply:StopParticles()
        ply:EmitSound("items/medshotno1.wav", 70, 100, 0.5)
    end
end)


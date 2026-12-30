-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_multiclonage.lua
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

local JUTSU_ID = "sub_multiclonage"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

if SERVER then

    util.AddNetworkString("Ark_MultiClonage_Return")

    -- Menotte, agrippe ou porte sur le dos (17/12/2026) : le clone ne sert pas a s'evader. Pas de rappel, et a la fin de la
    -- technique le lanceur reste ou il est. Meme regle que les autres techniques de deplacement (Hiraishin, lien d'ame).
    local function Tenu(ply)
        return ply:GetNWBool("Ark_Cuffed", false) or IsValid(ply:GetParent())
            or (ply.IsCarried ~= nil and ply:IsCarried()) or false
    end

    ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
        if not IsValid(ply) then return end
        if not ply:OnGround() then return end

        if ply.Ark_MultiClonage_Active then
            return
        end

        local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
        local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
        if not stats then return end

        if ARK_IsOnCooldown(ply, JUTSU_ID) then
            return
        end

        if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then
            return
        end

        ply:EmitSound("ark_sound/ark_fast_mudras.wav", 75, 100)

        local dur = 0.5
        if ARK_ANIM then
            dur = ARK_ANIM:Play(ply, "ark_multiclonage") or 0.8
        end

        ply.Ark_AnimLocked = CurTime() + dur

        timer.Simple(dur, function()
            if not IsValid(ply) or not ply:Alive() then return end
            if ply.Ark_MultiClonage_Active then return end

            local vecPos = ply:GetPos()
            local angAngles = ply:GetAngles()

            ParticleEffectAttach("arkaia_smoke_ayatsuri_4", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

            ply:EmitSound("slayn/arkaia/arkaia_bakuton/invocation_bigbird.wav", 75, 100)

            ply:SetNoDraw(true)

            local sHookId = "Ark_MultiClonage:" .. ply:EntIndex()
            local eFakePlayer = nil
            local bCountdownActive = false
            local sCountdownTimer = nil

            local savedMaxHP = ply:GetMaxHealth()
            local savedHP = ply:Health()
            local savedArkHP = ply:GetNWInt("Ark_HP", savedHP)
            local savedArkMaxHP = ply:GetNWInt("Ark_MaxHP", savedMaxHP)
            local savedRuntimeHP = ply.Ark_Runtime and ply.Ark_Runtime.HP or nil
            local savedChakra = ARK_GetChakra and ARK_GetChakra(ply) or ply:GetNWInt("Ark_Chakra", 0)
            ply.Ark_MultiClonage_Active = true
            -- les PV du personnage, pour qui les lit pendant le clone (la rage
            -- du combattant, sv_class_passives)
            ply.Ark_MultiClonage_ArkHP, ply.Ark_MultiClonage_ArkMaxHP = savedArkHP, savedArkMaxHP

            local bResetCalled = false
            local function fnReset()
                if bResetCalled then return end
                bResetCalled = true
                ply.Ark_MultiClonage_Active = false
                ply.Ark_MultiClonage_Reset = nil

                hook.Remove("ARK_PreDamageAbsorb", sHookId .. "_predmg")
                hook.Remove("EntityTakeDamage", sHookId)
                hook.Remove("EntityTakeDamage", sHookId .. "_clone")
                hook.Remove("Think", sHookId)
                hook.Remove("PlayerDeath", sHookId)
                hook.Remove("PlayerSpawn", "Ark_MultiClonage_Respawn:" .. ply:EntIndex())

                timer.Remove("Ark_MultiClonage_Duration_" .. ply:EntIndex())

                if sCountdownTimer then
                    timer.Remove(sCountdownTimer)
                    sCountdownTimer = nil
                end

                if IsValid(ply) then
                    ARK_StopDuration(ply, "multiclonage_hors_portee")
                    ARK_StopDuration(ply, JUTSU_ID)
                    ply:SetNWFloat("Ark_MC_DistRatio", -1)
                end

                if IsValid(ply) then
                    if IsValid(eFakePlayer) and not Tenu(ply) then
                        ply:SetPos(eFakePlayer:GetPos() + Vector(0, 0, 10))
                    end

                    local oldMax = savedMaxHP or ply:GetMaxHealth()
                    local oldHP = savedHP or ply:Health()
                    oldHP = math.min(oldHP, oldMax)
                    ply:SetMaxHealth(oldMax)
                    ply:SetHealth(oldHP)

                    local _hp_v = savedArkHP or oldHP if ply:GetNWInt("Ark_HP") ~= _hp_v then ply:SetNWInt("Ark_HP", _hp_v) end
                    ply:SetNWInt("Ark_MaxHP", savedArkMaxHP or oldMax)
                    if ply.Ark_Runtime and savedRuntimeHP then
                        ply.Ark_Runtime.HP = savedRuntimeHP
                    end

                    if ARK_SetChakra then
                        ARK_SetChakra(ply, savedChakra)
                    else
                        ply:SetNWInt("Ark_Chakra", savedChakra)
                    end

                    ply:EmitSound("slayn/arkaia/arkaia_bakuton/invocation_bigbird.wav", 75, 100)
                    ParticleEffectAttach("arkaia_smoke_ayatsuri_4", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

                end

                if IsValid(eFakePlayer) then
                    SafeRemoveEntity(eFakePlayer)
                end

                if IsValid(ply) then
                    ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)
                end
            end

            timer.Simple(0.5, function()
                if not IsValid(ply) or not ply:Alive() then
                    ply.Ark_MultiClonage_Active = false
                    return
                end

                eFakePlayer = ents.Create("ent_ark_multiclonage_clone")
                if not IsValid(eFakePlayer) then
                    ply:SetNoDraw(false)
                    ply.Ark_MultiClonage_Active = false
                    return
                end

                eFakePlayer:SetPos(vecPos + Vector(0, 0, 10))
                eFakePlayer:SetAngles(angAngles)
                eFakePlayer:Spawn()
                eFakePlayer:Setup(ply)

                ply:SetNoDraw(false)

                local cloneHP = stats.clone_hp or 300
                local cloneChakra = 1000
                ply:SetMaxHealth(cloneHP)
                ply:SetHealth(cloneHP)
                local _hp_v = cloneHP if ply:GetNWInt("Ark_HP") ~= _hp_v then ply:SetNWInt("Ark_HP", _hp_v) end
                ply:SetNWInt("Ark_MaxHP", cloneHP)
                if ply.Ark_Runtime then
                    ply.Ark_Runtime.HP = cloneHP
                end
                if ARK_SetChakra then
                    ARK_SetChakra(ply, cloneChakra)
                else
                    ply:SetNWInt("Ark_Chakra", cloneChakra)
                end

                ply:SetNWFloat("Ark_MC_DistRatio", 1)

                eFakePlayer.CloneHPRemaining = cloneHP

                hook.Add("EntityTakeDamage", sHookId .. "_clone", function(victim, dmgInfo)
                    if victim ~= eFakePlayer then return end
                    local dmg = dmgInfo:GetDamage()
                    if dmg <= 0 then return end

                    eFakePlayer.CloneHPRemaining = (eFakePlayer.CloneHPRemaining or cloneHP) - dmg

                    local newHP = math.max(0, math.floor(eFakePlayer.CloneHPRemaining))
                    ply:SetHealth(math.max(1, newHP))
                    if ply:GetNWInt("Ark_HP") ~= newHP then ply:SetNWInt("Ark_HP", newHP) end
                    if ply.Ark_Runtime then ply.Ark_Runtime.HP = newHP end

                    dmgInfo:SetDamage(0)

                    if eFakePlayer.CloneHPRemaining <= 0 then
                        hook.Remove("EntityTakeDamage", sHookId .. "_clone")
                        fnReset()
                    end
                    return true
                end)

                hook.Add("ARK_PreDamageAbsorb", sHookId .. "_predmg", function(victim, amount, attacker, dmgInfo)
                    if victim ~= ply then return end
                    if amount and amount > 0 then

                        eFakePlayer.CloneHPRemaining = (eFakePlayer.CloneHPRemaining or cloneHP) - amount

                        local newHP = math.max(0, math.floor(eFakePlayer.CloneHPRemaining))
                        ply:SetHealth(math.max(1, newHP))
                        if ply:GetNWInt("Ark_HP") ~= newHP then ply:SetNWInt("Ark_HP", newHP) end
                        if ply.Ark_Runtime then ply.Ark_Runtime.HP = newHP end

                        if eFakePlayer.CloneHPRemaining <= 0 then
                            timer.Simple(0, fnReset)
                        end

                        -- Ce hook REDIRIGE les degats vers la reserve des
                        -- clones, il ne les annule pas : les PV du joueur sont
                        -- recales juste au-dessus. Mais son `return true` fait
                        -- sortir CombatDamage:Apply avant ARK_OnPlayerDamaged,
                        -- si bien que tout ce qui reagit aux degats subis etait
                        -- muet pendant le multiclonage — le vol d'apparence ne
                        -- se brisait plus quand on frappait le lanceur, et le
                        -- suivi d'agresseur pour la reanimation ne voyait rien.
                        -- On previent donc nous-memes.
                        -- Sauf pendant un tick de DoT : ce hook porte les
                        -- effets "a chaque coup porte" (vols de vie, drains,
                        -- procs), qu'une brulure ne doit pas armer.
                        if not (ARK_IsDoTTick and ARK_IsDoTTick()) then
                            hook.Run("ARK_OnPlayerDamaged", ply, amount, attacker)
                        end
                    end
                    return true
                end)

                hook.Add("EntityTakeDamage", sHookId, function(victim, dmgInfo)
                    if victim ~= ply then return end
                    if dmgInfo:GetDamageCustom() == 777 then return end
                    local dmg = dmgInfo:GetDamage()
                    if dmg > 0 then
                        eFakePlayer.CloneHPRemaining = (eFakePlayer.CloneHPRemaining or cloneHP) - dmg
                        local newHP = math.max(0, math.floor(eFakePlayer.CloneHPRemaining))
                        ply:SetHealth(math.max(1, newHP))
                        if ply:GetNWInt("Ark_HP") ~= newHP then ply:SetNWInt("Ark_HP", newHP) end
                        if ply.Ark_Runtime then ply.Ark_Runtime.HP = newHP end
                        if eFakePlayer.CloneHPRemaining <= 0 then
                            timer.Simple(0.01, fnReset)
                        end
                    end
                    dmgInfo:SetDamage(0)
                    return true
                end)

                -- rappel au clone via la touche rebindable (menu des binds),
                -- déclenché par le net Ark_MultiClonage_Return
                ply.Ark_MultiClonage_Reset = fnReset

                hook.Add("PlayerDeath", sHookId, function(victim)
                    if victim ~= ply then return end

                    local respawnPos = IsValid(eFakePlayer) and (eFakePlayer:GetPos() + Vector(0, 0, 10)) or vecPos
                    local _savedHP = savedHP
                    local _savedMaxHP = savedMaxHP
                    local _savedArkHP = savedArkHP
                    local _savedArkMaxHP = savedArkMaxHP
                    local _savedRuntimeHP = savedRuntimeHP
                    local _savedChakra = savedChakra

                    fnReset()

                    local spawnHookId = "Ark_MultiClonage_Respawn:" .. ply:EntIndex()
                    hook.Add("PlayerSpawn", spawnHookId, function(spawned)
                        if spawned ~= ply then return end
                        hook.Remove("PlayerSpawn", spawnHookId)

                        timer.Simple(0, function()
                            if not IsValid(ply) then return end
                            ply:SetPos(respawnPos)
                            ply:SetMaxHealth(_savedMaxHP)
                            ply:SetHealth(_savedHP)
                            local _hp_v = _savedArkHP or _savedHP if ply:GetNWInt("Ark_HP") ~= _hp_v then ply:SetNWInt("Ark_HP", _hp_v) end
                            ply:SetNWInt("Ark_MaxHP", _savedArkMaxHP or _savedMaxHP)
                            if ply.Ark_Runtime and _savedRuntimeHP then
                                ply.Ark_Runtime.HP = _savedRuntimeHP
                            end
                            if ARK_SetChakra then
                                ARK_SetChakra(ply, _savedChakra)
                            else
                                ply:SetNWInt("Ark_Chakra", _savedChakra)
                            end
                        end)
                    end)

                    timer.Simple(0, function()
                        if not IsValid(ply) then return end
                        ply:Spawn()
                    end)
                end)

                local range = stats.range or 6000
                local sRangeBarId = "multiclonage_hors_portee"
                if range > 0 then
                    local nextUpdate = 0
                    local lastRatioStep = -1
                    hook.Add("Think", sHookId, function()
                        if not IsValid(ply) or not IsValid(eFakePlayer) then
                            fnReset()
                            return
                        end

                        local now = CurTime()
                        if now < nextUpdate then return end
                        nextUpdate = now + 0.25

                        local dist = ply:GetPos():Distance(eFakePlayer:GetPos())

                        local ratio = math.Clamp(1 - (dist / range), 0, 1)

                        local ratioStep = math.floor(ratio * 20) / 20
                        if ratioStep ~= lastRatioStep then
                            lastRatioStep = ratioStep
                            ply:SetNWFloat("Ark_MC_DistRatio", ratio)
                        end

                        if dist > range then
                            if not bCountdownActive then
                                bCountdownActive = true
                                sCountdownTimer = "Ark_MultiClonage_Range_" .. ply:EntIndex()

                                ARK_StartDuration(ply, sRangeBarId, "Hors portee !", 5, {255, 50, 50})
                                timer.Create(sCountdownTimer, 5, 1, function()
                                    fnReset()
                                end)
                            end
                        else
                            if bCountdownActive then
                                bCountdownActive = false

                                ARK_StopDuration(ply, sRangeBarId)
                                if sCountdownTimer then
                                    timer.Remove(sCountdownTimer)
                                    sCountdownTimer = nil
                                end
                            end
                        end
                    end)
                end

                local duration = stats.duration or 20
                timer.Create("Ark_MultiClonage_Duration_" .. ply:EntIndex(), duration, 1, function()
                    fnReset()
                end)

                ARK_StartDuration(ply, JUTSU_ID, "Multi-Clonage", duration, {50, 150, 255})

            end)
        end)
    end

    hook.Add("PlayerDisconnected", "Ark_MultiClonage_Cleanup", function(ply)
        if ply.Ark_MultiClonage_Active then
            local sHookId = "Ark_MultiClonage:" .. ply:EntIndex()
            hook.Remove("ARK_PreDamageAbsorb", sHookId .. "_predmg")
            hook.Remove("EntityTakeDamage", sHookId)
            hook.Remove("EntityTakeDamage", sHookId .. "_clone")
            hook.Remove("Think", sHookId)
            hook.Remove("PlayerDeath", sHookId)
            hook.Remove("PlayerSpawn", "Ark_MultiClonage_Respawn:" .. ply:EntIndex())
            timer.Remove("Ark_MultiClonage_Duration_" .. ply:EntIndex())
            ply:SetNWFloat("Ark_MC_DistRatio", -1)
            ply.Ark_MultiClonage_Reset = nil
        end
    end)

    local SafeNetReceive = ARK_SafeNetReceive or include("ark_core/net/sv_safe_receive.lua")

    SafeNetReceive("Ark_MultiClonage_Return", function(_, ply)
        if not IsValid(ply) or not ply:Alive() then return end
        if not ply.Ark_MultiClonage_Active or not ply.Ark_MultiClonage_Reset then return end
        if Tenu(ply) then return end

        local now = CurTime()
        if (ply.Ark_MC_ReturnCD or 0) > now then return end
        ply.Ark_MC_ReturnCD = now + 0.3

        -- si le joueur vise un élément utilisable (porte, joueur...), la touche
        -- sert probablement à interagir, pas à rappeler le clone
        local tr = ply:GetEyeTrace()
        if IsValid(tr.Entity) and tr.Entity:GetClass() ~= "ent_ark_multiclonage_clone" then
            local cls = tr.Entity:GetClass()
            if tr.Entity:IsPlayer() or tr.Entity.Use or cls:find("door") or cls:find("func_") then
                return
            end
        end

        ply.Ark_MultiClonage_Reset()
    end)
end

if CLIENT then

    local matBehind = Material("ark_hud/ark_cd_behind.png", "noclamp smooth")
    local matTop    = Material("ark_hud/ark_cd_top.png", "noclamp smooth")

    local IMG_W = 484
    local IMG_H = 38

    surface.CreateFont("ARK_MC_Dist_Name", {
        font = "Acme",
        size = 22,
        weight = 500,
        antialias = true,
    })

    surface.CreateFont("ARK_MC_Dist_Pct", {
        font = "Acme",
        size = 20,
        weight = 500,
        antialias = true,
    })

    hook.Add("HUDPaint", "ARK_MultiClonage_DistanceBar", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local ratio = ply:GetNWFloat("Ark_MC_DistRatio", -1)
        if ratio < 0 then return end

        local scaleX = ScrW() / 1920
        local scaleY = ScrH() / 1080

        local barW = IMG_W * scaleX
        local barH = IMG_H * scaleY

        local x = (ScrW() - barW) / 2
        local y = ScrH() - 290 * scaleY

        local r, g, b
        if ratio > 0.5 then
            r = math.floor(Lerp((1 - ratio) * 2, 50, 255))
            g = 200
            b = 50
        else
            r = 255
            g = math.floor(Lerp(ratio * 2, 50, 200))
            b = 50
        end

        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matBehind)
        surface.DrawTexturedRect(x, y, barW, barH)

        local fillW = barW * ratio
        if fillW > 0 then
            surface.SetDrawColor(r, g, b, 255)
            surface.SetMaterial(matTop)
            surface.DrawTexturedRectUV(x, y, fillW, barH, 0, 0, ratio, 1)
        end

        local shadow = Color(0, 0, 0, 200)
        local white = Color(255, 255, 255, 255)

        draw.SimpleText("Distance", "ARK_MC_Dist_Name",
            x + 12 * scaleX + 1, y + barH / 2 + 1,
            shadow, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Distance", "ARK_MC_Dist_Name",
            x + 12 * scaleX, y + barH / 2,
            white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local pct = math.floor(ratio * 100) .. "%"
        draw.SimpleText(pct, "ARK_MC_Dist_Pct",
            x + barW - 12 * scaleX + 1, y + barH / 2 + 1,
            shadow, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText(pct, "ARK_MC_Dist_Pct",
            x + barW - 12 * scaleX, y + barH / 2,
            white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end)
end


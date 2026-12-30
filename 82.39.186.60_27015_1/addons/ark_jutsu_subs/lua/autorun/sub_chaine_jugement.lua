-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_chaine_jugement.lua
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
    util.AddNetworkString("Ark_ChaineChakra_Launch")
    util.AddNetworkString("Ark_ChaineChakra_Pull")
    util.AddNetworkString("Ark_ChaineChakra_End")
end

local JUTSU_ID = "sub_chaine_jugement"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

if not SERVER then

    -- arkaia/slayn/767/beam_chain n'a jamais existe dans le contenu : la chaine
    -- s'affichait en damier rose et noir. Le maillon blanc de l'item 2 (fond
    -- transparent) se repete le long du rayon : un maillon tous les MAILLON u.
    local matChain = CreateMaterial("ark_chaine_chakra_beam", "UnlitGeneric", {
        ["$basetexture"] = "slayn/arkaia/arkaia_effects_workshop/unusual_chain",
        ["$nocull"] = "1",
        ["$translucent"] = "1",
        ["$vertexcolor"] = "1",
        ["$vertexalpha"] = "1",
    })

    local LARGEUR, MAILLON = 6, 6   -- unites : largeur du rayon, longueur d'un maillon

    local ActiveChains = {}

    net.Receive("Ark_ChaineChakra_Launch", function()
        local ply = net.ReadEntity()
        local target = net.ReadEntity()
        local hitPos = net.ReadVector()
        local hasTarget = net.ReadBool()

        if not IsValid(ply) then return end

        ActiveChains[ply] = {
            target = hasTarget and target or nil,
            hitPos = hitPos,
            startTime = CurTime(),
            endTime = CurTime() + (hasTarget and 0.6 or 0.8),
            phase = hasTarget and "extend" or "miss",
            hasTarget = hasTarget,
        }

        ply:EmitSound("slayn/arkaia/arkaia_x/chain_start.wav", 80, 100, 0.8)

        if ply == LocalPlayer() then
            util.ScreenShake(ply:GetPos(), 5, 5, 0.3, 200)
        end
    end)

    net.Receive("Ark_ChaineChakra_Pull", function()
        local ply = net.ReadEntity()
        local target = net.ReadEntity()

        if not IsValid(ply) or not IsValid(target) then return end

        if ActiveChains[ply] then
            ActiveChains[ply].phase = "pull"
            ActiveChains[ply].endTime = CurTime() + 10
        end

        ply:EmitSound("slayn/arkaia/arkaia_x/chain_attack.wav", 80, 100, 0.6)
    end)

    net.Receive("Ark_ChaineChakra_End", function()
        local ply = net.ReadEntity()
        if not IsValid(ply) then return end

        ActiveChains[ply] = nil
    end)

    local CULL_DIST_SQR = 3500 * 3500
    local WHITE = Color(255, 255, 255, 255)

    hook.Add("PostDrawOpaqueRenderables", "Ark_ChaineChakra_Beams", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        local lpPos = lp:GetPos()

        local now = CurTime()
        local scrollRate = now * -3

        for ply, data in pairs(ActiveChains) do
            if not IsValid(ply) then
                ActiveChains[ply] = nil
                continue
            end

            if now > data.endTime then
                ActiveChains[ply] = nil
                continue
            end

            if ply:GetPos():DistToSqr(lpPos) > CULL_DIST_SQR then continue end

            if not data.boneL then
                data.boneL = ply:LookupBone("ValveBiped.Bip01_L_Hand")
                data.boneR = ply:LookupBone("ValveBiped.Bip01_R_Hand")
            end
            if not data.boneL or not data.boneR then continue end

            local matL = ply:GetBoneMatrix(data.boneL)
            local matR = ply:GetBoneMatrix(data.boneR)
            if not matL or not matR then continue end

            local posL = matL:GetTranslation()
            local posR = matR:GetTranslation()

            local targetPos
            if data.hasTarget and IsValid(data.target) then
                targetPos = data.target:GetPos() + Vector(0, 0, 40)
            else
                targetPos = data.hitPos
            end

            local frac = 1
            if data.phase == "extend" or data.phase == "miss" then
                frac = math.Clamp((now - data.startTime) / 0.3, 0, 1)
            end

            local endL = LerpVector(frac, posL, targetPos)
            local endR = LerpVector(frac, posR, targetPos)

            -- le defilement decale le debut ET la fin : ajoute a la fin seule, il
            -- comprimait la texture un peu plus a chaque seconde de serveur
            render.SetMaterial(matChain)
            render.DrawBeam(posL, endL, LARGEUR, scrollRate, scrollRate + endL:Distance(posL) / MAILLON, WHITE)
            render.DrawBeam(posR, endR, LARGEUR, scrollRate, scrollRate + endR:Distance(posR) / MAILLON, WHITE)
        end
    end)

    return
end

local function FreeCaster(ply)
    if not IsValid(ply) then return end
    ply._ChaineChakraActive = false
    ply.Ark_CombatFrozen = false
    ply:Freeze(false)
    timer.Remove("Ark_ChaineChakra_AnimLoop_" .. ply:EntIndex())

    net.Start("Ark_ChaineChakra_End")
    net.WriteEntity(ply)
    net.SendPVS(ply:GetPos())
end

local function FreeVictim(victim)
    if not IsValid(victim) then return end
    victim._ChaineChakraPulled = false
    victim.Ark_CombatFrozen = false
    victim:Freeze(false)
end

local function ApplyChaineJugementNoChakraRegen(victim, duration)
    if not IsValid(victim) or not victim:IsPlayer() then return end
    duration = tonumber(duration) or 10

    victim.Ark_ChaineJugement_NoRegenUntil = CurTime() + duration

    if victim.Ark_ChakraCharging or victim:GetNWBool("IsChargingChakra", false) then
        victim.Ark_ChakraCharging = false
        victim:SetNWBool("IsChargingChakra", false)
        if ARK_StopChakraRechargeVisuals then
            ARK_StopChakraRechargeVisuals(victim)
        end
        victim.Ark_CombatFrozen = false
    end

    local timerName = "Ark_ChaineJugement_NoRegen_" .. victim:EntIndex()
    timer.Create(timerName, duration, 1, function()
        if not IsValid(victim) then return end
        if (victim.Ark_ChaineJugement_NoRegenUntil or 0) > CurTime() then return end
        victim.Ark_ChaineJugement_NoRegenUntil = nil
    end)
end

local function StartChaineJugementLeechBuff(ply, duration, lifestealPct, chakraStealPct)
    if not IsValid(ply) then return end

    duration = tonumber(duration) or 10
    lifestealPct = tonumber(lifestealPct) or 0.10
    chakraStealPct = tonumber(chakraStealPct) or 0.10
    local damageBonusPct = 0.10

    ply.Ark_ChaineJugementLeechEnd = CurTime() + duration
    ply:SetNWFloat("Ark_ChaineJugementLeechEnd", ply.Ark_ChaineJugementLeechEnd)

    -- Barre de duree : le lanceur porte un vol de vie et de chakra. Ca n'existait
    -- que dans la NWFloat ci-dessus, que rien n'affiche.
    if ARK_StartDuration then
        ARK_StartDuration(ply, JUTSU_ID, "Vol de vie", duration, Color(200, 40, 60))
    end

    if ARK_InitDamageLayers then
        ARK_InitDamageLayers(ply)
    end
    ply.Ark_Runtime = ply.Ark_Runtime or {}
    ply.Ark_Runtime.DamageLayers = ply.Ark_Runtime.DamageLayers or { physical = {}, jutsu = {} }
    ply.Ark_Runtime.DamageLayers.physical = ply.Ark_Runtime.DamageLayers.physical or {}
    ply.Ark_Runtime.DamageLayers.jutsu = ply.Ark_Runtime.DamageLayers.jutsu or {}
    ply.Ark_Runtime.DamageLayers.physical["chaine_jugement_buff"] = damageBonusPct
    ply.Ark_Runtime.DamageLayers.jutsu["chaine_jugement_buff"] = damageBonusPct

    local hookId = "Ark_ChaineJugement_Leech_" .. ply:SteamID64()
    hook.Remove("ARK_OnPlayerDamaged", hookId)
    hook.Add("ARK_OnPlayerDamaged", hookId, function(target, damage, attacker)
        if attacker ~= ply then return end
        if not IsValid(ply) or not ply:Alive() then
            hook.Remove("ARK_OnPlayerDamaged", hookId)
            return
        end
        if not ply.Ark_ChaineJugementLeechEnd or CurTime() > ply.Ark_ChaineJugementLeechEnd then
            hook.Remove("ARK_OnPlayerDamaged", hookId)
            return
        end
        if not IsValid(target) or target == ply then return end
        if not isnumber(damage) or damage <= 0 then return end

        local heal = math.floor(damage * lifestealPct)
        if heal > 0 and ARK_AddHP then
            ARK_AddHP(ply, heal)
        end

        local steal = math.floor(damage * chakraStealPct)
        if steal > 0 and ARK_TryStealChakra and target:IsPlayer() then
            ARK_TryStealChakra(ply, target, steal)   -- 19/12 : point commun, le lanceur ne gagne que la perte reelle
        elseif steal > 0 and ARK_GetChakra and ARK_AddChakra and target:IsPlayer() then
            local targetCur = ARK_GetChakra(target) or 0
            local take = math.min(steal, math.max(0, targetCur))
            if take > 0 then
                ARK_AddChakra(target, -take)
                ARK_AddChakra(ply, take)
            end
        end
    end)

    timer.Create("Ark_ChaineJugement_LeechBuff_" .. ply:EntIndex(), duration, 1, function()
        if not IsValid(ply) then return end
        hook.Remove("ARK_OnPlayerDamaged", hookId)
        if ply.Ark_Runtime and ply.Ark_Runtime.DamageLayers then
            if ply.Ark_Runtime.DamageLayers.physical then
                ply.Ark_Runtime.DamageLayers.physical["chaine_jugement_buff"] = nil
            end
            if ply.Ark_Runtime.DamageLayers.jutsu then
                ply.Ark_Runtime.DamageLayers.jutsu["chaine_jugement_buff"] = nil
            end
        end
        ply.Ark_ChaineJugementLeechEnd = nil
        ply:SetNWFloat("Ark_ChaineJugementLeechEnd", 0)
        if ARK_StopDuration then ARK_StopDuration(ply, JUTSU_ID) end
    end)
end

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end

    local lvl   = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return end

    if ply._ChaineChakraActive then return end

    if ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end

    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then return end

    ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)

    StartChaineJugementLeechBuff(ply, 10, 0.10, 0.10)

    ply._ChaineChakraActive = true

    local animDur = 1.0
    if ARK_ANIM and ARK_ANIM.PlayOverride then
        animDur = ARK_ANIM:PlayOverride(ply, "ark_chaine_chakra_attract") or 1.0
    end

    ply:EmitSound("slayn/arkaia/arkaia_x/chain_start.wav", 80, 100, 1)

    local castDelay = math.max(animDur * 0.3, 0.2)
    timer.Simple(castDelay, function()
        if not IsValid(ply) or not ply:Alive() then
            ply._ChaineChakraActive = false
            return
        end

        local chainRange = stats.chain_range or 500
        local chainDamage = stats.chain_damage or 80
        local stunDuration = stats.stun_duration or 3

        local startPos = ply:GetShootPos()
        local endPos = startPos + ply:GetAimVector() * chainRange

        local trHit = util.TraceHull({
            start = startPos,
            endpos = endPos,
            filter = ply,
            mins = Vector(-20, -20, -20),
            maxs = Vector(20, 20, 20),
        })

        local victim = nil
        -- Joueur ou mannequin d'entrainement.
        if trHit.Hit and ARK_EstCibleCombat(trHit.Entity) and trHit.Entity:Alive() then
            victim = trHit.Entity
        end

        if not IsValid(victim) then
            local bestDot = 0.85
            local forward = ply:GetAimVector()
            for _, v in ipairs(ARK_CiblesCombat()) do
                if v ~= ply and v:Alive() and not v:GetNWBool("Ark_KamuiActive", false) then
                    local d = ply:GetPos():DistToSqr(v:GetPos())
                    if d < (chainRange * chainRange) then
                        local dir = (v:GetPos() - ply:GetPos()):GetNormalized()
                        local dot = forward:Dot(dir)
                        if dot > bestDot then
                            -- LE CONE NE TRAVERSE PLUS LES MURS : sans trace, la
                            -- chaine attrapait une cible dans la piece voisine
                            -- puis la tirait a travers la cloison.
                            local vue = util.TraceLine({
                                start = startPos, endpos = v:WorldSpaceCenter(),
                                filter = { ply, v }, mask = MASK_SOLID_BRUSHONLY,
                            })
                            if not vue.Hit then
                                bestDot = dot
                                victim = v
                            end
                        end
                    end
                end
            end
        end

        -- LA SAISIE EST UN CONTROLE POSE A LA MAIN (Freeze puis SetPos), hors
        -- ARK_CC : elle demande elle-meme la permission. Staff en moderation,
        -- autre dimension, anti-CC ou immunite absolue : la chaine manque.
        if IsValid(victim) and ((ARK_HyugaHorsDeVue and ARK_HyugaHorsDeVue(victim))
            or (ARK_IsCCImmune and ARK_IsCCImmune(victim))
            -- 19/12 : son camp (escouade, lien, joueur interdit) n'est jamais saisi
            or (ARK_AlliesProteges and ARK_AlliesProteges(ply, victim))) then
            victim = nil
        end

        local hitPos = trHit.HitPos or endPos

        net.Start("Ark_ChaineChakra_Launch")
        net.WriteEntity(ply)
        net.WriteEntity(victim or ply)
        net.WriteVector(IsValid(victim) and victim:GetPos() + Vector(0, 0, 40) or hitPos)
        net.WriteBool(IsValid(victim))
        net.SendPVS(ply:GetPos())

        if not IsValid(victim) then

            timer.Simple(animDur * 0.5, function()
                FreeCaster(ply)
            end)
            return
        end

        -- Mannequin d'entrainement : la chaine le frappe et l'etourdit (Ark_Stun
        -- du mannequin -> ARK_CC), sans le tirer : la traction deplace la
        -- victime, et un mannequin garde sa place et sa piste.
        if not victim:IsPlayer() then
            victim:EmitSound("slayn/arkaia/arkaia_x/chain_hit.wav", 80, 100, 0.6)
            if CombatDamage and CombatDamage.ApplyPhysical then
                CombatDamage:ApplyPhysical(ply, victim, chainDamage)
            end
            if victim.Ark_Stun then victim:Ark_Stun(stunDuration, ply) end
            timer.Simple(animDur * 0.5, function()
                FreeCaster(ply)
            end)
            return
        end

        ply:Freeze(true)
        ply.Ark_CombatFrozen = true
        victim:Freeze(true)
        victim._ChaineChakraPulled = true
        victim.Ark_CombatFrozen = true

        victim:EmitSound("slayn/arkaia/arkaia_x/chain_hit.wav", 80, 100, 0.6)

        if CombatDamage and CombatDamage.ApplyPhysical then
            CombatDamage:ApplyPhysical(ply, victim, chainDamage)
        else
            victim:TakeDamage(chainDamage, ply)
        end

        ApplyChaineJugementNoChakraRegen(victim, 10)

        if ARK_ANIM and ARK_ANIM.PlayOverride then
            ARK_ANIM:PlayOverride(victim, "ark_chaine_chakra_victim_start")
        end

        local eidx = ply:EntIndex()
        timer.Create("Ark_ChaineChakra_AnimLoop_" .. eidx, animDur * 0.9, 0, function()
            if not IsValid(ply) or not ply._ChaineChakraActive then
                timer.Remove("Ark_ChaineChakra_AnimLoop_" .. eidx)
                return
            end
            if ARK_ANIM and ARK_ANIM.PlayOverride then
                ARK_ANIM:PlayOverride(ply, "ark_chaine_chakra_attract")
            end
        end)

        net.Start("Ark_ChaineChakra_Pull")
        net.WriteEntity(ply)
        net.WriteEntity(victim)
        net.SendPVS(ply:GetPos())

        timer.Simple(0.3, function()
            if IsValid(victim) and victim._ChaineChakraPulled then
                if ARK_ANIM and ARK_ANIM.PlayOverride then
                    ARK_ANIM:PlayOverride(victim, "ark_chaine_chakra_victim_loop")
                end
            end
        end)

        local pullTimerName = "Ark_ChaineChakra_Pull_" .. eidx
        local pullStartTime = CurTime()

        local function FinTraction()
            timer.Remove(pullTimerName)

            if ARK_ANIM and ARK_ANIM.PlayOverride then
                ARK_ANIM:PlayOverride(victim, "ark_chaine_chakra_victim_end")
            end

            victim:EmitSound("slayn/arkaia/arkaia_ab_battle/landingse_heavy.wav", 80, 100)
            util.ScreenShake(victim:GetPos(), 8, 8, 0.5, 300)

            FreeCaster(ply)

            victim:Freeze(false)
            victim._ChaineChakraPulled = false
            victim.Ark_CombatFrozen = false

            if victim.Ark_Stun then
                victim:Ark_Stun(stunDuration, ply)
            end
        end

        -- Gabarit de la traction : celui d'un joueur, souleve d'une hauteur de
        -- marche pour glisser sur le sol sans s'y accrocher.
        local PULL_LIFT = Vector(0, 0, 18)
        local PULL_MINS = Vector(-16, -16, 0)
        local PULL_MAXS = Vector(16, 16, 54)

        local PULL_INTERVAL = 0.05
        -- 08/12 : DUREE DE LA TRACTION (panel, pull_duration). 0 = traction rapide d'origine (1200 u/s qui
        -- accelere, ~0,5 s a portee max) ; > 0 = la victime arrive aupres du lanceur en ce nombre de secondes.
        local pullDuree = math.Clamp(tonumber(stats.pull_duration) or 0, 0, 4)
        timer.Create(pullTimerName, PULL_INTERVAL, 0, function()
            if not IsValid(ply) or not IsValid(victim) or not ply:Alive() then
                FreeCaster(ply)
                FreeVictim(victim)
                timer.Remove(pullTimerName)
                return
            end

            local elapsed = CurTime() - pullStartTime

            local destPos = ply:GetPos() + ply:GetForward() * 40
            local diff = destPos - victim:GetPos()
            local dist = diff:Length()

            -- garde-fou : 4 s en traction d'origine, la duree reglee + 0,3 s sinon
            if dist < 30 or elapsed >= (pullDuree > 0 and pullDuree + 0.3 or 4) then
                FinTraction()
                return
            end

            local speed
            if pullDuree > 0 then
                speed = dist / math.max(pullDuree - elapsed, PULL_INTERVAL)
            else
                speed = 1200 + (elapsed * 1000)
            end
            local step = speed * PULL_INTERVAL
            local newPos = victim:GetPos() + diff:GetNormalized() * math.min(step, dist)

            -- LA CHAINE NE TIRE PLUS A TRAVERS LE DECOR. Le SetPos en ligne
            -- droite ignorait murs et portes : la victime traversait la cloison
            -- jusqu'au lanceur. Un obstacle sur le pas termine la traction la
            -- ou elle en est.
            local tr = util.TraceHull({
                start = victim:GetPos() + PULL_LIFT, endpos = newPos + PULL_LIFT,
                mins = PULL_MINS, maxs = PULL_MAXS,
                filter = { ply, victim }, mask = MASK_PLAYERSOLID,
            })
            if tr.Hit or tr.StartSolid then
                FinTraction()
                return
            end

            victim:SetPos(newPos)
        end)
    end)
end

hook.Add("PlayerDeath", "Ark_ChaineChakra_Death", function(ply)
    if not IsValid(ply) then return end

    if ply._ChaineChakraActive then
        FreeCaster(ply)
    end

    if ply._ChaineChakraPulled then
        FreeVictim(ply)
    end
end)

hook.Add("PlayerDisconnected", "Ark_ChaineChakra_DC", function(ply)
    if not IsValid(ply) then return end

    if ply._ChaineChakraActive then
        FreeCaster(ply)
    end

    if ply._ChaineChakraPulled then
        FreeVictim(ply)
    end
end)

hook.Add("PlayerDeath", "Ark_ChaineJugement_Leech_ClearOnDeath", function(ply)
    if not IsValid(ply) then return end
    hook.Remove("ARK_OnPlayerDamaged", "Ark_ChaineJugement_Leech_" .. ply:SteamID64())
    timer.Remove("Ark_ChaineJugement_LeechBuff_" .. ply:EntIndex())
    if ply.Ark_Runtime and ply.Ark_Runtime.DamageLayers then
        if ply.Ark_Runtime.DamageLayers.physical then
            ply.Ark_Runtime.DamageLayers.physical["chaine_jugement_buff"] = nil
        end
        if ply.Ark_Runtime.DamageLayers.jutsu then
            ply.Ark_Runtime.DamageLayers.jutsu["chaine_jugement_buff"] = nil
        end
    end
    ply.Ark_ChaineJugementLeechEnd = nil
    ply:SetNWFloat("Ark_ChaineJugementLeechEnd", 0)
    -- A la mort, le timer d'expiration est retire juste au-dessus : son callback
    -- ne jouera jamais, donc le stop doit aussi vivre ici. Sans lui la barre
    -- resterait affichee jusqu'a la fin des secondes d'origine alors que le buff
    -- est deja purge.
    if ARK_StopDuration then ARK_StopDuration(ply, JUTSU_ID) end
end)

hook.Add("PlayerDisconnected", "Ark_ChaineJugement_Leech_ClearOnDC", function(ply)
    if not IsValid(ply) then return end
    hook.Remove("ARK_OnPlayerDamaged", "Ark_ChaineJugement_Leech_" .. ply:SteamID64())
    timer.Remove("Ark_ChaineJugement_LeechBuff_" .. ply:EntIndex())
    if ply.Ark_Runtime and ply.Ark_Runtime.DamageLayers then
        if ply.Ark_Runtime.DamageLayers.physical then
            ply.Ark_Runtime.DamageLayers.physical["chaine_jugement_buff"] = nil
        end
        if ply.Ark_Runtime.DamageLayers.jutsu then
            ply.Ark_Runtime.DamageLayers.jutsu["chaine_jugement_buff"] = nil
        end
    end
end)

hook.Add("PlayerDeath", "Ark_ChaineJugement_NoRegen_ClearOnDeath", function(ply)
    if not IsValid(ply) then return end
    timer.Remove("Ark_ChaineJugement_NoRegen_" .. ply:EntIndex())
    ply.Ark_ChaineJugement_NoRegenUntil = nil
end)


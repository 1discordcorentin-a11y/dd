-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/futon_repulsion_ciel.lua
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
    AddCSLuaFile()
end

local JUTSU_ID = "futon_repulsion_ciel"

local function apply_futon_cast_boost(ply, cfg)
    if not IsValid(ply) or not ply:Alive() then return end
    local bonus = math.Clamp(tonumber(cfg.speed_bonus) or 0, 0, 500)
    local dur   = math.Clamp(tonumber(cfg.speed_boost_duration) or 2, 1, 12)
    if bonus <= 0 then return end
    ply.Ark_Runtime = ply.Ark_Runtime or {}
    ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
    ply.Ark_Runtime.SpeedLayers.futon_cast_boost = bonus
    if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
    local tid = "ArkFutonCastBoost_" .. ply:EntIndex()
    timer.Remove(tid)
    timer.Create(tid, dur, 1, function()
        if IsValid(ply) then
            ply.Ark_Runtime = ply.Ark_Runtime or {}
            ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
            ply.Ark_Runtime.SpeedLayers.futon_cast_boost = nil
            if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
        end
    end)
end

hook.Add("PlayerDeath", "ArkFutonCastBoost_Death", function(ply)
    timer.Remove("ArkFutonCastBoost_" .. ply:EntIndex())
    if IsValid(ply) and ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
        ply.Ark_Runtime.SpeedLayers.futon_cast_boost = nil
        if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
    end
end)

if SERVER then
    hook.Add("ARK_PreDamageAbsorb", "Ark_RepulsionCiel_DmgImmune", function(target, damage, attacker)
        if IsValid(target) and target:IsPlayer() and target.Ark_RepulsionCielActive then
            if damage > 0 and IsValid(attacker) and attacker:IsPlayer() and attacker ~= target then
                net.Start("ARK_ShowDamageNumber")
                    net.WriteFloat(0)
                    net.WriteString("spell_invuln")
                    net.WriteVector(target:GetPos() + Vector(0, 0, 40))
                    net.WriteBool(false)
                    net.WriteBool(false)
                net.Send(attacker)
            end
            return true
        end
    end)
end

-- Immunite au controle pendant le vol : lue par ARK_IsCCImmune (sh_cc_immunity.lua, champ Ark_RepulsionCielActive).
-- Une enveloppe posee ici etait effacee : ce fichier se charge avant la definition (releve en jeu le 16/12/2026).

local function PerformJutsu(ply)
    if not IsValid(ply) then return end

    local tree = ARK_JUTSU_SV and ARK_JUTSU_SV.NatureExists("Futon")
    local jutsu = tree and tree[JUTSU_ID]
    local lvlIndex = ARK_GetJutsuLevel(ply, JUTSU_ID)
    local lvl = (jutsu and jutsu.levels and jutsu.levels[lvlIndex]) or {}

    local damage = lvl.Damage or 400
    local radius = lvl.Radius or 600
    local repelForce = lvl.RepelForce or 1500
    local upwardForce = lvl.UpwardForce or 1000

    local myPos = ply:GetPos()

    ParticleEffect("arkaia_futon_shinra", myPos, Angle(0,0,0), ply)
    util.ScreenShake(myPos, 15, 10, 1.5, radius)

    local victims = {ply}
    for _, ent in ipairs(ents.FindInSphere(myPos, radius)) do
        -- 19/12 : son camp (escouade, lien, joueur interdit) n'est ni pousse, ni tenu, ni ralenti
        if ARK_AlliesProteges and ARK_AlliesProteges(ply, ent) then continue end
        if ARK_EstCibleCombat(ent) and ent ~= ply and ent:Alive() then
            CombatDamage:ApplyJutsu(ply, ent, damage)
            if ARK_CC and ARK_CC.Add then
                ARK_CC.Add(ent, "airborne", JUTSU_ID .. "_hit", 1.5, ply)
            end
            local dirOutward = (ent:GetPos() - myPos):GetNormal()
            dirOutward.z = 0
            if dirOutward:IsZero() then dirOutward = Vector(math.Rand(-1, 1), math.Rand(-1, 1), 0):GetNormal() end
            local launchVel = (dirOutward * repelForce) + Vector(0, 0, upwardForce)
            ent:SetVelocity(launchVel * 0.4 + Vector(0, 0, 100))
            table.insert(victims, ent)
        end
    end
end

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end

    local tree = ARK_JUTSU_SV and ARK_JUTSU_SV.NatureExists("Futon")
    local jutsu = tree and tree[JUTSU_ID]
    local lvlIndex = ARK_GetJutsuLevel(ply, JUTSU_ID)
    local lvl = (jutsu and jutsu.levels and jutsu.levels[lvlIndex]) or {}

    local chakraCost = lvl.chakra_cost or 400
    local cooldown = lvl.cooldown or 60

    if not ARK_TryConsumeChakra(ply, chakraCost) then return end
    ARK_SetJutsuCooldown(ply, JUTSU_ID, cooldown)

    ply:SetNWBool("IsMudrasActive", true)
    ply.Ark_CombatFrozen = true
    local mudraDur = ARK_ANIM:Play(ply, "ark_jutsus_mudras") or 1.5
    ply:EmitSound("ark_sound/ark_fast_mudras.wav", 75, 100, 1, CHAN_AUTO)

    timer.Simple(mudraDur, function()
        if not IsValid(ply) then return end
        ply:SetNWBool("IsMudrasActive", false)
        if ARK_MudrasCoupees and ARK_MudrasCoupees(ply) then return end
        apply_futon_cast_boost(ply, lvl)

         if ARK_CC and ARK_CC.Add then
            ARK_CC.Add(ply, "hmz", JUTSU_ID, 3.5, ply)
        end

        local groundPos     = ply:GetPos()
        local airPos        = groundPos + Vector(0, 0, 150)
        local liftTimer     = "Ark_HMZ_Lift_" .. ply:EntIndex()
        local descentTimer  = "Ark_HMZ_Descent_" .. ply:EntIndex()

        ply:SetMoveType(MOVETYPE_NOCLIP)
        ply:Freeze(true)
        ply.Ark_RepulsionCielActive = true
        ARK_ANIM:Play(ply, "ark_shinra_jump")
        ply:SetNWString("ArkCameraMode", "futon_repulsion_ciel")

        local ent_fx = ents.Create("jutsu_repulsion_du_ciel")
        if IsValid(ent_fx) then
            ent_fx:SetPos(groundPos)
            ent_fx:SetNWEntity("Caster", ply)
            ent_fx:Spawn()
        end

        timer.Create(liftTimer, 0.02, 0, function()
            if not IsValid(ply) then timer.Remove(liftTimer) return end
            local cur = ply:GetPos()

            local targetPos = Vector(groundPos.x, groundPos.y, airPos.z)
            local nextPos = LerpVector(0.3, cur, targetPos)

            nextPos.x = targetPos.x
            nextPos.y = targetPos.y

            ply:SetPos(nextPos)
            ply:SetVelocity(Vector(0,0,0))

            if cur:DistToSqr(airPos) < 25 then
                ply:SetPos(airPos)
                ply:SetVelocity(Vector(0,0,0))
                timer.Remove(liftTimer)
            end
        end)

        timer.Simple(1.5, function()
            if not IsValid(ply) then return end

            timer.Remove(liftTimer)
            ply:SetPos(Vector(groundPos.x, groundPos.y, airPos.z))
            ply:SetVelocity(Vector(0,0,0))

            ARK_ANIM:Play(ply, "ark_shinra_attack")

            PerformJutsu(ply)

            local pauseTimer = "Ark_HMZ_Pause_" .. ply:EntIndex()
            timer.Create(pauseTimer, 0.02, 25, function()
                if not IsValid(ply) then timer.Remove(pauseTimer) return end
                ply:SetPos(Vector(groundPos.x, groundPos.y, airPos.z))
                ply:SetVelocity(Vector(0,0,0))
            end)

            timer.Simple(0.5, function()
                if not IsValid(ply) then return end
                timer.Remove(pauseTimer)

                timer.Create(descentTimer, 0.02, 0, function()
                    if not IsValid(ply) then timer.Remove(descentTimer) return end
                    local cur = ply:GetPos()

                    local nextPos = LerpVector(0.1, cur, groundPos)

                    nextPos.x = groundPos.x
                    nextPos.y = groundPos.y

                    ply:SetPos(nextPos)
                    ply:SetVelocity(Vector(0,0,0))

                    if cur:DistToSqr(groundPos) < 25 then
                        timer.Remove(descentTimer)
                        ply:SetPos(groundPos)
                        ply:SetVelocity(Vector(0,0,0))
                        ply.Ark_RepulsionCielActive = nil
                        ply:SetMoveType(MOVETYPE_WALK)
                        ply:Freeze(false)
                        ply.Ark_CombatFrozen = false
                        ply:SetNWString("ArkCameraMode", "normal")
                        if ARK_CC and ARK_CC.Remove then
                            ARK_CC.Remove(ply, "hmz", JUTSU_ID)
                        end
                    end
                end)
            end)
        end)
    end)
end


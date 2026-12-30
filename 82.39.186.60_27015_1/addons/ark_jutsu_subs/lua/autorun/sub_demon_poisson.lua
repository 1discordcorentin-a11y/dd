-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_demon_poisson.lua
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
    util.AddNetworkString("Ark_DemonPoisson_Toggle")
    util.AddNetworkString("Ark_DemonPoisson_Attack")
    util.AddNetworkString("Ark_DemonPoisson_Splash")
end

local JUTSU_ID = "sub_demon_poisson"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

-- 19/12 : lanceur a terre (K.O., etourdi, endormi, Nuibari, tenu par le Hakke) : regle commune de fin d'armement.
local function LanceurTombe(ply)
    return ply:GetNWBool("Ark_KO", false)
        or (ARK_CC and ARK_CC.Assomme and ARK_CC.Assomme(ply))
        or (ARK_HakkeTient and ARK_HakkeTient(ply))
        or false
end

local DEMON_MODEL = "models/slayn/arkaia/arkaia_jutsu_suigetsu_blob/arkaia_jutsu_suigetsu_blob.mdl"
local DEMON_SCALE = 3.0

local FX_WATER_BASE    = "arkaia_9_water_trap_2"
local FX_BITE          = "arkaia_9_water_trap_add_2"
local FX_SPLASH_DROPS  = "arkaia_9_waterdrops_main"
local FX_SPLASH_IMPACT = "arkaia_9_water_trap_add_2"
local FX_TORNADO       = "arkaia_sub_suiton_tornado_vraiton"
local FX_WATER_EXPLODE = "arkaia_water_explosion_2"
local FX_WATER_WAVE    = "arkaia_suiton_c_souffle"
local FX_ECLABOUSSURE  = "arkaia_suiton_eclaboussures1"
local FX_WATER_FLOOR   = "arkaia_suiton_floor"
local FX_VORTEX        = "arkaia_suiton_a_tourbillon"
local FX_WATER_PULSE   = "arkaia_3_water_pulse_hit"
local FX_WATER_AURA    = "arkaia_water_aura_armure_2"
local FX_WAVE_BUBBLE   = "arkaia_suiton_c_vague_bulle"
local FX_WATER_DOME    = "arkaia_suiton_dome"

if SERVER then

-- 19/12 : l'aura de la forme et l'eclat de morsure sur la victime sont sur des porteurs : leur fin n'eteint qu'eux
-- (avant, un StopParticles() general coupait toutes les auras du joueur a la fin de la forme, et toutes celles de
-- CHAQUE victime 2 s apres une morsure) ; la garde retire l'aura si la forme tombe par une autre voie.
local AURA_CLE     = "Ark_DemonPoissonPorteur"
local MORSURE_CLE  = "Ark_DemonPoissonMorsure"
local function AuraTient(p) return p:GetNWBool("Ark_IsDemonPoisson", false) end

-- SOUFFLE DES TORNADES. Ce fichier-la BOUCLE : sa boucle sans fin est inscrite
-- dans le .wav lui-meme (bloc smpl, nombre de tours 0, du debut a la fin).
-- Lance par EmitSound, il ne s'arretait qu'a la fin de la forme : une seule
-- tornade faisait souffler le requin pendant toute la transformation, bien
-- apres la disparition des tornades, et chaque nouvelle tornade empilait une
-- boucle de plus. On le joue par un patch, un seul par joueur, coupe au bout
-- d'un tour de fichier.
local SND_TORNADE         = "slayn/arkaia/arkaia_sfx/suiton_shark_cast.wav"
local SND_TORNADE_NIVEAU  = 100
local SND_TORNADE_HAUTEUR = 90
-- Le fichier dure 5,5 s ; joue a la hauteur 90, il s'etire a 6,1 s. On coupe
-- juste avant que la boucle ne reparte.
local SND_TORNADE_DUREE   = 6.0

local function CouperSonTornade(ply)
    timer.Remove("Ark_DemonPoisson_SonTornade_" .. ply:EntIndex())
    if ply.Ark_DP_TornadeSnd then
        ply.Ark_DP_TornadeSnd:Stop()
        ply.Ark_DP_TornadeSnd = nil
    end
end

local function JouerSonTornade(ply)
    -- Un seul souffle a la fois : l'ancien se ferme avant qu'un autre s'ouvre.
    CouperSonTornade(ply)

    local snd = CreateSound(ply, SND_TORNADE)
    if not snd then return end
    snd:SetSoundLevel(SND_TORNADE_NIVEAU)
    snd:PlayEx(1, SND_TORNADE_HAUTEUR)
    ply.Ark_DP_TornadeSnd = snd

    timer.Create("Ark_DemonPoisson_SonTornade_" .. ply:EntIndex(), SND_TORNADE_DUREE, 1, function()
        if IsValid(ply) then CouperSonTornade(ply) end
    end)
end

local function DoBite(ply, damage, radius)
    if not IsValid(ply) then return end

    radius = radius or 500
    local pos = ply:GetPos() + ply:GetForward() * 650 + Vector(0, 0, 100)
    local targets = ents.FindInSphere(pos, radius)

    ARK_FxSpawn{ effect = FX_WATER_EXPLODE, pos = pos, lifetime = 3 }

    ARK_FxSpawn{ effect = FX_WATER_WAVE, pos = pos, angles = ply:EyeAngles(), lifetime = 3 }

    ARK_FxSpawn{ effect = FX_WATER_PULSE, pos = pos, lifetime = 3 }

    ARK_FxSpawn{ effect = FX_WAVE_BUBBLE, pos = pos - Vector(0, 0, 50), lifetime = 3 }

    for k = 1, 6 do
        local a = (k / 6) * math.pi * 2
        local ringPos = pos + Vector(math.cos(a) * 300, math.sin(a) * 300, 0)
        ARK_FxSpawn{ effect = FX_SPLASH_DROPS, pos = ringPos, lifetime = 2 }
    end

    util.ScreenShake(pos, 12, 5, 1, 800)

    for _, ent in ipairs(targets) do
        if ent ~= ply and (ent:IsPlayer() or ent:IsNPC()) then
            if CombatDamage and CombatDamage.ApplyPhysical then
                CombatDamage:ApplyPhysical(ply, ent, damage or 350)
            else
                local d = DamageInfo()
                d:SetDamage(damage or 350)
                d:SetAttacker(ply)
                d:SetInflictor(ply)
                d:SetDamageType(DMG_CRUSH)
                ent:TakeDamageInfo(d)
            end

            -- 19/12 : la morsure ne projette plus son camp (escouade, lien, interdits) ; la poussee passe par le point
            -- commun (immunite, autre monde, refus des autres systemes), meme vecteur.
            if not (ARK_AlliesProteges and ARK_AlliesProteges(ply, ent)) then
                local dir = (ent:GetPos() - ply:GetPos()):GetNormalized()
                local pousse = dir * 500 + Vector(0, 0, 200)
                if ARK_ApplyKnockback then ARK_ApplyKnockback(ent, pousse, ply) else ent:SetVelocity(pousse) end
            end

            local eclat = ARK_PorteurParticule(ent, MORSURE_CLE, FX_BITE)
            timer.Simple(2, function()
                if IsValid(ent) and ent[MORSURE_CLE] == eclat then ARK_PorteurRetirer(ent, MORSURE_CLE) end
            end)
        end
    end

    -- Chemin d'avant le renommage des sons : il n'existait plus, la morsure
    -- partait sans son d'explosion. Trois variantes seulement dans le jeu livre.
    ply:EmitSound("slayn/arkaia/arkaia_ab_battle/water_explode_0" .. math.random(1, 3) .. ".wav", 110, 90)
    ply:EmitSound("slayn/arkaia/arkaia_sfx/suiton_shark_impact.wav", 100, 80)
end

local function DoSplash(ply, damage, height)
    if not IsValid(ply) then return end

    local startPos = ply:GetPos()

    ply:SetMoveType(MOVETYPE_WALK)

    local upVel = Vector(0, 0, height or 1000)
    ply:SetVelocity(upVel)

    ply:EmitSound("slayn/arkaia/arkaia_ab_battle/water_splash_03.wav", 110, 90)

    net.Start("Ark_DemonPoisson_Splash")
    net.WriteEntity(ply)
    net.WriteBool(true)
    net.SendPVS(ply:GetPos())

    timer.Simple(1.0, function()
        if not IsValid(ply) or not ply:GetNWBool("Ark_IsDemonPoisson") then return end

        ply:SetVelocity(-ply:GetVelocity())
        ply:SetMoveType(MOVETYPE_WALK)

        timer.Simple(0.3, function()
            if not IsValid(ply) or not ply:GetNWBool("Ark_IsDemonPoisson") then return end

            local groundTrace = util.TraceLine({
                start  = ply:GetPos(),
                endpos = ply:GetPos() - Vector(0, 0, 5000),
                filter = ply,
                mask   = MASK_PLAYERSOLID,
            })

            local groundZ = groundTrace.HitPos.z
            local currentZ = ply:GetPos().z
            local fallDist = currentZ - groundZ

            local diveSpeed = math.Clamp(fallDist * 4, 800, 2000)
            ply:SetVelocity(Vector(0, 0, -diveSpeed))

            net.Start("Ark_DemonPoisson_Splash")
            net.WriteEntity(ply)
            net.WriteBool(false)
            net.SendPVS(ply:GetPos())

            local fallTime = math.Clamp(fallDist / diveSpeed, 0.15, 0.6)

            timer.Simple(fallTime, function()
                if not IsValid(ply) or not ply:GetNWBool("Ark_IsDemonPoisson") then return end

                local safeTrace = util.TraceLine({
                    start  = ply:GetPos() + Vector(0, 0, 100),
                    endpos = ply:GetPos() - Vector(0, 0, 200),
                    filter = ply,
                    mask   = MASK_PLAYERSOLID,
                })

                if safeTrace.Hit then
                    ply:SetPos(safeTrace.HitPos + Vector(0, 0, 1))
                end

                local vel = ply:GetVelocity()
                if vel.z < -50 then
                    ply:SetVelocity(Vector(0, 0, -vel.z))
                end

                local impactPos = ply:GetPos()

                util.ScreenShake(impactPos, 25, 5, 2, 1500)

                ply:EmitSound("slayn/arkaia/arkaia_ab_battle/water_explode_03.wav", 120, 70)
                ply:EmitSound("slayn/arkaia/arkaia_ab_battle/water_splash_01.wav", 110, 80)

                ARK_FxSpawn{ effect = FX_WATER_EXPLODE, pos = impactPos, lifetime = 4 }
                ARK_FxSpawn{ effect = FX_SPLASH_DROPS, pos = impactPos + Vector(0, 0, 50), lifetime = 4 }
                ARK_FxSpawn{ effect = FX_ECLABOUSSURE, pos = impactPos, lifetime = 4 }
                ARK_FxSpawn{ effect = FX_WATER_FLOOR, pos = impactPos, lifetime = 6 }

                for i = 1, 12 do
                    local ang = (i / 12) * math.pi * 2
                    local ringPos = impactPos + Vector(math.cos(ang) * 550, math.sin(ang) * 550, 0)
                    ARK_FxSpawn{ effect = FX_SPLASH_DROPS, pos = ringPos, lifetime = 3 }
                end

                for i = 1, 8 do
                    local ang = (i / 8) * math.pi * 2
                    local ringPos2 = impactPos + Vector(math.cos(ang) * 400, math.sin(ang) * 400, 0)
                    ARK_FxSpawn{ effect = FX_WATER_PULSE, pos = ringPos2, lifetime = 3 }
                end

                ARK_FxSpawn{ effect = FX_WAVE_BUBBLE, pos = impactPos, lifetime = 5 }
                ARK_FxSpawn{ effect = FX_WATER_DOME, pos = impactPos, lifetime = 4 }

                for i = 1, 8 do
                    local ang = (i / 8) * math.pi * 2
                    local ringPos3 = impactPos + Vector(math.cos(ang) * 750, math.sin(ang) * 750, 0)
                    ARK_FxSpawn{ effect = FX_WATER_EXPLODE, pos = ringPos3, lifetime = 3 }
                end

                local splashRadius = 800
                for _, ent in ipairs(ents.FindInSphere(impactPos, splashRadius)) do
                    if ent ~= ply and (ent:IsPlayer() or ent:IsNPC()) then
                        if CombatDamage and CombatDamage.ApplyPhysical then
                            CombatDamage:ApplyPhysical(ply, ent, damage or 300)
                        else
                            local d = DamageInfo()
                            d:SetDamage(damage or 300)
                            d:SetAttacker(ply)
                            d:SetInflictor(ply)
                            d:SetDamageType(DMG_CRUSH)
                            ent:TakeDamageInfo(d)
                        end

                        -- 19/12 : la retombee ne projette plus son camp ; poussee par le point commun, meme vecteur.
                        if not (ARK_AlliesProteges and ARK_AlliesProteges(ply, ent)) then
                            local dir = (ent:GetPos() - impactPos):GetNormalized()
                            local pousse = dir * 800 + Vector(0, 0, 400)
                            if ARK_ApplyKnockback then ARK_ApplyKnockback(ent, pousse, ply) else ent:SetVelocity(pousse) end
                        end
                    end
                end
            end)
        end)
    end)
end

local function DoTornado(ply, damage, count)
    if not IsValid(ply) then return end

    count = count or 12
    local basePos = ply:GetPos()

    ARK_FxSpawn{ effect = FX_VORTEX, pos = basePos, lifetime = 5 }

    util.ScreenShake(basePos, 15, 5, 1.5, 1200)

    ply:EmitSound("slayn/arkaia/arkaia_ab_battle/water_explode_02.wav", 110, 80)
    JouerSonTornade(ply)

    for i = 1, count do
        timer.Simple(0.08 * (i - 1), function()
            if not IsValid(ply) or not ply:GetNWBool("Ark_IsDemonPoisson") then return end

            local angle = (i / count) * math.pi * 2
            local dir = Vector(math.cos(angle), math.sin(angle), 0)
            local spawnPos = basePos + dir * 120 + Vector(0, 0, 50)

            local tornado = ents.Create("info_particle_system")
            if not IsValid(tornado) then return end

            tornado:SetKeyValue("effect_name", FX_TORNADO)
            tornado:SetPos(spawnPos)
            tornado:Spawn()
            tornado:Activate()
            tornado:Fire("Start", "", 0)

            local speed = 550
            local maxDist = 2000
            local startTime = CurTime()

            local timerName = "DemonPoisson_Tornado_" .. ply:EntIndex() .. "_" .. i .. "_" .. CurTime()
            timer.Create(timerName, 0.05, 200, function()
                if not IsValid(tornado) then
                    timer.Remove(timerName)
                    return
                end

                local elapsed = CurTime() - startTime
                local traveled = speed * elapsed
                local newPos = spawnPos + dir * traveled

                tornado:SetPos(newPos)

                for _, ent in ipairs(ents.FindInSphere(newPos, 200)) do
                    if ent ~= ply and (ent:IsPlayer() or ent:IsNPC()) then
                        if not ent.DemonPoisson_TornadoHit or CurTime() > ent.DemonPoisson_TornadoHit + 0.5 then
                            ent.DemonPoisson_TornadoHit = CurTime()

                            if CombatDamage and CombatDamage.Apply then
                                CombatDamage:Apply(ent, damage or 150, "water", ply)
                            else
                                local d = DamageInfo()
                                d:SetDamage(damage or 150)
                                d:SetAttacker(ply)
                                d:SetInflictor(ply)
                                d:SetDamageType(DMG_DISSOLVE)
                                ent:TakeDamageInfo(d)
                            end

                            -- 19/12 : la tornade n'aspire plus son camp ; poussee par le point commun, meme vecteur.
                            if not (ARK_AlliesProteges and ARK_AlliesProteges(ply, ent)) then
                                local pull = (newPos - ent:GetPos()):GetNormalized()
                                local pousse = pull * 400 + Vector(0, 0, 250)
                                if ARK_ApplyKnockback then ARK_ApplyKnockback(ent, pousse, ply) else ent:SetVelocity(pousse) end
                            end
                        end
                    end
                end

                if traveled >= maxDist or elapsed > 6 then
                    tornado:Fire("Kill", "", 0)
                    timer.Remove(timerName)
                end
            end)

            timer.Simple(7, function()
                if IsValid(tornado) then tornado:Remove() end
                timer.Remove(timerName)
            end)
        end)
    end
end

-- Garde serveur des actions de la forme : le blocage des touches sous
-- etourdissement, controle ou KO n'existe que chez le client.
local function FormePeutAgir(ply)
    if not ply:Alive() or ply:GetNWBool("Ark_KO", false) or ply:GetNWBool("IsStunned", false) then return false end
    if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "attack") then return false end
    return true
end

hook.Add("KeyPress", "Ark_DemonPoisson_Input_" .. JUTSU_ID, function(ply, key)
    if not ply:GetNWBool("Ark_IsDemonPoisson") then return end
    if key ~= IN_ATTACK and key ~= IN_ATTACK2 and key ~= IN_USE then return end
    if not FormePeutAgir(ply) then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return end

    if key == IN_ATTACK then
        if ply.Ark_DPNextBite and CurTime() < ply.Ark_DPNextBite then return end
        ply.Ark_DPNextBite = CurTime() + (stats.cooldown_attack or 1.5)

        net.Start("Ark_DemonPoisson_Attack")
        net.WriteEntity(ply)
        net.WriteString("bite")
        net.SendPVS(ply:GetPos())

        timer.Simple(0.5, function()
            if IsValid(ply) and ply:GetNWBool("Ark_IsDemonPoisson") then
                DoBite(ply, stats.damage_bite, 500)
            end
        end)

    elseif key == IN_ATTACK2 then
        if ply.Ark_DPNextSplash and CurTime() < ply.Ark_DPNextSplash then return end
        ply.Ark_DPNextSplash = CurTime() + (stats.cooldown_splash or 3.0)

        net.Start("Ark_DemonPoisson_Attack")
        net.WriteEntity(ply)
        net.WriteString("splash")
        net.SendPVS(ply:GetPos())

        DoSplash(ply, stats.damage_splash, stats.splash_height)

    elseif key == IN_USE then
        if ply.Ark_DPNextTornado and CurTime() < ply.Ark_DPNextTornado then return end
        ply.Ark_DPNextTornado = CurTime() + (stats.cooldown_tornado or 6.0)

        if not ARK_TryConsumeChakra(ply, 50) then
            return
        end

        net.Start("Ark_DemonPoisson_Attack")
        net.WriteEntity(ply)
        net.WriteString("tornado")
        net.SendPVS(ply:GetPos())

        timer.Simple(0.3, function()
            if IsValid(ply) and ply:GetNWBool("Ark_IsDemonPoisson") then
                DoTornado(ply, stats.damage_tornado, stats.tornado_count)
            end
        end)
    end
end)

-- COUPE-SON. Separe du reste du nettoyage, et sans condition sur le drapeau de
-- forme : c'est ce drapeau qui faisait survivre le bruitage. Des qu'il retombait
-- pour une autre raison (mort, changement de personnage, rechargement), le
-- nettoyage sortait a la premiere ligne et n'arretait plus rien.
local function CouperLesSons(ply)
    if not IsValid(ply) then return end

    -- Le souffle des tornades d'abord, et sans condition : c'est la seule
    -- vraie boucle de la technique.
    CouperSonTornade(ply)

    -- Ce coupe-son passe a CHAQUE mort et a CHAQUE reapparition de TOUS les
    -- joueurs, et chaque StopSound part en message vers tout le serveur.
    -- On ne le deroule que chez qui a pris la forme depuis le dernier nettoyage,
    -- ou la porte encore (fichier recharge pendant une forme).
    if not ply.Ark_DP_SonsEmis and not ply:GetNWBool("Ark_IsDemonPoisson") then return end
    ply.Ark_DP_SonsEmis = nil

    if ply.Ark_DP_LoopSnd then
        ply.Ark_DP_LoopSnd:Stop()
        ply.Ark_DP_LoopSnd = nil
    end
    -- Copies lancees par l'ancien EmitSound si le fichier a ete recharge
    -- pendant une forme : elles bouclent aussi.
    ply:StopSound(SND_TORNADE)
    ply:StopSound("slayn/arkaia/arkaia_ab_battle/dragon_water.mp3")
    for i = 1, 3 do ply:StopSound("slayn/arkaia/arkaia_ab_battle/water_explode_0" .. i .. ".wav") end
    for i = 1, 4 do ply:StopSound("slayn/arkaia/arkaia_ab_battle/water_splash_0" .. i .. ".wav") end
    ply:StopSound("slayn/arkaia/arkaia_sfx/suiton_shark_impact.wav")
end

local function RestoreAppearance(ply)
    if not IsValid(ply) then return end
    -- Les sons se coupent AVANT le test du drapeau : voir CouperLesSons.
    CouperLesSons(ply)
    if not ply:GetNWBool("Ark_IsDemonPoisson") then return end

    ARK_StopDuration(ply, JUTSU_ID)
    ply:SetNWBool("Ark_IsDemonPoisson", false)
    ply:SetNWString("ArkCameraMode", "")

    if ply.Ark_Runtime and ply.Ark_Runtime.ResistanceLayers then
        if ply.Ark_Runtime.ResistanceLayers.physical then
            ply.Ark_Runtime.ResistanceLayers.physical.demon_poisson = nil
        end
        if ply.Ark_Runtime.ResistanceLayers.jutsu then
            ply.Ark_Runtime.ResistanceLayers.jutsu.demon_poisson = nil
        end
    end
    ARK_RecalculateFinalResistance(ply)

    ply.Ark_DemonPoisson_WaterInvincible = nil

    net.Start("Ark_DemonPoisson_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(false)
    net.SendPVS(ply:GetPos())

    ply:SetViewOffset(Vector(0, 0, 64))
    ply:SetViewOffsetDucked(Vector(0, 0, 28))
    ply:SetMoveType(MOVETYPE_WALK)

    ply:SetModelScale(ply.Ark_OriginalModelScale_DemonPoisson or 1, 0.5)
    ply.Ark_OriginalModelScale_DemonPoisson = nil
    ply:ResetHull()

    if ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
        ply.Ark_Runtime.SpeedLayers.demon_poisson = nil
        if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
    end
    ply.Ark_OriginalSpeed_DemonPoisson = nil

    timer.Remove("Ark_DemonPoisson_Duration_" .. ply:SteamID64())
    timer.Remove("Ark_DemonPoisson_Drain_" .. ply:SteamID64())
    timer.Remove("Ark_DemonPoisson_Water_" .. ply:SteamID64())

    ARK_PorteurRetirer(ply, AURA_CLE)
    CouperLesSons(ply)
end

local function TransformToDemonPoisson(ply, stats)
    if not IsValid(ply) then return end

    local speedMult = tonumber(stats.move_speed_bonus) or 1.8
    speedMult = math.Clamp(speedMult, 0.5, 3.0)
    ply.Ark_Runtime = ply.Ark_Runtime or {}
    ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
    ply.Ark_Runtime.SpeedLayers.demon_poisson = speedMult
    if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end

    ply:SetNWBool("Ark_IsDemonPoisson", true)

    ply:SetNWString("ArkCameraMode", "")

    ARK_InitResistanceLayers(ply)
    ply.Ark_Runtime.ResistanceLayers.physical.demon_poisson = stats.resistance_physical or 70
    ply.Ark_Runtime.ResistanceLayers.jutsu.demon_poisson = stats.resistance_jutsu or 70
    ARK_RecalculateFinalResistance(ply)

    net.Start("Ark_DemonPoisson_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(true)
    net.WriteString(stats.model or DEMON_MODEL)
    net.WriteFloat(stats.model_scale or DEMON_SCALE)
    net.SendPVS(ply:GetPos())

    local scaleVal = stats.model_scale or DEMON_SCALE
    ply.Ark_OriginalModelScale_DemonPoisson = ply:GetModelScale()
    ply:SetModelScale(scaleVal, 0.5)

    local adjustedHeight = 64 * scaleVal * 0.8
    ply:SetViewOffset(Vector(0, 0, adjustedHeight))
    ply:SetViewOffsetDucked(Vector(0, 0, adjustedHeight * 0.7))

    ARK_PorteurParticule(ply, AURA_CLE, { FX_WATER_BASE, FX_WATER_AURA }, AuraTient)

    -- Marque lue par CouperLesSons : ce joueur a des sons de la forme a couper.
    ply.Ark_DP_SonsEmis = true

    -- Son ambiant du form via CreateSound (patch stoppable) : StopSound sur un .mp3
    -- streame echoue souvent en GMod, d'ou le son qui restait apres la fin.
    if ply.Ark_DP_LoopSnd then ply.Ark_DP_LoopSnd:Stop() end
    -- Deux boucles superposees ne se coupent jamais toutes les deux : on ferme
    -- l'ancienne avant d'en ouvrir une.
    if ply.Ark_DP_LoopSnd then ply.Ark_DP_LoopSnd:Stop() ply.Ark_DP_LoopSnd = nil end
    ply.Ark_DP_LoopSnd = CreateSound(ply, "slayn/arkaia/arkaia_ab_battle/dragon_water.mp3")
    if ply.Ark_DP_LoopSnd then ply.Ark_DP_LoopSnd:Play() end
    ply:EmitSound("slayn/arkaia/arkaia_ab_battle/water_splash_04.wav", 90, 80)

    ARK_StartDuration(ply, JUTSU_ID, "Démon Poisson", stats.duration, {30, 130, 255})

    -- SteamID64 lu ici : apres une deconnexion, ply est NULL dans les rappels (erreur du 09/12, l. 541/552).
    local sid = ply:SteamID64()
    timer.Create("Ark_DemonPoisson_Duration_" .. sid, stats.duration, 1, function()
        RestoreAppearance(ply)
    end)

    local drainAmount = stats.chakra_drain or 8
    timer.Create("Ark_DemonPoisson_Drain_" .. sid, 1, 0, function()
        if not IsValid(ply) or not ply:GetNWBool("Ark_IsDemonPoisson") then
            timer.Remove("Ark_DemonPoisson_Drain_" .. sid)
            return
        end

        if not ARK_TryConsumeChakra(ply, drainAmount) then
            RestoreAppearance(ply)
        end
    end)

    timer.Create("Ark_DemonPoisson_Water_" .. sid, 0.5, 0, function()
        if not IsValid(ply) or not ply:GetNWBool("Ark_IsDemonPoisson") then
            timer.Remove("Ark_DemonPoisson_Water_" .. sid)
            return
        end

        if ply:WaterLevel() >= 2 then

            if not ply.Ark_DemonPoisson_WaterInvincible then
                ply.Ark_DemonPoisson_WaterInvincible = true
            end
        else
            if ply.Ark_DemonPoisson_WaterInvincible then
                ply.Ark_DemonPoisson_WaterInvincible = nil
            end
        end
    end)
end

--- Invincible maintenant ? Dans l'eau ET toujours en forme : un drapeau reste
--- de la forme (sortie par un autre chemin que RestoreAppearance) ne doit
--- jamais rendre un joueur intouchable.
local function InvincibleDansLEau(target)
    return target.Ark_DemonPoisson_WaterInvincible == true and target:GetNWBool("Ark_IsDemonPoisson", false)
end

hook.Add("EntityTakeDamage", "Ark_DemonPoisson_WaterInvincible", function(target, dmginfo)
    if not target:IsPlayer() then return end
    if InvincibleDansLEau(target) then
        dmginfo:SetDamage(0)
        return true
    end
end)

-- INVINCIBLE DANS L'EAU, POUR DE VRAI. Le hook ci-dessus ne voit que les
-- degats du moteur : les coups des joueurs (epee, jutsus, melee, brulures)
-- passent par CombatDamage:Apply, qui ecrit les PV Ark en direct et ne
-- consulte que ARK_PreDamageAbsorb. Sans ce crochet, on le frappait dans l'eau.
hook.Add("ARK_PreDamageAbsorb", "Ark_DemonPoisson_WaterInvincible", function(target, _, attacker)
    if not IsValid(target) or not target:IsPlayer() then return end
    if not InvincibleDansLEau(target) then return end
    if IsValid(attacker) and attacker:IsPlayer() and attacker ~= target then
        local pos = target:GetPos() + Vector(0, 0, 40)
        net.Start("ARK_ShowDamageNumber")
            net.WriteFloat(0)
            net.WriteString("spell_invuln")
            net.WriteVector(pos)
            net.WriteBool(false)
            net.WriteBool(false)
        net.Send(attacker)
    end
    return true
end)

-- Sortie complete, appelee aussi par le nettoyage central
-- (ARK_CleanupAllActiveEffects : mort, PNJ soigneur, rechargement du
-- personnage). Ce nettoyage baissait le drapeau de forme sans rien couper, et
-- une fois le drapeau tombe, plus rien ne demontait la forme.
ARK_DemonPoissonForceOff = RestoreAppearance

-- Sans condition sur le drapeau : le nettoyage central de la mort peut passer
-- AVANT ce hook et le baisser. RestoreAppearance coupe les sons avant de le lire.
hook.Add("PlayerDeath", "Ark_DemonPoisson_Restore_" .. JUTSU_ID, function(ply)
    RestoreAppearance(ply)
end)

hook.Add("PlayerDisconnected", "Ark_DemonPoisson_Disc_" .. JUTSU_ID, function(ply)
    CouperLesSons(ply)
end)

-- Les trois sorties qui laissaient le bruitage derriere elles : reapparition,
-- changement de personnage et changement de carte.
hook.Add("PlayerSpawn", "Ark_DemonPoisson_Spawn_" .. JUTSU_ID, function(ply)
    RestoreAppearance(ply)
end)

hook.Add("ARK_OnCharacterSelected", "Ark_DemonPoisson_Perso_" .. JUTSU_ID, function(ply)
    RestoreAppearance(ply)
end)

hook.Add("PreCleanupMap", "Ark_DemonPoisson_Map_" .. JUTSU_ID, function()
    for _, ply in ipairs(player.GetAll()) do RestoreAppearance(ply) end
end)

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end
    -- 19/12 : rien ne part d'un lanceur mort ou a terre.
    if not ply:Alive() or LanceurTombe(ply) then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return end

    if ply:GetNWBool("Ark_IsDemonPoisson") then return end

    if ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end

    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then
        return
    end

    ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)

    local dur = 1
    if ARK_ANIM then
        dur = ARK_ANIM:Play(ply, "ark_senju") or 1
    end

    ply.Ark_AnimLocked = CurTime() + dur

    timer.Simple(dur, function()
        -- 19/12 : mort ou tombe pendant la mise en forme : pas de forme (chakra et recharge restent pris, comme a la fin
        -- d'une incantation coupee).
        if not IsValid(ply) or not ply:Alive() or LanceurTombe(ply) then return end
        TransformToDemonPoisson(ply, stats)
    end)
end

end

if CLIENT then

net.Receive("Ark_DemonPoisson_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    local model = enable and net.ReadString() or nil
    local scale = enable and net.ReadFloat() or DEMON_SCALE

    if IsValid(ply) then
        if not enable and ply.Ark_CSModel_DemonPoisson then
            ply.Ark_CSModel_DemonPoisson:Remove()
            ply.Ark_CSModel_DemonPoisson = nil
            ply.Ark_DemonPoisson_SmoothYaw = nil
            ply.Ark_DemonPoisson_SmoothPitch = nil
            ply.Ark_DemonPoisson_SmoothRoll = nil
        end
        ply.Ark_DemonPoissonModelName = model
        ply.Ark_DemonPoissonScale = scale
    end
end)

net.Receive("Ark_DemonPoisson_Attack", function()
    local ply = net.ReadEntity()
    local attackType = net.ReadString()

    if not IsValid(ply) then return end

    ply.Ark_DemonPoisson_AttackType = attackType
    ply.Ark_DemonPoisson_AttackStart = CurTime()
    ply.Ark_DemonPoisson_AttackEnd = CurTime() + 1.2
end)

net.Receive("Ark_DemonPoisson_Splash", function()
    local ply = net.ReadEntity()
    local isUp = net.ReadBool()

    if not IsValid(ply) then return end

    ply.Ark_DemonPoisson_IsSplashing = true
    ply.Ark_DemonPoisson_SplashUp = isUp

    if not isUp then

        timer.Simple(1.5, function()
            if IsValid(ply) then
                ply.Ark_DemonPoisson_IsSplashing = false
            end
        end)
    end
end)

local function GetDemonPoissonModel(ply)
    if not IsValid(ply) then return nil end
    local mdlName = ply.Ark_DemonPoissonModelName or DEMON_MODEL
    local scale = ply.Ark_DemonPoissonScale or DEMON_SCALE

    if not IsValid(ply.Ark_CSModel_DemonPoisson) then
        ply.Ark_CSModel_DemonPoisson = ClientsideModel(mdlName)
        ply.Ark_CSModel_DemonPoisson:SetNoDraw(true)
        ply.Ark_CSModel_DemonPoisson:SetModelScale(scale)

        local mins, maxs = ply.Ark_CSModel_DemonPoisson:GetModelBounds()
        if mins and maxs then

            ply.Ark_DemonPoisson_ZOffset = math.abs(mins.z) * scale + 50
            ply.Ark_DemonPoisson_ModelHeight = (maxs.z - mins.z) * scale
        else
            ply.Ark_DemonPoisson_ZOffset = 80 * scale
            ply.Ark_DemonPoisson_ModelHeight = 120 * scale
        end
    end

    return ply.Ark_CSModel_DemonPoisson
end

local function DrawDemonPoissonModel(ply)
    local csModel = GetDemonPoissonModel(ply)
    if not IsValid(csModel) then return end

    local velocity = ply:GetVelocity()
    local speed = velocity:Length2D()
    local dt = FrameTime()
    local scale = ply.Ark_DemonPoissonScale or DEMON_SCALE
    local zOffset = ply.Ark_DemonPoisson_ZOffset or (60 * scale)

    local pos = ply:GetPos() + Vector(0, 0, zOffset)

    local bob = 15 + math.sin(CurTime() * 1.5) * 10 + math.sin(CurTime() * 3.7) * 4
    pos = pos + Vector(0, 0, bob)

    local targetYaw = ply:EyeAngles().y
    local targetPitch = 0
    local targetRoll = 0

    if speed > 10 then

        targetPitch = -math.Clamp(speed / 150, 0, 18)

        targetRoll = math.sin(CurTime() * 3) * math.Clamp(speed / 100, 1, 6)
    else

        targetRoll = math.sin(CurTime() * 1.2) * 2
        targetPitch = math.sin(CurTime() * 0.8) * 2
    end

    if ply.Ark_DemonPoisson_AttackEnd and CurTime() < ply.Ark_DemonPoisson_AttackEnd then
        local attackType = ply.Ark_DemonPoisson_AttackType
        local elapsed = CurTime() - (ply.Ark_DemonPoisson_AttackStart or CurTime())
        local progress = math.Clamp(elapsed / 1.2, 0, 1)

        if attackType == "bite" then

            local lungeStrength = math.sin(progress * math.pi)
            pos = pos + Angle(0, targetYaw, 0):Forward() * lungeStrength * 100
            targetPitch = targetPitch - lungeStrength * 25
        elseif attackType == "tornado" then

            local rearUp = math.sin(progress * math.pi)
            targetPitch = targetPitch + rearUp * 12
            pos = pos + Vector(0, 0, rearUp * 20)
        end
    end

    if ply.Ark_DemonPoisson_IsSplashing then
        if ply.Ark_DemonPoisson_SplashUp then
            targetPitch = targetPitch + 30
        else
            targetPitch = targetPitch - 40
        end
    end

    local smoothSpeed = 8
    ply.Ark_DemonPoisson_SmoothYaw = ply.Ark_DemonPoisson_SmoothYaw or targetYaw
    ply.Ark_DemonPoisson_SmoothPitch = ply.Ark_DemonPoisson_SmoothPitch or targetPitch
    ply.Ark_DemonPoisson_SmoothRoll = ply.Ark_DemonPoisson_SmoothRoll or targetRoll

    -- Lissage une fois par image : ce hook tourne a chaque passage de dessin,
    -- il allait d'autant plus vite (sh_ark_dessin_reglages.lua).
    if not ARK_LissageCetteImage or ARK_LissageCetteImage(ply, "demon_poisson") then
        local yawDiff = math.AngleDifference(targetYaw, ply.Ark_DemonPoisson_SmoothYaw)
        ply.Ark_DemonPoisson_SmoothYaw = ply.Ark_DemonPoisson_SmoothYaw + yawDiff * math.min(dt * smoothSpeed, 1)
        ply.Ark_DemonPoisson_SmoothPitch = Lerp(dt * smoothSpeed, ply.Ark_DemonPoisson_SmoothPitch, targetPitch)
        ply.Ark_DemonPoisson_SmoothRoll = Lerp(dt * smoothSpeed, ply.Ark_DemonPoisson_SmoothRoll, targetRoll)
    end

    local ang = Angle(ply.Ark_DemonPoisson_SmoothPitch, ply.Ark_DemonPoisson_SmoothYaw, ply.Ark_DemonPoisson_SmoothRoll)

    csModel:SetPos(pos)
    csModel:SetAngles(ang)
    csModel:SetPlaybackRate(math.Clamp(speed / 200, 0.5, 1.5))
    if ARK_AvancerAnim then ARK_AvancerAnim(csModel) else csModel:FrameAdvance(dt) end
    csModel:DrawModel()
end

hook.Add("PrePlayerDraw", "Ark_DemonPoisson_Draw_" .. JUTSU_ID, function(ply)
    local isActive = ply:GetNWBool("Ark_IsDemonPoisson", false)

    if not isActive then
        if ply.Ark_CSModel_DemonPoisson then
            ply.Ark_CSModel_DemonPoisson:Remove()
            ply.Ark_CSModel_DemonPoisson = nil
        end
        return
    end

    if ply == LocalPlayer() then
        return true
    end

    DrawDemonPoissonModel(ply)
    return true
end)

hook.Add("PostDrawOpaqueRenderables", "Ark_DemonPoisson_DrawLocal_" .. JUTSU_ID, function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_IsDemonPoisson", false) then
        if ply.Ark_CSModel_DemonPoisson then
            ply.Ark_CSModel_DemonPoisson:Remove()
            ply.Ark_CSModel_DemonPoisson = nil
        end
        return
    end

    DrawDemonPoissonModel(ply)
end)

-- (05/11/2026) La camera de jeu (ark_core) se retire pendant la forme. Depuis l'ajout d'autres CalcView
-- (03/11), elle passait avant celle-ci : la vue restait a hauteur du joueur, sous le demon.
ARK_CAM_CEDE = ARK_CAM_CEDE or {}
ARK_CAM_CEDE.DemonPoisson = function(ply) return ply == LocalPlayer() and ply:GetNWBool("Ark_IsDemonPoisson", false) end

hook.Add("CalcView", "Ark_DemonPoisson_Camera_" .. JUTSU_ID, function(ply, pos, angles, fov)
    if not IsValid(ply) or not ply:GetNWBool("Ark_IsDemonPoisson", false) then return end
    if ply ~= LocalPlayer() then return end

    local scale = ply.Ark_DemonPoissonScale or DEMON_SCALE
    local zOffset = ply.Ark_DemonPoisson_ZOffset or (60 * scale)
    local modelHeight = ply.Ark_DemonPoisson_ModelHeight or (120 * scale)

    local modelCenter = pos + Vector(0, 0, zOffset + modelHeight * 0.4)

    -- report-bug #23 (Kanban absent), 22/12 : « c'est super haut la cam, on voit meme pas si on attaque des allies ou
    -- ennemis ». La vue se rapproche : recul 0,6 -> 0,42 de 350 x echelle (630 -> 441 u a l'echelle 3 du panel), hauteur
    -- au-dessus du centre 0,5 -> 0,3 de 80 x echelle (120 -> 72 u). Elle suit en plus le reglage « Distance » du joueur
    -- (Echap > Camera, cl_ark_camera.lua) quand il la veut plus pres (0,6 a 1) ; plus loin que 1 n'eloigne pas la forme,
    -- deja loin, comme les formes geantes de la camera de jeu (MODES_CADRES).
    local reglage = ARK_CAM_REGLAGES and ARK_CAM_REGLAGES.Distance and tonumber(ARK_CAM_REGLAGES.Distance()) or 1
    local d = math.min(reglage, 1)
    local distance = 350 * scale * 0.42 * d
    local heightOffset = 80 * scale * 0.3 * d

    local view = {}
    view.origin = modelCenter - angles:Forward() * distance + Vector(0, 0, heightOffset)
    view.angles = angles
    view.fov = (ARK_CamFov and ARK_CamFov(fov) or fov)

    local tr = util.TraceLine({
        start = modelCenter,
        endpos = view.origin,
        filter = ply
    })

    if tr.Hit then
        view.origin = tr.HitPos + tr.HitNormal * 10
    end

    return view
end)

end


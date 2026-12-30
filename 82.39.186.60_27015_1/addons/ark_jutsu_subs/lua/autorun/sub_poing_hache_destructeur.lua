-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_poing_hache_destructeur.lua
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
    util.AddNetworkString("Ark_Hache_Toggle")
    util.PrecacheSound("ark_hache.wav")
    util.PrecacheSound("ark_hachestart.wav")

    hook.Add("InitPostEntity", "Ark_Hache_PrecacheParticles", function()
        PrecacheParticleSystem("arkaia_aura_porte5_add3")
        PrecacheParticleSystem("arkaia_14_hitpack_2")
        PrecacheParticleSystem("arkaia_16_hitpack_2")
        PrecacheParticleSystem("arkaia_4_hitpack_2")
    end)

    -- L'outil de mise au point de la hache (menu client `ark_hache_menu` et
    -- message `Ark_Hache_TweakProp`) est retire : ouvert a tous, sans cadence,
    -- il laissait chaque client ecrire six flottants libres dans la position de
    -- son prop, repliquee a tout le monde. Les reglages retenus vivent dans
    -- SpawnHacheProp ; c'etaient aussi les valeurs par defaut du menu.
end

local JUTSU_ID = "sub_poing_hache_destructeur"

local HACHE_ATK_KEYS = {
    "arkaia_v3_jugoatk1",
    "arkaia_v3_jugoatk2",
    "arkaia_v3_jugoatk3",
    "arkaia_v3_jugoatk4",
}

-- Le gesture fade commence à 70% du cycle (cf. ARK_Anim_CombatWeight).
-- On enchaîne à 72% pour que la nouvelle anim override le fade sans gap.
local CHAIN_AT = 0.72

local function SpawnParticle(pos, name, lifetime, parent)
    if not SERVER then return end
    local ent = ents.Create("info_particle_system")
    if not IsValid(ent) then return end
    ent:SetKeyValue("effect_name", name)
    ent:SetPos(pos)
    ent:Spawn() ent:Activate()
    if IsValid(parent) then
        ent:SetParent(parent)
        ent:SetLocalPos(Vector(0, 0, 40))
    end
    ent:Fire("Start")
    timer.Simple(lifetime or 1, function() if IsValid(ent) then ent:Remove() end end)
end

-- Bone du modèle hache à aligner sur la main du joueur.
local HACHE_PROP_BONE = ""   -- laisser vide = aucun offset automatique

local function SpawnHacheProp(ply, boneName)
    local prop = ents.Create("prop_dynamic")
    if not IsValid(prop) then return nil end
    prop:SetModel("models/fire_model/arkaia/mounib/fire_mounib_jugo_p1.mdl")
    prop:SetPos(ply:GetPos())
    prop:Spawn()
    prop:SetSolid(SOLID_NONE)
    prop:SetMoveType(MOVETYPE_NONE)
    prop:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
    prop:SetParent(ply)

    local playerBone = ply:LookupBone(boneName)
    if playerBone then
        prop:FollowBone(ply, playerBone)
    end

    -- Si un bone du prop est configuré, calcule l'offset pour que ce bone
    -- soit exactement à la position de la main du joueur.
    if HACHE_PROP_BONE ~= "" then
        prop:SetupBones()
        local propBoneIdx = prop:LookupBone(HACHE_PROP_BONE)
        if propBoneIdx and propBoneIdx >= 0 then
            local mat = prop:GetBoneMatrix(propBoneIdx)
            if mat then
                local boneLocal = prop:WorldToLocal(mat:GetTranslation())
                prop:SetLocalPos(-boneLocal)
                prop:SetLocalAngles(Angle(0, 0, 0))
            end
        end
    else
        prop:SetLocalPos(Vector(12, -51.2, -1.1))
        prop:SetLocalAngles(Angle(-95.4, 52, 268.9))
    end

    return prop
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

-- ─── SERVER ───────────────────────────────────────────────────────────────────

local function EndHache(ply)
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_IsHacheActive") then return end

    timer.Remove("Ark_Hache_Drain_" .. ply:EntIndex())
    ply:SetNWBool("Ark_IsHacheActive", false)
    ply:SetNWInt("Ark_HacheComboStep", 0)

    if IsValid(ply.Ark_HacheProp)  then ply.Ark_HacheProp:Remove()  ply.Ark_HacheProp  = nil end
    if IsValid(ply.Ark_HachePropL) then ply.Ark_HachePropL:Remove() ply.Ark_HachePropL = nil end
    ply.Ark_HacheBleedDmg      = nil
    ply.Ark_HacheBleedTicks    = nil
    ply.Ark_HacheBleedInterval = nil

    if ply.Ark_Runtime then
        if ply.Ark_Runtime.DamageLayers and ply.Ark_Runtime.DamageLayers.physical then
            ply.Ark_Runtime.DamageLayers.physical["poing_hache_destructeur"] = nil
        end
        if ply.Ark_Runtime.SpeedLayers then
            ply.Ark_Runtime.SpeedLayers.poing_hache_destructeur = nil
            if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
        end
    end

    net.Start("Ark_Hache_Toggle")
        net.WriteEntity(ply)
        net.WriteBool(false)
    net.Broadcast()
end

local function ActivateHache(ply, stats)
    if not IsValid(ply) then return end

    ARK_InitDamageLayers(ply)
    ply.Ark_Runtime.DamageLayers.physical = ply.Ark_Runtime.DamageLayers.physical or {}
    ply.Ark_Runtime.DamageLayers.physical["poing_hache_destructeur"] = stats.damage_bonus_physical or 0.25

    local speedBonus = stats.move_speed_bonus or 0
    if speedBonus > 0 and ply.Ark_Runtime.SpeedLayers then
        ply.Ark_Runtime.SpeedLayers.poing_hache_destructeur = 1 + speedBonus
        if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
    end

    ply.Ark_HacheBleedDmg      = stats.bleed_damage or 8
    ply.Ark_HacheBleedTicks    = stats.bleed_ticks or 4
    ply.Ark_HacheBleedInterval = stats.bleed_interval or 1

    ply:SetNWBool("Ark_IsHacheActive", true)
    ply:SetNWInt("Ark_HacheComboStep", 0)

    ply.Ark_HacheProp  = SpawnHacheProp(ply, "ValveBiped.Bip01_R_Hand")
    ply.Ark_HachePropL = nil

    if ARK_ANIM then ARK_ANIM:Stop(ply) end
    ply.Ark_AnimLocked = nil

    net.Start("Ark_Hache_Toggle")
        net.WriteEntity(ply)
        net.WriteBool(true)
    net.SendPVS(ply:GetPos())

    local drainPerSec = stats.chakra_per_second or 15
    local drainID = "Ark_Hache_Drain_" .. ply:EntIndex()
    timer.Create(drainID, 1, 0, function()
        if not IsValid(ply) or not ply:Alive() or not ply:GetNWBool("Ark_IsHacheActive") then
            EndHache(ply)
            return
        end
        local cur = ARK_GetChakra(ply)
        if cur < drainPerSec then
            EndHache(ply)
            return
        end
        if ARK_ConsumeChakraUpkeep then ARK_ConsumeChakraUpkeep(ply, drainPerSec)
        else ARK_SetChakra(ply, cur - drainPerSec) end
    end)
end

-- Saignement partage entre les hits POINGS et EPEE. Valeurs (degats/ticks/
-- intervalle) lues depuis la config -> tunables dans le panel equilibrage.
local function ApplyHacheBleed(attacker, target)
    if not IsValid(attacker) or not IsValid(target) or not target:Alive() then return end
    if target == attacker then return end

    local bleedID  = "Ark_Hache_Bleed_" .. target:EntIndex()
    local bleedDmg = attacker.Ark_HacheBleedDmg      or 8
    local ticks    = attacker.Ark_HacheBleedTicks    or 4
    local interval = attacker.Ark_HacheBleedInterval or 1

    timer.Remove(bleedID)
    timer.Create(bleedID, interval, ticks, function()
        if not IsValid(target) or not target:Alive() then timer.Remove(bleedID) return end
        if CombatDamage and CombatDamage.ApplyPhysical then
            CombatDamage:ApplyPhysical(attacker, target, bleedDmg)
        else
            local d = DamageInfo()
            d:SetDamage(bleedDmg)
            d:SetAttacker(IsValid(attacker) and attacker or game.GetWorld())
            d:SetInflictor(IsValid(attacker) and attacker or game.GetWorld())
            target:TakeDamageInfo(d)
        end
        SpawnParticle(target:GetPos() + Vector(0, 0, 40), "arkaia_swordhit_blood_2", 1, target)
    end)
end

-- Override du gesture M1 avec les anims Jûgo.
-- timer.Simple(0) : s'exécute après que le système melee a envoyé son ARK_PlayAnimation,
-- mais dans le même tick serveur → les deux messages arrivent dans le même batch client,
-- le second (Jûgo) l'emporte via isChaining = true.
hook.Add("ARK_Melee_OnLeftSwing", "Ark_Hache_AtkAnim", function(attacker)
    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    if not attacker:GetNWBool("Ark_IsHacheActive") then return end

    local step = (attacker:GetNWInt("Ark_HacheComboStep", 0) % 4) + 1
    attacker:SetNWInt("Ark_HacheComboStep", step)

    local animKey = HACHE_ATK_KEYS[step]
    if not ARK_ANIM then return end
    local dur = ARK_ANIM:Play(attacker, animKey) or 0.5
    attacker:SetNWString("Ark_AttackAnim", animKey)
    attacker:SetNWFloat("Ark_AttackEnd", CurTime() + dur)
end)

hook.Add("ARK_Melee_AfterStandardLeftHit", "Ark_Hache_HitParticles", function(attacker, target, dmg)
    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    if not attacker:GetNWBool("Ark_IsHacheActive") then return end

    local pos = target:GetPos() + Vector(0, 0, 40)
    SpawnParticle(pos, "arkaia_hit_juugo_add_2",      1, target)
    SpawnParticle(pos, "arkaia_hit_juugo_add_b_2",    1, target)
    SpawnParticle(pos, "arkaia_juugo_auto_01_add_f_2",    1, target)
    SpawnParticle(pos, "arkaia_swordhit_blood_2",            1, target)
    SpawnParticle(pos, "arkaia_14_hitpack_2",      1, target)
    SpawnParticle(pos, "arkaia_16_hitpack_2",      1, target)
    SpawnParticle(pos, "arkaia_4_hitpack_2",       1, target)
    if SERVER then
        target:EmitSound("ark_hache.wav", 80, 100, 1)
    end

    ApplyHacheBleed(attacker, target)
end)


-- Saignement quand une EPEE est en main : le pipeline kenjutsu (DoSlash) ne
-- passe pas par ARK_Melee_AfterStandardLeftHit, d'ou le bug (bleed KO epee en
-- main). On branche le meme saignement sur le hook de hit kenjutsu.
hook.Add("ARK_Kenjutsu_AfterLeftHit", "Ark_Hache_KenjutsuBleed", function(attacker, target, dmg, weapon, isFinisher)
    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    if not attacker:GetNWBool("Ark_IsHacheActive") then return end
    if not IsValid(target) or not (target:IsPlayer() or target:IsNPC()) then return end

    SpawnParticle(target:GetPos() + Vector(0, 0, 40), "arkaia_swordhit_blood_2", 1, target)
    ApplyHacheBleed(attacker, target)
end)

hook.Add("PlayerDeath", "Ark_Hache_CleanOnDeath", function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_IsHacheActive") then EndHache(ply) end
end)

hook.Add("PlayerDisconnected", "Ark_Hache_CleanOnDC", function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_IsHacheActive") then EndHache(ply) end
end)

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end
    if not ARK_CLAN_JUGO or not ARK_CLAN_JUGO.IsWhitelisted(ply) then
        ply:ChatPrint("[Clan Jûgo] Cette technique est réservée aux membres du clan Jûgo.")
        return
    end

    -- Anti-spam : bloque les doubles activations rapprochées
    if (ply._HacheLastToggle or 0) + 1.5 > CurTime() then return end
    ply._HacheLastToggle = CurTime()

    if ply:GetNWBool("Ark_IsHacheActive") then
        EndHache(ply)
        return
    end

    local lvl   = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return end

    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then return end

    if not ARK_ANIM then
        ActivateHache(ply, stats)
        return
    end

    -- Chaîne start → loop → end.
    -- math.max(..., 0.5) : si ARK_ANIM:Play retourne 0 (vrai en Lua, or 1 ne s'active pas),
    -- on garantit une durée minimale visible pour chaque segment.
    local durStart = math.max(ARK_ANIM:Play(ply, "ark_jugo_hache_start") or 0, 0.5)
    ply.Ark_AnimLocked = CurTime() + 99  -- verrou jusqu'à la fin de la séquence

    timer.Simple(durStart * CHAIN_AT, function()
        if not IsValid(ply) or not ply:Alive() then return end
        local durLoop = math.max(ARK_ANIM:Play(ply, "ark_jugo_hache_loop") or 0, 0.5)

        timer.Simple(durLoop * CHAIN_AT, function()
            if not IsValid(ply) or not ply:Alive() then return end
            local durEnd = math.max(ARK_ANIM:Play(ply, "ark_jugo_hache_end") or 0, 0.5)
            ply.Ark_AnimLocked = CurTime() + durEnd

            timer.Simple(durEnd, function()
                if IsValid(ply) then
                    ActivateHache(ply, stats)
                end
            end)
        end)
    end)
end

if SERVER then return end

-- ─── CLIENT ───────────────────────────────────────────────────────────────────

-- Force le loop des séquences idle/run Jûgo si elles ne sont pas flaggées
-- looping dans le QC du modèle (sinon elles freezent à la dernière frame).
hook.Add("UpdateAnimation", "Ark_Hache_ForceLoopBase", function(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:GetNWBool("Ark_IsHacheActive") then return end

    local isAttacking = ply:GetNWString("Ark_AttackAnim", "") ~= ""
                     and ply:GetNWFloat("Ark_AttackEnd", 0) > CurTime()
    if isAttacking then return end
    if not ply:OnGround() then return end

    local idleSeq = ply:LookupSequence("arkaia_v3_jugoidle")
    local runSeq  = ply:LookupSequence("arkaia_v3_jugo_run")
    local curSeq  = ply:GetSequence()

    if (curSeq == idleSeq or curSeq == runSeq) and ply:GetCycle() >= 0.99 then
        ply:SetCycle(0)
    end
end)

-- Stockage centralisé du vecteur de skin original, indépendant de ArkPlayerModels
local _hacheSkinSave = {}

net.Receive("Ark_Hache_Toggle", function()
    local ply    = net.ReadEntity()
    local enable = net.ReadBool()

    if not IsValid(ply) then return end

    if enable then
        -- `arkaia_blood_2` est un emetteur continu sans fin : pose dans le monde,
        -- il restait au sol a l'endroit de l'activation. `arkaia_blood_3` est la
        -- meme giclee en une salve finie (voir sub_lance_raiton.lua).
        ParticleEffect("arkaia_blood_3", ply:GetPos(), Angle(0, 0, 0), nil)

        local staffPath = "models/ark_characters/ark_skincolor/ark_skincolor_staff"
        local staffVec  = Vector(0.392, 0.357, 0.345)

        -- Sauvegarde du vecteur de peau original avant tout changement
        local cached = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]
        if cached then
            cached._hacheOrigSkin = cached.skin
            cached.skin = staffPath
            _hacheSkinSave[ply:EntIndex()] = ARK_ToVector and ARK_ToVector(cached._hacheOrigSkin) or nil
        end

        if ARK_ApplyBodySkinColor then ARK_ApplyBodySkinColor(ply, staffVec) end

        ply:EmitSound("ark_hachestart.wav", 80, 100, 1)

        local psys_aura = CreateParticleSystem(ply, "arkaia_aura_porte5_add3", PATTACH_ABSORIGIN_FOLLOW, 0)
        timer.Simple(2.5, function()
            if IsValid(psys_aura) then psys_aura:StopEmission(false, true) end
        end)

    else
        -- Restauration du skin : utilise le vecteur sauvegardé, fallback sur cached.skin
        local origVec = _hacheSkinSave[ply:EntIndex()]
        _hacheSkinSave[ply:EntIndex()] = nil

        local cached = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]
        if cached then
            if cached._hacheOrigSkin ~= nil then
                cached.skin = cached._hacheOrigSkin
            end
            cached._hacheOrigSkin = nil
            if not origVec and ARK_ToVector and cached.skin then
                origVec = ARK_ToVector(cached.skin)
            end
        end

        if ARK_ApplyBodySkinColor and origVec then
            ARK_ApplyBodySkinColor(ply, origVec)
        end

        ply:EmitSound("ark_hache.wav", 80, 100, 1)
        ply:EmitSound("player/pl_pain7.wav", 70, 80, 0.4)
    end
end)

-- Filet de sécurité : si le net message a été raté, le NWBool déclenche la restauration
local _hacheWasActive = false
hook.Add("Think", "Ark_Hache_SkinGuard", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local active = lp:GetNWBool("Ark_IsHacheActive", false)
    if active == _hacheWasActive then return end
    _hacheWasActive = active
    if active then return end

    local idx = lp:EntIndex()
    local origVec = _hacheSkinSave[idx]
    _hacheSkinSave[idx] = nil

    local cached = _G.ArkPlayerModels and _G.ArkPlayerModels[idx]
    if cached then
        if cached._hacheOrigSkin ~= nil then
            cached.skin = cached._hacheOrigSkin
            cached._hacheOrigSkin = nil
        end
        if not origVec and ARK_ToVector and cached.skin then
            origVec = ARK_ToVector(cached.skin)
        end
    end

    if ARK_ApplyBodySkinColor and origVec then
        ARK_ApplyBodySkinColor(lp, origVec)
    end
end)


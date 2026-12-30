-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_invocation_clone_medecin.lua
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

local JUTSU_ID     = "sub_invocation_clone_medecin"
local CLONE_COUNT  = 3
local CLONE_RADIUS = 80

local PART_AURA  = "arkaia_floor_heal_add_4_copy_2"
local PART_HEAL  = "arkaia_kakuzu_heal_parent_2"
local PART_SMOKE = "arkaia_smoke_ayatsuri_3"
local PART_SEAL  = "arkaia_inv_floor_2"

-- ─── Précache ────────────────────────────────────────────────────────────────
PrecacheParticleSystem(PART_AURA)
PrecacheParticleSystem(PART_HEAL)
PrecacheParticleSystem(PART_SMOKE)
PrecacheParticleSystem(PART_SEAL)

if not SERVER then return end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

-- ─── Aura persistante sur le lanceur ─────────────────────────────────────────
local function SpawnCasterAura(ply)
    local pent = ents.Create("info_particle_system")
    if not IsValid(pent) then return nil end
    pent:SetKeyValue("effect_name", PART_AURA)
    pent:SetPos(ply:GetPos() + Vector(0, 0, 30))
    pent:SetParent(ply)
    pent:SetLocalPos(Vector(0, 0, 30))
    pent:Spawn()
    pent:Activate()
    pent:Fire("Start")
    return pent
end

local function RemoveCasterAura(ply)
    if not IsValid(ply.Ark_CloneMedCasterAuraPent) then return end
    ply.Ark_CloneMedCasterAuraPent:Fire("Stop", "", 0)
    local pent = ply.Ark_CloneMedCasterAuraPent
    timer.Simple(0.5, function() if IsValid(pent) then pent:Remove() end end)
    ply.Ark_CloneMedCasterAuraPent = nil
end

-- ─── Suppression de tous les clones ──────────────────────────────────────────
local function RemoveAllClones(ply)
    if not ply.Ark_CloneMedecins then return end

    local clones = ply.Ark_CloneMedecins
    ply.Ark_CloneMedecins = {}

    for _, clone in ipairs(clones) do
        if IsValid(clone) then clone:Despawn() end
    end

    ply.Ark_CloneMedecins = nil
    RemoveCasterAura(ply)
    if ARK_StopDuration then ARK_StopDuration(ply, JUTSU_ID) end
end

-- ─── Invocation des clones ───────────────────────────────────────────────────
-- ─── Priorité au lanceur (26/10/2026, Slayn) ─────────────────────────────────
-- Blessé ou empoisonné, le lanceur passe avant ses camarades : un clone le prend
-- toujours en charge, au besoin en quittant un camarade. Les autres clones vont
-- aux camarades, et reviennent sur lui s'il n'y a personne d'autre à soigner.
-- Le choix de l'entité (ENT:FindBestTarget) reste le repli : on le remplace sur
-- chaque clone, pas dans l'entité.
local function ABesoinDeSoin(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    local maxHP = ply:GetNWInt("Ark_MaxHP", ply:GetMaxHealth())
    local curHP = (ARK_GetHP and ARK_GetHP(ply)) or ply:GetNWInt("Ark_HP", ply:Health())
    if curHP < maxHP then return true end
    return ARK_MEDICAL_PHARMA and ARK_MEDICAL_PHARMA.EstEmpoisonne
        and ARK_MEDICAL_PHARMA.EstEmpoisonne(ply) and true or false
end

local function LanceurPris(caster, sauf)
    for _, c in ipairs(caster.Ark_CloneMedecins or {}) do
        if IsValid(c) and c ~= sauf and c.MoveTarget == caster then return true end
    end
    return false
end

local function ChoisirPatient(self)
    local caster = self:GetCasterPlayer()
    if IsValid(caster) and ABesoinDeSoin(caster) and not LanceurPris(caster, self) then return caster end
    return self.ArkChoixOrigine(self)
end

-- Un clone déjà occupé par un camarade ne cherche plus : celui qui est le plus
-- près du lanceur blessé est réaffecté à lui.
timer.Create("Ark_CloneMedecin_Priorite", 0.25, 0, function()
    for _, ply in ipairs(player.GetHumans()) do
        local clones = ply.Ark_CloneMedecins
        if clones and #clones > 0 and ABesoinDeSoin(ply) and not LanceurPris(ply) then
            local choix, d0
            for _, c in ipairs(clones) do
                if IsValid(c) and c.ArkChoixOrigine then
                    local d = c:GetPos():DistToSqr(ply:GetPos())
                    if not d0 or d < d0 then choix, d0 = c, d end
                end
            end
            if choix then choix.MoveTarget = ply end
        end
    end
end)

-- Apparition plus vive (26/10) : les clones sortent à mi-geste au lieu d'attendre
-- la fin de l'animation, presque ensemble, et soignent aussitôt.
local APPARITION_PART = 0.5
local APPARITION_MAX  = 0.8
local ECART_CLONES    = 0.05
local PREMIER_SOIN    = 0.25

local function SpawnClones(ply, stats)
    if not IsValid(ply) then return end

    local params = {
        heal_pool       = stats.heal_pool       or 350,
        heal_radius     = stats.heal_radius      or 300,
        heal_per_tick   = stats.heal_per_tick    or 12,
        max_targets     = stats.max_targets      or 2,
        tick_interval   = stats.tick_interval    or 0.5,
        duration        = stats.duration         or 25,
        max_caster_dist = stats.max_caster_dist  or 1200,
    }

    ply.Ark_CloneMedecins = {}

    -- Sceau au sol + son d'invocation
    ParticleEffect(PART_SEAL, ply:GetPos(), Angle(0, 0, 0))
    ply:EmitSound("arkaia/jutsu/kuchiyose.wav", 90, 100)

    local yaw = ply:EyeAngles().y

    for i = 0, CLONE_COUNT - 1 do
        local spawnYaw = yaw + (i * (360 / CLONE_COUNT))
        local fwd      = Angle(0, spawnYaw, 0):Forward()
        local spawnPos = ply:GetPos() + fwd * CLONE_RADIUS

        local tr = util.TraceLine({
            start  = spawnPos + Vector(0, 0, 50),
            endpos = spawnPos - Vector(0, 0, 200),
            filter = ply,
            mask   = MASK_SOLID_BRUSHONLY,
        })
        if tr.Hit then spawnPos = tr.HitPos + Vector(0, 0, 2) end

        local delay = i * ECART_CLONES
        timer.Simple(delay, function()
            if not IsValid(ply) then return end

            local clone = ents.Create("ark_clone_medecin")
            if not IsValid(clone) then return end

            clone:SetPos(spawnPos)
            clone:SetAngles(Angle(0, (spawnYaw + 180) % 360, 0))
            clone:Spawn()
            clone:Activate()
            clone:Setup(ply, params)
            clone.NextHealTick = CurTime() + PREMIER_SOIN
            clone.ArkChoixOrigine = clone.FindBestTarget
            clone.FindBestTarget = ChoisirPatient

            ParticleEffect(PART_SMOKE, spawnPos, Angle(0, 0, 0))
            sound.Play("items/medshot4.wav", spawnPos, 75, 100 + i * 8, 0.8)

            table.insert(ply.Ark_CloneMedecins, clone)

            if #ply.Ark_CloneMedecins == CLONE_COUNT then
                if ARK_StartDuration then
                    ARK_StartDuration(ply, JUTSU_ID, "Clones Médecins", params.duration, {100, 220, 130})
                end
                -- Aura persistante sur le lanceur pendant toute la durée
                ply.Ark_CloneMedCasterAuraPent = SpawnCasterAura(ply)
            end
        end)
    end
end

-- ─── Handler principal ───────────────────────────────────────────────────────
ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end

    local lvl = (ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JUTSU_ID)) or 1
    if not lvl or lvl <= 0 then lvl = 1 end
    local stats = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig
        and ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)

    -- Toggle off
    if ply.Ark_CloneMedecins and #ply.Ark_CloneMedecins > 0 then
        RemoveAllClones(ply)
        if stats and stats.cooldown and ARK_SetJutsuCooldown then
            ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)
        end
        return
    end

    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JUTSU_ID) then return end

    local chakraCost = (stats and tonumber(stats.chakra_cost)) or 100
    if ARK_TryConsumeChakra and not ARK_TryConsumeChakra(ply, chakraCost) then return end

    if stats and stats.cooldown and ARK_SetJutsuCooldown then
        ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)
    end

    ply:EmitSound("slayn/arkaia/arkaia_x/fast_mudra.wav", 90, 100)

    local animDur = (ARK_ANIM and ARK_ANIM.Play) and ARK_ANIM:Play(ply, "ark_invocation_summoning") or 1.2
    ply.Ark_AnimLocked = CurTime() + animDur

    local tApparition = math.min(animDur * APPARITION_PART, APPARITION_MAX)
    if ARK_StartDuration then
        ARK_StartDuration(ply, JUTSU_ID .. "_prep", "Préparation Clones Médecins", tApparition, {100, 220, 130})
    end

    timer.Simple(tApparition, function()
        if not IsValid(ply) then return end
        if ARK_StopDuration then ARK_StopDuration(ply, JUTSU_ID .. "_prep") end
        SpawnClones(ply, stats or {})
    end)
end

-- ─── Nettoyage ───────────────────────────────────────────────────────────────
hook.Add("PlayerDeath", "Ark_CloneMedecin_DeathCleanup", function(ply)
    RemoveAllClones(ply)
end)

hook.Add("PlayerDisconnected", "Ark_CloneMedecin_DisconnectCleanup", function(ply)
    RemoveAllClones(ply)
end)


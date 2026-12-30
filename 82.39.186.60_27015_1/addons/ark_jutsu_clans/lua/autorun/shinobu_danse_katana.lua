-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/shinobu_danse_katana.lua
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

AddCSLuaFile()

local JUTSU_ID = "shinobu_danse_katana"
local CLAN = "Shinobu"
local NET_SLASH = "ARK_ShinobuDanseKatana_Slash"
local SLASH_MAX = 6
local SLASH_FADE = 0.2
local KATANA_HIT_SND_FMT = "kenjutsu/autoattacks/solve_geams_sword_autoattack_0%d_hit.wav"

local ANIM_STEPS = {
    { seq = "arkaia_kenjutsu_3mfncmb00_3mfnbod1_retarget", start_at = 0.00, hit_times = { 0.13 } },
    { seq = "arkaia_kenjutsu_3mfncmb01_3mfnbod1_retarget", start_at = 0.00, hit_times = { 0.19 } },
    { seq = "arkaia_kenjutsu_3mfncmb03_3mfnbod1_retarget", start_at = 0.20, hit_times = { 0.39 } },
    { seq = "arkaia_kenjutsu_3mfncma00_3mfnbod1_retarget", start_at = 0.00, hit_times = { 0.19 } },
    { seq = "arkaia_m_sd_attack_2edgesword_cmb_06", start_at = 0.00, hit_times = { 0.20 } },
    { seq = "m_sd_attack_sword_06_doubleslashing", start_at = 0.00, hit_times = { 0.29, 0.74 } },
    { seq = "sword_triplespinslashing", start_at = 0.37, hit_times = { 0.56, 0.97, 1.56 } },
}

if CLIENT then
    local slashEnd = 0
    local slashIdx = 1

    local function loadSlashMat(i)
        local base = "ark_clan/shinobu/slash_" .. i
        local m = Material(base, "smooth noclamp")
        if m and not m:IsError() then return m end
        m = Material(base .. ".png", "smooth noclamp")
        if m and not m:IsError() then return m end
        return nil
    end

    local mats = {
        [1] = loadSlashMat(1),
        [2] = loadSlashMat(2),
        [3] = loadSlashMat(3),
        [4] = loadSlashMat(4),
        [5] = loadSlashMat(5),
        [6] = loadSlashMat(6),
    }

    net.Receive(NET_SLASH, function()
        slashIdx = math.Clamp(net.ReadUInt(3), 1, SLASH_MAX)
        slashEnd = RealTime() + SLASH_FADE
    end)

    hook.Add("DrawOverlay", "ARK_ShinobuDanseKatana_SlashOverlay", function()
        local now = RealTime()
        if now >= slashEnd then return end
        local mat = mats[slashIdx] or mats[1] or mats[2] or mats[3] or mats[4] or mats[5] or mats[6]
        if not mat or mat:IsError() then return end
        local alpha = math.floor(255 * math.Clamp((slashEnd - now) / SLASH_FADE, 0, 1))
        surface.SetMaterial(mat)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
    end)
    return
end

util.AddNetworkString(NET_SLASH)
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}


-- Le verrou ne prend jamais un joueur invisible, et lache une cible qui le
-- devient avant d'etre frappee (15 octobre 2026).
local function Cache(p)
    return ARK_IsPlayerInvisible ~= nil and ARK_IsPlayerInvisible(p)
end

local function getMainSwordSWEP(ply)
    if not IsValid(ply) or not ply.ark_char_id then return nil end
    local inv = ArkInventory and ArkInventory.Get and ArkInventory.Get(ply.ark_char_id)
    local cfg = inv and inv.main and ArkItemConfig and ArkItemConfig[inv.main]
    return cfg and cfg.swordSWEP or nil
end

local function syncKenjutsuState(ply, state)
    if not IsValid(ply) then return end
    ply:SetNWBool("InKenjutsu", state)
    net.Start("ARK_UpdateKenjutsu")
        net.WriteBool(state)
    net.Send(ply)
    net.Start("ARK_KenjutsuPVS")
        net.WriteEntity(ply)
        net.WriteBool(state)
    -- Broadcast et non SendPVS : ce message double une NWVar sur laquelle le
    -- client VERROUILLE un rendu (posture, epee affichee au dos). En PVS le
    -- passage a false est un evenement ponctuel : qui le rate garde l'etat a
    -- vie. La NWVar jumelle est passee en BROADCAST pour la meme raison —
    -- corriger l'une sans l'autre laisserait le bug atteignable par ce chemin.
    net.Broadcast()
end

local function ResolveCastWeaponClass(ply)
    if not IsValid(ply) then return nil end
    local active = ply:GetActiveWeapon()
    if IsValid(active) then
        local cls = active:GetClass()
        if cls and cls ~= "" and cls ~= "weapon_hands" and cls ~= "gmod_hands" then
            return cls
        end
    end
    return nil
end

local function EnsureCastWeapon(ply, cls)
    if not IsValid(ply) or not cls or cls == "" then return end
    local wep = ply:GetWeapon(cls)
    if not IsValid(wep) then return end
    if ply:GetActiveWeapon() ~= wep then
        ply:SelectWeapon(cls)
    end
    if wep.SetNoDraw then
        wep:SetNoDraw(false)
    end
end

local function startKenjutsuVisualForSpell(ply)
    if not IsValid(ply) then return nil end
    local st = {}
    st.castWep = ResolveCastWeaponClass(ply) or getMainSwordSWEP(ply)
    if st.castWep and st.castWep ~= "" then
        ply:Give(st.castWep)
        ply:SelectWeapon(st.castWep)
    end
    syncKenjutsuState(ply, true)
    ply.Ark_ShinobuDanse_VisualState = st
    return st
end

local function stopKenjutsuVisualForSpell(ply)
    if not IsValid(ply) then return end
    local st = ply.Ark_ShinobuDanse_VisualState
    if not st then return end
    ply.Ark_ShinobuDanse_VisualState = nil
end

local function IsValidTarget(ent, caster)
    if not IsValid(ent) or ent == caster then return false end
    -- 19/12 : ni un coequipier, ni un esprit du meme lien, ni un joueur interdit (il serait etourdi toute la danse)
    if ent:IsPlayer() then
        return ent:Alive() and not Cache(ent) and not (ARK_AlliesProteges and ARK_AlliesProteges(caster, ent))
    end
    if ent:IsNPC() then return ent:Health() > 0 end
    return false
end

-- 19/12 : le repli ne choisit pas une cible derriere un mur (le lanceur atterrirait de l'autre cote).
local function MurEntre(depuis, vers)
    return util.TraceLine({ start = depuis, endpos = vers, mask = MASK_SOLID_BRUSHONLY }).Hit
end

local function FindEasyTarget(caster, cfg)
    local range = math.Clamp(tonumber(cfg.range) or 1300, 1000, 1500)
    local eyePos = caster:GetShootPos()
    local aim = caster:GetAimVector():GetNormalized()

    local tr = util.TraceLine({
        start = eyePos,
        endpos = eyePos + aim * range,
        filter = caster,
        mask = MASK_SHOT,
    })
    if IsValidTarget(tr.Entity, caster) then
        return tr.Entity
    end

    local best, bestDot, bestDist = nil, tonumber(cfg.target_dot_min) or 0.82, math.huge
    for _, p in ipairs(player.GetAll()) do
        if not IsValidTarget(p, caster) then continue end
        local to = p:WorldSpaceCenter() - eyePos
        local dist = to:Length()
        if dist > range then continue end
        to:Normalize()
        local dot = aim:Dot(to)
        if dot < bestDot then continue end
        if (dot > bestDot + 1e-4 or (math.abs(dot - bestDot) <= 1e-4 and dist < bestDist))
            and not MurEntre(eyePos, p:WorldSpaceCenter()) then
            best = p
            bestDot = dot
            bestDist = dist
        end
    end
    return best
end

local function CalcStepDuration(step)
    local startAt = tonumber(step.start_at) or 0
    local lastAbs = startAt
    for _, h in ipairs(step.hit_times or {}) do
        if h > lastAbs then lastAbs = h end
    end
    local rel = math.max(0.01, lastAbs - startAt)
    return rel + 0.2
end

local function GetStepCountByLevel(level)
    if level <= 1 then return 5 end
    if level == 2 then return 6 end
    return 7
end

-- 19/12 : chaque arrivee autour de la cible doit etre atteignable depuis la cible, meme regle que le Flash et le Juken
-- parfait : une ligne a mi-hauteur, du centre de la cible au point d'arrivee, ne traverse rien. Sinon le lanceur
-- garde sa place, comme quand la place manque.
local MI_HAUTEUR = Vector(0, 0, 36)
local function ArriveeAtteignable(caster, target, dest)
    local tr = util.TraceLine({
        start = target:WorldSpaceCenter(),
        endpos = dest + MI_HAUTEUR,
        filter = { caster, target },
        mask = MASK_PLAYERSOLID,
    })
    return not (tr.Hit or tr.StartSolid)
end

local function teleportAroundTarget(caster, target, idx, total, cfg)
    local radius = tonumber(cfg.tp_radius) or 95
    local base = (idx - 1) * (360 / math.max(1, total))
    local yaw = base + math.Rand(-18, 18)
    local dir = Angle(0, yaw, 0):Forward()
    local desired = target:GetPos() + dir * radius

    local mins, maxs = caster:GetHull()
    local tr = util.TraceHull({
        start = desired + Vector(0, 0, 12),
        endpos = desired + Vector(0, 0, 12),
        mins = mins,
        maxs = maxs,
        filter = function(ent) return ent ~= caster and ent ~= target end,
        mask = MASK_PLAYERSOLID,
    })
    local repli = tr.StartSolid or tr.Hit
    if repli then
        desired = caster:GetPos()
    end

    local g = util.TraceLine({
        start = desired + Vector(0, 0, 64),
        endpos = desired - Vector(0, 0, 220),
        filter = function(ent) return ent ~= caster and ent ~= target end,
        mask = MASK_SOLID_BRUSHONLY,
    })
    if g.Hit and not g.HitSky then
        desired = g.HitPos
    end

    if not repli and not ArriveeAtteignable(caster, target, desired) then
        desired = caster:GetPos()
    end

    caster:SetPos(desired)
    local look = target:WorldSpaceCenter() - desired
    look.z = 0
    if look:LengthSqr() > 1 then
        local face = Angle(0, look:Angle().y, 0)
        caster:SetEyeAngles(face)
        caster:SetAngles(face)
    end
end

local function faceTargetNow(caster, target)
    if not IsValid(caster) or not IsValid(target) then return end
    local look = target:WorldSpaceCenter() - caster:GetPos()
    look.z = 0
    if look:LengthSqr() < 1 then return end
    local face = Angle(0, look:Angle().y, 0)
    caster:SetEyeAngles(face)
    caster:SetAngles(face)
end

local function playAnimStep(ply, step)
    local seq = step.seq
    local startAt = math.max(0, tonumber(step.start_at) or 0)
    local startCycle = 0
    local seqid = ply:LookupSequence(seq)
    if seqid and seqid >= 0 then
        local full = ply:SequenceDuration(seqid) or 0
        if full > 0 then
            startCycle = math.Clamp(startAt / full, 0, 0.999)
        end
    end

    if ARK_ANIM then
        ARK_ANIM.Sequences = ARK_ANIM.Sequences or {}
        if not ARK_ANIM.Sequences[seq] then
            ARK_ANIM.Sequences[seq] = seq
        end
        if ARK_ANIM.Play then
            ARK_ANIM:Play(ply, seq, false, 1, startCycle)
        end
    end
    return startAt
end

local function applyOneHit(caster, target, damage)
    if not IsValid(caster) or not IsValid(target) then return end
    if target:IsPlayer() and not target:Alive() then return end

    if CombatDamage and CombatDamage.ApplyPhysical then
        CombatDamage:ApplyPhysical(caster, target, damage)
    else
        target:TakeDamage(damage, caster, caster)
    end

    local center = target:GetPos() + Vector(0, 0, target:OBBCenter().z)
    ParticleEffect("arkaia_hit10", center, caster:EyeAngles(), nil)
    ParticleEffect("arkaia_martialhit_heavy_slowhelper_1_2", center, caster:EyeAngles(), nil)
    ParticleEffect("arkaia_martialhit_heavy_slowhelper_1_2", center + Vector(0, 0, 8), caster:EyeAngles(), nil)
    target:EmitSound(string.format(KATANA_HIT_SND_FMT, math.random(1, 4)), 75, 100)

    if target:IsPlayer() then
        net.Start(NET_SLASH)
        net.WriteUInt(math.random(1, SLASH_MAX), 3)
        net.Send(target)
    end
end

-- pendant la danse, aucune autre technique ne part (champ Lua : coût nul hors technique)
hook.Add("CanPlayerUseJutsu", "ARK_ShinobuDanseKatana_Exclusive", function(ply, jutsuKey)
    local fin = ply.Ark_ShinobuDanse_Fin
    if not fin then return end
    if CurTime() > fin then ply.Ark_ShinobuDanse_Fin = nil return end
    if jutsuKey ~= JUTSU_ID then return false end
end)

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end

    local lvl = (ARK_GetClanJutsuLevel and ARK_GetClanJutsuLevel(ply, JUTSU_ID)) or 1
    local cfg = ARK_CLANS_SV and ARK_CLANS_SV.GetJutsuConfig(CLAN, JUTSU_ID, lvl)
    if not cfg then return end

    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end

    local target = FindEasyTarget(ply, cfg)
    if not IsValid(target) then
        return
    end

    if not ARK_TryConsumeChakra or not ARK_TryConsumeChakra(ply, cfg.chakra_cost or 170) then
        return
    end
    if ARK_SetJutsuCooldown then
        ARK_SetJutsuCooldown(ply, JUTSU_ID, cfg.cooldown or 7)
    end

    local stepCount = GetStepCountByLevel(lvl)
    local totalDuration = 0
    for i = 1, stepCount do
        totalDuration = totalDuration + CalcStepDuration(ANIM_STEPS[i])
    end

    if target.Ark_Stun then
        target:Ark_Stun(totalDuration + 0.1, ply)
    end

    local vis = startKenjutsuVisualForSpell(ply)
    local castWep = vis and vis.castWep
    local lockKey = "ARK_ShinobuDanseKatana_Lock_" .. ply:EntIndex()
    timer.Remove(lockKey)
    ply.Ark_CombatFrozen = true
    -- AUCUNE AUTRE TECHNIQUE PENDANT LA DANSE (report du 20/11/2026) : Ark_CombatFrozen fige le
    -- deplacement mais n'est pas lu par le lanceur de techniques, qui laissait partir d'autres
    -- sorts en pleine animation. Borne dans le temps : jamais de verrou orphelin.
    ply.Ark_ShinobuDanse_Fin = CurTime() + totalDuration + 0.3
    timer.Create(lockKey, 0.05, math.max(1, math.ceil((totalDuration + 0.25) / 0.05)), function()
        if not IsValid(ply) or not ply:Alive() then
            timer.Remove(lockKey)
            return
        end
        EnsureCastWeapon(ply, castWep)
    end)

    local stopped = false
    local function stopAll()
        if stopped then return end
        stopped = true
        timer.Remove(lockKey)
        if IsValid(ply) then
            ply.Ark_CombatFrozen = false
            ply.Ark_ShinobuDanse_Fin = nil
            stopKenjutsuVisualForSpell(ply)
        end
    end

    local dmg = tonumber(cfg.damage_per_hit) or 35

    local function runStep(i)
        if i > stepCount then
            stopAll()
            return
        end
        if not IsValid(ply) or not ply:Alive() or not IsValid(target) then
            stopAll()
            return
        end
        if target:IsPlayer() and (not target:Alive() or Cache(target)) then
            stopAll()
            return
        end

        local step = ANIM_STEPS[i]
        teleportAroundTarget(ply, target, i, stepCount, cfg)
        EnsureCastWeapon(ply, castWep)
        local startAt = playAnimStep(ply, step)

        local maxHit = 0.01
        for _, absT in ipairs(step.hit_times or {}) do
            local hitT = math.max(0, absT - startAt)
            if hitT > maxHit then maxHit = hitT end
            timer.Simple(hitT, function()
                if not IsValid(ply) or not IsValid(target) then return end
                faceTargetNow(ply, target)
                applyOneHit(ply, target, dmg)
            end)
        end

        timer.Simple(maxHit + 0.2, function()
            runStep(i + 1)
        end)
    end

    runStep(1)
end


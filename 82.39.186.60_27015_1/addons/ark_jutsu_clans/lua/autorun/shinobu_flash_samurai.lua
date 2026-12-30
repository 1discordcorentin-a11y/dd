-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/shinobu_flash_samurai.lua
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

local JUTSU_ID = "shinobu_flash_samurai"
local CLAN = "Shinobu"
local NET_SLASH = "ARK_ShinobuFlashSamurai_Slash"
local NET_CAST_BW = "ARK_ShinobuFlashSamurai_CastBW"
local SHINOBU_FLASH_ANIM = "ark_shinobu_flash_quickdraw"
local SHINOBU_SWORD_WEP = "ark_swep_shinobu_no_kata"
local SND_FLASH_ATTACK = "ark_sound/shinobu/flash_attack.wav"
local HIT_TIME = 0.40
local STUN_TIME = 1.5
local SLASH_FADE = 0.2
local SLASH_MAX = 6
local TARGET_IMPACT_BW = 0.08
local KENJUTSU_DRAW_DELAY = 0.22

if CLIENT then
    local slashEnd = 0
    local slashIdx = 1
    local targetImpactBwEnd = 0
    local castBwEnd = 0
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
        local now = RealTime()
        slashIdx = math.Clamp(net.ReadUInt(2), 1, SLASH_MAX)
        slashEnd = now + SLASH_FADE
        targetImpactBwEnd = now + TARGET_IMPACT_BW
    end)

    net.Receive(NET_CAST_BW, function()
        local dur = math.max(0.05, net.ReadFloat() or HIT_TIME)
        castBwEnd = RealTime() + dur
    end)

    -- table reutilisee (zero alloc par frame)
    local shinobuBwColorTab = {
        ["$pp_colour_addr"] = 0,
        ["$pp_colour_addg"] = 0,
        ["$pp_colour_addb"] = 0,
        ["$pp_colour_brightness"] = 0,
        ["$pp_colour_contrast"] = 1.0,
        ["$pp_colour_colour"] = 0,
        ["$pp_colour_mulr"] = 0,
        ["$pp_colour_mulg"] = 0,
        ["$pp_colour_mulb"] = 0,
    }

    hook.Add("RenderScreenspaceEffects", "ARK_ShinobuFlashSamurai_BW", function()
        local now = RealTime()
        local activeTargetBW = now < targetImpactBwEnd
        local activeCastBW = now < castBwEnd
        if not activeTargetBW and not activeCastBW then return end

        DrawColorModify(shinobuBwColorTab)
    end)

    hook.Add("DrawOverlay", "ARK_ShinobuFlashSamurai_SlashOverlay", function()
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
util.AddNetworkString(NET_CAST_BW)
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}


-- Le verrou ne prend jamais un joueur invisible, et lache une cible qui le
-- devient avant d'etre frappee (15 octobre 2026).
local function Cache(p)
    return ARK_IsPlayerInvisible ~= nil and ARK_IsPlayerInvisible(p)
end

local function play3DSoundAt50m(pos, snd)
    if not pos or not snd then return end

    local level = math.Clamp(75 + (2500 / 40), 75, 511)
    sound.Play(snd, pos, level, 100, 1)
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
    if net then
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
end

local function startKenjutsuVisualForSpell(ply)
    if not IsValid(ply) then return end
    local swep = getMainSwordSWEP(ply)
    if swep and swep ~= "" then
        ply:Give(swep)
        ply:SelectWeapon(swep)
    end
    syncKenjutsuState(ply, true)
end

local function ResolveCastWeaponClass(ply, cfg)
    if not IsValid(ply) then return nil end
    local active = ply:GetActiveWeapon()
    if IsValid(active) then
        local cls = active:GetClass()
        if cls and cls ~= "" and cls ~= "weapon_hands" and cls ~= "gmod_hands" then
            return cls
        end
    end
    return (cfg and (cfg.sword_swep or cfg.weapon_class)) or SHINOBU_SWORD_WEP
end

local function EnsureSwordInHands(ply, swepClass)
    if not IsValid(ply) then return false end
    if not swepClass or swepClass == "" then swepClass = SHINOBU_SWORD_WEP end

    local wep = ply:GetWeapon(swepClass)
    if not IsValid(wep) then return false end
    if ply:GetActiveWeapon() ~= wep then
        ply:SelectWeapon(swepClass)
    end
    if wep.SetNoDraw then
        wep:SetNoDraw(false)
    end
    return true
end

local function IsValidFlashTarget(ent, caster)
    if not IsValid(ent) or ent == caster then return false end
    -- 19/12 : ni un coequipier, ni un esprit du meme lien, ni un joueur interdit (il serait etourdi 1,5 s)
    if ent:IsPlayer() then
        return ent:Alive() and not Cache(ent) and not (ARK_AlliesProteges and ARK_AlliesProteges(caster, ent))
    end
    if ent:IsNPC() then return true end
    return false
end

-- 19/12 : le repli ne choisit pas une cible derriere un mur (le lanceur atterrirait de l'autre cote).
local function MurEntre(depuis, vers)
    return util.TraceLine({ start = depuis, endpos = vers, mask = MASK_SOLID_BRUSHONLY }).Hit
end

local function FindEasyTarget(caster, cfg)
    local range = tonumber(cfg.range) or tonumber(cfg.dash_distance) or 650
    local eyePos = caster:GetShootPos()
    local aim = caster:GetAimVector():GetNormalized()

    local tr = util.TraceLine({
        start = eyePos,
        endpos = eyePos + aim * range,
        filter = caster,
        mask = MASK_SHOT,
    })
    if IsValidFlashTarget(tr.Entity, caster) then
        return tr.Entity
    end

    local best, bestDot, bestDist = nil, tonumber(cfg.target_dot_min) or 0.82, math.huge
    for _, p in ipairs(player.GetAll()) do
        if not IsValidFlashTarget(p, caster) then continue end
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

-- 19/12 : l'arrivee derriere la cible doit etre atteignable depuis la cible, meme regle que le Juken parfait (et le
-- saut Hiraishin) : une ligne a mi-hauteur, du centre de la cible au point d'arrivee, ne traverse rien. Sinon le
-- lanceur reste ou il est, comme quand la place manque.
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

local function FindTeleportBehind(caster, target, cfg)
    local back = target:GetForward()
    back.z = 0
    if back:LengthSqr() < 1 then
        back = (target:GetPos() - caster:GetPos())
        back.z = 0
    end
    if back:LengthSqr() < 1 then
        back = caster:GetForward()
        back.z = 0
    end
    back:Normalize()

    local behindDist = tonumber(cfg.behind_distance) or 90
    local desired = target:GetPos() - back * behindDist

    local mins, maxs = caster:GetHull()
    local safe = util.TraceHull({
        start = desired + Vector(0, 0, 8),
        endpos = desired + Vector(0, 0, 8),
        mins = mins,
        maxs = maxs,
        filter = function(ent) return ent ~= caster and ent ~= target end,
        mask = MASK_PLAYERSOLID,
    })
    if safe.StartSolid or safe.Hit then
        return caster:GetPos()
    end

    local ground = util.TraceLine({
        start = desired + Vector(0, 0, 64),
        endpos = desired - Vector(0, 0, 220),
        filter = function(ent) return ent ~= caster and ent ~= target end,
        mask = MASK_SOLID_BRUSHONLY,
    })
    if ground.Hit and not ground.HitSky then
        if not ArriveeAtteignable(caster, target, ground.HitPos) then return caster:GetPos() end
        return ground.HitPos
    end

    return caster:GetPos()
end

local function ApplyFlashHit(caster, target, cfg)
    if not IsValid(caster) or not IsValid(target) then return end
    if target:IsPlayer() and not target:Alive() then return end

    local tpPos = FindTeleportBehind(caster, target, cfg)
    caster:SetPos(tpPos)

    local look = target:WorldSpaceCenter() - tpPos
    look.z = 0
    if look:LengthSqr() > 1 then
        caster:SetEyeAngles(Angle(0, look:Angle().y, 0))
    end

    local dmg = tonumber(cfg.damage) or 70
    if CombatDamage and CombatDamage.ApplyPhysical then
        CombatDamage:ApplyPhysical(caster, target, dmg)
    else
        target:TakeDamage(dmg, caster, caster)
    end

    if target.Ark_Stun then
        target:Ark_Stun(STUN_TIME, caster)
    end
    play3DSoundAt50m(target:WorldSpaceCenter(), SND_FLASH_ATTACK)
    target:EmitSound("physics/flesh/flesh_impact_hard" .. math.random(1, 5) .. ".wav", 80, 100)

    local bodyCenter = target:GetPos() + Vector(0, 0, target:OBBCenter().z)
    ParticleEffect("arkaia_hit10", bodyCenter, caster:EyeAngles(), nil)
    ParticleEffect("arkaia_martialhit_heavy_slowhelper_1_2", bodyCenter, caster:EyeAngles(), nil)
    ParticleEffect("arkaia_martialhit_heavy_slowhelper_1_2", bodyCenter + Vector(0, 0, 8), caster:EyeAngles(), nil)

    if target:IsPlayer() then
        net.Start(NET_SLASH)
        net.WriteUInt(math.random(1, SLASH_MAX), 2)
        net.Send(target)
    end
end

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end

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

    if not ARK_TryConsumeChakra or not ARK_TryConsumeChakra(ply, cfg.chakra_cost or 50) then
        return
    end
    if ARK_SetJutsuCooldown then
        ARK_SetJutsuCooldown(ply, JUTSU_ID, cfg.cooldown or 5)
    end

    local wasKenjutsu = ply:GetNWBool("InKenjutsu", false)
    startKenjutsuVisualForSpell(ply)
    local prepDelay = wasKenjutsu and 0 or KENJUTSU_DRAW_DELAY

    local castWepClass = ResolveCastWeaponClass(ply, cfg)
    EnsureSwordInHands(ply, castWepClass)
    ply.Ark_CombatFrozen = true
    local animDur = 0.75
    timer.Simple(prepDelay, function()
        if not IsValid(ply) or not ply:Alive() then return end
        EnsureSwordInHands(ply, castWepClass)
        if ARK_ANIM and ARK_ANIM.Play then
            animDur = ARK_ANIM:Play(ply, SHINOBU_FLASH_ANIM, false) or animDur
        end
        net.Start(NET_CAST_BW)
        net.WriteFloat(HIT_TIME)
        net.Send(ply)
    end)

    local lockTimer = "ARK_ShinobuFlashSamurai_HoldSword_" .. ply:EntIndex()
    timer.Remove(lockTimer)
    local totalLock = prepDelay + math.max(animDur, HIT_TIME) + 0.1
    timer.Create(lockTimer, 0.05, math.max(1, math.ceil(totalLock / 0.05)), function()
        if not IsValid(ply) or not ply:Alive() then
            timer.Remove(lockTimer)
            return
        end
        EnsureSwordInHands(ply, castWepClass)
    end)

    timer.Simple(prepDelay + HIT_TIME, function()
        -- 19/12 : mort, etourdi, K.O., tenu ou signes coupes pendant le geste : le coup ne part pas
        if not IsValid(ply) or not ply:Alive() or (ARK_MudrasCoupees and ARK_MudrasCoupees(ply)) then return end
        if not IsValid(target) or (target:IsPlayer() and Cache(target)) then return end
        EnsureSwordInHands(ply, castWepClass)
        ApplyFlashHit(ply, target, cfg)
    end)

    local unlockTime = prepDelay + math.max(animDur, HIT_TIME + 0.02)
    timer.Simple(unlockTime, function()
        if not IsValid(ply) then return end
        timer.Remove(lockTimer)
        ply.Ark_CombatFrozen = false
    end)
end


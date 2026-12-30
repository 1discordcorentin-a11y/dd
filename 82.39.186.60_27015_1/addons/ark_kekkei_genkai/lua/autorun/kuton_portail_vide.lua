-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/kuton_portail_vide.lua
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

local JUTSU_ID = "kuton_ph_3"
local KG_NAME = "Kuton"
local PORTAL_FX = "arkaia_nnk_blackhole_micro_double"
local PORTAL_AURA_FX = "arkaia_nnk_blackhole_micro"
local PORTAL_SOUND_COOLDOWN = 0.5
local ORIENT_KEY_WINDOW = 2.0
local PORTAL_GROUND_LIFT = 42
local PORTAL_PROJECTILE_RADIUS_PAD = 36
local SND_PLAYER_TELEPORT = "ark_sound/void_teleport.wav"
local SND_JUTSU_TELEPORT = "ark_sound/jutsu_void_teleport.wav"
local KUTON_PORTAL_SELF_BUFF_DURATION = 20
local KUTON_PORTAL_SELF_BUFF_MULT = 1.25

if SERVER then
    util.AddNetworkString("Ark_KutonPortal_OutlineAdd")
    util.AddNetworkString("Ark_KutonPortal_OutlineRemove")
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
local activePairs = activePairs or {}
local lastUseDown = lastUseDown or {}

local function createPortalFX(pos, ang, life)
    local fx = ents.Create("info_particle_system")
    if not IsValid(fx) then return nil end
    fx:SetKeyValue("effect_name", PORTAL_FX)
    fx:SetKeyValue("start_active", "1")
    fx:SetPos(pos)
    fx:SetAngles(ang or angle_zero)
    fx:Spawn()
    fx:Activate()
    fx:Fire("Start")
    fx:Fire("Stop", "", math.max(0.05, (life or 1) - 0.05))
    fx:Fire("Kill", "", math.max(0.1, life or 1))
    local aura = ents.Create("info_particle_system")
    if IsValid(aura) then
        aura:SetKeyValue("effect_name", PORTAL_AURA_FX)
        aura:SetKeyValue("start_active", "1")
        aura:SetPos(pos)
        aura:SetAngles(ang or angle_zero)
        aura:Spawn()
        aura:Activate()
        aura:Fire("Start")
        aura:Fire("Stop", "", math.max(0.05, (life or 1) - 0.05))
        aura:Fire("Kill", "", math.max(0.1, life or 1))
    end
    return fx, aura
end

local function transformVectorBetweenPortals(vec, inAng, outAng)
    local f1, r1, u1 = inAng:Forward(), inAng:Right(), inAng:Up()
    local x = vec:Dot(f1)
    local y = vec:Dot(r1)
    local z = vec:Dot(u1)
    local f2, r2, u2 = outAng:Forward(), outAng:Right(), outAng:Up()
    return (f2 * x) + (r2 * y) + (u2 * z)
end

local function transformEyeAngles(eyeAng, inAng, outAng)
    local fwd = eyeAng:Forward()
    local outFwd = transformVectorBetweenPortals(fwd, inAng, outAng)
    if outFwd:LengthSqr() < 1e-4 then outFwd = outAng:Forward() end
    return outFwd:Angle()
end

function ARK_KutonPortal_TransformRay(startPos, endPos, caster)
    if not startPos or not endPos then return nil end
    local seg = endPos - startPos
    local segLen = seg:Length()
    if segLen < 1e-3 then return nil end
    local inDir = seg / segLen

    local best = nil
    local bestT = math.huge
    local bestFrom, bestTo

    local function testCross(portalFrom, portalTo, radius)
        local n = portalFrom.ang:Forward()
        local d0 = n:Dot(startPos - portalFrom.pos)
        local d1 = n:Dot(endPos - portalFrom.pos)
        if math.abs(d0 - d1) < 1e-6 then return end
        if d0 > 0 and d1 > 0 then return end
        if d0 < 0 and d1 < 0 then return end

        local t = d0 / (d0 - d1)
        if t < 0 or t > 1 then return end

        local hit = startPos + seg * t
        local effectiveRadius = (radius or 72) + PORTAL_PROJECTILE_RADIUS_PAD
        if hit:DistToSqr(portalFrom.pos) > (effectiveRadius * effectiveRadius) then return end

        if t < bestT then
            bestT = t
            best = hit
            bestFrom = portalFrom
            bestTo = portalTo
        end
    end

    for _, pair in pairs(activePairs) do
        if pair and pair.entry and pair.exit then

            testCross(pair.entry, pair.exit, pair.radius)
            testCross(pair.exit, pair.entry, pair.radius)
        end
    end

    if not best or not bestFrom or not bestTo then return nil end

    local outDir = transformVectorBetweenPortals(inDir, bestFrom.ang, bestTo.ang)
    if outDir:LengthSqr() < 1e-6 then return nil end
    outDir:Normalize()

    local remain = segLen * (1 - bestT)
    if remain <= 1 then return nil end

    local outStart = bestTo.pos + bestTo.ang:Forward() * 52
    return {
        start = outStart,
        dir = outDir,
        remaining = remain,
    }
end

-- Verdict de classe pour isProjectileCandidate, calcule UNE fois par nom de
-- classe. Le think des portails tourne a 20 Hz sur deux spheres de ~500 u : sans
-- ce cache, chaque entite non-joueur payait string.lower + StartWith + 6 find a
-- chaque passage. Le verdict n'est PAS un simple booleen : selon la classe il
-- depend encore de l'entite (proprietaire joueur, vitesse), d'ou trois etats.
local CLASS_ALWAYS = 1        -- jutsu_*, ent_* avec un mot-cle projectile
local CLASS_OWNER_OR_VEL = 2  -- base_anim, ent_* sans mot-cle : oui si owner joueur, sinon test vitesse
local CLASS_VELOCITY = 3      -- tout le reste : seul le test de vitesse decide
local classVerdict = {}

local function computeClassVerdict(rawCls)
    local cls = string.lower(rawCls or "")

    if cls == "base_anim" then return CLASS_OWNER_OR_VEL end
    if string.StartWith(cls, "jutsu_") then return CLASS_ALWAYS end
    if string.StartWith(cls, "ent_") then
        if (string.find(cls, "project", 1, true)
            or string.find(cls, "rocket", 1, true)
            or string.find(cls, "bullet", 1, true)
            or string.find(cls, "dragon", 1, true)
            or string.find(cls, "ball", 1, true)
            or string.find(cls, "golem", 1, true)) then
            return CLASS_ALWAYS
        end
        return CLASS_OWNER_OR_VEL
    end

    return CLASS_VELOCITY
end

local function isProjectileCandidate(ent, caster)
    if not IsValid(ent) then return false end
    if ent == caster or ent:IsPlayer() or ent:IsNPC() or ent:IsWeapon() then return false end

    -- GetClass est deja en minuscules : la cle brute suffit, string.lower ne
    -- tourne qu'au premier passage d'une classe.
    local rawCls = ent:GetClass() or ""
    local verdict = classVerdict[rawCls]
    if not verdict then
        verdict = computeClassVerdict(rawCls)
        classVerdict[rawCls] = verdict
    end

    if verdict == CLASS_ALWAYS then return true end

    if verdict == CLASS_OWNER_OR_VEL then
        local owner = ent.GetOwner and ent:GetOwner() or nil
        if IsValid(owner) and owner:IsPlayer() then return true end
    end

    local v = ent.GetVelocity and ent:GetVelocity() or vector_origin
    return v:LengthSqr() > (220 * 220)
end

local function passEntityThroughPortal(ent, fromPortal, toPortal, pair)
    if not IsValid(ent) then return end

    local pairCaster = pair and pair.caster or nil

    local vel = ent.GetVelocity and ent:GetVelocity() or vector_origin
    local outVel = transformVectorBetweenPortals(vel, fromPortal.ang, toPortal.ang)
    local outPos = toPortal.pos + toPortal.ang:Forward() * 52

    if ent:IsPlayer() then
        local isCaster = IsValid(pairCaster) and ent == pairCaster
        ent:SetPos(outPos + Vector(0, 0, 8))
        ent:SetGroundEntity(nil)
        ent:SetVelocity(-ent:GetVelocity())

        ent:SetVelocity(vel)

        if isCaster then
            ent:SetNWFloat("Ark_KutonPortalSelfBuffMult", KUTON_PORTAL_SELF_BUFF_MULT)
            ent:SetNWFloat("Ark_KutonPortalSelfBuffEnd", CurTime() + KUTON_PORTAL_SELF_BUFF_DURATION)
        end

        local sndCd = ent:GetNWFloat("Ark_KutonPortalSndCD", 0)
        if sndCd <= CurTime() then
            local level = math.Clamp(75 + (((fromPortal.radius or 72) * 2) / 40), 75, 511)
            sound.Play(SND_PLAYER_TELEPORT, outPos, level, 100, 1)
            ent:SetNWFloat("Ark_KutonPortalSndCD", CurTime() + PORTAL_SOUND_COOLDOWN)
        end
    else
        ent:SetPos(outPos)
        if ent.SetAngles then ent:SetAngles(transformEyeAngles(ent:GetAngles(), fromPortal.ang, toPortal.ang)) end
        if ent.SetVelocity then
            ent:SetVelocity(-ent:GetVelocity())
            ent:SetVelocity(outVel)
        end
        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then phys:SetVelocity(outVel) end

        local owner = ent.GetOwner and ent:GetOwner() or nil
        if IsValid(owner) and owner:IsPlayer() and IsValid(pairCaster) and owner == pairCaster then
            local perPass = (pair and pair.projPassBonus) or 1
            local maxMult = (pair and pair.projMultMax) or 2
            ent.Ark_KutonPortalPassCount = math.max(0, math.floor(tonumber(ent.Ark_KutonPortalPassCount) or 0)) + 1
            ent.Ark_KutonPortalOutgoingDmgMult = math.min(1 + ent.Ark_KutonPortalPassCount * perPass, maxMult)
            ent.Ark_KutonPortalLastPassAt = CurTime()
            ent.Ark_KutonPortalBoostExpireAt = CurTime() + ((pair and pair.projBoostDuration) or 20)
            ent.Ark_KutonPortalSpellName = ent.Ark_KutonPortalSpellName
                or string.Trim((ent.PrintName and tostring(ent.PrintName) or ent:GetClass() or "Spell"):gsub("_", " "))

            owner.Ark_KutonPortalInflictors = owner.Ark_KutonPortalInflictors or {}
            owner.Ark_KutonPortalInflictors[ent:EntIndex()] = {
                ent = ent,
                t = CurTime()
            }
        end

        ent.Ark_KutonPortalSndCD = ent.Ark_KutonPortalSndCD or 0
        if ent.Ark_KutonPortalSndCD <= CurTime() then
            local level = math.Clamp(75 + (((fromPortal.radius or 72) * 2) / 40), 75, 511)
            sound.Play(SND_JUTSU_TELEPORT, outPos, level, 100, 1)
            ent.Ark_KutonPortalSndCD = CurTime() + PORTAL_SOUND_COOLDOWN
        end
    end
end

local function removePair(pair)
    if not pair then return end
    if IsValid(pair.entry.fx) then pair.entry.fx:Remove() end
    if IsValid(pair.entry.auraFx) then pair.entry.auraFx:Remove() end
    if IsValid(pair.exit.fx) then pair.exit.fx:Remove() end
    if IsValid(pair.exit.auraFx) then pair.exit.auraFx:Remove() end
    timer.Remove(pair.timerId)
    activePairs[pair.id] = nil

    net.Start("Ark_KutonPortal_OutlineRemove")
        net.WriteString(pair.id)
    net.SendPVS(pair.entry.pos)

end

local function startPairThink(pair)
    pair._lastProjPos = pair._lastProjPos or {}
    pair._projPortalLock = pair._projPortalLock or {}
    pair._playerPortalLock = pair._playerPortalLock or {}
    -- Scratch des candidats projectile, vide a chaque passage plutot que
    -- realloue 20 fois par seconde.
    pair._nearbyProj = pair._nearbyProj or {}

    local function crossedPortalPlane(lastPos, curPos, portal, radius)
        if not lastPos or not curPos then return false end
        local n = portal.ang:Forward()
        local d0 = n:Dot(lastPos - portal.pos)
        local d1 = n:Dot(curPos - portal.pos)

        if math.abs(d0 - d1) < 1e-6 then return false end
        if d0 > 0 and d1 > 0 then return false end
        if d0 < 0 and d1 < 0 then return false end

        local t = d0 / (d0 - d1)
        if t < 0 or t > 1 then return false end
        local hit = lastPos + (curPos - lastPos) * t
        local effectiveRadius = radius + PORTAL_PROJECTILE_RADIUS_PAD
        return hit:DistToSqr(portal.pos) <= (effectiveRadius * effectiveRadius)
    end

    -- Une seule FindInSphere par portail (rayon projectile, strict sur-ensemble
    -- de l'ancienne petite sphere joueurs a radius + 24) : les joueurs y sont
    -- traites sur place, le reste alimente les candidats projectile. Le test de
    -- toucher reste NearestPoint (boite englobante), pas l'origine : un joueur
    -- dont les pieds sont hors du rayon peut avoir sa hull dedans.
    local function scanPortal(portal, other, lockHere, lockThere, nearbyProj)
        local playerBandSqr = (pair.radius + 24) * (pair.radius + 24)
        local touchSqr = pair.radius * pair.radius
        for _, ent in ipairs(ents.FindInSphere(portal.pos, pair.radius + 420)) do
            if not IsValid(ent) then continue end
            if ent:IsPlayer() then
                -- Reproduit l'ancienne petite sphere : hors de la bande de 24 u
                -- le joueur n'etait pas vu du tout, son verrou restait intact.
                local nearest = ent.NearestPoint and ent:NearestPoint(portal.pos) or ent:GetPos()
                local distSqr = nearest:DistToSqr(portal.pos)
                if distSqr > playerBandSqr then continue end
                local touching = distSqr <= touchSqr
                local idx = ent:EntIndex()
                local lock = pair._playerPortalLock[idx]
                if lock == lockHere and touching then
                    continue
                elseif lock == lockHere then
                    pair._playerPortalLock[idx] = nil
                end
                if touching and ent:Alive() then
                    passEntityThroughPortal(ent, portal, other, pair)
                    pair._playerPortalLock[idx] = lockThere
                end
            elseif isProjectileCandidate(ent, pair.caster) then
                nearbyProj[ent] = true
            end
        end
    end

    timer.Create(pair.timerId, 0.05, 0, function()
        if CurTime() > pair.endTime then
            removePair(pair)
            return
        end

        local nearbyProj = pair._nearbyProj
        table.Empty(nearbyProj)
        -- L'entree est traitee entierement avant l'enumeration de la sortie :
        -- un joueur qui vient d'etre teleporte y est retrouve avec son verrou.
        scanPortal(pair.entry, pair.exit, "entry", "exit", nearbyProj)
        scanPortal(pair.exit, pair.entry, "exit", "entry", nearbyProj)

        for ent in pairs(nearbyProj) do
            if not IsValid(ent) then continue end

            local idx = ent:EntIndex()
            local curPos = ent:GetPos()
            local lastPos = pair._lastProjPos[idx]
            local lock = pair._projPortalLock[idx]
            local lockRadius = pair.radius + PORTAL_PROJECTILE_RADIUS_PAD

            if lock == "entry" then
                if curPos:DistToSqr(pair.entry.pos) <= (lockRadius * lockRadius) then
                    pair._lastProjPos[idx] = curPos
                    continue
                else
                    pair._projPortalLock[idx] = nil
                end
            elseif lock == "exit" then
                if curPos:DistToSqr(pair.exit.pos) <= (lockRadius * lockRadius) then
                    pair._lastProjPos[idx] = curPos
                    continue
                else
                    pair._projPortalLock[idx] = nil
                end
            end

            if lastPos then

                if crossedPortalPlane(lastPos, curPos, pair.entry, pair.radius) then
                    passEntityThroughPortal(ent, pair.entry, pair.exit, pair)
                    curPos = ent:GetPos()
                    pair._projPortalLock[idx] = "exit"
                elseif crossedPortalPlane(lastPos, curPos, pair.exit, pair.radius) then
                    passEntityThroughPortal(ent, pair.exit, pair.entry, pair)
                    curPos = ent:GetPos()
                    pair._projPortalLock[idx] = "entry"
                end
            end

            pair._lastProjPos[idx] = curPos
        end
    end)
end

local function spawnPortalPair(ply, cfg)
    local sid = ply:SteamID64() or ("e" .. ply:EntIndex())
    local range = cfg.range or 1400
    local duration = cfg.duration or 8
    local radius = cfg.portal_radius or 72
    local frontOffset = cfg.entry_front_offset or 95
    local eyePos = ply:GetShootPos()
    local aimVec = ply:GetAimVector():GetNormalized()

    local tr = util.TraceLine({
        start = eyePos,
        endpos = eyePos + aimVec * range,
        filter = ply,
        mask = MASK_SHOT_HULL,
    })

    local exitPos = tr.Hit and (tr.HitPos + tr.HitNormal * 18) or (eyePos + aimVec * range)
    exitPos = exitPos + Vector(0, 0, PORTAL_GROUND_LIFT)
    local orientByYaw = (ply.Ark_KutonPortalUseYawUntil or 0) > CurTime()
    local exitAng

    if orientByYaw then
        local yaw = ply:EyeAngles().y
        exitAng = Angle(0, yaw, 0)
        ply.Ark_KutonPortalUseYawUntil = nil
    else
        local faceCaster = (ply:GetPos() - exitPos)
        faceCaster.z = 0
        if faceCaster:LengthSqr() < 1e-4 then
            faceCaster = Vector(1, 0, 0)
        end
        exitAng = faceCaster:Angle()
    end

    local entryPos = ply:GetPos() + aimVec * frontOffset + Vector(0, 0, 36 + PORTAL_GROUND_LIFT)
    local entryAng = (-aimVec):Angle()

    local pairId = sid .. "_" .. tostring(math.floor(CurTime() * 100))
    local entryFx, entryAuraFx = createPortalFX(entryPos, entryAng, duration + 0.1)
    local exitFx, exitAuraFx = createPortalFX(exitPos, exitAng, duration + 0.1)

    local pair = {
        id = pairId,
        caster = ply,
        endTime = CurTime() + duration,
        radius = radius,
        projPassBonus = cfg.proj_pass_dmg_bonus or 1,
        projMultMax = cfg.proj_dmg_mult_max or 2,
        projBoostDuration = cfg.proj_boost_duration or 20,
        timerId = "ark_kuton_portal_pair_" .. pairId,
        entry = { pos = entryPos, ang = entryAng, fx = entryFx, auraFx = entryAuraFx, radius = radius },
        exit = { pos = exitPos, ang = exitAng, fx = exitFx, auraFx = exitAuraFx, radius = radius },
    }

    activePairs[pairId] = pair
    startPairThink(pair)

    net.Start("Ark_KutonPortal_OutlineAdd")
        net.WriteString(pairId)
        net.WriteVector(entryPos)
        net.WriteVector(exitPos)
        net.WriteFloat(radius)
        net.WriteFloat(CurTime() + duration)
    net.SendPVS(entryPos)

    if not ply:OnGround() then
        passEntityThroughPortal(ply, pair.entry, pair.exit, pair)

        local idx = ply:EntIndex()
        pair._playerPortalLock = pair._playerPortalLock or {}
        pair._playerPortalLock[idx] = "exit"
    end
end

if CLIENT then
    net.Receive("ARK_KutonPortalSpellBonusHUD", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        lp.ARK_KutonPortalHUD = net.ReadString()
    end)
end

if SERVER then
    util.AddNetworkString("ARK_KutonPortalSpellBonusHUD")

    CreateConVar("ark_kuton_portal_boost_range", "600", FCVAR_ARCHIVE,
        "Distance max (HU) entre l'entité boostée par le portail et la victime pour que le multiplicateur s'applique", 0, 5000)

    hook.Add("PlayerDeath", "Ark_KutonPortal_DeathCleanup", function(ply)
        if not IsValid(ply) then return end
        ply.Ark_KutonPortalInflictors = nil
        -- guard : ces clés ne sont pas dans ARK_NV, on évite d'écrire des NW natives
        -- pour les joueurs qui n'ont jamais eu le buff
        if ply:GetNWFloat("Ark_KutonPortalSelfBuffEnd", 0) ~= 0 then
            ply:SetNWFloat("Ark_KutonPortalSelfBuffEnd", 0)
            ply:SetNWFloat("Ark_KutonPortalSelfBuffMult", 1)
        end
        for _, pair in pairs(activePairs) do
            if pair.caster == ply then
                removePair(pair)
            end
        end
    end)

    local function sendKutonPortalHud(ply, body)
        if ply._kuton_portal_hud_last == body then return end
        ply._kuton_portal_hud_last = body
        net.Start("ARK_KutonPortalSpellBonusHUD")
        net.WriteString(body)
        net.Send(ply)
    end

    local function updateKutonPortalSpellHud(ply)
        if not IsValid(ply) then return end
        local cache = ply.Ark_KutonPortalInflictors
        if not istable(cache) then
            sendKutonPortalHud(ply, "")
            return
        end

        local byName = {}
        local any = false
        for k, payload in pairs(cache) do
            local ent = istable(payload) and payload.ent or payload
            if not IsValid(ent) or (tonumber(ent.Ark_KutonPortalBoostExpireAt) or 0) <= CurTime() then
                cache[k] = nil
            else
                any = true
                local mult = tonumber(ent.Ark_KutonPortalOutgoingDmgMult) or 1
                if mult > 1 then
                    local name = ent.Ark_KutonPortalSpellName or ent:GetClass() or "Spell"
                    local prev = byName[name]
                    if not prev or mult > prev then
                        byName[name] = mult
                    end
                end
            end
        end

        if not any then
            ply.Ark_KutonPortalInflictors = nil
            sendKutonPortalHud(ply, "")
            return
        end

        local lines = {}
        for name, mult in pairs(byName) do
            lines[#lines + 1] = string.format("%s : x%.2f", name, mult)
        end
        table.sort(lines)
        sendKutonPortalHud(ply, table.concat(lines, "\n"))
    end

    timer.Create("Ark_KutonPortal_OwnerHudDecay", 0.5, 0, function()
        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) then continue end
            local selfBuffEnd = ply:GetNWFloat("Ark_KutonPortalSelfBuffEnd", 0)
            if selfBuffEnd > 0 and selfBuffEnd <= CurTime() then
                ply:SetNWFloat("Ark_KutonPortalSelfBuffEnd", 0)
                ply:SetNWFloat("Ark_KutonPortalSelfBuffMult", 1)
            end
            updateKutonPortalSpellHud(ply)
        end
    end)

    ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
        if not IsValid(ply) then return end
        local lvl = (ARK_GetJutsuLevel and ARK_GetJutsuLevel(ply, JUTSU_ID)) or 1
        local cfg = ARK_KG_SV and ARK_KG_SV.GetJutsuConfig and ARK_KG_SV.GetJutsuConfig(KG_NAME, JUTSU_ID, lvl)
        if not cfg then return end

        if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JUTSU_ID) then
            return
        end

        if not ARK_TryConsumeChakra or not ARK_TryConsumeChakra(ply, cfg.chakra_cost or 320) then
            return
        end

        if ARK_SetJutsuCooldown then
            ARK_SetJutsuCooldown(ply, JUTSU_ID, cfg.cooldown or 95)
        end

        ply:SetNWBool("IsMudrasActive", true)
        ply.Ark_CombatFrozen = true
        ply:EmitSound("ark_sound/ark_fast_mudras.wav", 75, 100, 1, CHAN_AUTO)

        local mudraDur = 1.35
        if ARK_ANIM and ARK_ANIM.Play then
            mudraDur = ARK_ANIM:Play(ply, "ark_jutsus_mudras") or mudraDur
        end

        timer.Simple(mudraDur, function()
            if not IsValid(ply) or not ply:Alive() then return end
            ply:SetNWBool("IsMudrasActive", false)
            ply.Ark_CombatFrozen = false
            if ARK_MudrasCoupees and ARK_MudrasCoupees(ply) then return end
            spawnPortalPair(ply, cfg)
        end)
    end

    -- 09/12/2026 (CPU du principal) : memoire de la touche E tenue par joueur, et non plus par SteamID64 formate a
    -- chaque commande de chaque joueur. Une entree par joueur, comme avant.
    hook.Add("StartCommand", "Ark_KutonPortal_OrientOnUse", function(ply, cmd)
        if not IsValid(ply) then return end
        local isDown = cmd:KeyDown(IN_USE)
        local wasDown = lastUseDown[ply] == true
        lastUseDown[ply] = isDown

        if isDown and not wasDown then
            -- Var serveur simple : lue uniquement par spawnPortalPair (serveur).
            -- En NW, chaque appui E de chaque joueur flushait un timestamp au reseau.
            ply.Ark_KutonPortalUseYawUntil = CurTime() + ORIENT_KEY_WINDOW
        end
    end)

    hook.Add("PlayerDisconnected", "Ark_KutonPortal_DisconnectCleanup", function(ply)
        lastUseDown[ply] = nil
        for id, pair in pairs(activePairs) do
            if pair.caster == ply then
                removePair(pair)
                activePairs[id] = nil
            end
        end
    end)
end


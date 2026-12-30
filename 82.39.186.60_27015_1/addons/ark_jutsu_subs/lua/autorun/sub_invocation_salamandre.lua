-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_invocation_salamandre.lua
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

-- ───────────────────────────────────────────────────────────────

-- Hébergé par arkaia-community.com
-- Tous droits réservés. Toute reproduction, distribution ou
-- modification de ce code est strictement interdite sans une
-- autorisation par Slayn écrite préalable.
-- ───────────────────────────────────────────────────────────────

local JUTSU_ID = "sub_invocation_salamandre"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

if SERVER then
    util.AddNetworkString("Ark_Salamandre_Particle")
    util.AddNetworkString("Ark_Salamandre_ParticleStop")
    util.AddNetworkString("Ark_Salamandre_Tir")
end

local FX_HIT = "arkaia_hit_salamandre_2"

-- L'ARRET D'UNE BOUCLE SE BROADCAST, JAMAIS EN PVS.
--
-- Il doit atteindre tous ceux qui ont recu le DEPART, pas ceux qui se trouvent a
-- portee au moment de l'arret : la victime a bouge entre-temps, et un client sorti
-- du PVS garderait la particule collee pour toujours (OPTIMISATION.md §6).
--
-- Declaree avant BroadcastParticle, qui l'appelle.
local function StopBroadcastParticle(sName, eEntity)
    if not SERVER then return end
    if not IsValid(eEntity) then return end

    net.Start("Ark_Salamandre_ParticleStop")
        net.WriteString(sName)
        net.WriteEntity(eEntity)
    net.Broadcast()
end

-- `pSauf` : un joueur qui ne recoit PAS l'effet (le cavalier, assis dans son
-- propre nuage, n'y voyait plus rien ; les autres le voient toujours).
local function BroadcastParticle(sName, iAttachType, eEntity, iAttachment, fDuration, pSauf)
    if not SERVER then return end
    if not IsValid(eEntity) then return end

    net.Start("Ark_Salamandre_Particle")
        net.WriteString(sName)
        net.WriteUInt(iAttachType, 4)
        net.WriteEntity(eEntity)
        net.WriteUInt(iAttachment or 0, 8)
    if IsValid(pSauf) then
        local rf = RecipientFilter()
        rf:AddPVS(eEntity:GetPos())
        rf:RemovePlayer(pSauf)
        net.Send(rf)
    else
        net.SendPVS(eEntity:GetPos())
    end

    -- Sans duree, la particule vit jusqu'a ce que quelqu'un l'arrete. C'est bon
    -- pour un effet porte par une entite qui disparait (projectile, nuage), pas
    -- pour un effet pose sur un JOUEUR : lui reste, et l'effet avec.
    if fDuration and fDuration > 0 then
        timer.Simple(fDuration, function()
            StopBroadcastParticle(sName, eEntity)
        end)
    end
end

-- L'impact de poison sur une victime : toujours borne dans le temps. Une
-- victime qui le porte deja ne le recoit pas une seconde fois : le nuage et la
-- zone frappent toutes les demi-secondes, et chaque coup renvoyait un depart
-- PVS et un arret diffuse a tous (l'anti-spam reseau sautait a 31 messages/s).
local function HitParticle(pVictim, stats)
    if not IsValid(pVictim) then return end
    local now = CurTime()
    if (pVictim.Ark_SalaHitFxFin or 0) > now then return end
    local fDuree = (stats and tonumber(stats.hit_fx_duration)) or 2.5
    pVictim.Ark_SalaHitFxFin = now + fDuree
    BroadcastParticle(FX_HIT, PATTACH_ABSORIGIN_FOLLOW, pVictim, 0, fDuree)
end

if CLIENT then
    net.Receive("Ark_Salamandre_Particle", function()
        local sName = net.ReadString()
        local iAttachType = net.ReadUInt(4)
        local eEntity = net.ReadEntity()
        local iAttachment = net.ReadUInt(8)

        if IsValid(eEntity) then
            ParticleEffectAttach(sName, iAttachType, eEntity, iAttachment)
        end
    end)

    -- LE TIR PART DE CE QUE LE JOUEUR VISE A L'ECRAN (22 octobre 2026, report :
    -- « clic gauche et droit vont un peu au-dessus de la ou je regarde »).
    -- Monte, la camera est loin derriere et au-dessus de la bete (et le style de
    -- camera, propre a chaque joueur, peut encore l'incliner) : le serveur ne la
    -- connait pas. On lui envoie donc, au clic, l'origine et la direction de la
    -- vue reellement rendue (EyePos/EyeAngles cote client = la camera).
    hook.Add("KeyPress", "Ark_Salamandre_Tir", function(ply, key)
        if key ~= IN_ATTACK and key ~= IN_ATTACK2 then return end
        if ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
        if not ply:GetNWBool("Ark_IsSalamandreMount", false) then return end
        net.Start("Ark_Salamandre_Tir")
            net.WriteBool(key == IN_ATTACK2)
            net.WriteVector(EyePos())
            net.WriteNormal(EyeAngles():Forward())
        net.SendToServer()
    end)

    net.Receive("Ark_Salamandre_ParticleStop", function()
        local sName = net.ReadString()
        local eEntity = net.ReadEntity()

        -- net.ReadEntity rend NULL quand l'entite n'est pas repliquee chez ce
        -- client : il n'a alors aucune particule dessus, rien a arreter.
        if not IsValid(eEntity) then return end
        if eEntity.StopParticlesNamed then
            eEntity:StopParticlesNamed(sName)
        end
    end)
end

if SERVER then

local MOUNT_DISTANCE = 200

-- LES ATTAQUES SUIVENT LA PUISSANCE DE LA BETE (22 octobre 2026, report : « le
-- souffle ne fait rien »). Chaque attaque montee a une valeur fixe en config,
-- calee sur damage_attack du meme niveau (balle 80 pour 300, souffle 10 par
-- tick...). Le panneau a releve damage_attack (645 a 1 500 en prod) sans toucher
-- aux attaques : seule la melee en profitait, et le souffle restait a 10 par
-- tick, rien sur des joueurs a plusieurs milliers de PV. Une attaque garde donc
-- sa proportion : valeur de config x (damage_attack en vigueur / damage_attack de
-- config). Une valeur reglee au panneau POUR cette attaque est prise telle quelle.
local ATTAQUES_MONTEES = { "balle_damage", "balle_poison_damage", "crachat_damage",
    "crachat_aoe_damage", "souffle_tick_damage", "zone_tick_damage" }

local function StatsMonture(ply)
    local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return nil end
    local brut = ARK_SUBJUTSU_SV.GetJutsu and ARK_SUBJUTSU_SV.GetJutsu(JUTSU_ID)
    brut = brut and brut.levels and brut.levels[lvl]
    local base, atk = brut and tonumber(brut.damage_attack), tonumber(stats.damage_attack)
    if not (base and base > 0 and atk and atk ~= base) then return stats end
    local r = atk / base
    local V = ARK_EQ and ARK_EQ.Values
    local out = {}
    for k, v in pairs(stats) do out[k] = v end
    for _, k in ipairs(ATTAQUES_MONTEES) do
        local regle = V and V[JUTSU_ID .. "_" .. k .. "_lv" .. lvl]
        if regle == nil and tonumber(out[k]) then
            out[k] = math.floor(tonumber(out[k]) * r + 0.5)
        end
    end
    return out
end
ARK_SALAMANDRE_StatsMonture = StatsMonture

-- Direction du tir depuis la gueule `vecStart` : vers le point que touche le
-- rayon de la camera du joueur (envoye au clic, voir plus haut) ; a defaut,
-- vers le point que touche le rayon des yeux. Une camera annoncee loin de la
-- bete est ignoree (on ne tire jamais d'ailleurs que de la gueule).
local CAMERA_MAX = 900
local function DirectionTir(ply, sala, vecStart)
    local aim = ply:GetAimVector()
    local origine, dir = ply:EyePos(), aim
    local v = ply.Ark_SalaVisee
    if v and v.t > CurTime() - 1 and v.o:DistToSqr(sala:GetPos()) <= CAMERA_MAX * CAMERA_MAX then
        origine, dir = v.o, v.d
    end
    local tr = util.TraceLine({
        start = origine, endpos = origine + dir * 8000,
        filter = { ply, sala }, mask = MASK_SHOT,
    })
    local vers = tr.HitPos - vecStart
    if vers:LengthSqr() < 1 then return dir end
    vers:Normalize()
    -- Point vise derriere la gueule (camera collee a un mur) : on garde la visee.
    if vers:Dot(dir) < 0.2 then return dir end
    return vers
end
ARK_SALAMANDRE_DirectionTir = DirectionTir

local function SalaDmgFromAttack(stats, key, fracOfAttack, minVal)
    minVal = minVal or 1
    if not stats then return math.max(minVal, 1) end
    local override = stats[key]
    if override ~= nil then
        return math.max(minVal, math.floor(tonumber(override) or 0))
    end
    local atk = tonumber(stats.damage_attack) or 300
    return math.max(minVal, math.floor(atk * fracOfAttack + 0.5))
end

local function CreatePoisonZone(vecPos, pOwner, stats)
    local iZoneRadius = stats.zone_radius or 150
    local iZoneDuration = stats.zone_duration or 6
    local iTickInterval = stats.zone_tick_interval or 1
    local iTickDamage = SalaDmgFromAttack(stats, "zone_tick_damage", 10 / 300)
    local iSlowAmount = stats.zone_slow_amount or 0.7
    local iSlowDuration = stats.zone_slow_duration or 2

    local eZone = ents.Create("base_anim")
    if not IsValid(eZone) then return end
    eZone:SetPos(vecPos)
    eZone:SetModel("models/hunter/plates/plate1x1.mdl")
    eZone:Spawn()
    eZone:SetNoDraw(true)
    eZone:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    eZone:SetSolid(SOLID_NONE)

    BroadcastParticle("arkaia_salamande_bullet_touch_2", PATTACH_ABSORIGIN_FOLLOW, eZone, 0)

    local sZoneTimer = ("Ark_Salamandre_PoisonZone_%i"):format(eZone:EntIndex())
    timer.Create(sZoneTimer, iTickInterval, math.floor(iZoneDuration / iTickInterval), function()
        if not IsValid(eZone) or not IsValid(pOwner) then return end
        for _, pVictim in ipairs(ents.FindInSphere(eZone:GetPos(), iZoneRadius)) do
            if not ARK_EstCibleCombat(pVictim) then continue end
            if pVictim == pOwner then continue end

            if CombatDamage and CombatDamage.ApplyJutsu then
                CombatDamage:ApplyJutsu(pOwner, pVictim, iTickDamage)
            end

            HitParticle(pVictim, stats)

            if ARK_ApplySlow then
                ARK_ApplySlow(pVictim, "salamandre_poison_zone", iSlowAmount, iSlowDuration, pOwner)
            end
        end
    end)

    timer.Simple(iZoneDuration, function()
        if IsValid(eZone) then eZone:Remove() end
        timer.Remove(sZoneTimer)
    end)
end

local function DoCrachatDePoison(ply, sala, stats)
    if not IsValid(ply) or not IsValid(sala) then return end

    local now = CurTime()
    if (ply.Ark_Salamandre_CrachatCD or 0) > now then return end
    ply.Ark_Salamandre_CrachatCD = now + (stats.crachat_cooldown or 8)

    local iDamage = SalaDmgFromAttack(stats, "crachat_damage", 100 / 300)
    local iAoeRadius = stats.crachat_aoe_radius or 200
    local iAoeDamage = SalaDmgFromAttack(stats, "crachat_aoe_damage", 50 / 300)

    local vecStart = sala:GetPos() + sala:GetForward() * 60 + Vector(0, 0, 40)
    local vecDir = DirectionTir(ply, sala, vecStart)

    local proj = ents.Create("base_anim")
    if not IsValid(proj) then return end
    proj:SetModel("models/hunter/blocks/cube075x1x075.mdl")
    proj:SetPos(vecStart)
    proj:SetAngles(vecDir:Angle())
    proj:PhysicsInit(SOLID_VPHYSICS)
    proj:SetMoveType(MOVETYPE_VPHYSICS)
    proj:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)
    proj:Spawn()
    proj:SetRenderMode(RENDERMODE_TRANSALPHA)
    proj:SetColor(Color(0, 0, 0, 0))

    BroadcastParticle("arkaia_salamandre_ball_2", PATTACH_ABSORIGIN_FOLLOW, proj, 0)

    sala:EmitSound("slayn/arkaia/arkaia_x/salamander_1.wav", 75, 100)

    local oPhys = proj:GetPhysicsObject()
    if IsValid(oPhys) then
        oPhys:EnableGravity(false)
        oPhys:SetDragCoefficient(0)
        oPhys:SetVelocity(vecDir * 1500)
    end

    local tHitPlayers = {}

    local sThinkHook = "Ark_Salamandre_Crachat_" .. proj:EntIndex()
    hook.Add("Think", sThinkHook, function()
        if not IsValid(proj) then
            hook.Remove("Think", sThinkHook)
            return
        end

        local projPos = proj:GetPos()

        local tr = util.TraceLine({
            start = projPos,
            endpos = projPos + vecDir * 40,
            filter = {ply, sala, proj}
        })

        if tr.Hit then
            for _, pVictim in ipairs(ents.FindInSphere(tr.HitPos, iAoeRadius)) do
                if not ARK_EstCibleCombat(pVictim) then continue end
                if pVictim == ply then continue end
                if tHitPlayers[pVictim:EntIndex()] then continue end
                tHitPlayers[pVictim:EntIndex()] = true

                if CombatDamage and CombatDamage.ApplyJutsu then
                    CombatDamage:ApplyJutsu(ply, pVictim, iAoeDamage)
                end

                HitParticle(pVictim, stats)
            end

            local trGround = util.TraceLine({
                start = tr.HitPos + Vector(0, 0, 10),
                endpos = tr.HitPos - Vector(0, 0, 1000),
                mask = MASK_SOLID_BRUSHONLY,
            })
            CreatePoisonZone(trGround.HitPos + Vector(0, 0, 5), ply, stats)
            proj:Remove()
            hook.Remove("Think", sThinkHook)
            return
        end

        for _, pVictim in ipairs(ents.FindInSphere(projPos, 40)) do
            if not ARK_EstCibleCombat(pVictim) then continue end
            if pVictim == ply then continue end
            if tHitPlayers[pVictim:EntIndex()] then continue end
            tHitPlayers[pVictim:EntIndex()] = true

            if CombatDamage and CombatDamage.ApplyJutsu then
                CombatDamage:ApplyJutsu(ply, pVictim, iDamage)
            end

            HitParticle(pVictim, stats)

            CreatePoisonZone(pVictim:GetPos(), ply, stats)
            proj:Remove()
            hook.Remove("Think", sThinkHook)
            return
        end
    end)

    SafeRemoveEntityDelayed(proj, 5)
    timer.Simple(5, function()
        hook.Remove("Think", sThinkHook)
    end)
end

local function DoCloudDePoison(ply, sala, stats)
    if not IsValid(ply) or not IsValid(sala) then return end

    local now = CurTime()
    if (ply.Ark_Salamandre_SouffleCD or 0) > now then return end
    if ply.Ark_Salamandre_SouffleActive then return end

    local iCloudDuration   = stats.souffle_duration or 3
    local iCloudRadius     = stats.souffle_cone_length or 275
    local iTickInterval    = stats.souffle_tick_interval or 0.5
    local iTickDamage      = SalaDmgFromAttack(stats, "souffle_tick_damage", 10 / 300)
    local iSlowAmount      = stats.souffle_slow_amount or 0.5
    local iSlowDuration    = stats.souffle_slow_duration or 1.5

    ply.Ark_Salamandre_SouffleCD = now + (stats.souffle_cooldown or 12)
    ply.Ark_Salamandre_SouffleActive = true

    sala:EmitSound("slayn/arkaia/arkaia_x/salamander_2.wav", 75, 100)

    local pCloudFX = ents.Create("base_anim")
    if IsValid(pCloudFX) then
        pCloudFX:SetModel("models/hunter/plates/plate.mdl")
        pCloudFX:SetPos(sala:GetPos() + Vector(0, 0, 40))
        pCloudFX:SetParent(sala)
        pCloudFX:Spawn()
        pCloudFX:SetNoDraw(true)
        pCloudFX:SetSolid(SOLID_NONE)

        -- Le cavalier est assis au coeur du nuage : il ne le recoit pas.
        BroadcastParticle("arkaia_cloud_salamandre_2", PATTACH_ABSORIGIN_FOLLOW, pCloudFX, 0, nil, ply)
    end

    local sCloudTimer = "Ark_Salamandre_Cloud_" .. ply:SteamID64()
    timer.Create(sCloudTimer, iTickInterval, math.floor(iCloudDuration / iTickInterval), function()
        if not IsValid(ply) or not IsValid(sala) then
            timer.Remove(sCloudTimer)
            return
        end

        local vecCenter = sala:GetPos() + Vector(0, 0, 40)

        for _, pVictim in ipairs(ents.FindInSphere(vecCenter, iCloudRadius)) do
            if not ARK_EstCibleCombat(pVictim) then continue end
            if pVictim == ply then continue end

            if CombatDamage and CombatDamage.ApplyJutsu then
                CombatDamage:ApplyJutsu(ply, pVictim, iTickDamage)
            end

            HitParticle(pVictim, stats)

            if ARK_ApplySlow then
                ARK_ApplySlow(pVictim, "salamandre_cloud", iSlowAmount, iSlowDuration, ply)
            end
        end
    end)

    timer.Simple(iCloudDuration, function()
        if IsValid(pCloudFX) then
            pCloudFX:Remove()
        end
        if IsValid(ply) then
            ply.Ark_Salamandre_SouffleActive = false
        end
        timer.Remove(sCloudTimer)
    end)
end

local function DoBalleDePoison(ply, sala, stats)
    if not IsValid(ply) or not IsValid(sala) then return end

    local now = CurTime()
    if (ply.Ark_Salamandre_BalleCD or 0) > now then return end
    ply.Ark_Salamandre_BalleCD = now + (stats.balle_cooldown or 2)

    local iDamage = SalaDmgFromAttack(stats, "balle_damage", 80 / 300)
    local iPoisonDmg = SalaDmgFromAttack(stats, "balle_poison_damage", 15 / 300)
    local iPoisonTicks = stats.balle_poison_ticks or 4
    local iPoisonInterval = stats.balle_poison_interval or 1

    local vecStart = sala:GetPos() + sala:GetForward() * 60 + Vector(0, 0, 40)
    local vecDir = DirectionTir(ply, sala, vecStart)

    local proj = ents.Create("base_anim")
    if not IsValid(proj) then return end
    proj:SetModel("models/hunter/blocks/cube075x1x075.mdl")
    proj:SetPos(vecStart)
    proj:SetAngles(vecDir:Angle())
    proj:PhysicsInit(SOLID_VPHYSICS)
    proj:SetMoveType(MOVETYPE_VPHYSICS)
    proj:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)
    proj:Spawn()
    proj:SetRenderMode(RENDERMODE_TRANSALPHA)
    proj:SetColor(Color(0, 0, 0, 0))

    BroadcastParticle("arkaia_salamandre_ball_2", PATTACH_ABSORIGIN_FOLLOW, proj, 0)

    sala:EmitSound("slayn/arkaia/arkaia_x/salamander_1.wav", 75, 80)

    local oPhys = proj:GetPhysicsObject()
    if IsValid(oPhys) then
        oPhys:EnableGravity(false)
        oPhys:SetDragCoefficient(0)
        oPhys:SetVelocity(vecDir * 2000)
    end

    local tHitPlayers = {}

    local sThinkHook = "Ark_Salamandre_Balle_" .. proj:EntIndex()
    hook.Add("Think", sThinkHook, function()
        if not IsValid(proj) then
            hook.Remove("Think", sThinkHook)
            return
        end

        local projPos = proj:GetPos()

        local tr = util.TraceLine({
            start = projPos,
            endpos = projPos + vecDir * 30,
            filter = {ply, sala, proj}
        })

        if tr.Hit then
            proj:Remove()
            hook.Remove("Think", sThinkHook)
            return
        end

        for _, pVictim in ipairs(ents.FindInSphere(projPos, 35)) do
            if not ARK_EstCibleCombat(pVictim) then continue end
            if pVictim == ply then continue end
            if tHitPlayers[pVictim:EntIndex()] then continue end
            tHitPlayers[pVictim:EntIndex()] = true

            if CombatDamage and CombatDamage.ApplyJutsu then
                CombatDamage:ApplyJutsu(ply, pVictim, iDamage)
            end

            HitParticle(pVictim, stats)

            local sPoisonTimer = "Ark_Salamandre_Poison_" .. pVictim:EntIndex() .. "_" .. now
            timer.Create(sPoisonTimer, iPoisonInterval, iPoisonTicks, function()
                if not IsValid(pVictim) or not IsValid(ply) then
                    timer.Remove(sPoisonTimer)
                    return
                end

                if CombatDamage and CombatDamage.ApplyJutsu then
                    CombatDamage:ApplyJutsu(ply, pVictim, iPoisonDmg)
                end

                HitParticle(pVictim, stats)
            end)

            proj:Remove()
            hook.Remove("Think", sThinkHook)
            return
        end
    end)

    SafeRemoveEntityDelayed(proj, 4)
    timer.Simple(4, function()
        hook.Remove("Think", sThinkHook)
    end)
end

local function RemoveSalamandre(ply)
    if not IsValid(ply) then return end

    local sala = ply.Ark_SalamandreEntity
    if IsValid(sala) then
        BroadcastParticle("arkaia_smoke_ayatsuri_4", PATTACH_ABSORIGIN_FOLLOW, sala, 0)
        sala:EmitSound("slayn/arkaia/arkaia_bakuton/invocation_bigbird.wav", 75, 100)

        if sala.IsMounted then
            sala:Dismount()
        end

        SafeRemoveEntityDelayed(sala, 0.3)
    end

    timer.Remove("Ark_Salamandre_Cloud_" .. ply:SteamID64())
    ply.Ark_Salamandre_SouffleActive = false

    ply.Ark_SalamandreEntity = nil
    if ARK_StopDuration then ARK_StopDuration(ply, JUTSU_ID) end
    timer.Remove("Ark_Salamandre_Duration_" .. ply:SteamID64())
end

local function SpawnSalamandre(ply, stats, lvl)
    if not IsValid(ply) then return end

    if IsValid(ply.Ark_SalamandreEntity) then
        ply.Ark_SalamandreEntity:Remove()
    end

    local spawnPos = ply:GetPos() + ply:GetRight() * 120 + Vector(0, 0, 20)

    local sala = ents.Create("ent_ark_salamandre")
    if not IsValid(sala) then
        return
    end

    sala:SetPos(spawnPos)
    sala:SetAngles(Angle(0, ply:EyeAngles().y, 0))
    sala:SetOwner(ply)
    sala:Spawn()
    sala:Activate()

    sala:SetupFromStats(stats, lvl)

    -- PV a zero : meme sortie que la fin de duree, pour que monture, timers et
    -- jauge de duree tombent avec elle.
    sala.SurTombee = function(ent)
        if IsValid(ply) and ply.Ark_SalamandreEntity == ent then
            RemoveSalamandre(ply)
        elseif IsValid(ent) then
            ent:Remove()
        end
    end

    ply.Ark_SalamandreEntity = sala

    BroadcastParticle("arkaia_smoke_ayatsuri_4", PATTACH_ABSORIGIN_FOLLOW, sala, 0)
    ply:EmitSound("slayn/arkaia/arkaia_bakuton/invocation_bigbird.wav", 75, 100)

    BroadcastParticle("arkaia_ermitesalamandre", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

    local duration = stats.duration or 60
    if ARK_StartDuration then
        ARK_StartDuration(ply, JUTSU_ID, "Invocation Salamandre Nv." .. (lvl or 1), duration, {200, 100, 40})
    end

    timer.Create("Ark_Salamandre_Duration_" .. ply:SteamID64(), duration, 1, function()
        RemoveSalamandre(ply)
    end)
end

-- Garde serveur des actions de l'invocation : le blocage des touches sous
-- etourdissement, controle ou KO n'existe que chez le client. Descendre de
-- la monture reste toujours possible.
local function FormePeutAgir(ply)
    if not ply:Alive() or ply:GetNWBool("Ark_KO", false) or ply:GetNWBool("IsStunned", false) then return false end
    if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "attack") then return false end
    -- 18/12/2026 (relais : « etourdi = aucun ordre » aux invocations) : tout ce qui coupe ses signes (sommeil, peur,
    -- silence, prise, prison...) lui retire aussi les ordres a la bete
    if ARK_SignesInterrompus and ARK_SignesInterrompus(ply) then return false end
    return true
end

hook.Add("KeyPress", "Ark_Salamandre_Input_" .. JUTSU_ID, function(ply, key)
    local sala = ply.Ark_SalamandreEntity
    if not IsValid(sala) then return end

    if key == IN_JUMP then
        if sala.IsMounted then
            sala:Dismount()
        end
        return
    end

    if key ~= IN_USE and key ~= IN_ATTACK and key ~= IN_ATTACK2 and key ~= IN_RELOAD then return end
    if not FormePeutAgir(ply) then return end

    if key == IN_USE then
        if not sala.IsMounted then
            local dist = ply:GetPos():Distance(sala:GetPos())
            if dist <= MOUNT_DISTANCE then
                sala:Mount(ply)
            end
        else
            local stats = StatsMonture(ply)
            if stats then
                DoCloudDePoison(ply, sala, stats)
            end
        end
        return
    end
    -- Clic gauche / droit : tires a la reception du rayon de la camera
    -- (Ark_Salamandre_Tir), envoye par le client au meme clic.
end)

net.Receive("Ark_Salamandre_Tir", function(_, ply)
    if not IsValid(ply) then return end
    local droit = net.ReadBool()
    local o, d = net.ReadVector(), net.ReadNormal()
    local sala = ply.Ark_SalamandreEntity
    if not IsValid(sala) or not sala.IsMounted or not FormePeutAgir(ply) then return end
    ply.Ark_SalaVisee = { o = o, d = d, t = CurTime() }
    local stats = StatsMonture(ply)
    if not stats then return end
    if droit then DoCrachatDePoison(ply, sala, stats) else DoBalleDePoison(ply, sala, stats) end
end)

hook.Add("PlayerDeath", "Ark_Salamandre_Death_" .. JUTSU_ID, function(ply)
    if IsValid(ply.Ark_SalamandreEntity) then
        RemoveSalamandre(ply)
    end
end)

hook.Add("PlayerDisconnected", "Ark_Salamandre_DC_" .. JUTSU_ID, function(ply)
    if IsValid(ply.Ark_SalamandreEntity) then
        RemoveSalamandre(ply)
    end
end)

-- Montee, la salamandre se tient sur la position de son cavalier : les coups
-- qui la visent touchent le joueur. Ils partent dans les PV de la bete tant
-- qu'il lui en reste (ARK_PreDamageAbsorb, le seul point qui voit un coup AVANT
-- que la vie du joueur soit ecrite), comme le basilic du Karatachi.
hook.Add("ARK_PreDamageAbsorb", "Ark_Salamandre_PV_" .. JUTSU_ID, function(target, amount, attacker, _, dmgType)
    if not IsValid(target) or not target:IsPlayer() then return end
    local sala = target.Ark_SalamandreEntity
    if not IsValid(sala) or not sala.IsMounted or not sala.EncaisserCoup then return end
    if sala:EncaisserCoup(amount, attacker, dmgType) then return true end
end)

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return end

    if IsValid(ply.Ark_SalamandreEntity) then
        local sala = ply.Ark_SalamandreEntity

        if sala.IsMounted then
            sala:Dismount()
            return
        end

        RemoveSalamandre(ply)
        return
    end

    if ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end

    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then
        return
    end

    ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)

    local dur = 1
    if ARK_ANIM and ARK_ANIM.Play then
        dur = ARK_ANIM:Play(ply, "ark_senju") or 1
    end

    ply.Ark_AnimLocked = CurTime() + dur

    BroadcastParticle("arkaia_ermitesalamandre", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

    timer.Simple(dur, function()
        if IsValid(ply) then
            SpawnSalamandre(ply, stats, lvl)
        end
    end)
end

end


-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/ranton_noir_total.lua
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

local JUTSU_ID = "ranton_5"
local KG_NAME = "Ranton"
local SOUND_LEVEL_50M = 90
local SND_SMOKE_ZONE = "ark_sound/ranton/smoke_zone.wav"

-- La fumee de la zone est dessinee par chaque client (cl_ranton_noir_total.lua),
-- qui la masque quand sa camera est dedans : lanceur et ennemis y voient clair.
-- 0 = coupe-circuit de session, la fumee reste opaque partout comme avant.
CreateConVar("ark_ranton_noir_vue_interieure", "1", FCVAR_REPLICATED,
    "Noir Total : 1 = on voit a l'interieur de la zone, 0 = fumee opaque partout")

if not SERVER then return end

function ARK_RantonNoirTotal_End(ply)
    if not IsValid(ply) then return end

    local hasStorms = ply.Ark_RantonNoir_Storms and #ply.Ark_RantonNoir_Storms > 0
    if not ply.Ark_RantonNoir_Active and not IsValid(ply.Ark_RantonNoir_ZoneFx) and not hasStorms then return end

    local eidx = ply:EntIndex()
    ply.Ark_RantonNoir_Active = false
    ply:SetNWBool("Ark_RantonNoir_Active", false)

    timer.Remove("Ark_RantonNoir_Tick_" .. eidx)

    if ARK_StopDuration then
        ARK_StopDuration(ply, JUTSU_ID)
    end

    if IsValid(ply.Ark_RantonNoir_ZoneFx) then
        ply.Ark_RantonNoir_ZoneFx:StopSound(SND_SMOKE_ZONE)
        ply.Ark_RantonNoir_ZoneFx:Fire("Stop", "", 0)
        ply.Ark_RantonNoir_ZoneFx:Fire("Kill", "", 0.12)
        ply.Ark_RantonNoir_ZoneFx = nil
    end

    if ply.Ark_RantonNoir_Storms then
        for _, e in ipairs(ply.Ark_RantonNoir_Storms) do
            if IsValid(e) then
                e:Fire("Stop", "", 0)
                e:Remove()
            end
        end
    end
    ply.Ark_RantonNoir_Storms = nil

    -- 19/12 : plus de StopParticles() ici : la zone, les orages (info_particle_system) et la fumee (posee par chaque
    -- client sans entite) ne sont pas sur le joueur ; l'arret general effacait toutes ses auras a la fin de la zone.

    ply.Ark_RantonNoir_Center = nil
    ply.Ark_RantonNoir_EndTime = nil
    ply.Ark_RantonNoir_Cfg = nil

    ply:SetNWVector("Ark_RantonNoir_DbgO", vector_origin)
    ply:SetNWFloat("Ark_RantonNoir_DbgR", 0)
    ply:SetNWFloat("Ark_RantonNoir_DbgZH", 0)
end

local function getCfg(ply)
    local lvl = (ARK_GetJutsuLevel and ARK_GetJutsuLevel(ply, JUTSU_ID)) or 1
    if ARK_KG_SV and ARK_KG_SV.UpdateConfig then
        ARK_KG_SV.UpdateConfig()
    end
    if not ARK_KG_SV or not ARK_KG_SV.GetJutsuConfig then return nil end
    return ARK_KG_SV.GetJutsuConfig(KG_NAME, JUTSU_ID, lvl)
end

local function inCylinder(pos, center, radius, zHalf)
    local dx = pos.x - center.x
    local dy = pos.y - center.y
    if (dx * dx + dy * dy) > radius * radius then return false end
    if math.abs(pos.z - center.z) > zHalf then return false end
    return true
end

local function enemiesInZone(owner, center, cfg)
    local r = tonumber(cfg.zone_radius) or 420
    local zh = tonumber(cfg.zone_vertical_half_height) or 140
    local list = {}
    -- Joueurs, puis mannequins d'entrainement.
    for _, pl in ipairs(ARK_CiblesCombat()) do
        if IsValid(pl) and pl ~= owner and pl:Alive() and inCylinder(pl:GetPos(), center, r, zh) then
            list[#list + 1] = pl
        end
    end
    return list
end

local function spawnStorm(owner, center, cfg)
    local pfx = cfg.storm_particle_name or "arkaia_nnk_ranton_storm"
    local zOff = tonumber(cfg.storm_spawn_z) or 12
    local pos = center + Vector(0, 0, zOff)
    local life = math.max(0.15, tonumber(cfg.storm_entity_lifetime) or 2.5)

    owner.Ark_RantonNoir_Storms = owner.Ark_RantonNoir_Storms or {}

    local e = ents.Create("info_particle_system")
    if not IsValid(e) then return end
    e:SetKeyValue("effect_name", pfx)
    e:SetKeyValue("start_active", "1")
    e:SetPos(pos)
    e:SetAngles(Angle(0, 0, 0))
    e:Spawn()
    e:Activate()
    e:Fire("Start", "", 0)
    owner.Ark_RantonNoir_Storms[#owner.Ark_RantonNoir_Storms + 1] = e
    SafeRemoveEntityDelayed(e, life)
end

local function applyHits(owner, victims, cfg)
    local dmg = tonumber(cfg.tick_damage) or 45
    local st = math.max(0, tonumber(cfg.stun_duration) or 0.8)

    for _, vic in ipairs(victims) do
        if CombatDamage and CombatDamage.ApplyJutsu then
            CombatDamage:ApplyJutsu(owner, vic, dmg)
        else
            local di = DamageInfo()
            di:SetDamage(dmg)
            di:SetAttacker(owner)
            di:SetInflictor(owner)
            di:SetDamageType(DMG_SHOCK)
            vic:TakeDamageInfo(di)
        end

        -- 19/12 : un coequipier, un esprit du meme lien ou un joueur interdit dans l'obscurite n'est plus etourdi
        -- ni charge
        local allie = ARK_AlliesProteges and ARK_AlliesProteges(owner, vic)
        if st > 0 and not allie and ARK_CC and ARK_CC.Add then
            ARK_CC.Add(vic, "stun", "ranton_5_noir_total", st, owner)
        end

        if ARK_Ranton_AddStatik and not allie then ARK_Ranton_AddStatik(owner, vic) end
    end
end

local function runTick(owner, cfg)
    if not IsValid(owner) or not owner.Ark_RantonNoir_Active then return end
    local center = owner.Ark_RantonNoir_Center
    if not center then return end

    spawnStorm(owner, center, cfg)

    local victims = enemiesInZone(owner, center, cfg)
    if #victims > 0 then
        applyHits(owner, victims, cfg)
    end
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if ply.Ark_RantonNoir_Active then
        return
    end

    local cfg = getCfg(ply)
    if not cfg then return end

    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end
    if ARK_TryConsumeChakra and not ARK_TryConsumeChakra(ply, cfg.chakra_cost) then
        return
    end
    if ARK_SetJutsuCooldown then
        ARK_SetJutsuCooldown(ply, JUTSU_ID, cfg.cooldown)
    end

    ply:SetNWBool("IsMudrasActive", true)
    ply.Ark_CombatFrozen = true
    local mudraDur = tonumber(cfg.mudra_duration) or 2
    if ARK_ANIM and ARK_ANIM.Play then
        mudraDur = ARK_ANIM:Play(ply, "ark_jutsus_mudras") or mudraDur
    end
    ply:EmitSound("ark_sound/ark_fast_mudras.wav", 75, 100, 1, CHAN_AUTO)

    timer.Simple(mudraDur, function()
        if not IsValid(ply) or not ply:Alive() then return end
        ply:SetNWBool("IsMudrasActive", false)
        ply.Ark_CombatFrozen = false
        if ARK_MudrasCoupees and ARK_MudrasCoupees(ply) then return end

        local cfgCast = getCfg(ply)
        if not cfgCast then return end

        local tr = util.TraceLine({
            start = ply:GetPos() + Vector(0, 0, 24),
            endpos = ply:GetPos() - Vector(0, 0, 4096),
            filter = ply,
            mask = MASK_SOLID
        })
        if not tr.Hit or tr.HitSky then
            return
        end

        local center = tr.HitPos + Vector(0, 0, 4)
        local zoneDur = tonumber(cfgCast.zone_duration) or 15
        local tickInt = math.max(0.25, tonumber(cfgCast.tick_interval) or 1)

        ply.Ark_RantonNoir_Active = true
        ply:SetNWBool("Ark_RantonNoir_Active", true)
        ply.Ark_RantonNoir_Center = center
        ply.Ark_RantonNoir_EndTime = CurTime() + zoneDur
        ply.Ark_RantonNoir_Cfg = cfgCast
        ply.Ark_RantonNoir_Storms = {}

        -- Lus par cl_ranton_noir_total.lua pour poser la fumee chez chaque client.
        ply:SetNWVector("Ark_RantonNoir_DbgO", center)
        ply:SetNWFloat("Ark_RantonNoir_DbgR", tonumber(cfgCast.zone_radius) or 460)
        ply:SetNWFloat("Ark_RantonNoir_DbgZH", tonumber(cfgCast.zone_vertical_half_height) or 150)
        ply:SetNWString("Ark_RantonNoir_Fumee", cfgCast.zone_smoke_particle or "arkaia_nnk_smoke_ranton")

        -- Point d'ancrage du son de zone, jamais demarre : la fumee n'est plus
        -- emise par le serveur, sinon personne ne pourrait la masquer.
        local zfx = ents.Create("info_particle_system")
        if IsValid(zfx) then
            zfx:SetKeyValue("effect_name", cfgCast.zone_smoke_particle or "arkaia_nnk_smoke_ranton")
            zfx:SetKeyValue("start_active", "0")
            zfx:SetPos(center)
            zfx:SetAngles(Angle(0, 0, 0))
            zfx:Spawn()
            zfx:Activate()
            ply.Ark_RantonNoir_ZoneFx = zfx
            -- la fin la retire avant ; filet si le lanceur part (le crochet de depart est differe et ne la voit plus)
            SafeRemoveEntityDelayed(zfx, zoneDur + 1)
        end

        if IsValid(zfx) then
            zfx:EmitSound(SND_SMOKE_ZONE, SOUND_LEVEL_50M, 100, 0.9, CHAN_STATIC)
        end

        if ARK_StartDuration then
            ARK_StartDuration(ply, JUTSU_ID, "Noir Total", zoneDur, { 40, 40, 48 })
        end

        local eidx = ply:EntIndex()
        local tid = "Ark_RantonNoir_Tick_" .. eidx

        timer.Create(tid, tickInt, 0, function()
            if not IsValid(ply) or not ply:Alive() then
                timer.Remove(tid)
                if IsValid(ply) then ARK_RantonNoirTotal_End(ply) end
                return
            end
            if not ply.Ark_RantonNoir_Active then
                timer.Remove(tid)
                ARK_RantonNoirTotal_End(ply)
                return
            end
            if CurTime() >= (ply.Ark_RantonNoir_EndTime or 0) then
                timer.Remove(tid)
                ARK_RantonNoirTotal_End(ply)
                return
            end
            runTick(ply, ply.Ark_RantonNoir_Cfg or cfgCast)
        end)
    end)
end

hook.Add("PlayerDeath", "Ark_RantonNoirTotal_Death", function(victim)
    if IsValid(victim) and victim.Ark_RantonNoir_Active then
        ARK_RantonNoirTotal_End(victim)
    end
end)

hook.Add("PlayerDisconnected", "Ark_RantonNoirTotal_DC", function(ply)
    if not IsValid(ply) then return end
    if ply.Ark_RantonNoir_Active or IsValid(ply.Ark_RantonNoir_ZoneFx) or (ply.Ark_RantonNoir_Storms and #ply.Ark_RantonNoir_Storms > 0) then
        ARK_RantonNoirTotal_End(ply)
    end
end)

print("[ARK KG] ranton_noir_total (" .. JUTSU_ID .. ") chargé")


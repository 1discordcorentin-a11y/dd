-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_marque_transposition.lua
ARK_BONTEN = ARK_BONTEN or {}

-- Le panel d'equilibrage ne voit que `levels`. Le decor de l'aureole, les sons
-- et les constantes moteur vivent dans `interne` et sont recolles ici : le code
-- lit une seule table, les equilibreurs n'en voient que la partie utile.
function ARK_BONTEN.Config(level)
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE["sub_marque_transposition"]
    local base = entry and entry.levels and entry.levels[level or 1]
    if not base then return end
    -- Cote serveur, la config passe par la copie serveur (ARK_SUBJUTSU_SV) :
    -- c'est elle qui fait foi, pas la table partagee.
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        base = ARK_SUBJUTSU_SV.GetJutsuConfig("sub_marque_transposition", level or 1) or base
        local copie = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config["sub_marque_transposition"]
        if copie and copie.interne then entry = copie end
    elseif ARK_EQ and ARK_EQ.ApplyToConfig then
        base = ARK_EQ.ApplyToConfig(base, "sub_marque_transposition", level or 1)
    end
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(entry.interne or {}) do if cfg[k] == nil then cfg[k] = v end end
    return cfg
end

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("subjutsu/cl_bonten_switch.lua")
else
    include("subjutsu/cl_bonten_switch.lua")
    return
end

local JID = "sub_marque_transposition"
local PREFIX = "ArkBonten_"
local marks, cooldowns, locks = {}, {}, {}
local zero = Vector()
util.PrecacheSound("slayn/arkaia/arkaia_sfx/hiraishin.wav")
util.AddNetworkString("ArkBontenMarque")

local function cooldownKey(p)
    return p:IsBot() and ("bot:"..p:UserID()) or p:SteamID64()
end

local function usable(p)
    return IsValid(p) and p:IsPlayer() and p:Alive() and not p:InVehicle()
        and not p:GetNWBool("Ark_KO", false) and not (ARK_IsKO and ARK_IsKO(p))
        and not (ARK_EstModeStaff and ARK_EstModeStaff(p))
end

-- Menotte, agrippe ou porte sur le dos : on ne l'echange pas, la marque reste (17/12/2026). Meme regle que le lien d'ame.
local function tenu(p)
    -- 19/12 : en cellule ou gele par le staff non plus.
    return p:GetNWBool("Ark_Cuffed", false) or p:GetNWBool("Ark_InCustody", false) or p:IsFrozen()
        or IsValid(p:GetParent()) or (p.IsCarried ~= nil and p:IsCarried()) or false
end

-- L'aureole ne part qu'au lanceur. Une variable repliquee, meme limitee au
-- voisinage, aurait fini sur l'ecran du marque : il aurait su qu'il porte une
-- marque, ce qui retire tout l'interet de la technique.
local function envoyerMarque(p, record)
    if not IsValid(p) then return end
    net.Start("ArkBontenMarque")
        net.WriteEntity(record and record.target or NULL)
        net.WriteFloat(record and record.expires or 0)
    net.Send(p)
end

local function stopAnimation(p)
    local deadline = locks[p]
    locks[p] = nil
    if not IsValid(p) or not deadline or p.Ark_AnimLocked ~= deadline then return end
    p.Ark_AnimLocked = nil
    if ARK_ANIM and ARK_ANIM.Stop then ARK_ANIM:Stop(p, true) end
end

local function animate(p, key, rate)
    if not ARK_ANIM or not ARK_ANIM.Play then return end
    local duration = ARK_ANIM:Play(p, key, false, rate)
    if duration and duration > 0 then
        locks[p] = CurTime() + duration
        p.Ark_AnimLocked = locks[p]
    end
end

local function clear(p, record, withCooldown)
    if marks[p] ~= record then return end
    marks[p] = nil
    timer.Remove(record.timer)
    envoyerMarque(p, nil)
    stopAnimation(p)
    if not IsValid(p) then return end
    ARK_StopDuration(p, JID)
    if withCooldown then
        cooldowns[cooldownKey(p)] = CurTime() + record.cfg.cooldown
        ARK_SetJutsuCooldown(p, JID, record.cfg.cooldown)
    end
end

-- Mourir rend la technique : le compte a rebours du lanceur repart de zero,
-- y compris celui pose juste avant par le nettoyage de sa propre marque.
local function resetCooldown(p)
    if not IsValid(p) then return end
    -- Rien a rendre a qui n'a jamais lance : on ne va pas poser une entree de
    -- cooldown a zero sur l'adversaire qui vient de mourir.
    if not cooldowns[cooldownKey(p)] and not ARK_IsOnCooldown(p, JID) then return end
    cooldowns[cooldownKey(p)] = nil
    ARK_SetJutsuCooldown(p, JID, 0)
    ARK_StopDuration(p, JID)
end

local function freeDestination(p, pos, pair, cfg)
    if math.abs(pos.x) >= cfg.world_limit or math.abs(pos.y) >= cfg.world_limit
        or math.abs(pos.z) >= cfg.world_limit or not util.IsInWorld(pos) then return false end
    local mins, maxs
    if p:Crouching() then mins, maxs = p:GetHullDuck() else mins, maxs = p:GetHull() end
    local tr = util.TraceHull({start=pos, endpos=pos, mins=mins, maxs=maxs, filter=pair, mask=MASK_PLAYERSOLID})
    return not tr.Hit and not tr.StartSolid and not tr.AllSolid
end

-- Le pied du joueur EST pose sur le sol, et l'autre est peut-etre accroupi,
-- sur une pente ou une marche : la boite testee pile a ses pieds ressort
-- pleine une fois sur deux, et l'echange etait refuse sans raison visible.
-- On essaie donc la place exacte, puis quelques decalages courts autour.
local ESSAIS = {
    Vector(0, 0, 0),   Vector(0, 0, 8),    Vector(0, 0, 18),
    Vector(20, 0, 8),  Vector(-20, 0, 8),  Vector(0, 20, 8),  Vector(0, -20, 8),
}

local function placeLibre(p, pos, pair, cfg)
    for _, ecart in ipairs(ESSAIS) do
        local essai = pos + ecart
        if freeDestination(p, essai, pair, cfg) then return essai end
    end
    return nil
end

local function expire(p, record)
    if marks[p] ~= record then return end
    clear(p, record, true)
    if IsValid(p) then p:ChatPrint("Bonten Switch : la marque a expire.") end
end

local function swap(p, record)
    local target, cfg = record.target, record.cfg
    if CurTime() >= record.expires then expire(p, record); return end
    if not usable(target) then clear(p, record, true); return end
    if tenu(p) then return end
    if tenu(target) or target:GetNWBool("Ark_BlockActions", false) or (ARK_CC and ARK_CC.IsBlocked(target, "jutsu"))
        or (ARK_InteractionInterdite and ARK_InteractionInterdite(p, target))   -- 19/12 : relu a l'echange
        or (ARK_IsCCImmune and ARK_IsCCImmune(target)) then
        p:ChatPrint("Bonten Switch : la cible ne peut pas etre deplacee actuellement.")
        return
    end
    local pos1, pos2 = p:GetPos(), target:GetPos()
    local pair = {p, target}
    local arrivee1 = placeLibre(p, pos2, pair, cfg)
    local arrivee2 = placeLibre(target, pos1, pair, cfg)
    if not arrivee1 or not arrivee2 then
        p:ChatPrint("Echange impossible : destination bloquee. La marque reste active.")
        return
    end
    local ang1, ang2 = p:EyeAngles(), target:EyeAngles()
    p:SetPos(arrivee1); target:SetPos(arrivee2)
    p:SetEyeAngles(ang2); target:SetEyeAngles(ang1)
    p:SetLocalVelocity(zero); target:SetLocalVelocity(zero)
    clear(p, record, true)
    animate(p, cfg.swap_anim, cfg.anim_rate)
    for _, pos in ipairs({pos1, pos2}) do
        ParticleEffect(cfg.dash_particle, pos, angle_zero)
        ParticleEffect(cfg.swap_particle, pos, angle_zero)
        sound.Play(cfg.swap_sound, pos, cfg.sound_level, cfg.sound_pitch, cfg.sound_volume)
    end
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(p)
    if not usable(p) then return end
    local record = marks[p]
    if record and CurTime() >= record.expires then expire(p, record); return end
    if p:GetNWBool("IsMudrasActive", false) or p:GetNWBool("Ark_BlockActions", false)
        or (ARK_CC and ARK_CC.IsBlocked(p, "jutsu")) then return end
    if record then swap(p, record); return end
    for key, deadline in pairs(cooldowns) do
        if CurTime() >= deadline then cooldowns[key] = nil end
    end
    if CurTime() < (cooldowns[cooldownKey(p)] or 0) or ARK_IsOnCooldown(p, JID) then return end
    local level = ARK_GetSubJutsuLevel(p, JID)
    if not level or level <= 0 then return end
    local cfg = ARK_BONTEN.Config(level)
    if not cfg then return end
    local start = p:EyePos()
    -- Boite de visee : un rayon d'epaisseur nulle demandait de viser le torse
    -- au pixel pres. Le rayon a desormais la largeur de `mark_hitbox`.
    local epaisseur = math.max(0, tonumber(cfg.mark_hitbox) or 0)
    local fin = start + p:GetAimVector() * cfg.mark_range
    local tr
    if epaisseur > 0 then
        tr = util.TraceHull({start=start, endpos=fin, filter=p, mask=MASK_SHOT,
            mins=Vector(-epaisseur, -epaisseur, -epaisseur),
            maxs=Vector(epaisseur, epaisseur, epaisseur)})
    else
        tr = util.TraceLine({start=start, endpos=fin, filter=p, mask=MASK_SHOT})
    end
    local target = tr.Entity
    if not tr.Hit or not usable(target) or target == p or start:DistToSqr(tr.HitPos) > cfg.mark_range*cfg.mark_range then
        p:ChatPrint("Bonten Switch : visez un adversaire visible a portee.")
        return
    end
    if not ARK_TryConsumeChakra(p, cfg.chakra_cost) then return end
    record = {target=target, expires=CurTime()+cfg.mark_duration, cfg=cfg, timer=PREFIX..p:EntIndex()}
    marks[p] = record
    envoyerMarque(p, record)
    timer.Create(record.timer, cfg.mark_duration, 1, function() expire(p, record) end)
    -- Tout reste au lanceur : compte a rebours, aureole, message. Le marque
    -- n'apprend l'existence de la marque qu'en se retrouvant deplace.
    ARK_StartDuration(p, JID, "Bonten Switch", cfg.mark_duration, cfg.halo_color)
    animate(p, cfg.mark_anim, cfg.anim_rate)
    p:ChatPrint("Adversaire marque : relancez Bonten Switch avant la fin du delai pour echanger les positions.")
end

local function invalidate(ent)
    for p, record in pairs(marks) do
        if p == ent or record.target == ent then clear(p, record, true) end
    end
    stopAnimation(ent)
end
hook.Add("PlayerDeath", PREFIX.."Death", function(ply)
    invalidate(ply)
    resetCooldown(ply)
end)
hook.Add("PlayerDisconnected", PREFIX.."Disconnect", invalidate)
hook.Add("ARK_OnCharacterSelected", PREFIX.."Character", invalidate)
hook.Add("PlayerSpawn", PREFIX.."Spawn", invalidate)
hook.Add("EntityRemoved", PREFIX.."Removed", invalidate)
local function cleanupMap()
    for p, record in pairs(marks) do clear(p, record, false) end
    for p in pairs(locks) do stopAnimation(p) end
    for p in pairs(cooldowns) do cooldowns[p] = nil end
end
hook.Add("PreCleanupMap", PREFIX.."Map", cleanupMap)
hook.Add("ShutDown", PREFIX.."Shutdown", cleanupMap)


-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_jashin_rituel_rp.lua
-- ═══════════════════════════════════════════════════════════════
--  RITUEL DE JASHIN (RP) — sub_jashin_rituel_rp (22 octobre 2026)
-- ═══════════════════════════════════════════════════════════════
--
-- Demande d'un jashiniste (relayee par Slayn) : montrer le rituel a ses eleves
-- en scene RP sans passer par le coup special de la faux. Purement visuel :
-- aucun degat, aucune invulnerabilite, aucun effet de combat, aucune duree.
--
--   Activer   : le sceau de Jashin se pose au sol a ses pieds (il y RESTE, meme
--               s'il s'eloigne), le pieu apparait dans sa main droite, son
--               corps noircit et l'aura du rituel l'entoure.
--   R         : il se plante le pieu (pose, son, sang au torse). Hors mode combat.
--   Desactiver: meme touche que l'activation. Tout disparait.
--   Mort, reapparition, deconnexion, changement de personnage : tout disparait.
--
-- Memes assets que le coup special (kenjutsu/abilities/sv_jashin_ritual.lua),
-- mais SON drapeau a lui (Ark_JashinRituelRP) : celui du coup special
-- (Ark_JashinRitualActive) donne aussi invulnerabilite et immunite aux
-- controles, il ne doit jamais servir ici. L'aura vit cote client sur une
-- poignee qui se rallume seule (un StopParticles d'une autre technique ne
-- l'eteint pas pour de bon), pilotee par le drapeau.

local JID  = "sub_jashin_rituel_rp"
local FLAG = "Ark_JashinRituelRP"
local FX_AURA  = "arkaia_jashin_aura_bone"
local FX_BLOOD = "arkaia_blood_short"

if CLIENT then
    local auras = {}   -- joueur -> poignee de l'aura
    timer.Create("ARK_JashinRituelRP_Aura", 0.5, 0, function()
        for _, p in ipairs(player.GetAll()) do
            local actif = p:Alive() and not p:IsDormant() and p:GetNWBool(FLAG, false)
            local fx = auras[p]
            if actif then
                if not (fx and fx:IsValid() and not fx:IsFinished()) then
                    auras[p] = CreateParticleSystem(p, FX_AURA, PATTACH_ABSORIGIN_FOLLOW, 0)
                end
            elseif fx then
                if fx:IsValid() then fx:StopEmission(false, true) end
                auras[p] = nil
            end
        end
        for p, fx in pairs(auras) do
            if not IsValid(p) then
                if fx and fx:IsValid() then fx:StopEmission(false, true) end
                auras[p] = nil
            end
        end
    end)
    return
end

local SIGNE_MDL = "models/slayn/arkaia/arkaia_jashin_sign_floor/arkaia_jashin_sign_floor.mdl"
local PIEU_MDL  = "models/slayn/arkaia/arkaia_pieu_jashin/arkaia_pieu_jashin.mdl"
local SND_CRY   = "ark_jashin/jashin_hidan_cry.wav"
local SND_HIT   = "ark_jashin/ark_hit.wav"
util.PrecacheModel(SIGNE_MDL)
util.PrecacheModel(PIEU_MDL)
util.PrecacheSound(SND_CRY)
util.PrecacheSound(SND_HIT)

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local function Config(ply)
    local lvl = ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID) or 1
    return ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl) or {}
end

local function Eteindre(ply)
    local e = ply.Ark_JashinRP
    ply.Ark_JashinRP = nil
    if e then
        if IsValid(e.sceau) then e.sceau:Remove() end
        if IsValid(e.pieu) then e.pieu:Remove() end
    end
    if IsValid(ply) and ply:GetNWBool(FLAG, false) then ply:SetNWBool(FLAG, false) end
end
ARK_JASHIN_RITUEL_RP_Eteindre = Eteindre

local function Allumer(ply, cfg)
    local e = {}

    -- Le sceau, pose SUR le sol a ses pieds ; il reste la jusqu'a l'extinction.
    local pos = ply:GetPos()
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 40), endpos = pos - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
    local sceau = ents.Create("prop_dynamic")
    if IsValid(sceau) then
        sceau:SetModel(SIGNE_MDL)
        sceau:SetPos((tr.Hit and tr.HitPos or pos) + Vector(0, 0, 2))
        sceau:SetAngles(Angle(0, ply:EyeAngles().y, 0))
        sceau:Spawn()
        sceau:SetSolid(SOLID_NONE)
        sceau:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
        sceau:SetModelScale(tonumber(cfg.floor_scale) or 1, 0)
        e.sceau = sceau
    end

    -- Le pieu dans la main droite (prop cosmetique, jamais prop_physics).
    local pieu = ents.Create("prop_dynamic")
    if IsValid(pieu) then
        pieu:SetModel(PIEU_MDL)
        pieu:SetPos(ply:GetPos())
        pieu:Spawn()
        pieu:SetSolid(SOLID_NONE)
        pieu:SetMoveType(MOVETYPE_NONE)
        pieu:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
        pieu:SetModelScale(2, 0)
        pieu:SetParent(ply)
        local os_ = ply:LookupBone("ValveBiped.Bip01_R_Hand")
        if os_ then
            pieu:FollowBone(ply, os_)
            pieu:SetLocalPos(Vector(3, 0, 0))
            pieu:SetLocalAngles(Angle(30, 90, 0))
        end
        e.pieu = pieu
    end

    ply.Ark_JashinRP = e
    ply:SetNWBool(FLAG, true)   -- corps noir + aura, chez tous les clients
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, "ark_jashin_ritual_cast") end
    ply:EmitSound(SND_CRY, 90, 100)
end

-- Il se plante le pieu : pose, son, sang au torse. Rien d'autre.
local function Planter(ply, cfg)
    local now = CurTime()
    if (ply.Ark_JashinRPCoup or 0) > now then return end
    ply.Ark_JashinRPCoup = now + (tonumber(cfg.coup_cooldown) or 2)
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, "ark_jashin_start") end
    timer.Simple(0.5, function()
        if not IsValid(ply) or not ply.Ark_JashinRP then return end
        ply:EmitSound(SND_HIT)
        local apos = ply:GetPos() + Vector(0, 0, 45)
        local att = ply:LookupAttachment("anim_attachment_chest")
        if att and att > 0 then
            local a = ply:GetAttachment(att)
            if a then apos = a.Pos end
        end
        ParticleEffect(FX_BLOOD, apos, angle_zero)
    end)
end

ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if ply.Ark_JashinRP then
        Eteindre(ply)
        return
    end
    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JID) then return end
    local cfg = Config(ply)
    if ARK_SetJutsuCooldown then ARK_SetJutsuCooldown(ply, JID, tonumber(cfg.cooldown) or 2) end
    Allumer(ply, cfg)
end

hook.Add("KeyPress", "ARK_JashinRituelRP_Pieu", function(ply, key)
    if key ~= IN_RELOAD or not ply.Ark_JashinRP or not ply:Alive() then return end
    if ply:GetNWBool("Ark_KO", false) or ply:GetNWBool("InCombatMode", false) then return end
    Planter(ply, Config(ply))
end)

local function Nettoyer(ply) if IsValid(ply) and ply.Ark_JashinRP then Eteindre(ply) end end
hook.Add("PlayerDeath", "ARK_JashinRituelRP", Nettoyer)
hook.Add("PlayerSpawn", "ARK_JashinRituelRP", Nettoyer)
hook.Add("PlayerDisconnected", "ARK_JashinRituelRP", Nettoyer)
hook.Add("ARK_OnCharacterSelected", "ARK_JashinRituelRP", Nettoyer)


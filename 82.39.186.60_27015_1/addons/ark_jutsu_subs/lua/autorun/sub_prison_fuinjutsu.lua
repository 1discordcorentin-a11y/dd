-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_prison_fuinjutsu.lua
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
    util.AddNetworkString("Ark_PrisonFuinjutsu_Spawn")
    util.PrecacheModel("models/slayn/arkaia/arkaia_squarejutsu/arkaia_squarejutsu.mdl")

    CreateConVar("ark_prison_fuin_halfsize", "260", FCVAR_ARCHIVE,
        "Demi-taille de la zone de détection buff en HU (tweak temps-réel)", 30, 500)
    CreateConVar("ark_prison_fuin_scale", "5", FCVAR_ARCHIVE,
        "Scale du modèle visuel (appliqué au prochain spawn)", 1, 50)

    -- La commande de diagnostic `ark_prison_fuin_debug` est retiree : sans
    -- aucune permission, n'importe quel joueur lisait en chat le lanceur et la
    -- position exacte de chaque prison active.
end

local JID = "sub_prison_fuinjutsu"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local CUBE_TYPES = {
    [1] = { label = "Prison Rouge — Force",       color = { 220, 60,  60  } },
    [2] = { label = "Prison Verte — Soin",        color = { 60,  200, 60  } },
    [3] = { label = "Prison Bleue — Résistance",  color = { 60,  100, 220 } },
}

if SERVER then
    hook.Add("InitPostEntity", "PrisonFuinjutsu_Precache", function()
        PrecacheParticleSystem("arkaia_aura_buff_monkey_c_2")
        PrecacheParticleSystem("arkaia_aura_buff_ramen_add_b_2")
        PrecacheParticleSystem("arkaia_aura_uzu_add_6")
    end)
end

ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) then return end

    local lvl  = ARK_GetSubJutsuLevel(ply, JID) or 1
    local cfg  = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
    if not cfg then return end

    if ARK_IsOnCooldown(ply, JID) then return end

    if not ARK_TryConsumeChakra(ply, cfg.chakra_cost) then return end
    ARK_SetJutsuCooldown(ply, JID, cfg.cooldown)

    local cubeType = math.random(1, 3)
    local typeInfo = CUBE_TYPES[cubeType]

    -- Son d'invocation immédiat, pas d'animation (évite la déviation de caméra)
    ply:EmitSound("arkaia/jutsu/kuchiyose.wav", 80, 100)

    ARK_StartDuration(ply, JID, typeInfo.label, cfg.duration, typeInfo.color)

    local ent = ents.Create("prison_fuinjutsu")
    if not IsValid(ent) then return end

    -- Sondage adaptatif du terrain : 9 traces sur la grille du cube.
    -- On retient la hauteur minimale pour que le modèle s'enfonce dans le
    -- sol sur terrain irrégulier et supprime les espaces visuels.
    local feet = ply:GetPos()
    local hs   = GetConVar("ark_prison_fuin_halfsize"):GetFloat()

    local sampleOffsets = {
        Vector( hs,  hs, 0), Vector(0,  hs, 0), Vector(-hs,  hs, 0),
        Vector( hs,   0, 0), Vector(0,   0, 0), Vector(-hs,   0, 0),
        Vector( hs, -hs, 0), Vector(0, -hs, 0), Vector(-hs, -hs, 0),
    }

    local lowestZ = feet.z
    for _, off in ipairs(sampleOffsets) do
        local from = Vector(feet.x + off.x, feet.y + off.y, feet.z + 200)
        local tr   = util.TraceLine({
            start  = from,
            endpos = from + Vector(0, 0, -2500),
            filter = ply,
            mask   = MASK_PLAYERSOLID,
        })
        if tr.Hit then
            lowestZ = math.min(lowestZ, tr.HitPos.z)
        end
    end

    local spawnPos = Vector(feet.x, feet.y, lowestZ)

    ent.Caster          = ply
    ent.CubeType        = cubeType
    ent.Duration        = cfg.duration        or 15
    ent.DamageBonus     = cfg.damage_bonus     or 0.20
    ent.HealPercent     = cfg.heal_percent      or 5
    ent.DamageReduction = cfg.damage_reduction  or 0.20

    ent:SetPos(spawnPos)
    ent:SetOwner(ply)
    ent:Spawn()
    ent:Activate()

    net.Start("Ark_PrisonFuinjutsu_Spawn")
        net.WriteEntity(ent)
        net.WriteInt(cubeType, 4)
    net.SendPVS(spawnPos)
end

hook.Add("PlayerDeath", "PrisonFuinjutsu_CasterDeath_" .. JID, function(ply)
    ARK_StopDuration(ply, JID)
end)


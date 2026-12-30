-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_byakugo.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  SCEAU DE LA CENTAINE (sub_byakugo) — rang S, médecins, bascule
--
--  Lancer : paumes jointes, le losange du front se charge (`delai_eclat`), puis
--  éclate. À l'éclat : PV et chakra rendus d'un coup (part du max), puis, tant
--  que le sceau tient (`duration` au plus) :
--    - les PV remontent en continu (part du max par seconde), chiffres verts ;
--    - couches de dégâts « byakugo » : physique (corps-à-corps, taijutsu,
--      kenjutsu) et jutsu, reposées à chaque tick (ARK_ApplyCharacterFull les vide).
--  Relancer l'éteint. À l'extinction (à la main, au bout de la durée, ou K.O.) :
--  ÉPUISEMENT — le chakra s'écoule (part du max par seconde) et ne se recharge
--  plus pendant `epuisement_duree`. La mort et le changement de personnage
--  coupent tout, sans épuisement.
--
--  La recharge part au LANCER (règle des bascules) ; la touche éteint toujours
--  le sceau malgré elle (sv_combat_menu : isActiveToggle).
--
--  Réseau : « ArkByakugo », un état par joueur (actif / épuisé / rien), rediffusé
--  chaque seconde tant qu'il vit ; le client l'oublie sans nouvelles (TTL).
-- ============================================================================

ARK_BYAKUGO = ARK_BYAKUGO or {}
local JID = "sub_byakugo"
local B = ARK_BYAKUGO
B.JID = JID
B.OP_RIEN, B.OP_ACTIF, B.OP_EPUISE = 0, 1, 2

-- Le panel ne voit que `levels` ; sons, gestes et délais vivent dans `interne`.
function B.Config(level)
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    local base = entry and entry.levels and entry.levels[level or 1]
    if not base then return end
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        base = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, level or 1) or base
        local copie = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[JID]
        if copie and copie.interne then entry = copie end
    elseif ARK_EQ and ARK_EQ.ApplyToConfig then
        base = ARK_EQ.ApplyToConfig(base, JID, level or 1)
    end
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(entry.interne or {}) do if cfg[k] == nil then cfg[k] = v end end
    return cfg
end

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("subjutsu/cl_byakugo_fx.lua")
    AddCSLuaFile("subjutsu/cl_byakugo.lua")
else
    include("subjutsu/cl_byakugo_fx.lua")
    include("subjutsu/cl_byakugo.lua")
    return
end

util.AddNetworkString("ArkByakugo")

hook.Add("InitPostEntity", "ArkByakugo_Precache", function()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    for _, v in pairs(entry and entry.interne or {}) do
        if isstring(v) and string.find(v, "%.wav$") then util.PrecacheSound(v) end
    end
end)

local ROSE = Color(255, 92, 196)
local GRIS = Color(150, 140, 160)
local TICK = 0.25

local actifs = {}     -- [ply] = { debut, fin, perso, cfg, prochainSoin, regen }
local epuises = {}    -- [ply] = { jusqua, perso, cfg, prochain }

local function Perso(ply)
    local d = ply.Ark_CharacterData
    return tonumber(d and d.ark_char_id or ply.ark_char_id) or 0
end
local function MaxPV(ply) return tonumber(ply.Ark_MaxHP) or ply:GetNWInt("Ark_MaxHP", 100) end
local function Num(cfg, k, def) return tonumber(cfg[k]) or def end

-- ── Couches de dégâts ───────────────────────────────────────────────────────
local function PoserCouches(ply, cfg)
    if not ARK_InitDamageLayers then return end
    ARK_InitDamageLayers(ply)
    local L = ply.Ark_Runtime.DamageLayers
    L.physical.byakugo = Num(cfg, "damage_bonus_physical", 0)
    L.jutsu.byakugo = Num(cfg, "damage_bonus_jutsu", 0)
end
local function RetirerCouches(ply)
    local L = ply.Ark_Runtime and ply.Ark_Runtime.DamageLayers
    if not L then return end
    if L.physical then L.physical.byakugo = nil end
    if L.jutsu then L.jutsu.byakugo = nil end
end

-- ── Diffusion ───────────────────────────────────────────────────────────────
-- op, index du joueur (en clair : net.ReadEntity rend NULL hors PVS), temps écoulé dans
-- l'état, durée totale de l'état, et la régénération en cours (la vapeur la suit).
local function Diffuser(ply, op, ecoule, total, regen)
    net.Start("ArkByakugo")
        net.WriteUInt(op, 2)
        net.WriteUInt(ply:EntIndex(), 13)
        net.WriteFloat(math.max(0, ecoule or 0))
        net.WriteFloat(math.max(0, total or 0))
        net.WriteBool(regen and true or false)
    net.Broadcast()
end

-- ── Allumer / éteindre ──────────────────────────────────────────────────────
local function Eclat(ply, cfg)
    if not IsValid(ply) or not ply:Alive() then return end
    if ARK_IsKO and ARK_IsKO(ply) then return end
    local maxPV = MaxPV(ply)
    if ARK_AddHP then ARK_AddHP(ply, math.floor(maxPV * Num(cfg, "soin_pv_activation", 0)), ply) end
    if ARK_AddChakra and ARK_GetMaxChakra then
        ARK_AddChakra(ply, math.floor((ARK_GetMaxChakra(ply) or 0) * Num(cfg, "soin_chakra_activation", 0)))
    end
    local now = CurTime()
    local duree = Num(cfg, "duration", 30)
    actifs[ply] = { debut = now, fin = now + duree, perso = Perso(ply), cfg = cfg,
                    prochainSoin = now + Num(cfg, "intervalle_regen", 0.5), regen = false }
    epuises[ply] = nil
    ply.ArkByakugo_Actif = true
    PoserCouches(ply, cfg)
    if ARK_StopDuration then ARK_StopDuration(ply, JID .. "_epuisement") end
    if ARK_StartDuration then ARK_StartDuration(ply, JID, "Sceau de la Centaine", duree, ROSE) end
    if cfg.son_eclat then ply:EmitSound(cfg.son_eclat, 80, 100, 1) end
    if cfg.son_soin then ply:EmitSound(cfg.son_soin, 75, 100, 0.9) end
end

--- raison : "main" | "fin" | "ko" (épuisement) ; "mort" | "perso" | "deco" (rien)
local function Eteindre(ply, raison)
    local e = actifs[ply]
    if not e then return end
    actifs[ply] = nil
    if not IsValid(ply) then return end
    ply.ArkByakugo_Actif = nil
    RetirerCouches(ply)
    if ARK_StopDuration then ARK_StopDuration(ply, JID) end
    local cfg = e.cfg
    if raison == "main" or raison == "fin" or raison == "ko" then
        local d = Num(cfg, "epuisement_duree", 15)
        local now = CurTime()
        epuises[ply] = { jusqua = now + d, perso = e.perso, cfg = cfg, prochain = now + 1 }
        -- PAS DE RECHARGE PENDANT LE CONTRECOUP. La boucle de recharge (sv_mode_combat) relit
        -- B.EstEpuise à chaque tour : le blocage tient tant que l'épuisement vit, et lui seul.
        -- Il passait par Ark_ChaineJugement_NoRegenUntil, un champ que la Chaîne du Jugement
        -- réécrit plus court et que sa fin efface : la recharge rouvrait en plein contrecoup.
        -- Une charge déjà lancée (R tenu avant l'extinction) est coupée tout de suite.
        if ARK_StopChakraCharge then ARK_StopChakraCharge(ply) end
        if ARK_StartDuration then ARK_StartDuration(ply, JID .. "_epuisement", "Épuisement", d, GRIS) end
        if cfg.son_fin then ply:EmitSound(cfg.son_fin, 75, 100, 0.9) end
        Diffuser(ply, B.OP_EPUISE, 0, d, false)
    else
        Diffuser(ply, B.OP_RIEN, 0, 0, false)
    end
end
B.Eteindre = Eteindre
function B.EstActif(ply) return actifs[ply] ~= nil end
--- Contrecoup en cours : la recharge de chakra est refusée (sv_mode_combat, canCharge).
function B.EstEpuise(ply)
    local p = epuises[ply]
    return p ~= nil and CurTime() < p.jusqua
end

local function FinEpuisement(ply)
    local p = epuises[ply]
    if not p then return end
    epuises[ply] = nil
    if IsValid(ply) then
        if ARK_StopDuration then ARK_StopDuration(ply, JID .. "_epuisement") end
        Diffuser(ply, B.OP_RIEN, 0, 0, false)
    end
end

-- ── Le lanceur ──────────────────────────────────────────────────────────────
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) then return end
    -- allumé : la touche l'éteint, recharge ou pas
    if actifs[ply] then Eteindre(ply, "main") return end
    if ply.ArkByakugo_Charge and ply.ArkByakugo_Charge > CurTime() then return end
    local cfg = B.Config(ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID) or 1)
    if not cfg then return end
    if ARK_IsOnCooldown(ply, JID) then return end
    local cout = Num(cfg, "chakra_cost", 0)
    if cout > 0 and not ARK_TryConsumeChakra(ply, cout) then return end
    ARK_SetJutsuCooldown(ply, JID, Num(cfg, "cooldown", 240))

    local delai = Num(cfg, "delai_eclat", 0.45)
    ply.ArkByakugo_Charge = CurTime() + delai
    if ARK_ANIM and ARK_ANIM.Play and cfg.anim then
        local d = ARK_ANIM:Play(ply, cfg.anim) or 1
        ply.Ark_AnimLocked = CurTime() + math.min(d, Num(cfg, "verrou_geste", 0.9))
    end
    if cfg.son_signe then ply:EmitSound(cfg.son_signe, 75, 100, 0.9) end
    -- la charge se voit tout de suite (le losange s'allume), l'éclat suit
    Diffuser(ply, B.OP_ACTIF, 0, delai + Num(cfg, "duration", 30), false)
    timer.Simple(delai, function()
        if not IsValid(ply) then return end
        ply.ArkByakugo_Charge = nil
        if not ply:Alive() or (ARK_IsKO and ARK_IsKO(ply)) then Diffuser(ply, B.OP_RIEN, 0, 0, false) return end
        Eclat(ply, cfg)
    end)
end

-- ── Le tick : régénération, couches, fins ───────────────────────────────────
local prochaineDiffusion = 0
timer.Create("ArkByakugo_Tick", TICK, 0, function()
    local now = CurTime()
    local rediffuser = now >= prochaineDiffusion
    if rediffuser then prochaineDiffusion = now + 1 end

    for ply, e in pairs(actifs) do
        if not IsValid(ply) then actifs[ply] = nil
        elseif not ply:Alive() then Eteindre(ply, "mort")
        elseif Perso(ply) ~= e.perso then Eteindre(ply, "perso")
        elseif ARK_IsKO and ARK_IsKO(ply) then Eteindre(ply, "ko")
        elseif now >= e.fin then Eteindre(ply, "fin")
        else
            PoserCouches(ply, e.cfg)
            if now >= e.prochainSoin then
                local pas = Num(e.cfg, "intervalle_regen", 0.5)
                e.prochainSoin = now + pas
                local maxPV = MaxPV(ply)
                local pv = ARK_GetHP and ARK_GetHP(ply) or ply:Health()
                e.regen = pv < maxPV
                if e.regen and ARK_AddHP then
                    ARK_AddHP(ply, math.max(1, math.floor(maxPV * Num(e.cfg, "regen_pv_par_seconde", 0) * pas)), ply)
                end
            end
            if rediffuser then Diffuser(ply, B.OP_ACTIF, now - e.debut + Num(e.cfg, "delai_eclat", 0.45), e.fin - e.debut + Num(e.cfg, "delai_eclat", 0.45), e.regen) end
        end
    end

    for ply, p in pairs(epuises) do
        if not IsValid(ply) then epuises[ply] = nil
        elseif now >= p.jusqua or not ply:Alive() or Perso(ply) ~= p.perso then FinEpuisement(ply)
        else
            if now >= p.prochain then
                p.prochain = now + 1
                if ARK_AddChakra and ARK_GetMaxChakra then
                    ARK_AddChakra(ply, -math.floor((ARK_GetMaxChakra(ply) or 0) * Num(p.cfg, "epuisement_chakra_par_seconde", 0)))
                end
            end
            if rediffuser then
                local d = Num(p.cfg, "epuisement_duree", 15)
                Diffuser(ply, B.OP_EPUISE, d - (p.jusqua - now), d, false)
            end
        end
    end
end)

-- ── Nettoyage ───────────────────────────────────────────────────────────────
hook.Add("PlayerDeath", "ArkByakugo_Mort", function(ply)
    if actifs[ply] then Eteindre(ply, "mort") end
    if epuises[ply] then FinEpuisement(ply) end
end)
hook.Add("PlayerDisconnected", "ArkByakugo_Deco", function(ply)
    actifs[ply], epuises[ply] = nil, nil
end)
hook.Add("ARK_OnCharacterSelected", "ArkByakugo_Perso", function(ply)
    if actifs[ply] then Eteindre(ply, "perso") end
    if epuises[ply] then FinEpuisement(ply) end
end)


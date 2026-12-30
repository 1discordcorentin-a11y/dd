-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_taiyogan.lua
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
--  TAIYŌGAN (sub_taiyogan) — la pupille du soleil, 4 étapes
--
--  Bascule. Ouverte : l'iris passe à l'or de son étape (ARK_OcularOverrides,
--  drapeau Ark_TaiyoganActive + Ark_TaiyoganNiveau), la lumière brille dans les
--  yeux (cl_taiyogan_fx.lua), et le porteur court plus vite, esquive (lu au centre,
--  sv_damage : cfg.buffs.dodge en %) et frappe plus fort au corps-à-corps. Le
--  chakra s'écoule chaque seconde ; à sec, la pupille se ferme.
--
--  Étape 4, SOLEIL ÉTERNEL : [E] (action de pupille) fait naître des soleils
--  autour du porteur ; chaque nouvel appui en lance un vers la visée : il éclate à
--  l'impact (dégâts de zone) et laisse une brûlure. Les soleils non lancés
--  s'éteignent seuls au bout de leur durée.
--
--  Recharge au LANCER (règle des bascules ; la touche ferme toujours la pupille :
--  sv_combat_menu, isActiveToggle). Nettoyage : mort, déconnexion, changement de
--  personnage, nettoyage central (sv_effect_cleanup → ARK_TAIYOGAN.Fermer).
-- ============================================================================

ARK_TAIYOGAN = ARK_TAIYOGAN or {}
local JID = "sub_taiyogan"
local T = ARK_TAIYOGAN
T.JID = JID
T.NIVEAUX = 4

function T.Texture(niv) return "models/ark_characters/ark_soleil/ark_soleil_" .. math.Clamp(tonumber(niv) or 1, 1, T.NIVEAUX) end

function T.Config(level)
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
    AddCSLuaFile("subjutsu/cl_taiyogan_fx.lua")
    AddCSLuaFile("subjutsu/cl_taiyogan.lua")
else
    include("subjutsu/cl_taiyogan_fx.lua")
    include("subjutsu/cl_taiyogan.lua")
    return
end

util.AddNetworkString("ArkTaiyogan_Soleil")

hook.Add("InitPostEntity", "ArkTaiyogan_Precache", function()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    for _, v in pairs(entry and entry.interne or {}) do
        if isstring(v) and string.find(v, "%.wav$") then util.PrecacheSound(v) end
    end
end)

local OR = Color(255, 196, 90)
local ouverts = {}      -- [ply] = { niveau, cfg, perso, prochain }

local function Num(v, d) return tonumber(v) or d end
--- 5 = 5 %, 0.05 = 5 % (même lecture que les autres pupilles)
local function Pct01(v) v = tonumber(v) or 0 if v <= 0 then return 0 end return v < 1 and v or v * 0.01 end
local function Perso(ply)
    local d = ply.Ark_CharacterData
    return tonumber(d and d.ark_char_id or ply.ark_char_id) or 0
end
local function Niveau(ply)
    return math.Clamp(tonumber(ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID)) or 1, 1, T.NIVEAUX)
end

-- ── Couches (vitesse, dégâts physiques) : reposées à chaque tick ────────────
local function PoserCouches(ply, cfg)
    local b = cfg.buffs or {}
    ply.Ark_Runtime = ply.Ark_Runtime or {}
    ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
    local v = Num(b.speed_bonus, 0)
    if ply.Ark_Runtime.SpeedLayers.taiyogan ~= v then
        ply.Ark_Runtime.SpeedLayers.taiyogan = v
        if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
    end
    if ARK_InitDamageLayers then
        ARK_InitDamageLayers(ply)
        ply.Ark_Runtime.DamageLayers.physical.taiyogan = Pct01(b.dmg_physical)
    end
end
local function RetirerCouches(ply)
    local rt = ply.Ark_Runtime
    if not rt then return end
    if rt.SpeedLayers and rt.SpeedLayers.taiyogan then
        rt.SpeedLayers.taiyogan = nil
        if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
    end
    if rt.DamageLayers and rt.DamageLayers.physical then rt.DamageLayers.physical.taiyogan = nil end
end

--- L'iris suit l'override client (drapeau + étape) ; la fiche est renvoyée telle quelle pour qu'il se réapplique.
local function RafraichirYeux(ply)
    if ply.Ark_CharacterData and ARK_SendCharacterUpdate then ARK_SendCharacterUpdate(nil, ply, ply.Ark_CharacterData, true) end
end

-- ── Les soleils (étape 4) ───────────────────────────────────────────────────
local function Soleils(ply)
    local l = {}
    for _, e in ipairs(ents.FindByClass("ent_ark_taiyogan_soleil")) do
        if e:GetOwner() == ply and not e:GetLance() then l[#l + 1] = e end
    end
    table.sort(l, function(a, b) return a:GetIndex() < b:GetIndex() end)
    return l
end
local function EteindreSoleils(ply)
    for _, e in ipairs(ents.FindByClass("ent_ark_taiyogan_soleil")) do
        if e:GetOwner() == ply and not e:GetLance() then e:Remove() end
    end
end

-- ── Ouvrir / fermer ─────────────────────────────────────────────────────────
local function Ouvrir(ply, cfg, niv)
    ouverts[ply] = { niveau = niv, cfg = cfg, perso = Perso(ply), prochain = CurTime() + 1 }
    ply:SetNWInt("Ark_TaiyoganNiveau", niv)
    ply:SetNWBool("Ark_TaiyoganActive", true)
    RafraichirYeux(ply)
    PoserCouches(ply, cfg)
    if ARK_StartDuration then ARK_StartDuration(ply, JID, "Taiyōgan", 1, OR, true) end
    if cfg.son_ouverture then ply:EmitSound(cfg.son_ouverture, 72, 96 + niv * 6, 0.8) end
end

function T.Fermer(ply)
    if not IsValid(ply) then return end
    local etait = ouverts[ply] ~= nil
    ouverts[ply] = nil
    EteindreSoleils(ply)
    if not etait and not ply:GetNWBool("Ark_TaiyoganActive", false) then return end
    ply:SetNWBool("Ark_TaiyoganActive", false)
    RetirerCouches(ply)
    RafraichirYeux(ply)
    if ARK_StopDuration then ARK_StopDuration(ply, JID) end
end
function T.EstOuvert(ply) return ouverts[ply] ~= nil end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) then return end
    if ouverts[ply] then T.Fermer(ply) return end
    local niv = Niveau(ply)
    local cfg = T.Config(niv)
    if not cfg then return end
    if ARK_IsOnCooldown(ply, JID) then return end
    if not ARK_TryConsumeChakra(ply, Num(cfg.chakra_cost, 0)) then return end
    ARK_SetJutsuCooldown(ply, JID, Num(cfg.cooldown, 8))
    Ouvrir(ply, cfg, niv)
end

-- ── Le tick : écoulement du chakra, couches, fins ───────────────────────────
timer.Create("ArkTaiyogan_Tick", 0.5, 0, function()
    local now = CurTime()
    for ply, o in pairs(ouverts) do
        if not IsValid(ply) then ouverts[ply] = nil
        elseif not ply:Alive() or Perso(ply) ~= o.perso then T.Fermer(ply)
        else
            PoserCouches(ply, o.cfg)
            if now >= o.prochain then
                o.prochain = now + 1
                local cps = Num(o.cfg.chakra_per_second, 0)
                if cps > 0 and not (ARK_DrainPupille or ARK_TryConsumeChakra)(ply, cps) then T.Fermer(ply) end
            end
        end
    end
end)

-- ── [E] : faire naître les soleils, puis les lancer un par un ───────────────
net.Receive("ArkTaiyogan_Soleil", function(_, ply)
    if not IsValid(ply) or not ply:Alive() then return end
    local o = ouverts[ply]
    if not o or o.niveau < 4 then return end
    if (ply.ArkTaiyogan_Prochain or 0) > CurTime() then return end
    ply.ArkTaiyogan_Prochain = CurTime() + 0.25
    -- KO, etourdi ou tenu : aucun soleil, ni a naitre ni a lancer (meme garde que les formes).
    if ply:GetNWBool("Ark_KO", false) or ply:GetNWBool("IsStunned", false) or ply:GetNWBool("Ark_BlockActions", false) then return end
    if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "jutsu") then return end
    local cle = JID .. "_soleils"
    -- Garde levee du nouveau combat, menottes, garde a vue... : le refus commun des techniques (CanPlayerUseJutsu).
    if hook.Run("CanPlayerUseJutsu", ply, cle) == false then return end
    local cfg = o.cfg
    local libres = Soleils(ply)
    if #libres > 0 then
        -- lancer le premier soleil vers la visée
        local s = libres[1]
        local tr = util.TraceLine({ start = ply:GetShootPos(), endpos = ply:GetShootPos() + ply:GetAimVector() * 6000,
            filter = { ply, s }, mask = MASK_SHOT })
        s:Lancer(tr.HitPos)
        -- le geste seul, sans verrou : on enchaine les trois soleils en courant
        if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, "ark_amaterasu_throw") end
        if cfg.son_lancer then ply:EmitSound(cfg.son_lancer, 75, math.random(95, 108), 0.9) end
        return
    end
    -- en faire naître
    if ARK_IsOnCooldown(ply, cle) then return end
    ARK_SetJutsuCooldown(ply, cle, Num(cfg.soleils_cooldown, 40))
    if ARK_SendMovementCD then ARK_SendMovementCD(ply, cle, "Soleils [E]", Num(cfg.soleils_cooldown, 40)) end
    local n = math.Clamp(math.floor(Num(cfg.soleils_nombre, 3)), 1, 6)
    for i = 1, n do
        local e = ents.Create("ent_ark_taiyogan_soleil")
        if IsValid(e) then
            e:SetOwner(ply)
            e:SetPos(ply:GetPos() + Vector(0, 0, 70))
            e:SetIndex(i)
            e:SetNombre(n)
            e.Config = cfg
            e.JID = JID
            e:Spawn()
        end
    end
    if cfg.son_soleils then ply:EmitSound(cfg.son_soleils, 80, 100, 1) end
end)

-- ── Nettoyage ───────────────────────────────────────────────────────────────
hook.Add("PlayerDeath", "ArkTaiyogan_Mort", function(ply) T.Fermer(ply) end)
hook.Add("PlayerDisconnected", "ArkTaiyogan_Deco", function(ply) ouverts[ply] = nil EteindreSoleils(ply) end)
hook.Add("ARK_OnCharacterSelected", "ArkTaiyogan_Perso", function(ply) T.Fermer(ply) end)


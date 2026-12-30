-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_aura_demoniaque.lua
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

if SERVER then
    util.AddNetworkString("Ark_AuraDemoniaque_Toggle")
end

local JUTSU_ID = "sub_aura_demoniaque"
local FX_SMOKE = "arkaia_advisor_pod_explosion_smoke"

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local function RemoveAuraDemoniaque(ply)
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_AuraDemoniaque_Active", false) then return end

    ply:SetNWBool("Ark_AuraDemoniaque_Active", false)
    ARK_StopDuration(ply, JUTSU_ID)

    if ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
        ply.Ark_Runtime.SpeedLayers.aura_demoniaque = nil
        if ARK_RecalculateFinalSpeed then
            ARK_RecalculateFinalSpeed(ply)
        end
    end

    if ply.Ark_Runtime and ply.Ark_Runtime.ResistanceLayers then
        if ply.Ark_Runtime.ResistanceLayers.physical then
            ply.Ark_Runtime.ResistanceLayers.physical.aura_demoniaque = nil
        end
        if ply.Ark_Runtime.ResistanceLayers.jutsu then
            ply.Ark_Runtime.ResistanceLayers.jutsu.aura_demoniaque = nil
        end
        if ARK_RecalculateFinalResistance then
            ARK_RecalculateFinalResistance(ply)
        end
    end

    if ply.Ark_Runtime and ply.Ark_Runtime.DamageLayers then
        if ply.Ark_Runtime.DamageLayers.physical then
            ply.Ark_Runtime.DamageLayers.physical.aura_demoniaque = nil
        end
        if ply.Ark_Runtime.DamageLayers.jutsu then
            ply.Ark_Runtime.DamageLayers.jutsu.aura_demoniaque = nil
        end
    end

    local old = ply.Ark_AuraDemoniaque_OldColor
    if old then
        ply:SetColor(old)
    else
        ply:SetColor(Color(255, 255, 255, 255))
    end

    ply:SetRenderMode(RENDERMODE_NORMAL)
    ply:SetMaterial("")
    ply.Ark_AuraDemoniaque_OldColor = nil

    timer.Remove("Ark_AuraDemoniaque_End_" .. ply:SteamID64())
    timer.Remove("Ark_AuraDemoniaque_EnforceVisual_" .. ply:SteamID64())

    if IsValid(ply.Ark_AuraDemoniaque_SmokeEnt) then
        ply.Ark_AuraDemoniaque_SmokeEnt:Fire("Stop")
        ply.Ark_AuraDemoniaque_SmokeEnt:Fire("Kill", "", 0.05)
        ply.Ark_AuraDemoniaque_SmokeEnt = nil
    end

    net.Start("Ark_AuraDemoniaque_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(false)
    net.SendPVS(ply:GetPos())
end

local function ApplyAuraDemoniaque(ply, cfg)
    if not IsValid(ply) then return end

    local speedBonus = tonumber(cfg.move_speed_bonus) or 0.15
    local resist = tonumber(cfg.damage_resistance) or 15
    -- Report #16 : le panel a recu ces valeurs en fraction (0,1 = 10 %, comme vitesse et degats de l'aura, et comme
    -- la fiche du menu les affiche), alors que ce code les divisait par 100 : 0,1 % de resistance reelle.
    -- A partir de 1 c'est un pourcentage (config : 15), en dessous une fraction.
    if resist > 0 and resist < 1 then resist = resist * 100 end
    local dmgBonus = tonumber(cfg.damage_bonus) or 0.15
    local duration = tonumber(cfg.duration) or 20

    ARK_InitDamageLayers(ply)
    ARK_InitResistanceLayers(ply)

    ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
    ply.Ark_Runtime.SpeedLayers.aura_demoniaque = 1 + speedBonus
    if ARK_RecalculateFinalSpeed then
        ARK_RecalculateFinalSpeed(ply)
    end

    ply.Ark_Runtime.ResistanceLayers.physical = ply.Ark_Runtime.ResistanceLayers.physical or {}
    ply.Ark_Runtime.ResistanceLayers.jutsu = ply.Ark_Runtime.ResistanceLayers.jutsu or {}
    ply.Ark_Runtime.ResistanceLayers.physical.aura_demoniaque = resist / 100
    ply.Ark_Runtime.ResistanceLayers.jutsu.aura_demoniaque = resist / 100
    if ARK_RecalculateFinalResistance then
        ARK_RecalculateFinalResistance(ply)
    end

    ply.Ark_Runtime.DamageLayers.physical = ply.Ark_Runtime.DamageLayers.physical or {}
    ply.Ark_Runtime.DamageLayers.jutsu = ply.Ark_Runtime.DamageLayers.jutsu or {}
    ply.Ark_Runtime.DamageLayers.physical.aura_demoniaque = dmgBonus
    ply.Ark_Runtime.DamageLayers.jutsu.aura_demoniaque = dmgBonus

    ply.Ark_AuraDemoniaque_OldColor = ply:GetColor()

    ply:SetColor(Color(0, 0, 0, 255))

    local smoke = ents.Create("info_particle_system")
    if IsValid(smoke) then
        smoke:SetKeyValue("effect_name", FX_SMOKE)
        smoke:SetKeyValue("start_active", "1")
        smoke:SetPos(ply:GetPos() + Vector(0, 0, 40))
        smoke:SetParent(ply)
        smoke:Spawn()
        smoke:Activate()
        ply.Ark_AuraDemoniaque_SmokeEnt = smoke
    end

    ply:SetNWBool("Ark_AuraDemoniaque_Active", true)
    ARK_StartDuration(ply, JUTSU_ID, "Aura Demoniaque", duration, {30, 30, 30})

    net.Start("Ark_AuraDemoniaque_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(true)
    net.WriteFloat(duration)
    net.SendPVS(ply:GetPos())

    timer.Create("Ark_AuraDemoniaque_EnforceVisual_" .. ply:SteamID64(), 0.15, 0, function()
        if not IsValid(ply) or not ply:GetNWBool("Ark_AuraDemoniaque_Active", false) then
            timer.Remove("Ark_AuraDemoniaque_EnforceVisual_" .. ply:SteamID64())
            return
        end
        ply:SetColor(Color(0, 0, 0, 255))
    end)

    timer.Create("Ark_AuraDemoniaque_End_" .. ply:SteamID64(), duration, 1, function()
        RemoveAuraDemoniaque(ply)
    end)
end

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if ply:GetNWBool("Ark_AuraDemoniaque_Active", false) then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local cfg = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig and ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not cfg then return end

    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end

    if not ARK_TryConsumeChakra(ply, cfg.chakra_cost) then return end
    ARK_SetJutsuCooldown(ply, JUTSU_ID, cfg.cooldown or 85)

    local castDur = 0.8
    if ARK_ANIM and ARK_ANIM.Play then
        castDur = ARK_ANIM:Play(ply, "ark_jutsus_mudras") or castDur
    end
    ply.Ark_AnimLocked = CurTime() + castDur

    timer.Simple(castDur, function()
        if not IsValid(ply) or not ply:Alive() then return end
        if ply:GetNWBool("Ark_AuraDemoniaque_Active", false) then return end
        if ARK_MudrasCoupees and ARK_MudrasCoupees(ply) then return end
        ApplyAuraDemoniaque(ply, cfg)
    end)
end

hook.Add("PlayerDeath", "Ark_AuraDemoniaque_Death", function(ply)
    if IsValid(ply) and ply:GetNWBool("Ark_AuraDemoniaque_Active", false) then
        RemoveAuraDemoniaque(ply)
    end
end)

hook.Add("PlayerDisconnected", "Ark_AuraDemoniaque_DC", function(ply)
    if IsValid(ply) and ply:GetNWBool("Ark_AuraDemoniaque_Active", false) then
        RemoveAuraDemoniaque(ply)
    end
end)

if SERVER then return end

-- Partages entre deux chargements du fichier : rejoue a chaud pendant une aura, il oublierait la vraie couleur
-- des tetes deja noircies, et le balayage commun garde l'ancienne inscription.
ARK_AURA_DEMO = ARK_AURA_DEMO or { tetes = {}, porteurs = {} }
local auraHeadState, porteurs = ARK_AURA_DEMO.tetes, ARK_AURA_DEMO.porteurs
local AURA_HEAD_COLOR = Color(0, 0, 0, 255)

-- Porte UNIQUE du noircissement. Elle memorise l'etat de la tete AVANT de la
-- noircir : sans ca, rien ne peut la restaurer et le visage reste noir a vie.
-- C'est exactement ce qui arrivait aux joueurs hors PVS au moment du lancement :
-- ils ne recevaient pas le message reseau, mais la NWVar les faisait quand meme
-- passer par l'enforce ci-dessous, qui noircissait sans rien sauvegarder.
local function BlackenAuraHead(ply)
    if not IsValid(ply) then return false end
    local head = ply.ARKHead
    if not IsValid(head) then return false end

    local eid = ply:EntIndex()
    local st = auraHeadState[eid]
    if not st then
        st = {
            material   = head:GetMaterial(),
            color      = head:GetColor(),
            renderMode = head:GetRenderMode(),
        }
        auraHeadState[eid] = st
    end

    head:SetRenderMode(RENDERMODE_NORMAL)
    head:SetMaterial(st.material or "")
    head:SetColor(AURA_HEAD_COLOR)
    return true
end

local function RestoreAuraHead(ply)
    if not IsValid(ply) then return false end
    local eid = ply:EntIndex()
    local head = ply.ARKHead
    if not IsValid(head) then return false end

    local st = auraHeadState[eid]
    if not st then return true end          -- jamais noircie ici (aura trop courte, ou deja rendue) : on n'y touche pas
    head:SetRenderMode(st.renderMode or RENDERMODE_NORMAL)
    head:SetMaterial(st.material or "")
    head:SetColor(st.color or Color(255, 255, 255, 255))
    auraHeadState[eid] = nil
    return true
end

net.Receive("Ark_AuraDemoniaque_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    if enable then
        net.ReadFloat()
    end

    if not IsValid(ply) then return end

    local eid = ply:EntIndex()
    local head = ply.ARKHead

    if enable then
        timer.Remove("Ark_AuraDemoniaque_HeadRestoreRetry_" .. eid)
        BlackenAuraHead(ply)
    else
        if RestoreAuraHead(ply) then return end

        timer.Create("Ark_AuraDemoniaque_HeadRestoreRetry_" .. eid, 0.1, 30, function()
            if not IsValid(ply) then
                timer.Remove("Ark_AuraDemoniaque_HeadRestoreRetry_" .. eid)
                auraHeadState[eid] = nil
                return
            end
            if ply:GetNWBool("Ark_AuraDemoniaque_Active", false) then return end
            if RestoreAuraHead(ply) then
                timer.Remove("Ark_AuraDemoniaque_HeadRestoreRetry_" .. eid)
            end
        end)
    end
end)

-- Porteurs de l'aura, tenus par le balayage commun (5 Hz) ; la tete est noircie
-- des qu'il en trouve un. Mise en attente si ce fichier se charge avant lui.
ARK_FxScan = ARK_FxScan or {}
if ARK_FxScan.RegisterBool then
    ARK_FxScan.RegisterBool("Ark_AuraDemoniaque_Active", porteurs, BlackenAuraHead)
else
    ARK_FxScan._pending = ARK_FxScan._pending or {}
    table.insert(ARK_FxScan._pending, { kind = "bool", args = { "Ark_AuraDemoniaque_Active", porteurs, BlackenAuraHead } })
end

local function TenirTete(p)
    if not IsValid(p) or not IsValid(p.ARKHead) then return end
    if p:GetNWBool("Ark_AuraDemoniaque_Active", false) then
        -- Passe par la porte unique : elle sauvegarde l'etat d'origine, ce que
        -- ce chemin ne faisait pas — d'ou les visages noirs a vie.
        BlackenAuraHead(p)
    elseif auraHeadState[p:EntIndex()] then
        RestoreAuraHead(p)
    end
end

-- 10 fois par seconde, mais seulement les porteurs ET les tetes deja noircies
-- (16/12/2026 : tous les joueurs etaient examines, soit 0,03 ms par image sans
-- aucune aura). La SECONDE boucle est celle qui rend les visages : sans elle,
-- une tete noircie par le message reseau d'un joueur que le balayage n'a pas
-- encore vu, ou n'a plus, resterait noire.
local auraNextEnforce = 0

hook.Add("Think", "Ark_AuraDemoniaque_HeadEnforce", function()
    local now = CurTime()
    if now < auraNextEnforce then return end
    auraNextEnforce = now + 0.1

    for p in pairs(porteurs) do TenirTete(p) end
    for eid in pairs(auraHeadState) do
        local p = Entity(eid)
        if not porteurs[p] and IsValid(p) and p:IsPlayer() then TenirTete(p) end
    end
end)


-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/sokuton_impulsion_eclat.lua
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

local JUTSU_ID = "sokuton_1"
local KG_NAME  = "Sokuton"

-- E lance la rafale plus tot. Tant que la technique attend E (mudras, visee) ou frappe encore, les actions
-- de pupille, sur la meme touche par defaut (saut Mugen, vision Hyuga, copie Sharingan, soleils Taiyogan),
-- ne partent pas, ni le coup special du katana. Le client ne voit que les drapeaux reseau ; le serveur voit
-- aussi la rafale en cours. Declaree dans ARK_TOUCHE_E (ark_core, sh_ark_touche_e.lua).
function ARK_Sokuton1TientE(ply)
    if not IsValid(ply) then return false end
    if ply:GetNWBool("Ark_Sokuton1_EToAdvance", false) or ply:GetNWBool("Ark_Sokuton1_Selecting", false) then return true end
    return SERVER and ply.Ark_Sokuton1_Active == true
end
ARK_TOUCHE_E = ARK_TOUCHE_E or {}
ARK_TOUCHE_E.sokuton_1 = ARK_Sokuton1TientE

local NET_LOCK      = "Ark_Sokuton1_LockTarget"
local NET_MARK_ADD  = "Ark_Sokuton1_MarkAdded"
local NET_MARK_CLR  = "Ark_Sokuton1_MarksClear"
local NET_ADVANCE   = "Ark_Sokuton1_AdvanceSelect"
local NET_DASH_VFX  = "Ark_Sokuton1_DashVFX"

local function sameSquad(a, b)
    local find = _G.ARK_FindPlayerSquad
    if not find or not IsValid(a) or not IsValid(b) then return false end
    local sa, sb = find(a), find(b)
    if sa == nil or sb == nil then return false end
    if sa == false or sb == false then return false end
    if type(sa) == "number" and type(sb) == "number" and sa == 0 and sb == 0 then return false end
    return sa == sb
end

local function losToTarget(attacker, target)
    if not IsValid(attacker) or not IsValid(target) then return false end
    local tr = util.TraceLine({
        start = attacker:GetShootPos(),
        endpos = target:WorldSpaceCenter(),
        filter = attacker,
        mask = MASK_SHOT,
    })
    return IsValid(tr.Entity) and tr.Entity == target
end

-- Un joueur invisible n'est ni entoure d'un halo (a travers les murs, il le
-- trahirait), ni marquable, ni frappe s'il le devient avant son tour
-- (15 octobre 2026).
local function Cache(p)
    return ARK_IsPlayerInvisible ~= nil and ARK_IsPlayerInvisible(p)
end

if SERVER then include("ark_sv_blocs/autorun/sokuton_impulsion_eclat.lua")(NET_LOCK, NET_MARK_ADD, NET_MARK_CLR, NET_ADVANCE, NET_DASH_VFX, Cache, sameSquad, losToTarget, JUTSU_ID, KG_NAME) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sokuton_impulsion_eclat.lua, plus envoyee aux joueurs

if CLIENT then
    local nextLockSend = 0
    local nextAdvanceSend = 0
    local lastLockEntIdx = -1
    local marked = {}
    local haloCacheTime = 0
    local haloRed = {}
    local haloWhite = {}

    local function getSokuton1MarkMaxRange(ply)
        if not IsValid(ply) then return 2400 end
        local lvl = (ARK_GetJutsuLevel and ARK_GetJutsuLevel(ply, JUTSU_ID)) or 1
        local tree = ARK_KEKKEI_GENKAI_TREES and ARK_KEKKEI_GENKAI_TREES[KG_NAME]
        local j = tree and tree[JUTSU_ID]
        local lv = j and j.levels and j.levels[lvl]
        return math.max(400, tonumber(lv and lv.mark_max_range) or 2400)
    end

    net.Receive(NET_MARK_ADD, function()
        local e = Entity(net.ReadUInt(16))
        if IsValid(e) and e:IsPlayer() then
            table.insert(marked, e)
            haloCacheTime = 0
        end
    end)

    net.Receive(NET_MARK_CLR, function()
        marked = {}
        haloRed = {}
        haloWhite = {}
    end)

    local function rebuildSokuton1HaloCache(lp)
        haloRed = {}
        haloWhite = {}
        local maxR = getSokuton1MarkMaxRange(lp)
        local maxRSq = maxR * maxR
        local markedSet = {}
        for _, m in ipairs(marked) do
            if IsValid(m) then markedSet[m] = true end
        end
        for _, m in ipairs(marked) do
            if IsValid(m) and m:Alive() and m ~= lp and not Cache(m) then
                haloRed[#haloRed + 1] = m
            end
        end
        for _, p in ipairs(player.GetAll()) do
            if not IsValid(p) or not p:Alive() or p == lp then continue end
            if markedSet[p] then continue end
            if sameSquad(lp, p) then continue end
            if lp:GetPos():DistToSqr(p:GetPos()) > maxRSq then continue end
            if Cache(p) then continue end
            if not losToTarget(lp, p) then continue end
            haloWhite[#haloWhite + 1] = p
        end
    end

    hook.Add("PreDrawHalos", "Ark_Sokuton1_SelectHalos", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        if not lp:GetNWBool("Ark_Sokuton1_Selecting", false) then return end
        if CurTime() > lp:GetNWFloat("Ark_Sokuton1_SelectEnd", 0) then return end

        if #haloWhite > 0 then
            ARK.HaloAdd(haloWhite, Color(255, 255, 255), 2, 2, 2, true, true)
        end
        if #haloRed > 0 then
            ARK.HaloAdd(haloRed, Color(255, 50, 50), 2, 2, 2, true, true)
        end
    end)

    -- table reutilisee (zero alloc par frame)
    local sokuton1SelectBwColorTab = {
        ["$pp_colour_addr"] = 0,
        ["$pp_colour_addg"] = 0,
        ["$pp_colour_addb"] = 0,
        ["$pp_colour_brightness"] = -0.02,
        ["$pp_colour_contrast"] = 1.12,
        ["$pp_colour_colour"] = 0,
        ["$pp_colour_mulr"] = 0,
        ["$pp_colour_mulg"] = 0,
        ["$pp_colour_mulb"] = 0,
    }

    hook.Add("RenderScreenspaceEffects", "Ark_Sokuton1_SelectBW", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        if not lp:GetNWBool("Ark_Sokuton1_Selecting", false) then return end
        if CurTime() > lp:GetNWFloat("Ark_Sokuton1_SelectEnd", 0) then return end

        DrawColorModify(sokuton1SelectBwColorTab)
    end)

    hook.Add("Think", "Ark_Sokuton1_ClientSelect", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        local selecting = lp:GetNWBool("Ark_Sokuton1_Selecting", false)
        local selEnd = lp:GetNWFloat("Ark_Sokuton1_SelectEnd", 0)
        if selecting and CurTime() <= selEnd then
            local t = CurTime()
            if t >= haloCacheTime then
                haloCacheTime = t + 0.12
                rebuildSokuton1HaloCache(lp)
            end
            local tr = util.TraceHull({
                start = lp:GetShootPos(),
                endpos = lp:GetShootPos() + lp:GetAimVector() * 8192,
                mins = Vector(-8, -8, -8),
                maxs = Vector(8, 8, 8),
                filter = lp,
                mask = MASK_SHOT,
            })
            local ent = tr.Entity
            if not IsValid(ent) or not ent:IsPlayer() or ent == lp then return end
            local entIdx = ent:EntIndex()
            if entIdx ~= lastLockEntIdx then

                nextLockSend = 0
                lastLockEntIdx = entIdx
            end
            if t < nextLockSend then return end
            nextLockSend = t + 0.035
            net.Start(NET_LOCK)
            net.WriteUInt(entIdx, 16)
            net.SendToServer()
        else
            -- 19/12 : au repos (chaque image, chez tous les clients), plus deux tables neuves : on ne vide que ce qui est
            -- plein, comme `marked` juste au-dessus
            if #marked > 0 then marked = {} end
            if haloRed[1] ~= nil then haloRed = {} end
            if haloWhite[1] ~= nil then haloWhite = {} end
            lastLockEntIdx = -1
        end
    end)

    hook.Add("PlayerButtonDown", "Ark_Sokuton1_AdvanceKey", function(ply, btn)
        if ply ~= LocalPlayer() then return end
        if btn ~= KEY_E then return end
        if not ply:GetNWBool("Ark_Sokuton1_EToAdvance", false) then return end
        local t = CurTime()
        if t < nextAdvanceSend then return end
        nextAdvanceSend = t + 0.35
        net.Start(NET_ADVANCE)
        net.SendToServer()
    end)

    net.Receive(NET_DASH_VFX, function()
        local ply = net.ReadEntity()
        local startPos = net.ReadVector()
        local endPos = net.ReadVector()
        if not IsValid(ply) then return end

        ParticleEffect("arkaia_20_forward_dash_main", startPos, Angle(0, 0, 0))
        timer.Simple(0.05, function()
            if IsValid(ply) then
                ParticleEffect("arkaia_20_forward_dash_main", endPos, Angle(0, 0, 0))
            end
        end)

        local direction = (endPos - startPos):GetNormalized()
        local distance = startPos:Distance(endPos)
        local steps = math.min(10, math.floor(distance / 50))
        for i = 1, steps do
            local t = i / steps
            local pos = LerpVector(t, startPos, endPos)
            timer.Simple(t * 0.1, function()
                local ed = EffectData()
                ed:SetOrigin(pos)
                ed:SetScale(0.5)
                util.Effect("ManhackSparks", ed)
            end)
        end
    end)
end


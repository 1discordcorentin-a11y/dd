-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_kibutsuji_pupille.lua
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

if not CLIENT then return end

local detectedPlayers = {}
local jutsuIconCache = {}
local LOCAL_MEDAN_PFX = "arkaia_medan_kibu_v2"
local LOCAL_MEDAN_SFX = "ark_sound/kibutsuji/kibutsuji_medan.wav"

local MEDAN_HEAD_FX_DURATION = 5

local function IsKibutsujiClanLocal()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    local c = lp:GetNWString("ark_clan", "")
    if c ~= "" then return c == "Kibutsuji" end
    return lp.Ark_CharacterData and lp.Ark_CharacterData.ark_clan == "Kibutsuji"
end

local function cleanupMedanHeadFx(target)
    if not IsValid(target) then return end
    local fx = target._ArkKibuMedanClientFx
    if IsValid(fx) then
        fx:Fire("Stop")
        fx:Fire("Kill", "", 0.08)
    end
    target._ArkKibuMedanClientFx = nil
    local tname = target._ArkKibuMedanClientFxTimer
    if tname then
        timer.Remove(tname)
        target._ArkKibuMedanClientFxTimer = nil
    end
end

local function PlayLocalMedanOn(target)
    if not IsValid(target) or not target:IsPlayer() then return end
    if not IsKibutsujiClanLocal() then return end

    if game and game.PrecacheParticleSystem then
        pcall(game.PrecacheParticleSystem, LOCAL_MEDAN_PFX)
    end

    cleanupMedanHeadFx(target)

    local fx = ents.CreateClientside and ents.CreateClientside("info_particle_system") or nil
    if IsValid(fx) then
        fx:SetKeyValue("effect_name", LOCAL_MEDAN_PFX)
        fx:SetKeyValue("start_active", "1")
        fx:SetMoveType(MOVETYPE_NONE)
        fx:SetSolid(SOLID_NONE)
        fx:SetNotSolid(true)
        fx:SetPos(target:GetPos())
        fx:SetAngles(angle_zero)
        fx:SetParent(target)
        local headBone = target:LookupBone("ValveBiped.Bip01_Head1")
        if headBone and headBone >= 0 and fx.FollowBone then
            fx:FollowBone(target, headBone)
            fx:SetLocalPos(Vector(0, 0, 8))
            fx:SetLocalAngles(angle_zero)
        else
            fx:SetLocalPos(Vector(0, 0, 72))
            fx:SetLocalAngles(angle_zero)
        end
        fx:Spawn()
        fx:Activate()
        fx:Fire("Start")
        target._ArkKibuMedanClientFx = fx

        local tname = "ArkKibuMedanHead_" .. target:EntIndex()
        timer.Remove(tname)
        timer.Create(tname, MEDAN_HEAD_FX_DURATION, 1, function()
            if IsValid(target) then
                cleanupMedanHeadFx(target)
            end
        end)
        target._ArkKibuMedanClientFxTimer = tname
    elseif ParticleEffectAttach then
        local att = target:LookupAttachment("eyes")
        if not att or att <= 0 then
            att = target:LookupAttachment("head")
        end
        if att and att > 0 then
            ParticleEffectAttach(LOCAL_MEDAN_PFX, PATTACH_POINT_FOLLOW, target, att)
        else
            ParticleEffect(LOCAL_MEDAN_PFX, target:EyePos(), Angle(0, 0, 0), target)
        end
    end

    if target == LocalPlayer() then
        surface.PlaySound(LOCAL_MEDAN_SFX)
    end
end

net.Receive("ARK_Kibutsuji_LocalMedan", function()
    local target = net.ReadEntity()
    PlayLocalMedanOn(target)
end)

net.Receive("KIBUTSUJI_DETECT", function()
    detectedPlayers = {}
    local count = net.ReadUInt(16)
    for i = 1, count do
        local ent = net.ReadEntity()
        if IsValid(ent) then
            detectedPlayers[#detectedPlayers + 1] = ent
        end
    end
end)

hook.Add("PreDrawTranslucentRenderables", "Kibutsuji_PlayerHalos", function(bDepth, bSky)
    -- Les passes profondeur/skybox ne demandent pas de contours.
    if bDepth or bSky then return end
    local ply = LocalPlayer()
    if not ply:GetNWBool("KibutsujiPupilleActive", false) then return end
    if #detectedPlayers == 0 then return end
    if not CustomOutline then return end

    local visionRange = ply:GetNWFloat("Kibutsuji_VisionRange", 8000)
    local maxDistSqr  = visionRange * visionRange
    local myPos       = ply:GetPos()
    local myFaction   = ply.Ark_CharacterData and ply.Ark_CharacterData.ark_faction

    local allies, enemies = {}, {}
    for _, p in ipairs(detectedPlayers) do
        if IsValid(p) and p:Alive() and myPos:DistToSqr(p:GetPos()) <= maxDistSqr then
            local theirFaction = p:GetNWString("ark_faction", "")
            if myFaction and theirFaction == myFaction then
                allies[#allies + 1] = p
            else
                enemies[#enemies + 1] = p
            end
        end
    end

    CustomOutline.AddOutline(allies, Color(0, 150, 255), "Kibutsuji.Allies")
    CustomOutline.AddOutline(enemies, Color(255, 50, 50), "Kibutsuji.Enemies")
end)

hook.Add("PostDrawTranslucentRenderables", "Kibutsuji_ShowJutsu", function()
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    local ply = LocalPlayer()
    if not ply:GetNWBool("KibutsujiPupilleActive", false) then return end

    for _, p in ipairs(detectedPlayers) do
        if not IsValid(p) or not p:Alive() or p == ply then continue end

        local jutsuKey = ARK_TechniqueVue and ARK_TechniqueVue(p) or ""
        if jutsuKey == "" then
            jutsuKey = p:GetNWString("ArkCombat_ActiveJutsu", "")
        end
        if jutsuKey == "" then continue end

        local jutsuIcon = nil
        if JUTSU_SKILL_TREES then
            for _, tree in pairs(JUTSU_SKILL_TREES) do
                if tree[jutsuKey] and tree[jutsuKey].icon then
                    local iconPath = tree[jutsuKey].icon
                    if not jutsuIconCache[iconPath] then
                        jutsuIconCache[iconPath] = Material(ARK_JutsuIconPath(iconPath))
                    end
                    jutsuIcon = jutsuIconCache[iconPath]
                    break
                end
            end
        end

        if not jutsuIcon and SUB_JUTSU_TREE and SUB_JUTSU_TREE[jutsuKey] then
            local iconPath = SUB_JUTSU_TREE[jutsuKey].icon
            if iconPath then
                if not jutsuIconCache[iconPath] then
                    jutsuIconCache[iconPath] = Material(ARK_JutsuIconPath(iconPath))
                end
                jutsuIcon = jutsuIconCache[iconPath]
            end
        end

        if not jutsuIcon then continue end

        local headPos = p:GetPos() + Vector(0, 0, 85)
        local dist = ply:EyePos():Distance(headPos)
        local maxDist = ply:GetNWFloat("Kibutsuji_VisionRange", 0)
        if maxDist <= 0 then maxDist = 8000 end
        if dist > maxDist then continue end

        local ang = (headPos - ply:EyePos()):Angle()
        ang:RotateAroundAxis(ang:Up(), -90)
        ang:RotateAroundAxis(ang:Forward(), 90)

        local scale = math.Clamp(0.1 + (dist / 15000), 0.1, 0.25)
        local iconSize = 128

        cam.Start3D2D(headPos, ang, scale)
            surface.SetDrawColor(0, 0, 0, 150)
            surface.DrawRect(-iconSize / 2 - 4, -iconSize / 2 - 4, iconSize + 8, iconSize + 8)
            surface.SetDrawColor(255, 255, 255, 230)
            surface.SetMaterial(jutsuIcon)
            surface.DrawTexturedRect(-iconSize / 2, -iconSize / 2, iconSize, iconSize)
        cam.End3D2D()
    end
end)


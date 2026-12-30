-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/mokuton_miriade.lua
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
    AddCSLuaFile()
end

-- Miriade portee en SUB-JUTSU (cle conservee "mokuton_miriade" pour ne pas
-- casser les couches de resistance / refs NWvar). Config lue depuis
-- SUB_JUTSU_TREE via ARK_SUBJUTSU_SV, niveau via ARK_GetSubJutsuLevel.
local JUTSU_ID = "mokuton_miriade"
local MIRIADE_MODEL = "models/arkaia/slayn/376/statutbois.mdl"

local MIRIADE_SEQS = {
    IDLE = "statutbois_idle",
    ATTACK1 = "statutbois_atk1",
    ATTACK2 = "statutbois_atk2",
    ATTACK3 = "statutbois_atk3"
}

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end

    -- doit reellement posseder le sub-jutsu (pas de fallback niveau 1 : evite
    -- qu'un slot perime ex-KG permette de lancer la transfo sans la posseder)
    local lvlIndex = ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JUTSU_ID)
    if not lvlIndex or lvlIndex < 1 then return end

    local stats = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvlIndex)
    if not stats then return end

    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end

    if ARK_TryConsumeChakra and not ARK_TryConsumeChakra(ply, stats.chakra_cost) then
        return
    end

    if ARK_SetJutsuCooldown then
        ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)
    end

    if ply:GetNWBool("Ark_IsMiriade") or ply:GetNWBool("Ark_IsGolem") then return end

    -- handseal Mokuton (wooden dragon) au lieu des mudras classiques
    ply.Ark_CombatFrozen = true
    ARK_Mokuton_Handseal(ply, 3.0, function()
        ply.Ark_CombatFrozen = false
        PerformMiriade(ply, stats)
    end)
end

function PerformMiriade(ply, stats)

    ply:SetNWBool("Ark_IsMiriade", true)
    ply:SetNWBool("Ark_IsGolem", true)
    ply:SetNWString("ArkCameraMode", "miriade")
    ply.Ark_FormattedMiriadeStats = stats

    if ply:GetNWBool("InCombatMode", false) then
        ply:SetNWBool("InCombatMode", false)
        net.Start("ARK_UpdateCombatMode")
        net.WriteBool(false)
        net.Send(ply)
    end

    ply:DrawShadow(false)

    ply:SetWalkSpeed(1)
    ply:SetRunSpeed(1)
    ply:SetJumpPower(0)

    ParticleEffectAttach("arkaia_striderbuster_explode_smoke", PATTACH_ABSORIGIN_FOLLOW, ply, 0)
    ParticleEffectAttach("arkaia_smoke_big_striker_2", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

    ply:EmitSound("slayn/arkaia/arkaia_bakuton/invocation_bigbird.wav", 100, 100)
    ply:EmitSound("ark_miriade.wav", 100, 100)

    net.Start("Ark_Miriade_Transform")
        net.WriteEntity(ply)
        net.WriteBool(true)
        net.WriteString(MIRIADE_MODEL)
    net.SendPVS(ply:GetPos())

    ply.MiriadeHandDamage = stats.hand_damage or 100

    if ARK_InitResistanceLayers then
        ARK_InitResistanceLayers(ply)
        local res = stats.resistance or 0.6
        ply.Ark_Runtime.ResistanceLayers.physical.mokuton_miriade = res
        ply.Ark_Runtime.ResistanceLayers.jutsu.mokuton_miriade = res
        if ARK_RecalculateFinalResistance then ARK_RecalculateFinalResistance(ply) end
    end

    ARK_StartDuration(ply, JUTSU_ID, "Miriade des Paumes", stats.duration or 60, {60, 160, 60})

    timer.Create("Ark_Miriade_Timer_"..ply:SteamID64(), stats.duration or 60, 1, function()
        if IsValid(ply) then
            EndMiriade(ply)
        end
    end)
end

function EndMiriade(ply)

    ARK_StopDuration(ply, JUTSU_ID)

    ply:SetNWBool("Ark_IsMiriade", false)
    ply:SetNWBool("Ark_IsGolem", false)
    ply:SetNWString("ArkCameraMode", "")
    ply:DrawShadow(true)

    -- 19/12 : la vitesse revient par le calcul commun (grade, classe, equipement, couches en cours). L'ancien appel
    -- visait une fonction absente, et le repli posait 250 / 500 en dur, qui restaient jusqu'au prochain recalcul.
    if ARK_RecalculateFinalSpeed and ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
        ARK_RecalculateFinalSpeed(ply)
    else
        ply:SetWalkSpeed(250)
        ply:SetRunSpeed(500)
    end
    ply:SetJumpPower(200)

    if ply.Ark_Runtime and ply.Ark_Runtime.ResistanceLayers then
        ply.Ark_Runtime.ResistanceLayers.physical.mokuton_miriade = nil
        ply.Ark_Runtime.ResistanceLayers.jutsu.mokuton_miriade = nil
        if ARK_RecalculateFinalResistance then ARK_RecalculateFinalResistance(ply) end
    end

    net.Start("Ark_Miriade_Transform")
        net.WriteEntity(ply)
        net.WriteBool(false)
    net.SendPVS(ply:GetPos())

    ply:EmitSound("slayn/arkaia/arkaia_physics_concrete/concrete_break2.wav")
end

if SERVER then
    hook.Add("KeyPress", "Ark_Miriade_Input", function(ply, key)
        if not ply:GetNWBool("Ark_IsMiriade") then return end

        if key == IN_ATTACK then
        if (ply.Ark_MiriadeAttackDelay or 0) > CurTime() then return end

        local anims = {MIRIADE_SEQS.ATTACK1, MIRIADE_SEQS.ATTACK2, MIRIADE_SEQS.ATTACK3}
        local anim = table.Random(anims)
        local duration = 2.0

        net.Start("Ark_Miriade_Attack")
            net.WriteEntity(ply)
            net.WriteString(anim)
        net.SendPVS(ply:GetPos())

        ply.Ark_MiriadeAttackDelay = CurTime() + 12.0

        local dmg = ply.MiriadeHandDamage or 100
        local handCount = 100

        local aimDir = Angle(0, ply:EyeAngles().y, 0):Forward()

        local centerPos = ply:GetPos() + aimDir * 800

        for i=1, handCount do
            timer.Simple(i * 0.1, function()
                if not IsValid(ply) or not ply:GetNWBool("Ark_IsMiriade") then return end

                local targetOffset = Vector(math.random(-1000, 1000), math.random(-1000, 1000), 0)
                local targetPos = centerPos + targetOffset

                local spawnOrigin = ply:GetPos() + Vector(0,0,800) + ply:GetForward() * 30 + ply:GetRight() * (math.random(-300, 300))

                local hand = ents.Create("ent_mokuton_miriade_hand")
                if IsValid(hand) then
                    hand:SetPos(spawnOrigin)

                    local dir = (targetPos - spawnOrigin):GetNormalized()
                    local ang = dir:Angle()

                    ang:RotateAroundAxis(ang:Right(), -90)

                    hand:SetAngles(ang)
                    hand:SetOwner(ply)
                    hand:SetDamage(dmg)
                    hand:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)
                    hand:Spawn()

                    local phys = hand:GetPhysicsObject()
                    if IsValid(phys) then
                        phys:Wake()
                        phys:SetVelocity(dir * 3000)
                    end
                end
            end)
        end
    end
end)
end

hook.Add("PlayerDeath", "Ark_Miriade_Death", function(ply)
    if ply:GetNWBool("Ark_IsMiriade") then
        EndMiriade(ply)
    end
end)

if SERVER then
    util.AddNetworkString("Ark_Miriade_Transform")
    util.AddNetworkString("Ark_Miriade_Attack")
end

if CLIENT then
    local function GetMiriadeModel(ply, model)
        if not IsValid(ply) then return nil end
        if not IsValid(ply.Ark_CSModel_Miriade) then
            local cs = ClientsideModel(model or MIRIADE_MODEL)
            if IsValid(cs) then
                cs:SetNoDraw(true)

                cs:SetRenderBounds(Vector(-1000, -1000, -500), Vector(1000, 1000, 2000))
                ply.Ark_CSModel_Miriade = cs
            end
        end
        return ply.Ark_CSModel_Miriade
    end

    net.Receive("Ark_Miriade_Transform", function()
        local ply = net.ReadEntity()
        local enable = net.ReadBool()
        local model = net.ReadString() or ""

        if not IsValid(ply) then return end

        if enable then
            ply.Ark_IsMiriade_Active = true
            ply.Ark_Miriade_ModelName = model
            GetMiriadeModel(ply, model)
        else
            ply.Ark_IsMiriade_Active = false
            if IsValid(ply.Ark_CSModel_Miriade) then
                ply.Ark_CSModel_Miriade:Remove()
                ply.Ark_CSModel_Miriade = nil
            end
        end
    end)

    hook.Add("PrePlayerDraw", "Ark_Miriade_GlobalDraw", function(ply)
        if not ply:GetNWBool("Ark_IsMiriade") then
            if ply.Ark_CSModel_Miriade then
                ply.Ark_CSModel_Miriade:Remove()
                ply.Ark_CSModel_Miriade = nil
            end
            return
        end

        local cs = GetMiriadeModel(ply, ply.Ark_Miriade_ModelName)
        if not IsValid(cs) then return end

        cs:SetPos(ply:GetPos())
        cs:SetAngles(Angle(0, ply:EyeAngles().y, 0))

        if ARK_AvancerAnim then ARK_AvancerAnim(cs) else cs:FrameAdvance(FrameTime()) end
        cs:DrawModel()

        return true
    end)

    net.Receive("Ark_Miriade_Attack", function()
        local ply = net.ReadEntity()
        local anim = net.ReadString()

        if IsValid(ply) and IsValid(ply.Ark_CSModel_Miriade) then
            local cs = ply.Ark_CSModel_Miriade
            cs:ResetSequence(anim)
            cs:SetCycle(0)
            cs:SetPlaybackRate(1.0)

        end
    end)
end


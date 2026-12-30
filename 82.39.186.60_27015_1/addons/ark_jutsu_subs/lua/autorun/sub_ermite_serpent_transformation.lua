-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_ermite_serpent_transformation.lua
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
    util.AddNetworkString("Ark_SerpentGiant_Toggle")
    util.AddNetworkString("Ark_SerpentGiant_Attack")
end

local JUTSU_ID = "sub_ermite_serpent_transformation"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local SNAKE_MODEL = "models/arkaia/slayn/376/giantsnake.mdl"

local SERPENT_SEQS = {
    IDLE = "giantsnakeidle",
    RUN = "giantsnake_run_base",
    ATTACK_BITE = "giantsnakeattackbite",
    ATTACK_CONSECUTIVE = "giantsnakeconsuquetiveattack",
    ATTACK_BULLET = "giantsnakebullet",
    ATTACK_SPINE = "guabtsbajespineattack"
}

local DMG_BITE = 800
local DMG_ZONE = 600

if SERVER then include("ark_sv_blocs/autorun/sub_ermite_serpent_transformation.lua")(JUTSU_ID, SERPENT_SEQS) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_ermite_serpent_transformation.lua, plus envoyee aux joueurs

local function RestoreAppearance(ply)
    if not IsValid(ply) then return end

    if ply:GetNWBool("Ark_IsGiantSnake") then
        ARK_StopDuration(ply, JUTSU_ID)
        ply:SetNWBool("Ark_IsGiantSnake", false)

        ply:SetNWString("ArkCameraMode", "")

        net.Start("Ark_SerpentGiant_Toggle")
        net.WriteEntity(ply)
        net.WriteBool(false)
        net.SendPVS(ply:GetPos())

        if IsValid(ply.Ark_TransformAura) then
            ply.Ark_TransformAura:Remove()
            ply.Ark_TransformAura = nil
        end

        ply:SetViewOffset(Vector(0, 0, 64))
        ply:SetViewOffsetDucked(Vector(0, 0, 28))

        if ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
            ply.Ark_Runtime.SpeedLayers.serpent_giant = nil
            if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
        end
        ply.Ark_OriginalSpeed_Snake = nil

        -- La reserve de PV de la forme disparait avec elle.
        ply:SetNWInt("Ark_SerpentGiant_PV", 0)
        ply:SetNWInt("Ark_SerpentGiant_PVMax", 0)
        ply.Ark_SerpentGiant_FormeRes = nil
    end
end

local function TransformToSnake(ply, stats)
    if not IsValid(ply) then return end

    if ply:GetNWBool("InCombatMode", false) then
        ply:SetNWBool("InCombatMode", false)
        net.Start("ARK_UpdateCombatMode")
        net.WriteBool(false)
        net.Send(ply)
        hook.Run("ARK_OnCombatModeDisabled", ply)
    end

    local speedMult = tonumber(stats.move_speed_bonus) or 1.0
    speedMult = math.Clamp(speedMult, 0.5, 3.0)
    ply.Ark_Runtime = ply.Ark_Runtime or {}
    ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
    ply.Ark_Runtime.SpeedLayers.serpent_giant = speedMult
    if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end

    -- LA FORME A SES PROPRES PV (`health_bonus`, reglable au panel). Declares
    -- depuis toujours, lus par personne : le serpent encaissait tout sur les
    -- PV de son lanceur. Sa resistance (`damage_resistance`, jusqu'ici lue par
    -- personne elle aussi) reduit ce que la reserve paie. La config parle en
    -- pour-cent (50), la reserve en fraction, plafonnee a 90 % comme l'araignee.
    local formeRes = tonumber(stats.damage_resistance) or 0
    if formeRes > 1 then formeRes = formeRes / 100 end
    ply.Ark_SerpentGiant_FormeRes = math.Clamp(formeRes, 0, 0.9)
    local formePV = math.max(0, math.floor(tonumber(stats.health_bonus) or 0))
    ply:SetNWInt("Ark_SerpentGiant_PVMax", formePV)
    ply:SetNWInt("Ark_SerpentGiant_PV", formePV)

    ply:SetNWBool("Ark_IsGiantSnake", true)

    ply:SetNWString("ArkCameraMode", "snake_giant")

    net.Start("Ark_SerpentGiant_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(true)
    net.WriteString(stats.model or SNAKE_MODEL)
    net.SendPVS(ply:GetPos())

    local effectdata = EffectData()
    effectdata:SetOrigin(ply:GetPos())
    util.Effect("Explosion", effectdata)

    if IsValid(ply.Ark_TransformAura) then ply.Ark_TransformAura:Remove() end
    local aura = ents.Create("info_particle_system")
    if IsValid(aura) then
        aura:SetKeyValue("effect_name", "arkaia_smoke_ayatsuri_4")
        aura:SetPos(ply:GetPos())
        aura:SetParent(ply)
        aura:Spawn()
        aura:Activate()
        aura:Fire("Start")
        ply.Ark_TransformAura = aura
    end

    ARK_StartDuration(ply, JUTSU_ID, "Serpent Géant", stats.duration, {100, 220, 100})

    timer.Create("Ark_SerpentGiant_" .. ply:SteamID64(), stats.duration, 1, function()
        RestoreAppearance(ply)
    end)
end

hook.Add("PlayerDeath", "Ark_SerpentGiant_Restore_" .. JUTSU_ID, function(ply)
    if ply:GetNWBool("Ark_IsGiantSnake") then
        timer.Remove("Ark_SerpentGiant_" .. ply:SteamID64())
        RestoreAppearance(ply)
    end
end)

-- LA FORME ENCAISSE A LA PLACE DU JOUEUR.
--
--  Meme contrat que le basilic Karatachi et le Susano parfait : tant que la
--  reserve tient, le coup va sur elle et pas sur les PV du lanceur ; a zero
--  la transformation prend fin, et le coup qui l'a brisee est absorbe en
--  entier (c'est lui qui a paye la derniere miette de la forme).
--
--  ARK_PreDamageAbsorb passe AVANT les resistances du pipeline : on applique
--  donc ici la resistance de la forme a ce que la reserve paie. Sans ca,
--  damage_resistance redevenait lettre morte des que la forme a des PV.
if SERVER then
    hook.Add("ARK_PreDamageAbsorb", "Ark_SerpentGiant_FormePV", function(target, amount, attacker, _, dmgType)
        if not IsValid(target) or not target:IsPlayer() then return end
        if not target:GetNWBool("Ark_IsGiantSnake") then return end

        local pv = target:GetNWInt("Ark_SerpentGiant_PV", 0)
        if pv <= 0 then return end

        -- Un cout paye par le lanceur lui-meme reste sur ses PV. Un coequipier
        -- d'escouade, lui, n'use pas la forme : le pipeline annule son coup
        -- plus loin, on le laisse passer jusque-la.
        if attacker == target then return end
        if ARK_TelepathieProtege and ARK_TelepathieProtege(attacker, target) then return end
        if IsValid(attacker) and attacker:IsPlayer() and ARK_FindPlayerSquad then
            local src = ARK_AttaquantReel and ARK_AttaquantReel(attacker) or attacker
            local sqA, sqT = ARK_FindPlayerSquad(src), ARK_FindPlayerSquad(target)
            if sqA and sqT and sqA == sqT then return end
        end
        -- 19/12 : un joueur interdit (echecs, Battle, autre monde) n'use pas la forme non plus.
        if ARK_AlliesProteges and ARK_AlliesProteges(attacker, target) then return end

        local paye = math.max(0, math.floor((tonumber(amount) or 0) * (1 - (target.Ark_SerpentGiant_FormeRes or 0))))
        pv = math.max(0, pv - paye)
        target:SetNWInt("Ark_SerpentGiant_PV", pv)

        -- L'attaquant voit son chiffre : sans lui, frapper la forme ne
        -- montrait rien et passait pour un coup sans effet.
        if paye > 0 and ARK_ShowDamageTo and IsValid(attacker) then
            ARK_ShowDamageTo(attacker, target, paye, dmgType or "physical", false, false)
        end

        if pv <= 0 then
            timer.Remove("Ark_SerpentGiant_" .. target:SteamID64())
            RestoreAppearance(target)

            local ed = EffectData()
            ed:SetOrigin(target:GetPos())
            util.Effect("Explosion", ed)
        end

        return true
    end)
end

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)

    if not stats then return end

    if ply:GetNWBool("Ark_IsGiantSnake") then
        return
    end

    if ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end

    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then
        return
    end

    ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)

    local dur = 1
    if ARK_ANIM then
        dur = ARK_ANIM:Play(ply, "ark_senju") or 1
    end

    ply.Ark_AnimLocked = CurTime() + dur

    timer.Simple(dur, function()
        TransformToSnake(ply, stats)
    end)
end

if SERVER then return end

hook.Remove("KeyPress", "Ark_SerpentGiant_InputServer_" .. JUTSU_ID)

net.Receive("Ark_SerpentGiant_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    local model = enable and net.ReadString() or nil

    if IsValid(ply) then
        ply.Ark_IsGiantSnake_Client = enable
        ply.Ark_GiantSnake_ModelName = model

        if not enable and ply.Ark_CSModel_Snake then
            ply.Ark_CSModel_Snake:Remove()
            ply.Ark_CSModel_Snake = nil
        end
    end
end)

net.Receive("Ark_SerpentGiant_Attack", function()
    local ply = net.ReadEntity()
    local seqName = net.ReadString()

    if IsValid(ply) and ply.Ark_CSModel_Snake then
        local csModel = ply.Ark_CSModel_Snake
        local seqId = csModel:LookupSequence(seqName)

        if seqId and seqId ~= -1 then
            local dur = csModel:SequenceDuration(seqId)

            ply.Ark_SnakeAttackSeq = seqId
            ply.Ark_SnakeAttackEnd = CurTime() + dur

            csModel:ResetSequence(seqId)
            csModel:SetCycle(0)

        end
    end
end)

local function GetSnakeModel(ply)
    if not IsValid(ply) then return nil end
    local mdlName = ply.Ark_GiantSnake_ModelName or SNAKE_MODEL

    if not IsValid(ply.Ark_CSModel_Snake) then
        ply.Ark_CSModel_Snake = ClientsideModel(mdlName)
        ply.Ark_CSModel_Snake:SetNoDraw(true)
        ply.Ark_CSModel_Snake:SetModelScale(3)
    end

    return ply.Ark_CSModel_Snake
end

hook.Add("PrePlayerDraw", "Ark_SerpentGiant_Draw_" .. JUTSU_ID, function(ply)
    if not ply:GetNWBool("Ark_IsGiantSnake") then

        if ply.Ark_CSModel_Snake then
            ply.Ark_CSModel_Snake:Remove()
            ply.Ark_CSModel_Snake = nil
        end
        return
    end

    local csModel = GetSnakeModel(ply)
    if not IsValid(csModel) then return end

    local velocity = ply:GetVelocity()
    local speed = velocity:Length2D()
    local desiredSeqName = SERPENT_SEQS.IDLE
    local playbackRate = 1.0
    local zOffset = 120

    if speed > 5 then
        desiredSeqName = SERPENT_SEQS.RUN
        playbackRate = math.Clamp(speed / 900, 0.1, 1.2)
        zOffset = 0
    end

    local isAttacking = false

    if ply.Ark_SnakeAttackSeq and ply.Ark_SnakeAttackEnd and CurTime() < ply.Ark_SnakeAttackEnd then

         if csModel:GetSequence() ~= ply.Ark_SnakeAttackSeq then
             csModel:ResetSequence(ply.Ark_SnakeAttackSeq)
             csModel:SetCycle(0)
         end

         isAttacking = true
         playbackRate = 1.0
         zOffset = 120
    else

        ply.Ark_SnakeAttackSeq = nil
    end

    if not isAttacking then

        local seqId = csModel:LookupSequence(desiredSeqName)

        -- Une sequence introuvable rend -1 : sans ce garde, ResetSequence(-1)
        -- repartait a chaque image et figeait le serpent sur sa premiere pose.
        if seqId >= 0 and csModel:GetSequence() ~= seqId then
            csModel:ResetSequence(seqId)
            csModel:SetCycle(0)
        end
    end

    local pos = ply:GetPos()
    pos.z = pos.z + zOffset

    csModel:SetPos(pos)
    -- Yaw du regard (pitch/roll a 0). ply:GetAngles() = angles du MODELE joueur : ce hook
    -- retourne true donc le modele joueur n'est jamais rendu et ses angles restent figes
    -- a la transformation -> le serpent ne tournait pas. Meme fix que le taureau/golems.
    csModel:SetAngles(Angle(0, ply:EyeAngles().y, 0))

    csModel:SetPlaybackRate(playbackRate)
    if ARK_AvancerAnim then ARK_AvancerAnim(csModel) else csModel:FrameAdvance(FrameTime()) end

    csModel:DrawModel()

    return true
end)

-- Jauge des PV de la forme, pour le seul transforme : sans elle, on ne sait
-- pas combien le serpent peut encore encaisser avant de se rompre. Le texte n'est
-- recompose que quand la valeur change (aucune concatenation par image), et
-- les couleurs viennent d'ARK_UI, resolu a l'appel : ark_ui se charge apres
-- cet addon.
local formeHudPV, formeHudMax, formeHudTxt = -1, -1, ""

hook.Add("HUDPaint", "Ark_SerpentGiant_FormePV_HUD", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:GetNWBool("Ark_IsGiantSnake") then return end

    local UI = ARK_UI
    if not UI then return end

    local max = lp:GetNWInt("Ark_SerpentGiant_PVMax", 0)
    if max <= 0 then return end
    local pv = math.Clamp(lp:GetNWInt("Ark_SerpentGiant_PV", 0), 0, max)

    if pv ~= formeHudPV or max ~= formeHudMax then
        formeHudPV, formeHudMax = pv, max
        formeHudTxt = "SERPENT  " .. pv .. " / " .. max
    end

    local S = UI.S
    local w, h = S(420), S(18)
    local x, y = math.floor((ScrW() - w) * 0.5), ScrH() - S(196)

    UI.Draw(S(10), x - S(2), y - S(2), w + S(4), h + S(4), UI.C(UI.BG, 220))
    UI.Draw(S(8), x, y, w, h, UI.SURFACE_2)
    local fw = math.floor(w * pv / max)
    if fw > 0 then UI.Draw(S(8), x, y, fw, h, UI.SUCCESS) end
    draw.SimpleText(formeHudTxt, "ArkUI_Tiny", x + w * 0.5, y + h * 0.5, UI.TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

hook.Add("PostCleanupMap", "Ark_Serpent_Cleanup", function()
    for _, ply in ipairs(player.GetAll()) do
        if ply.Ark_CSModel_Snake then
            ply.Ark_CSModel_Snake:Remove()
            ply.Ark_CSModel_Snake = nil
        end
    end
end)


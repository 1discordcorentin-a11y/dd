-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_ermite_araignee_transformation.lua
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
    util.AddNetworkString("Ark_Spider_Toggle")
    util.AddNetworkString("Ark_Spider_Attack")
    util.AddNetworkString("Ark_Spider_Special")
end

local JUTSU_ID = "sub_ermite_araignee_transformation"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local SPIDER_MODEL = "models/arkaia/slayn/376/narutospider.mdl"

local SPIDER_SEQS = {
    IDLE = "spideridle",
    RUN = "spiderspl1",
    JUMP = "spiderspl2",
    WEB = "spiderspl3",
    ATTACK = "spiderspl4"
}

if SERVER then include("ark_sv_blocs/autorun/sub_ermite_araignee_transformation.lua")(JUTSU_ID, SPIDER_SEQS) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_ermite_araignee_transformation.lua, plus envoyee aux joueurs

local function RestoreSpiderAppearance(ply)
    if not IsValid(ply) then return end

    if ply:GetNWBool("Ark_IsSpider") then
        ARK_StopDuration(ply, JUTSU_ID)
        ply:SetNWBool("Ark_IsSpider", false)
        ply:SetNWString("ArkCameraMode", "")

        net.Start("Ark_Spider_Toggle")
        net.WriteEntity(ply)
        net.WriteBool(false)
        net.SendPVS(ply:GetPos())

        ply:SetViewOffset(Vector(0, 0, 64))
        ply:SetViewOffsetDucked(Vector(0, 0, 28))

        if ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
            ply.Ark_Runtime.SpeedLayers.ermite_araignee = nil
            if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
        end
        ply.Ark_OriginalSpeed_Spider = nil

        -- La reserve de PV de la forme disparait avec elle.
        ply:SetNWInt("Ark_Spider_PV", 0)
        ply:SetNWInt("Ark_Spider_PVMax", 0)
        ply.Ark_Spider_FormeRes = nil

        -- La resistance tombe avec la forme, sur tous les chemins de sortie.
        if ply.Ark_Runtime and ply.Ark_Runtime.ResistanceLayers then
            ply.Ark_Runtime.ResistanceLayers.physical.ermite_araignee = nil
            ply.Ark_Runtime.ResistanceLayers.jutsu.ermite_araignee = nil
            if ARK_RecalculateFinalResistance then ARK_RecalculateFinalResistance(ply) end
        end
    end
end

local function TransformToSpider(ply, stats)
    if not IsValid(ply) then return end

    local speedMult = tonumber(stats.move_speed_bonus) or 1.5
    speedMult = math.Clamp(speedMult, 0.5, 3.0)
    ply.Ark_Runtime = ply.Ark_Runtime or {}
    ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
    ply.Ark_Runtime.SpeedLayers.ermite_araignee = speedMult
    if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end

    -- LA RESISTANCE EXISTAIT DANS LA CONFIG, ET NULLE PART AILLEURS.
    --
    --  `damage_resistance` etait declare (40 ici, 20 au panel), affiche au
    --  joueur comme « Résistance (phys. + jutsu) »... et lu par personne :
    --  aucune couche de resistance n'etait posee. Slayn a teste : memes
    --  degats avec ou sans. Meme mecanique que les pics Doton : une couche
    --  par nom dans `ResistanceLayers`, physique ET jutsu, retiree a la fin.
    --  La config parle en pour-cent (40), la couche en fraction (0,4) : on
    --  convertit si la valeur depasse 1, et on plafonne a 90 %.
    local resistance = tonumber(stats.damage_resistance) or 0
    if resistance > 1 then resistance = resistance / 100 end
    resistance = math.Clamp(resistance, 0, 0.9)
    if resistance > 0 and ARK_InitResistanceLayers then
        ARK_InitResistanceLayers(ply)
        ply.Ark_Runtime.ResistanceLayers.physical.ermite_araignee = resistance
        ply.Ark_Runtime.ResistanceLayers.jutsu.ermite_araignee = resistance
        if ARK_RecalculateFinalResistance then ARK_RecalculateFinalResistance(ply) end
    end

    -- LA FORME A SES PROPRES PV (`health_bonus`, reglable au panel). Declares
    -- depuis toujours, lus par personne : l'araignee encaissait tout sur les
    -- PV de son lanceur. La reserve est posee avant le drapeau, et la meme
    -- resistance que ci-dessus reduit ce qu'elle paie (hook plus bas).
    local formePV = math.max(0, math.floor(tonumber(stats.health_bonus) or 0))
    ply.Ark_Spider_FormeRes = resistance
    ply:SetNWInt("Ark_Spider_PVMax", formePV)
    ply:SetNWInt("Ark_Spider_PV", formePV)

    ply:SetNWBool("Ark_IsSpider", true)
    ply:SetNWString("ArkCameraMode", "snake_giant")

    net.Start("Ark_Spider_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(true)
    net.WriteString(stats.model or SPIDER_MODEL)
    net.SendPVS(ply:GetPos())

    local effectdata = EffectData()
    effectdata:SetOrigin(ply:GetPos())
    util.Effect("Explosion", effectdata)

    ARK_StartDuration(ply, JUTSU_ID, "Araignée Géante", stats.duration, {100, 220, 100})

    timer.Create("Ark_Spider_" .. ply:SteamID64(), stats.duration, 1, function()
        RestoreSpiderAppearance(ply)
    end)
end

hook.Add("PlayerDeath", "Ark_Spider_Restore_" .. JUTSU_ID, function(ply)
    if ply:GetNWBool("Ark_IsSpider") then
        timer.Remove("Ark_Spider_" .. ply:SteamID64())
        RestoreSpiderAppearance(ply)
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
    hook.Add("ARK_PreDamageAbsorb", "Ark_Spider_FormePV", function(target, amount, attacker, _, dmgType)
        if not IsValid(target) or not target:IsPlayer() then return end
        if not target:GetNWBool("Ark_IsSpider") then return end

        local pv = target:GetNWInt("Ark_Spider_PV", 0)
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

        local paye = math.max(0, math.floor((tonumber(amount) or 0) * (1 - (target.Ark_Spider_FormeRes or 0))))
        pv = math.max(0, pv - paye)
        target:SetNWInt("Ark_Spider_PV", pv)

        -- L'attaquant voit son chiffre : sans lui, frapper la forme ne
        -- montrait rien et passait pour un coup sans effet.
        if paye > 0 and ARK_ShowDamageTo and IsValid(attacker) then
            ARK_ShowDamageTo(attacker, target, paye, dmgType or "physical", false, false)
        end

        if pv <= 0 then
            timer.Remove("Ark_Spider_" .. target:SteamID64())
            RestoreSpiderAppearance(target)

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
    if ply:GetNWBool("Ark_IsSpider") then return end
    if ARK_IsOnCooldown(ply, JUTSU_ID) then return end
    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then return end

    ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)

    local dur = 1
    if ARK_ANIM then
        dur = ARK_ANIM:Play(ply, "ark_senju") or 1
    end

    ply.Ark_AnimLocked = CurTime() + dur

    timer.Simple(dur, function()
        TransformToSpider(ply, stats)
    end)
end

if SERVER then return end

net.Receive("Ark_Spider_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    local model = enable and net.ReadString() or nil

    if IsValid(ply) then
        ply.Ark_IsSpider_Client = enable
        ply.Ark_Spider_ModelName = model

        if not enable and ply.Ark_CSModel_Spider then
            ply.Ark_CSModel_Spider:Remove()
            ply.Ark_CSModel_Spider = nil
        end
    end
end)

local function PlaySpiderSequence(ply, seqName)
    if not IsValid(ply) or not ply.Ark_CSModel_Spider then return end
    local csModel = ply.Ark_CSModel_Spider
    local seqId = csModel:LookupSequence(seqName)

    if seqId and seqId ~= -1 then
        local dur = csModel:SequenceDuration(seqId)
        ply.Ark_SpiderCurrentSequence = seqId
        ply.Ark_SpiderSequenceEnd = CurTime() + dur
        csModel:ResetSequence(seqId)
        csModel:SetCycle(0)
    end
end

net.Receive("Ark_Spider_Attack", function()
    local ply = net.ReadEntity()
    local seqName = net.ReadString()
    PlaySpiderSequence(ply, seqName)
end)

net.Receive("Ark_Spider_Special", function()
    local ply = net.ReadEntity()
    local seqName = net.ReadString()
    PlaySpiderSequence(ply, seqName)
end)

local function GetSpiderModel(ply)
    if not IsValid(ply) then return nil end
    local mdlName = ply.Ark_Spider_ModelName or SPIDER_MODEL

    if not IsValid(ply.Ark_CSModel_Spider) then
        ply.Ark_CSModel_Spider = ClientsideModel(mdlName)
        ply.Ark_CSModel_Spider:SetNoDraw(true)
        ply.Ark_CSModel_Spider:SetModelScale(3.0)
    end

    return ply.Ark_CSModel_Spider
end

hook.Add("PrePlayerDraw", "Ark_Spider_Draw_" .. JUTSU_ID, function(ply)
    if not ply:GetNWBool("Ark_IsSpider") then
        if ply.Ark_CSModel_Spider then
            ply.Ark_CSModel_Spider:Remove()
            ply.Ark_CSModel_Spider = nil
        end
        return
    end

    local csModel = GetSpiderModel(ply)
    if not IsValid(csModel) then return end

    local velocity = ply:GetVelocity()
    local speed = velocity:Length2D()
    local desiredSeqName = SPIDER_SEQS.IDLE
    local playbackRate = 1.0

    if not ply:IsOnGround() then
        desiredSeqName = SPIDER_SEQS.JUMP
    elseif speed > 5 then
        desiredSeqName = SPIDER_SEQS.RUN
        playbackRate = math.Clamp(speed / 200, 0.5, 2.0)
    end

    local inSpecialSequence = false

    -- LE TEST PORTE SUR LA VALEUR QU'ON DEREFERENCE.
    --
    -- Il ne regardait que l'echeance et se servait de la sequence : deux
    -- variables posees ensemble plus bas, mais nettoyees separement ici (seule
    -- la sequence etait remise a nil, l'echeance restait). Le moindre chemin qui
    -- laissait une echeance vivante sans sequence appelait ResetSequence(nil) —
    -- et comme on est dans un hook de rendu, l'erreur repartait A CHAQUE IMAGE.
    --
    -- Les deux se posent ensemble, elles se nettoient ensemble.
    local seqSpecial = ply.Ark_SpiderCurrentSequence
    if seqSpecial and ply.Ark_SpiderSequenceEnd and CurTime() < ply.Ark_SpiderSequenceEnd then
        if csModel:GetSequence() ~= seqSpecial then
            csModel:ResetSequence(seqSpecial)
            csModel:SetCycle(0)
        end
        inSpecialSequence = true
        playbackRate = 1.0
    else
        ply.Ark_SpiderCurrentSequence = nil
        ply.Ark_SpiderSequenceEnd = nil
    end

    if not inSpecialSequence then
        local seqId = csModel:LookupSequence(desiredSeqName)
        -- Une sequence introuvable rend -1 : sans ce garde, ResetSequence(-1)
        -- repartait a chaque image et figeait l'araignee sur sa premiere pose.
        if seqId >= 0 and csModel:GetSequence() ~= seqId then
            csModel:ResetSequence(seqId)
            csModel:SetCycle(0)
        end
    end

    csModel:SetPos(ply:GetPos())
    csModel:SetAngles(Angle(0, ply:EyeAngles().y, 0))
    csModel:SetPlaybackRate(playbackRate)
    if ARK_AvancerAnim then ARK_AvancerAnim(csModel) else csModel:FrameAdvance(FrameTime()) end
    csModel:DrawModel()

    return true
end)

-- Jauge des PV de la forme, pour le seul transforme : sans elle, on ne sait
-- pas combien l'araignee peut encore encaisser avant de se rompre. Le texte n'est
-- recompose que quand la valeur change (aucune concatenation par image), et
-- les couleurs viennent d'ARK_UI, resolu a l'appel : ark_ui se charge apres
-- cet addon.
local formeHudPV, formeHudMax, formeHudTxt = -1, -1, ""

hook.Add("HUDPaint", "Ark_Spider_FormePV_HUD", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:GetNWBool("Ark_IsSpider") then return end

    local UI = ARK_UI
    if not UI then return end

    local max = lp:GetNWInt("Ark_Spider_PVMax", 0)
    if max <= 0 then return end
    local pv = math.Clamp(lp:GetNWInt("Ark_Spider_PV", 0), 0, max)

    if pv ~= formeHudPV or max ~= formeHudMax then
        formeHudPV, formeHudMax = pv, max
        formeHudTxt = "ARAIGNÉE  " .. pv .. " / " .. max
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


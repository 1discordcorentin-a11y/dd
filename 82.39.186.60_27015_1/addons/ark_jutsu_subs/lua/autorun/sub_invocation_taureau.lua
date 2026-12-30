-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_invocation_taureau.lua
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
    util.AddNetworkString("Ark_Taureau_Toggle")
    util.AddNetworkString("Ark_Taureau_Attack")
    util.AddNetworkString("Ark_Taureau_Ruee")
    util.AddNetworkString("Ark_Taureau_PV")
end

local JUTSU_ID      = "sub_invocation_taureau"
ARK_JUTSU_HANDLER   = ARK_JUTSU_HANDLER or {}

local TAUREAU_MODEL = "models/fire_model/arkaia/kohaku/fuma_inv.mdl"

local TAUREAU_SEQS = {
    IDLE = "idle",
    WALK = "walk",
    RUN  = "run",
    HIT  = "hit",
}

-- ── SERVEUR ─────────────────────────────────────────────────────

if SERVER then include("ark_sv_blocs/autorun/sub_invocation_taureau.lua")(TAUREAU_SEQS, JUTSU_ID, TAUREAU_MODEL) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_invocation_taureau.lua, plus envoyee aux joueurs

-- ── CLIENT ──────────────────────────────────────────────────────

if SERVER then return end

hook.Remove("KeyPress", "Ark_Taureau_InputServer_" .. JUTSU_ID)

-- Jauge des PV du taureau, pour son maitre : sans elle on ne sait pas quand la
-- bete va tomber et rendre les coups au joueur. Le serveur n'envoie qu'a lui.
-- Le texte n'est refait que quand la valeur change : rien n'est alloue par frame.
local taureauPV, taureauPVMax = 0, 0
local taureauTxt, taureauTxtPV, taureauTxtMax = "", -1, -1

net.Receive("Ark_Taureau_PV", function()
    taureauPV    = net.ReadUInt(20)
    taureauPVMax = net.ReadUInt(20)
end)

hook.Add("HUDPaint", "Ark_Taureau_PV_" .. JUTSU_ID, function()
    if taureauPVMax <= 0 then return end
    local UI = ARK_UI
    if not UI then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:GetNWBool("Ark_IsTaureauTransform") then return end

    if taureauPV ~= taureauTxtPV or taureauPVMax ~= taureauTxtMax then
        taureauTxtPV, taureauTxtMax = taureauPV, taureauPVMax
        taureauTxt = "TAUREAU  " .. taureauPV .. " / " .. taureauPVMax
    end

    local w, h = UI.S(260), UI.S(12)
    local x, y = math.floor(ScrW() * 0.5 - w * 0.5), ScrH() - UI.S(234)
    UI.Draw(UI.S(4), x - 2, y - 2, w + 4, h + 4, UI.C(UI.SURFACE, 215))
    local fw = math.floor(w * math.Clamp(taureauPV / taureauPVMax, 0, 1))
    if fw > 0 then UI.Draw(UI.S(4), x, y, fw, h, UI.DANGER) end
    draw.SimpleText(taureauTxt, "ArkUI_Tiny", x + w * 0.5, y - UI.S(3), UI.TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end)

net.Receive("Ark_Taureau_Toggle", function()
    local ply    = net.ReadEntity()
    local enable = net.ReadBool()
    local model  = enable and net.ReadString() or nil
    local scale  = enable and net.ReadFloat()  or nil

    if not IsValid(ply) then return end

    ply.Ark_IsTaureau_Client   = enable
    ply.Ark_Taureau_ModelName  = model
    ply.Ark_Taureau_ModelScale = scale

    if not enable then
        ply.Ark_IsTaureauRuee_Client = false
        if ply == LocalPlayer() then
            taureauPV, taureauPVMax = 0, 0
        end
        if IsValid(ply.Ark_CSModel_Taureau) then
            ply.Ark_CSModel_Taureau:Remove()
            ply.Ark_CSModel_Taureau = nil
        end
    end
end)

net.Receive("Ark_Taureau_Ruee", function()
    local ply    = net.ReadEntity()
    local active = net.ReadBool()
    if not IsValid(ply) then return end
    ply.Ark_IsTaureauRuee_Client = active
end)

net.Receive("Ark_Taureau_Attack", function()
    local ply     = net.ReadEntity()
    local seqName = net.ReadString()

    if not IsValid(ply) or not IsValid(ply.Ark_CSModel_Taureau) then return end

    local csModel = ply.Ark_CSModel_Taureau
    local seqId   = csModel:LookupSequence(seqName)

    if seqId and seqId ~= -1 then
        local dur = csModel:SequenceDuration(seqId)
        ply.Ark_TaureauAttackSeq = seqId
        ply.Ark_TaureauAttackEnd = CurTime() + dur
        csModel:ResetSequence(seqId)
        csModel:SetCycle(0)
    end
end)

local function GetTaureauModel(ply)
    if not IsValid(ply) then return nil end

    local mdlName = ply.Ark_Taureau_ModelName  or TAUREAU_MODEL
    local scale   = ply.Ark_Taureau_ModelScale or 0.7

    if not IsValid(ply.Ark_CSModel_Taureau) then
        ply.Ark_CSModel_Taureau = ClientsideModel(mdlName)
        ply.Ark_CSModel_Taureau:SetNoDraw(true)
        ply.Ark_CSModel_Taureau:SetModelScale(scale)
    end

    return ply.Ark_CSModel_Taureau
end

hook.Add("PrePlayerDraw", "Ark_Taureau_Draw_" .. JUTSU_ID, function(ply)
    if not ply:GetNWBool("Ark_IsTaureauTransform") then
        if IsValid(ply.Ark_CSModel_Taureau) then
            ply.Ark_CSModel_Taureau:Remove()
            ply.Ark_CSModel_Taureau = nil
        end
        ply.Ark_TaureauPosLerp  = nil
        ply.Ark_TaureauAngLerp  = nil
        ply.Ark_TaureauRateLerp = nil
        ply.Ark_TaureauLastSeq  = nil
        return
    end

    local csModel = GetTaureauModel(ply)
    if not IsValid(csModel) then return end

    local ft    = FrameTime()
    local speed = ply:GetVelocity():Length2D()

    local desiredSeq   = TAUREAU_SEQS.IDLE
    local targetRate   = 1.2

    if ply.Ark_IsTaureauRuee_Client then
        desiredSeq = TAUREAU_SEQS.RUN
        targetRate = 2.2
    elseif speed > 200 then
        desiredSeq = TAUREAU_SEQS.RUN
        targetRate = math.Clamp(speed / 350, 0.8, 1.5)
    elseif speed > 10 then
        desiredSeq = TAUREAU_SEQS.WALK
        targetRate = math.Clamp(speed / 200, 0.6, 1.4)
    end

    local isAttacking = ply.Ark_TaureauAttackSeq
                     and ply.Ark_TaureauAttackEnd
                     and CurTime() < ply.Ark_TaureauAttackEnd

    if isAttacking then
        if csModel:GetSequence() ~= ply.Ark_TaureauAttackSeq then
            csModel:ResetSequence(ply.Ark_TaureauAttackSeq)
            csModel:SetCycle(0)
        end
        targetRate = 1.3
    else
        ply.Ark_TaureauAttackSeq = nil

        if ply.Ark_TaureauLastSeq ~= desiredSeq then
            ply.Ark_TaureauLastSeq = desiredSeq
            local seqId = csModel:LookupSequence(desiredSeq)
            if seqId and seqId ~= -1 then
                csModel:SetSequence(seqId)
            end
        end
    end

    -- Lissage une fois par image : ce hook tourne a chaque passage de dessin,
    -- il allait d'autant plus vite (sh_ark_dessin_reglages.lua).
    local lisser = not ARK_LissageCetteImage or ARK_LissageCetteImage(ply, "taureau")
        or ply.Ark_TaureauPosLerp == nil

    -- Lerp cadence
    if lisser then
        ply.Ark_TaureauRateLerp = Lerp(ft * 6, ply.Ark_TaureauRateLerp or targetRate, targetRate)
    end

    -- Lerp position
    local targetPos = ply:GetPos()
    if lisser then
        ply.Ark_TaureauPosLerp = ply.Ark_TaureauPosLerp
            and LerpVector(ft * 20, ply.Ark_TaureauPosLerp, targetPos)
            or targetPos
    end

    -- Lerp angles : on suit le YAW DU REGARD (pitch/roll a 0), comme mokuton_golem et
    -- les autres transformations. Avant : ply:GetAngles() = angles du MODELE joueur, pas
    -- la direction de vue -> le taureau restait fige dans le sens de l'invocation (et
    -- aurait penche avec le pitch). Les hitbox serveur utilisent deja ply:GetForward(),
    -- donc ce fix realigne le visuel sur les degats, il ne change pas le gameplay.
    if lisser then
        local targetAng = Angle(0, ply:EyeAngles().y, 0)
        ply.Ark_TaureauAngLerp = ply.Ark_TaureauAngLerp
            and LerpAngle(ft * 12, ply.Ark_TaureauAngLerp, targetAng)
            or targetAng
    end

    csModel:SetPos(ply.Ark_TaureauPosLerp)
    csModel:SetAngles(ply.Ark_TaureauAngLerp)
    csModel:SetPlaybackRate(ply.Ark_TaureauRateLerp)
    if ARK_AvancerAnim then ARK_AvancerAnim(csModel) else csModel:FrameAdvance(ft) end
    csModel:DrawModel()

    return true
end)

hook.Add("PostCleanupMap", "Ark_Taureau_Cleanup", function()
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply.Ark_CSModel_Taureau) then
            ply.Ark_CSModel_Taureau:Remove()
            ply.Ark_CSModel_Taureau = nil
        end
    end
end)


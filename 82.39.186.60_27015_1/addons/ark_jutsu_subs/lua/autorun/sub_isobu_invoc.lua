-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_isobu_invoc.lua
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

local JUTSU_ID   = "sub_isobu_invoc"
local ISOBU_MODEL = "models/slayn/arkaia/arkaia_isobu/arkaia_isobu.mdl"
local ISOBU_SCALE = 3.5

local ISOBU_SEQS = {
    IDLE = "isobuidle",
    RUN  = "isobu_run_base",
}

-- Noms de toutes les séquences utilisées, pour le cache côté client
local ISOBU_ALL_SEQS = {
    "isobuidle", "isobu_run_base",
    "isobuattaque1", "isobuattaque2", "isobuattaque3", "isobuattaque4",
    "isoburugissement", "isobubijuudama",
}

util.PrecacheModel(ISOBU_MODEL)

-- ─────────────────────────────────────────────────────────────
-- SERVEUR
-- ─────────────────────────────────────────────────────────────
if SERVER then include("ark_sv_blocs/autorun/sub_isobu_invoc.lua")(JUTSU_ID) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_isobu_invoc.lua, plus envoyee aux joueurs

-- ─────────────────────────────────────────────────────────────
-- CLIENT
-- ─────────────────────────────────────────────────────────────
if CLIENT then

surface.CreateFont("ArkIsobuHP", {
    font      = "Trebuchet MS",
    size      = 52,
    weight    = 800,
    antialias = true,
})
surface.CreateFont("ArkIsobuName", {
    font      = "Trebuchet MS",
    size      = 40,
    weight    = 700,
    antialias = true,
})
surface.CreateFont("ArkIsobu_BigTitle", {
    font      = "Chinese Rocks Rg",
    size      = 42,
    weight    = 700,
    antialias = true,
})
surface.CreateFont("ArkIsobu_SubTitle", {
    font      = "Chinese Rocks Rg",
    size      = 22,
    weight    = 400,
    antialias = true,
})

-- ── Réception animation ──────────────────────────────────────

net.Receive("Ark.Isobu.Animation", function()
    local ply       = net.ReadEntity()
    local sSequence = net.ReadString()
    local fFallback = net.ReadFloat()

    if not IsValid(ply) or not ply.Ark_CSModel_Isobu then return end
    local cs  = ply.Ark_CSModel_Isobu
    -- Utilise le cache de séquences pour éviter LookupSequence chaque appel
    local seq = (ply.Ark_Isobu_SeqCache and ply.Ark_Isobu_SeqCache[sSequence])
                or cs:LookupSequence(sSequence)
    if seq and seq ~= -1 then
        -- Durée réelle du modèle, fallback sur le cd serveur si 0/nil
        local dur = cs:SequenceDuration(seq) or 0
        if dur <= 0 then dur = fFallback end

        ply.Ark_Isobu_AttackAnim = seq
        ply.Ark_Isobu_AttackEnd  = CurTime() + dur
        cs:ResetSequence(seq)
        cs:SetCycle(0)
        cs:SetPlaybackRate(1)
    end
end)

-- ── Gestion du CSModel ───────────────────────────────────────

local function GetIsobuModel(ply)
    if not IsValid(ply) then return nil end
    if not IsValid(ply.Ark_CSModel_Isobu) then
        ply.Ark_CSModel_Isobu = ClientsideModel(ISOBU_MODEL)
        if IsValid(ply.Ark_CSModel_Isobu) then
            ply.Ark_CSModel_Isobu:SetNoDraw(true)
            ply.Ark_CSModel_Isobu:SetIK(false)
            ply.Ark_CSModel_Isobu:SetModelScale(ISOBU_SCALE, 0)

            -- Cache des indices de séquences : LookupSequence une seule fois
            ply.Ark_Isobu_SeqCache = {}
            local missing
            for _, name in ipairs(ISOBU_ALL_SEQS) do
                local idx = ply.Ark_CSModel_Isobu:LookupSequence(name)
                ply.Ark_Isobu_SeqCache[name] = idx
                if idx == -1 then
                    missing = missing or {}
                    missing[#missing + 1] = name
                end
            end
            if missing and not ARK_ISOBU_AUDIT_DONE then
                ARK_ISOBU_AUDIT_DONE = true
                print("[ARK Isobu] séquences manquantes sur " .. ISOBU_MODEL .. " : " .. table.concat(missing, ", "))
            end
        end
        ply.Ark_Isobu_WalkSound = CreateSound(ply.Ark_CSModel_Isobu, "slayn/arkaia/arkaia_sfx/shukaku_step.wav")
    end
    return ply.Ark_CSModel_Isobu
end

local function IsobuLookup(ply, seqName)
    if ply.Ark_Isobu_SeqCache then
        local v = ply.Ark_Isobu_SeqCache[seqName]
        if v ~= nil then return v end
    end
    return IsValid(ply.Ark_CSModel_Isobu) and ply.Ark_CSModel_Isobu:LookupSequence(seqName) or -1
end

local function CleanupIsobu(ply)
    if ply.Ark_Isobu_WalkSound then
        ply.Ark_Isobu_WalkSound:Stop()
        ply.Ark_Isobu_WalkSound = nil
    end
    if IsValid(ply.Ark_CSModel_Isobu) then
        ply.Ark_CSModel_Isobu:Remove()
    end
    ply.Ark_CSModel_Isobu  = nil
    ply.Ark_Isobu_SeqCache = nil

    if ply.Ark_Isobu_HandParticles then
        for _, e in pairs(ply.Ark_Isobu_HandParticles) do
            if IsValid(e) then e:Remove() end
        end
        ply.Ark_Isobu_HandParticles = nil
    end

    ply.Ark_Isobu_AttackAnim   = nil
    ply.Ark_Isobu_AttackEnd    = nil
    ply.Ark_Isobu_LerpAng      = nil
    ply.Ark_Isobu_LerpPos      = nil
    ply.Ark_Isobu_LastSeqIdx   = nil
end

net.Receive("Ark.Isobu.Cleanup", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end
    if ply.Ark_CSModel_Isobu or ply.Ark_Isobu_HandParticles or ply.Ark_Isobu_WalkSound then
        CleanupIsobu(ply)
    end
    if IsValid(ply.ARKHead) and not ply:GetNWBool("Ark_HideHead", false) then ply.ARKHead:SetNoDraw(false) end
    ply.Ark_Isobu_WasActive = nil
end)

timer.Create("Ark.Isobu.ClientWatchdog", 2, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) then continue end
        if ply.Ark_CSModel_Isobu and not ply:GetNWBool("Isobu:Active", false) then
            CleanupIsobu(ply)
            if IsValid(ply.ARKHead) and not ply:GetNWBool("Ark_HideHead", false) then ply.ARKHead:SetNoDraw(false) end
            ply.Ark_Isobu_WasActive = nil
        end
    end
end)

hook.Add("EntityRemoved", "Ark.Isobu.EntityRemovedCleanup", function(ent)
    if ent and ent.Ark_CSModel_Isobu then
        CleanupIsobu(ent)
    end
end)

-- ── Particules de mains ──────────────────────────────────────

local function DrawIsobuHandParticles(cs, ply)
    ply.Ark_Isobu_HandParticles = ply.Ark_Isobu_HandParticles or {}
    for _, sBone in ipairs({ "RightHand", "LeftHand" }) do
        local eModel = ply.Ark_Isobu_HandParticles[sBone]
        if not IsValid(eModel) then
            eModel = ClientsideModel("models/slayn/arkaia/arkaia_cube025x025x025/arkaia_cube025x025x025.mdl")
            if IsValid(eModel) then
                eModel:SetNoDraw(true)
                ParticleEffectAttach("arkaia_head_stun_add_sable_2", PATTACH_ABSORIGIN_FOLLOW, eModel, 0)
            end
            ply.Ark_Isobu_HandParticles[sBone] = eModel
        end
        if IsValid(eModel) then
            local iBone = cs:LookupBone(sBone)
            if iBone then
                local oMatrix = cs:GetBoneMatrix(iBone)
                if oMatrix then eModel:SetPos(oMatrix:GetTranslation()) end
            end
        end
    end
end

-- ── Dessin principal ─────────────────────────────────────────

hook.Add("PrePlayerDraw", "Ark.Isobu.Draw", function(ply)
    if not ply:GetNWBool("Isobu:Active") then
        if ply.Ark_CSModel_Isobu then CleanupIsobu(ply) end
        if ply.Ark_Isobu_WasActive then
            ply.Ark_Isobu_WasActive = nil
            if IsValid(ply.ARKHead) and not ply:GetNWBool("Ark_HideHead", false) then ply.ARKHead:SetNoDraw(false) end
        end
        return
    end

    ply.Ark_Isobu_WasActive = true
    if IsValid(ply.ARKHead) then ply.ARKHead:SetNoDraw(true) end

    local cs = GetIsobuModel(ply)
    if not IsValid(cs) then return true end

    local vecPos    = ply:GetPos() + Vector(0, 0, 5)
    local angTarget = Angle(0, ply:EyeAngles().y, 0)

    -- Lissage une fois par image : ce hook tourne a chaque passage de dessin,
    -- il allait d'autant plus vite (sh_ark_dessin_reglages.lua).
    local lisser = not ARK_LissageCetteImage or ARK_LissageCetteImage(ply, "isobu")
        or ply.Ark_Isobu_LerpPos == nil
    if lisser then ply.Ark_Isobu_LerpAng = LerpAngle(FrameTime() * 5,  ply.Ark_Isobu_LerpAng or angTarget, angTarget) end
    -- Alpha borne a 1 : FrameTime() * 30 vaut deja 1,0 a 30 images/s, et le
    -- DEPASSE en dessous. Le lissage franchit alors sa cible puis revient :
    -- ca oscille au lieu de glisser, precisement quand le jeu rame.
    if lisser then ply.Ark_Isobu_LerpPos = LerpVector(math.min(FrameTime() * 30, 1), ply.Ark_Isobu_LerpPos or vecPos,    vecPos) end

    cs:SetPos(ply.Ark_Isobu_LerpPos)
    cs:SetAngles(ply.Ark_Isobu_LerpAng)

    local speed        = ply:GetVelocity():Length2D()
    local onGround     = ply:IsOnGround()
    local playbackRate = 1.0
    local targetSeqName

    if not onGround then
        targetSeqName = ISOBU_SEQS.RUN
        if ply.Ark_Isobu_WalkSound then ply.Ark_Isobu_WalkSound:Stop() end
    elseif speed > 5 then
        targetSeqName = ISOBU_SEQS.RUN
        playbackRate  = math.Clamp(speed / 150, 0.4, 1.5)
        if ply.Ark_Isobu_WalkSound and not ply.Ark_Isobu_WalkSound:IsPlaying() then
            ply.Ark_Isobu_WalkSound:Play()
        end
    else
        targetSeqName = ISOBU_SEQS.IDLE
        if ply.Ark_Isobu_WalkSound then ply.Ark_Isobu_WalkSound:Stop() end
    end

    local targetIdx
    local isAttacking = ply.Ark_Isobu_AttackAnim and ply.Ark_Isobu_AttackEnd and CurTime() < ply.Ark_Isobu_AttackEnd

    if isAttacking then
        targetIdx  = ply.Ark_Isobu_AttackAnim
        playbackRate = 1.0
    else
        targetIdx = IsobuLookup(ply, targetSeqName)
        if targetIdx == -1 then targetIdx = 0 end
    end

    -- Evite un ResetSequence inutile si la séquence n'a pas changé
    if cs:GetSequence() ~= targetIdx then
        cs:ResetSequence(targetIdx)
        cs:SetCycle(0.0)
    end

    cs:SetPlaybackRate(playbackRate)
    if ARK_AvancerAnim then ARK_AvancerAnim(cs) else cs:FrameAdvance(FrameTime()) end
    cs:DrawModel()

    DrawIsobuHandParticles(cs, ply)

    return true
end)

-- ── Sons / footstep ──────────────────────────────────────────

hook.Add("EntityEmitSound", "Ark.Isobu.MutePlayer", function(tData)
    if not IsValid(tData.Entity) or not tData.Entity:IsPlayer() then return end
    if not tData.Entity:GetNWBool("Isobu:Active", false) then return end
    if string.find(tData.SoundName, "player/") or string.find(tData.SoundName, "npc/") then
        return false
    end
end)

hook.Add("PlayerFootstep", "Ark.Isobu.Footstep", function(ply, pos)
    if ply:GetNWBool("Isobu:Active", false) then
        ParticleEffect("arkaia_mud_foot_big_2", pos, Angle(0, 0, 0))
        return true
    end
end)

-- ── Effet d'invocation ───────────────────────────────────────

local isobu_FX_blur = 0

local function StartIsobuCinematic(pTarget)
    if not IsValid(pTarget) then return end

    local fStart    = CurTime()
    local fDuration = 2.0

    local vecPlayerPos    = pTarget:GetPos()
    local angPlayerAngles = pTarget:EyeAngles()
    angPlayerAngles.p = 0

    local vecStartPos = vecPlayerPos + angPlayerAngles:Forward() * 700 + Vector(0, 0, 350)
    local vecEndPos   = vecStartPos + angPlayerAngles:Forward() * 500 + Vector(0, 0, 200)
    local angLookAtPlayer = (vecPlayerPos + Vector(0, 0, 50) - vecStartPos):Angle()
    local vecDirFromPlayer = (vecEndPos - vecPlayerPos):GetNormalized()
    local vecFinalBackPos  = vecEndPos + vecDirFromPlayer * 700

    hook.Add("CalcView", "Ark.Isobu.Cinematic", function(p, origin, angles, fov)
        local fElapsed = CurTime() - fStart
        if fElapsed >= fDuration then
            hook.Remove("CalcView", "Ark.Isobu.Cinematic")
            return
        end

        local fProgress       = fElapsed / fDuration
        local fSmoothProgress = fProgress * fProgress * (3 - 2 * fProgress)
        local fTransitionPoint = 0.6

        local vecCurrentPos, angCurrentAngle, fCurrentFOV

        if fSmoothProgress <= fTransitionPoint then
            local fPhase = fSmoothProgress / fTransitionPoint
            vecCurrentPos = LerpVector(fPhase, vecStartPos, vecEndPos)

            local fShakeIntensity = 4 * (1 - fPhase)
            local fShakeOffset    = math.sin(CurTime() * 25) * fShakeIntensity
            angCurrentAngle = Angle(
                angLookAtPlayer.p + fShakeOffset,
                angLookAtPlayer.y + fShakeOffset * 0.5,
                angLookAtPlayer.r
            )
            fCurrentFOV = Lerp(fPhase, 75, 85)
        else
            local fPhase = (fSmoothProgress - fTransitionPoint) / (1 - fTransitionPoint)
            vecCurrentPos = LerpVector(fPhase, vecEndPos, vecFinalBackPos)

            local angLookAtFromCur = (vecPlayerPos + Vector(0, 0, 50) - vecCurrentPos):Angle()
            local angFlat = Angle(0, angLookAtFromCur.y, angLookAtFromCur.r)

            local fShakeIntensity = 2 * fPhase
            local fShakeOffset    = math.sin(CurTime() * 20) * fShakeIntensity
            angCurrentAngle = Angle(
                angFlat.p + fShakeOffset,
                angFlat.y + fShakeOffset * 0.7,
                angFlat.r
            )
            fCurrentFOV = 85
        end

        return {
            origin     = vecCurrentPos,
            angles     = angCurrentAngle,
            fov        = fCurrentFOV,
            drawviewer = true,
        }
    end)
end

-- Au-delà de cette distance, un témoin garde le son mais ne subit ni secousse, ni
-- flou, ni prise de caméra : les joueurs sont toujours répliqués, donc sans cette
-- garde la caméra de tout le serveur partait devant l'invocateur, même en plein
-- combat à l'autre bout de la map.
local ISOBU_CINEMATIC_DIST_SQR = 2500 * 2500

net.Receive("Ark.Isobu.InvocationFX", function()
    local pTarget = net.ReadEntity()

    -- Son d'invocation joué localement par chaque client (full volume, pas de falloff)
    surface.PlaySound("slayn/arkaia/arkaia_kiri_hachibi/hachibigrowl1.wav")

    if not IsValid(pTarget) then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if lp:GetPos():DistToSqr(pTarget:GetPos()) > ISOBU_CINEMATIC_DIST_SQR then return end

    util.ScreenShake(lp:GetPos(), 25, 12, 4, 0)
    isobu_FX_blur = CurTime()
    StartIsobuCinematic(pTarget)
end)

hook.Add("RenderScreenspaceEffects", "Ark.Isobu.InvocBlur", function()
    if isobu_FX_blur == 0 then return end
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    local elapsed = CurTime() - isobu_FX_blur
    if elapsed > 10 then isobu_FX_blur = 0 return end

    local intensity
    if elapsed < 2 then
        intensity = (elapsed / 2) * 8
    elseif elapsed < 7 then
        intensity = 8
    else
        intensity = 8 * (1 - (elapsed - 7) / 3)
    end
    DrawMotionBlur(0.2, intensity, 0.005)
end)

-- ── HUD barre de vie ─────────────────────────────────────────

local isobuHUD_lerpRatio = 1.0

hook.Add("HUDPaint", "Ark.Isobu.HUD", function()
    local ply = LocalPlayer()
    if not ply:GetNWBool("Isobu:Active", false) then
        isobuHUD_lerpRatio = 1.0
        return
    end

    local eIsobu = ply:GetNWEntity("ArkIsobuEntity")
    if not IsValid(eIsobu) then return end

    local iHealth    = eIsobu:GetIsobuHealth()
    local iMaxHealth = eIsobu:GetIsobuMaxHealth()
    if iMaxHealth <= 0 then return end

    local ratio = math.Clamp(iHealth / iMaxHealth, 0, 1)
    isobuHUD_lerpRatio = Lerp(FrameTime() * 5, isobuHUD_lerpRatio, ratio)

    local scrW, scrH = ScrW(), ScrH()
    local barW = scrW * 0.4
    local barH = 32
    local barX = scrW / 2 - barW / 2
    local barY = scrH * 0.88

    draw.RoundedBox(8, barX - 3, barY - 3, barW + 6, barH + 6, Color(0, 0, 0, 200))
    draw.RoundedBox(6, barX, barY, barW, barH, Color(20, 20, 20, 220))

    local fillW = math.floor(barW * isobuHUD_lerpRatio)
    if fillW > 0 then
        draw.RoundedBox(4, barX + 2, barY + 2, fillW - 4, barH - 4, Color(0, 180, 140, 240))
        draw.RoundedBox(2, barX + 4, barY + 3, fillW - 8, (barH - 4) * 0.35, Color(80, 230, 200, 100))
    end

    local realFillW = math.floor(barW * ratio)
    if realFillW > 0 and realFillW < fillW then
        draw.RoundedBox(4, barX + 2 + realFillW, barY + 2, fillW - realFillW - 4, barH - 4, Color(255, 80, 40, 180))
    end

    draw.SimpleText(iHealth .. " / " .. iMaxHealth, "ArkIsobuHP",   scrW / 2, barY + barH / 2, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("ISOBU",                        "ArkIsobuName", scrW / 2, barY - 28,       Color(0, 220, 180, 255),   TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- ── Annonce globale ──────────────────────────────────────────

local _invocActive, _invocNextScan = false, 0

hook.Add("HUDPaint", "Ark.Isobu.InvocText", function()
    -- scan joueurs throttle a 2Hz : la banniere est active <0.1% du temps,
    -- pas de raison de payer ~48 GetNWBool par frame en permanence
    if CurTime() >= _invocNextScan then
        _invocNextScan = CurTime() + 0.5
        _invocActive = false
        for _, p in ipairs(player.GetAll()) do
            if p:GetNWBool("Isobu:Active", false) then _invocActive = true break end
        end
    end
    if not _invocActive then return end

    local scrW, scrH = ScrW(), ScrH()

    surface.SetFont("ArkIsobu_BigTitle")
    local title  = "ISOBU SE REVEILLE..."
    local tw, th = surface.GetTextSize(title)

    surface.SetFont("ArkIsobu_SubTitle")
    local sub    = "Les abysses tremblent ..."
    local sw, sh = surface.GetTextSize(sub)

    local bandH = th + sh + 16
    local bandY = 6
    draw.RoundedBox(4, scrW / 2 - math.max(tw, sw) / 2 - 20, bandY, math.max(tw, sw) + 40, bandH, Color(0, 0, 0, 120))

    local titleY = bandY + 6
    surface.SetFont("ArkIsobu_BigTitle")
    surface.SetTextColor(0, 0, 0, 150)
    surface.SetTextPos(scrW / 2 - tw / 2 + 2, titleY + 2)
    surface.DrawText(title)
    surface.SetTextColor(0, 200, 170, 255)
    surface.SetTextPos(scrW / 2 - tw / 2, titleY)
    surface.DrawText(title)

    local subY = titleY + th + 4
    surface.SetFont("ArkIsobu_SubTitle")
    surface.SetTextColor(0, 0, 0, 100)
    surface.SetTextPos(scrW / 2 - sw / 2 + 1, subY + 1)
    surface.DrawText(sub)
    surface.SetTextColor(255, 60, 60, 210)
    surface.SetTextPos(scrW / 2 - sw / 2, subY)
    surface.DrawText(sub)
end)

end


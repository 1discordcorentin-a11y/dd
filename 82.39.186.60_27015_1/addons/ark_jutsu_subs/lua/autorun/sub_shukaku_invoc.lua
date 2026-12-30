-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_shukaku_invoc.lua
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

local JUTSU_ID = "sub_shukaku_invoc"
local SHUKAKU_MODEL = "models/arkaia/slayn/360/shukaku.mdl"
local SHUKAKU_SCALE = 5

local SEQ_PREFIX = "falko_SK_CHR_Shukaku.ao_"

local SHUKAKU_SEQS = {
    IDLE = SEQ_PREFIX .. "Shukaku_Idle_Type01",
    RUN  = SEQ_PREFIX .. "Shukaku_Run_Loop_Type02",
    JUMP = SEQ_PREFIX .. "Shukaku_Jump_Front",
    DIE  = SEQ_PREFIX .. "Shukaku_Suggest",
}

local function ShukakuLookup(cs, seqName)
    if not IsValid(cs) then return -1 end
    local seq = cs:LookupSequence(seqName)
    if seq == -1 then

        local short = string.gsub(seqName, "^falko_SK_CHR_Shukaku%.ao_", "")
        seq = cs:LookupSequence(short)
    end
    return seq
end

util.PrecacheModel(SHUKAKU_MODEL)

if SERVER then include("ark_sv_blocs/autorun/sub_shukaku_invoc.lua")(JUTSU_ID, SEQ_PREFIX) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_shukaku_invoc.lua, plus envoyee aux joueurs

if CLIENT then

surface.CreateFont("ArkShukakuHP", {
    font = "Trebuchet MS",
    size = 52,
    weight = 800,
    antialias = true,
})
surface.CreateFont("ArkShukakuName", {
    font = "Trebuchet MS",
    size = 40,
    weight = 700,
    antialias = true,
})

net.Receive("Ark.Shukaku.Animation", function()
    local ply = net.ReadEntity()
    local sSequence = net.ReadString()
    local fDuration = net.ReadFloat()

    if IsValid(ply) and ply.Ark_CSModel_Shukaku then
        local cs = ply.Ark_CSModel_Shukaku
        local seq = ShukakuLookup(cs, sSequence)
        if seq ~= -1 then
            ply.Ark_Shukaku_AttackAnim = seq
            ply.Ark_Shukaku_AttackEnd = CurTime() + fDuration
            cs:ResetSequence(seq)
            cs:SetCycle(0)
        end
    end
end)

local function GetShukakuModel(ply)
    if not IsValid(ply) then return nil end
    if not IsValid(ply.Ark_CSModel_Shukaku) then
        ply.Ark_CSModel_Shukaku = ClientsideModel(SHUKAKU_MODEL)
        if IsValid(ply.Ark_CSModel_Shukaku) then
            ply.Ark_CSModel_Shukaku:SetNoDraw(true)
            ply.Ark_CSModel_Shukaku:SetIK(false)
            ply.Ark_CSModel_Shukaku:SetModelScale(SHUKAKU_SCALE, 0)
        end

        ply.Ark_Shukaku_WalkSound = CreateSound(ply.Ark_CSModel_Shukaku, "slayn/arkaia/arkaia_jutsu_uchiha/susanoo_walk.wav")
    end
    return ply.Ark_CSModel_Shukaku
end

local function CleanupShukaku(ply)
    if ply.Ark_Shukaku_WalkSound then
        ply.Ark_Shukaku_WalkSound:Stop()
        ply.Ark_Shukaku_WalkSound = nil
    end
    if IsValid(ply.Ark_CSModel_Shukaku) then
        ply.Ark_CSModel_Shukaku:Remove()
    end
    ply.Ark_CSModel_Shukaku = nil

    if ply.Ark_Shukaku_HandParticles then
        for _, e in pairs(ply.Ark_Shukaku_HandParticles) do
            if IsValid(e) then e:Remove() end
        end
        ply.Ark_Shukaku_HandParticles = nil
    end

    ply.Ark_Shukaku_LastSeqName = nil
    ply.Ark_Shukaku_AttackAnim = nil
    ply.Ark_Shukaku_AttackEnd = nil
    ply.Ark_Shukaku_LerpAng = nil
    ply.Ark_Shukaku_LerpPos = nil
end

net.Receive("Ark.Shukaku.Cleanup", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end
    if ply.Ark_CSModel_Shukaku or ply.Ark_Shukaku_HandParticles or ply.Ark_Shukaku_WalkSound then
        CleanupShukaku(ply)
    end

    if IsValid(ply.ARKHead) and not ply:GetNWBool("Ark_HideHead", false) then ply.ARKHead:SetNoDraw(false) end
    ply.Ark_Shukaku_WasActive = nil
end)

timer.Create("Ark.Shukaku.ClientWatchdog", 2, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) then continue end
        if ply.Ark_CSModel_Shukaku and not ply:GetNWBool("Shukaku:Active", false) then
            CleanupShukaku(ply)
            if IsValid(ply.ARKHead) and not ply:GetNWBool("Ark_HideHead", false) then ply.ARKHead:SetNoDraw(false) end
            ply.Ark_Shukaku_WasActive = nil
        end
    end
end)

hook.Add("EntityRemoved", "Ark.Shukaku.EntityRemovedCleanup", function(ent)
    if ent and ent.Ark_CSModel_Shukaku then
        CleanupShukaku(ent)
    end
end)

local shukakuHUD_lerpRatio = 1.0

hook.Add("HUDPaint", "Ark.Shukaku.HUD", function()
    local ply = LocalPlayer()
    if not ply:GetNWBool("Shukaku:Active", false) then
        shukakuHUD_lerpRatio = 1.0
        return
    end

    local eShukaku = ply:GetNWEntity("ArkShukakuEntity")
    if not IsValid(eShukaku) then return end

    local iHealth = eShukaku:GetShukakuHealth()
    local iMaxHealth = eShukaku:GetShukakuMaxHealth()
    if iMaxHealth <= 0 then return end

    local ratio = math.Clamp(iHealth / iMaxHealth, 0, 1)
    shukakuHUD_lerpRatio = Lerp(FrameTime() * 5, shukakuHUD_lerpRatio, ratio)

    local scrW, scrH = ScrW(), ScrH()
    local barW = scrW * 0.4
    local barH = 32
    local barX = scrW / 2 - barW / 2
    local barY = scrH * 0.88

    draw.RoundedBox(8, barX - 3, barY - 3, barW + 6, barH + 6, Color(0, 0, 0, 200))
    draw.RoundedBox(6, barX, barY, barW, barH, Color(20, 20, 20, 220))

    local fillW = math.floor(barW * shukakuHUD_lerpRatio)
    if fillW > 0 then
        draw.RoundedBox(4, barX + 2, barY + 2, fillW - 4, barH - 4, Color(214, 139, 0, 240))
        draw.RoundedBox(2, barX + 4, barY + 3, fillW - 8, (barH - 4) * 0.35, Color(255, 210, 100, 100))
    end

    local realFillW = math.floor(barW * ratio)
    if realFillW > 0 and realFillW < fillW then
        draw.RoundedBox(4, barX + 2 + realFillW, barY + 2, fillW - realFillW - 4, barH - 4, Color(255, 80, 40, 180))
    end

    draw.SimpleText(iHealth .. " / " .. iMaxHealth, "ArkShukakuHP", scrW / 2, barY + barH / 2, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    draw.SimpleText("SHUKAKU", "ArkShukakuName", scrW / 2, barY - 28, Color(214, 139, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

local function DrawShukakuHandParticles(cs, ply)
    ply.Ark_Shukaku_HandParticles = ply.Ark_Shukaku_HandParticles or {}

    local tBones = { "RightHand", "LeftHand" }
    for _, sBone in ipairs(tBones) do
        local eModel = ply.Ark_Shukaku_HandParticles[sBone]
        if not IsValid(eModel) then
            eModel = ClientsideModel("models/slayn/arkaia/arkaia_cube025x025x025/arkaia_cube025x025x025.mdl")
            if IsValid(eModel) then
                eModel:SetNoDraw(true)
                ParticleEffectAttach("arkaia_head_stun_add_sable_2", PATTACH_ABSORIGIN_FOLLOW, eModel, 0)
            end
            ply.Ark_Shukaku_HandParticles[sBone] = eModel
        end

        if IsValid(eModel) then
            local iBone = cs:LookupBone(sBone)
            if iBone then
                local oMatrix = cs:GetBoneMatrix(iBone)
                if oMatrix then
                    eModel:SetPos(oMatrix:GetTranslation())
                end
            end
        end
    end
end

hook.Add("PrePlayerDraw", "Ark.Shukaku.Draw", function(ply)
    if not ply:GetNWBool("Shukaku:Active") then

        if ply.Ark_CSModel_Shukaku then
            CleanupShukaku(ply)
        end

        if ply.Ark_Shukaku_WasActive then
            ply.Ark_Shukaku_WasActive = nil
            if IsValid(ply.ARKHead) and not ply:GetNWBool("Ark_HideHead", false) then ply.ARKHead:SetNoDraw(false) end
        end
        return
    end

    ply.Ark_Shukaku_WasActive = true
    if IsValid(ply.ARKHead) then
        ply.ARKHead:SetNoDraw(true)
    end

    local cs = GetShukakuModel(ply)
    if not IsValid(cs) then return true end

    local vecPos = ply:GetPos() + Vector(0, 0, 5)
    local angTarget = Angle(0, ply:EyeAngles().y, 0)

    -- Lissage une fois par image : ce hook tourne a chaque passage de dessin,
    -- il allait d'autant plus vite (sh_ark_dessin_reglages.lua).
    local lisser = not ARK_LissageCetteImage or ARK_LissageCetteImage(ply, "shukaku")
        or ply.Ark_Shukaku_LerpPos == nil
    if lisser then ply.Ark_Shukaku_LerpAng = LerpAngle(FrameTime() * 5, ply.Ark_Shukaku_LerpAng or angTarget, angTarget) end
    -- Alpha borne a 1 : FrameTime() * 30 vaut deja 1,0 a 30 images/s, et le
    -- DEPASSE en dessous. Le lissage franchit alors sa cible puis revient :
    -- ca oscille au lieu de glisser, precisement quand le jeu rame.
    if lisser then ply.Ark_Shukaku_LerpPos = LerpVector(math.min(FrameTime() * 30, 1), ply.Ark_Shukaku_LerpPos or vecPos, vecPos) end

    cs:SetPos(ply.Ark_Shukaku_LerpPos)
    cs:SetAngles(ply.Ark_Shukaku_LerpAng)

    local onGround = ply:IsOnGround()
    local velocity = ply:GetVelocity()
    local speed = velocity:Length2D()
    local playbackRate = 1.0
    local isDied = ply:GetNWBool("Shukaku:Died", false)

    local targetSeqName = SHUKAKU_SEQS.IDLE

    if isDied then
        targetSeqName = SHUKAKU_SEQS.DIE
        if ply.Ark_Shukaku_WalkSound then ply.Ark_Shukaku_WalkSound:Stop() end
    elseif not onGround then
        targetSeqName = SHUKAKU_SEQS.JUMP
    elseif speed > 5 then
        targetSeqName = SHUKAKU_SEQS.RUN
        playbackRate = math.Clamp(speed / 150, 0.4, 1.5)
        if ply.Ark_Shukaku_WalkSound and not ply.Ark_Shukaku_WalkSound:IsPlaying() then
            ply.Ark_Shukaku_WalkSound:Play()
        end
    else
        if ply.Ark_Shukaku_WalkSound then ply.Ark_Shukaku_WalkSound:Stop() end
    end

    local currentTargetIndex = -1
    local isAttacking = false

    if ply.Ark_Shukaku_AttackAnim and ply.Ark_Shukaku_AttackEnd and CurTime() < ply.Ark_Shukaku_AttackEnd then
        currentTargetIndex = ply.Ark_Shukaku_AttackAnim
        isAttacking = true
        playbackRate = 1.0
    else
        currentTargetIndex = ShukakuLookup(cs, targetSeqName)
        if currentTargetIndex == -1 then currentTargetIndex = 0 end
    end

    if cs:GetSequence() ~= currentTargetIndex then
        cs:ResetSequence(currentTargetIndex)
        cs:SetCycle(0.0)
    end

    cs:SetPlaybackRate(playbackRate)
    if ARK_AvancerAnim then ARK_AvancerAnim(cs) else cs:FrameAdvance(FrameTime()) end
    cs:DrawModel()

    DrawShukakuHandParticles(cs, ply)

    return true
end)

hook.Add("EntityEmitSound", "Ark.Shukaku.MutePlayer", function(tData)
    if not IsValid(tData.Entity) then return end
    if not tData.Entity:IsPlayer() then return end
    if not tData.Entity:GetNWBool("Shukaku:Active", false) then return end
    if string.find(tData.SoundName, "player/") or string.find(tData.SoundName, "npc/") then
        return false
    end
end)

hook.Add("PlayerFootstep", "Ark.Shukaku.Footstep", function(ply, pos)
    if ply:GetNWBool("Shukaku:Active", false) then
        ParticleEffect("arkaia_mud_foot_big_2", pos, Angle(0, 0, 0))
        return true
    end
end)

local shukakuFX_blur = 0
local shukakuFX_text = 0

-- Au-delà de cette distance, un témoin garde le son mais ne subit ni secousse ni
-- flou de 10 s : un PVS peut être large, la garde tranche à la distance réelle.
local SHUKAKU_CINEMATIC_DIST_SQR = 2500 * 2500

net.Receive("Ark.Shukaku.InvocationFX", function()
    local pTarget = net.ReadEntity()
    if not IsValid(pTarget) then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if lp:GetPos():DistToSqr(pTarget:GetPos()) > SHUKAKU_CINEMATIC_DIST_SQR then return end

    util.ScreenShake(lp:GetPos(), 25, 12, 4, 0)
    shukakuFX_blur = CurTime()
    shukakuFX_text = CurTime()
end)

hook.Add("RenderScreenspaceEffects", "Ark.Shukaku.InvocBlur", function()
    if shukakuFX_blur == 0 then return end
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end

    local elapsed = CurTime() - shukakuFX_blur
    local duration = 10

    if elapsed > duration then
        shukakuFX_blur = 0
        return
    end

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

surface.CreateFont("ArkShukaku_BigTitle", {
    font = "Chinese Rocks Rg",
    size = 42,
    weight = 700,
    antialias = true,
})
surface.CreateFont("ArkShukaku_SubTitle", {
    font = "Chinese Rocks Rg",
    size = 22,
    weight = 400,
    antialias = true,
})

local _invocActive, _invocNextScan = false, 0

hook.Add("HUDPaint", "Ark.Shukaku.InvocText", function()

    -- scan joueurs throttle a 2Hz (voir sub_isobu_invoc) : banniere active
    -- <0.1% du temps, plus de ~48 GetNWBool par frame en permanence
    if CurTime() >= _invocNextScan then
        _invocNextScan = CurTime() + 0.5
        _invocActive = false
        for _, p in ipairs(player.GetAll()) do
            if p:GetNWBool("Shukaku:Active", false) then _invocActive = true break end
        end
    end
    if not _invocActive then return end

    local scrW, scrH = ScrW(), ScrH()

    surface.SetFont("ArkShukaku_BigTitle")
    local title = "SHUKAKU S'EST EVEILLE"
    local tw, th = surface.GetTextSize(title)

    surface.SetFont("ArkShukaku_SubTitle")
    local sub = "Toute personne tuee par Shukaku perdra son personnage definitivement."
    local sw, sh = surface.GetTextSize(sub)

    local bandH = th + sh + 16
    local bandY = 6
    draw.RoundedBox(4, scrW / 2 - math.max(tw, sw) / 2 - 20, bandY, math.max(tw, sw) + 40, bandH, Color(0, 0, 0, 120))

    local titleY = bandY + 6
    surface.SetFont("ArkShukaku_BigTitle")
    surface.SetTextColor(0, 0, 0, 150)
    surface.SetTextPos(scrW / 2 - tw / 2 + 2, titleY + 2)
    surface.DrawText(title)

    surface.SetTextColor(214, 139, 0, 255)
    surface.SetTextPos(scrW / 2 - tw / 2, titleY)
    surface.DrawText(title)

    local subY = titleY + th + 4
    surface.SetFont("ArkShukaku_SubTitle")
    surface.SetTextColor(0, 0, 0, 100)
    surface.SetTextPos(scrW / 2 - sw / 2 + 1, subY + 1)
    surface.DrawText(sub)

    surface.SetTextColor(255, 60, 60, 210)
    surface.SetTextPos(scrW / 2 - sw / 2, subY)
    surface.DrawText(sub)
end)

end


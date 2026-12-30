-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_kurama_transformation.lua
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

-- Declares AVANT tout le reste. Une locale n'est visible que par le code ecrit
-- APRES elle : quand le hook de precache etait pose au-dessus de cette ligne,
-- KURAMA_MODEL y valait nil (il lisait un global inexistant), util.PrecacheModel
-- levait une erreur, et le callback mourait avant d'atteindre les precache de
-- sons qui le suivaient.
local JUTSU_ID = "sub_kurama_transformation"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local KURAMA_MODEL = "models/arkaia/slayn/360/kurama.mdl"

-- Sons de la forme. Regroupes ici pour que le precache et les emissions lisent
-- la meme source : un chemin corrige a un seul endroit.
local SND = {
    SPAWN   = "slayn/arkaia/arkaia_bijuu/arkaia_bijuu_spawn.wav",    -- apparition (5.6 s)
    GROWL   = "slayn/arkaia/arkaia_bijuu/arkaia_bijuu_growl.wav",    -- grognement (2.7 s)
    WALK    = "slayn/arkaia/arkaia_bijuu/arkaia_bijuu_walk.wav",     -- pas (1.17 s)
    SPECIAL = "slayn/arkaia/arkaia_bijuu/arkaia_bijuu_special.mp3",  -- coup special
    BOOM    = "ambient/explosions/explode_9.wav",                    -- detonation
}

-- Les trois coups s'enchainent en sequence : un joueur qui frappe sans pause
-- entend 1, puis 2, puis 3, comme un combo, au lieu du meme claquement repete.
local SND_PUNCH = {
    "slayn/arkaia/arkaia_bijuu/arkaia_bijuu_punch1.wav",
    "slayn/arkaia/arkaia_bijuu/arkaia_bijuu_punch2.wav",
    "slayn/arkaia/arkaia_bijuu/arkaia_bijuu_punch3.wav",
}

-- Au-dela de ce delai sans frapper, la sequence repart au premier coup.
local PUNCH_CHAIN_RESET = 2.5

-- Precache des deux cotes : util.PrecacheSound existe en client comme en
-- serveur, et c'est le client qui doit avoir le fichier pret au moment ou il
-- recoit l'ordre de le jouer.
for _, path in pairs(SND) do
    util.PrecacheSound(path)
end
for _, path in ipairs(SND_PUNCH) do
    util.PrecacheSound(path)
end

if SERVER then

hook.Add("InitPostEntity", "Ark_Kurama_Precache", function()
    util.PrecacheModel(KURAMA_MODEL)
end)

    util.AddNetworkString("Ark_Kurama_Toggle")
    util.AddNetworkString("Ark_Kurama_Attack")
    util.AddNetworkString("Ark_Kurama_HP")
    util.AddNetworkString("Ark_Kurama_Sound")
    util.AddNetworkString("Ark_Kurama_FX")
end

local KURAMA_SEQS = {
    IDLE = "falko_kurama_KuraDef_Idle_Loop",
    RUN = "falko_kurama_KuraDef_Run_Loop",
    JUMP = "falko_kurama_KuraDef_Attack_JumpCrush",
    PUNCH = "falko_kurama_KuraDef_Attack_DoubleHandScratch",
    KICK = "falko_kurama_KuraDef_Attack_DoubleLowTurnKick",
    BIJUU = "falko_kurama_KuraDef_Ninjutsu_TailedBeastBomb"
}

if SERVER then include("ark_sv_blocs/autorun/sub_kurama_transformation.lua")(PUNCH_CHAIN_RESET, SND_PUNCH, SND, JUTSU_ID, KURAMA_SEQS, KURAMA_MODEL) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_kurama_transformation.lua, plus envoyee aux joueurs

if CLIENT then

-- Qui est transforme, du point de vue du client. [entIndex] = true.
--
-- Cette table remplace la lecture de la NWVar "Ark_IsKurama" : celle-ci est
-- enregistree en portee PVS (ark_core/netvar/sh_ark_netvar.lua:91), donc un
-- client qui s'eloigne pendant la transformation ne recoit JAMAIS son passage a
-- false. L'etat restait vrai chez lui pour toujours et le renard geant restait
-- plante a l'ecran, par-dessus un joueur redevenu humain. Les deux sources qui
-- alimentent cette table sont diffusees a tout le monde, sans exception.
local kuramaActive = {}

local function IsKurama(ply)
    return IsValid(ply) and kuramaActive[ply:EntIndex()] == true
end
-- Lu par le repartiteur de dessin (cl_ark_dessin_joueur.lua) : son etat vit
-- dans cette table locale, il ne peut pas le lire autrement.
ARK_KuramaActif = IsKurama

net.Receive("Ark_Kurama_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    local model = enable and net.ReadString() or nil
    local scale = enable and net.ReadFloat() or 1.0

    if IsValid(ply) then
        kuramaActive[ply:EntIndex()] = enable or nil

        if not enable and ply.Ark_CSModel_Kurama then
            ply.Ark_CSModel_Kurama:Remove()
            ply.Ark_CSModel_Kurama = nil
        end
        ply.Ark_KuramaModelName = model
        ply.Ark_KuramaScale = scale
    end
end)

-- Pendant client du pas de la forme. Le hook serveur seul ne suffit pas : le
-- client joue AUSSI son propre pas en local (meme montage que doton_golem, qui
-- enregistre le hook des deux cotes). Ici on se contente de le taire -- le pas
-- lourd arrive par la diffusion sonore.
hook.Add("PlayerFootstep", "Ark_Kurama_Footstep_CL_" .. JUTSU_ID, function(ply)
    if IsKurama(ply) then return true end
end)

-- ── Retour d'ecran : secousse + voile ──────────────────────────────────────
-- Repris de l'apparition de Shukaku (secousse) et de son aura (voile + pulse
-- colorimetrique), aux couleurs du renard. Aucun flou de mouvement : c'est le
-- poste le plus cher a l'image, et rien ne l'exige ici.
local KURAMA_FADE = Color(235, 120, 45, 110)
local KURAMA_PULSE_DUR = 1.6

local kuramaFX_at, kuramaFX_dur = 0, 0

-- Table reutilisee : une allocation par frame de rendu serait du dechet pur.
local kuramaPulseTab = {
    ["$pp_colour_addr"]       = 0,
    ["$pp_colour_addg"]       = 0,
    ["$pp_colour_addb"]       = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"]   = 1,
    ["$pp_colour_colour"]     = 1,
    ["$pp_colour_mulr"]       = 0,
    ["$pp_colour_mulg"]       = 0,
    ["$pp_colour_mulb"]       = 0,
}

net.Receive("Ark_Kurama_FX", function()
    local kind   = net.ReadUInt(2)
    local origin = net.ReadVector()

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    -- Dosee sur la distance : de plein fouet a cote, une vibration au loin.
    local d = lp:GetPos():Distance(origin)
    local force = math.Clamp(1 - (d / 8000), 0.2, 1)

    if kind == 1 then
        util.ScreenShake(lp:GetPos(), 25 * force, 12, 4, 0)
        kuramaFX_dur = KURAMA_PULSE_DUR
    else
        util.ScreenShake(lp:GetPos(), 18 * force, 14, 2, 0)
        kuramaFX_dur = KURAMA_PULSE_DUR * 0.7
    end

    kuramaFX_at = CurTime()
    lp:ScreenFade(SCREENFADE.IN, KURAMA_FADE, 0.20, 0.05)
end)

hook.Add("RenderScreenspaceEffects", "Ark_Kurama_FXPulse_" .. JUTSU_ID, function()
    if kuramaFX_at == 0 then return end

    local elapsed = CurTime() - kuramaFX_at
    if elapsed >= kuramaFX_dur then kuramaFX_at = 0 return end

    local frac = 1 - (elapsed / kuramaFX_dur)

    kuramaPulseTab["$pp_colour_addr"]       = 0.07 * frac
    kuramaPulseTab["$pp_colour_addg"]       = 0.03 * frac
    kuramaPulseTab["$pp_colour_brightness"] = 0.04 * frac
    kuramaPulseTab["$pp_colour_contrast"]   = 1 + (0.22 * frac)
    DrawColorModify(kuramaPulseTab)
end)

-- Son de la forme. Deux traitements selon qui ecoute.
net.Receive("Ark_Kurama_Sound", function()
    local ply   = net.ReadEntity()
    local path  = net.ReadString()
    local pitch = net.ReadUInt(8)
    local pos   = net.ReadVector()

    if path == "" then return end

    -- Le porteur : en 2D, sans position. Sa camera etant loin de son corps
    -- pendant la transformation, tout son positionne sur lui-meme lui revient
    -- attenue -- c'etait la raison du silence.
    if IsValid(ply) and ply == LocalPlayer() then
        surface.PlaySound(path)
        return
    end

    -- Les autres l'entendent d'ou il vient. Niveau 115 : une bete de cette
    -- taille doit s'entendre de loin, pas seulement au corps a corps.
    sound.Play(path, pos, 115, pitch, 1)
end)

net.Receive("Ark_Kurama_Attack", function()
    local ply = net.ReadEntity()
    local seqName = net.ReadString()

    if IsValid(ply) and ply.Ark_CSModel_Kurama then
        local csModel = ply.Ark_CSModel_Kurama
        local seqId = csModel:LookupSequence(seqName)

        if seqId and seqId ~= -1 then
            local dur = csModel:SequenceDuration(seqId)
            ply.Ark_KuramaAttackSeq = seqId
            ply.Ark_KuramaAttackEnd = CurTime() + dur
            csModel:ResetSequence(seqId)
            csModel:SetCycle(0)
        end
    end
end)

local function GetKuramaModel(ply)
    if not IsValid(ply) then return nil end

    -- NWVar d'abord : elle arrive a TOUT LE MONDE, y compris a qui se connecte
    -- pendant la transformation. La variable locale n'est qu'un repli pour les
    -- clients qui avaient deja recu le message.
    local mdlName = ply:GetNWString("Ark_KuramaModel", "")
    if mdlName == "" then mdlName = ply.Ark_KuramaModelName or KURAMA_MODEL end

    local scale = ply:GetNWFloat("Ark_KuramaScale", 0)
    if scale <= 0 then scale = ply.Ark_KuramaScale or 5.0 end

    if not IsValid(ply.Ark_CSModel_Kurama) then
        ply.Ark_CSModel_Kurama = ClientsideModel(mdlName)
        if not IsValid(ply.Ark_CSModel_Kurama) then return nil end

        -- On juge le modele APRES creation, sur ce qui a reellement ete charge.
        -- util.IsValidModel repondait faux sur un modele pourtant monte depuis
        -- un .gma workshop : l'avertissement partait alors que tout marchait.
        if ply.Ark_CSModel_Kurama:GetModel() == "models/error.mdl"
            and not ply.Ark_KuramaModelWarned then
            ply.Ark_KuramaModelWarned = true
            print("[ARK][KURAMA] Modele introuvable cote client : " .. tostring(mdlName)
                .. " -- l'item workshop qui le contient n'est pas monte.")
        end
        ply.Ark_CSModel_Kurama:SetNoDraw(true)
        ply.Ark_CSModel_Kurama:SetModelScale(scale)
    end

    return ply.Ark_CSModel_Kurama
end

hook.Add("PrePlayerDraw", "Ark_Kurama_Draw_" .. JUTSU_ID, function(ply)
    local isKurama = IsKurama(ply)

    if not isKurama then
        if ply.Ark_CSModel_Kurama then
            ply.Ark_CSModel_Kurama:Remove()
            ply.Ark_CSModel_Kurama = nil
        end
        -- Rendre la tete a la sortie, sauf si un autre systeme la cache.
        if ply.Ark_Kurama_WasActive then
            ply.Ark_Kurama_WasActive = nil
            if IsValid(ply.ARKHead) and not ply:GetNWBool("Ark_HideHead", false) then
                ply.ARKHead:SetNoDraw(false)
            end
        end
        return
    end

    -- Tete ARK masquee pendant la transformation, comme les autres formes
    -- geantes : sinon elle flotte a taille humaine au milieu du modele.
    if IsValid(ply.ARKHead) then ply.ARKHead:SetNoDraw(true) end
    ply.Ark_Kurama_WasActive = true

    local csModel = GetKuramaModel(ply)
    if not IsValid(csModel) then return true end

    local velocity = ply:GetVelocity()
    local speed = velocity:Length2D()
    local desiredSeqName = KURAMA_SEQS.IDLE
    local playbackRate = 1.0

    if not ply:IsOnGround() then
        desiredSeqName = KURAMA_SEQS.JUMP
    elseif speed > 5 then
        desiredSeqName = KURAMA_SEQS.RUN
        playbackRate = math.Clamp(speed / 400, 0.5, 1.5)
    end

    local isAttacking = false
    if ply.Ark_KuramaAttackSeq and ply.Ark_KuramaAttackEnd and CurTime() < ply.Ark_KuramaAttackEnd then
         if csModel:GetSequence() ~= ply.Ark_KuramaAttackSeq then
             csModel:ResetSequence(ply.Ark_KuramaAttackSeq)
             csModel:SetCycle(0)
         end
         isAttacking = true
    end

    if not isAttacking then
        local seqId = csModel:LookupSequence(desiredSeqName)
        if seqId and seqId ~= -1 then
            if csModel:GetSequence() ~= seqId then
                csModel:ResetSequence(seqId)
                csModel:SetCycle(0)
            end
        end
    end

    local pos = ply:GetPos()
    csModel:SetPos(pos)
    csModel:SetAngles(Angle(0, ply:EyeAngles().y, 0))
    csModel:SetPlaybackRate(playbackRate)
    if ARK_AvancerAnim then ARK_AvancerAnim(csModel) else csModel:FrameAdvance(FrameTime()) end
    csModel:DrawModel()

    return true
end)

-- ── Barre de PV de la forme, visible par TOUT LE SERVEUR ───────────────────
-- Elle ne lit AUCUNE NWVar : la vie du transforme est en portee PVS cote
-- serveur, donc invisible aux joueurs eloignes. La seule source est le message
-- Ark_Kurama_HP, diffuse a tout le monde. Meme facture que la barre du boss
-- pour rester coherent a l'ecran.
surface.CreateFont("ArkKuramaName", { font = "Chinese Rocks Rg", size = 30, weight = 500, antialias = true })
surface.CreateFont("ArkKuramaHP",   { font = "Poppins",          size = 15, weight = 500, antialias = true })

local KURAMA_COL_BG     = Color(12, 12, 14, 220)
local KURAMA_COL_BORDER = Color(0, 0, 0, 220)
local KURAMA_COL_FILL   = Color(214, 88, 24)
local KURAMA_COL_CHIP   = Color(255, 196, 110, 160)
local KURAMA_COL_TEXT   = Color(236, 226, 214)

-- [entIndex] = { ply, hp, max, at, shown, chip, chipAt }
local kuramaBars = {}

net.Receive("Ark_Kurama_HP", function()
    local n = net.ReadUInt(4)
    local vus = {}

    for _ = 1, n do
        local ply = net.ReadEntity()
        local hp  = net.ReadUInt(32)
        local max = net.ReadUInt(32)

        if IsValid(ply) and max > 0 then
            local idx = ply:EntIndex()
            vus[idx] = true

            local bar = kuramaBars[idx]
            if not bar then
                -- Premiere vue : la barre demarre pleine a la valeur recue, pas
                -- a zero -- sinon elle se remplit d'un coup a l'apparition.
                bar = { shown = hp / max, chip = hp / max, chipAt = 0 }
                kuramaBars[idx] = bar
            end

            bar.ply = ply
            bar.hp  = hp
            bar.max = max
            bar.at  = CurTime()

            -- Rattrape ceux qui se sont connectes en pleine transformation, ou
            -- qui etaient hors PVS quand elle a commence.
            kuramaActive[idx] = true
        end
    end

    -- Ce qui n'est plus annonce disparait. Le serveur envoie un message vide
    -- quand le dernier transforme reprend forme humaine : n = 0 vide donc tout.
    for idx in pairs(kuramaBars) do
        if not vus[idx] then
            kuramaBars[idx] = nil
            kuramaActive[idx] = nil
        end
    end
end)

-- Le boss occupe deja le haut de l'ecran. On regarde une fois par seconde s'il
-- affiche sa barre, pour glisser les notres dessous au lieu de se superposer.
local bossOffset, bossNextCheck = 0, 0
local function BossBarOffset()
    local t = CurTime()
    if t < bossNextCheck then return bossOffset end
    bossNextCheck = t + 1

    bossOffset = 0
    local lp = LocalPlayer()
    if not IsValid(lp) then return 0 end

    for _, e in ipairs(ents.FindByClass("ark_boss_bear")) do
        if IsValid(e) and e.IsAwake and e:IsAwake()
            and lp:GetPos():DistToSqr(e:GetPos()) < 3200 * 3200 then
            bossOffset = 62
            break
        end
    end
    return bossOffset
end

-- 19/12 : tri et couleur du texte faits une fois (avant : une fonction et une couleur neuves a chaque image)
local function ParIndex(a, b) return a.ply:EntIndex() < b.ply:EntIndex() end
local KURAMA_COL_HPTXT = Color(KURAMA_COL_TEXT.r, KURAMA_COL_TEXT.g, KURAMA_COL_TEXT.b, 190)

hook.Add("HUDPaint", "Ark_Kurama_HP_" .. JUTSU_ID, function()
    -- 19/12 : aucune barre (presque toujours) -> rien a faire a chaque image
    if next(kuramaBars) == nil then return end
    local now = CurTime()

    -- Filet : si le message de fin s'est perdu, la barre s'efface d'elle-meme.
    for idx, bar in pairs(kuramaBars) do
        if not IsValid(bar.ply) or (now - (bar.at or 0)) > 3 then
            kuramaBars[idx] = nil
        end
    end

    local ordre = {}
    for _, bar in pairs(kuramaBars) do ordre[#ordre + 1] = bar end
    if #ordre == 0 then return end

    -- Ordre stable : sans ca les barres sautent de place a chaque frame quand
    -- il y a plusieurs transformes (pairs ne garantit aucun ordre).
    table.sort(ordre, ParIndex)

    local sw, sh = ScrW(), ScrH()
    local w, h = math.min(sw * 0.46, 900), 20
    local x = (sw - w) * 0.5
    local y = math.floor(sh * 0.075) + BossBarOffset()

    for _, bar in ipairs(ordre) do
        local frac = math.Clamp(bar.hp / math.max(1, bar.max), 0, 1)

        -- La barre descend en douceur, et une trainee claire marque ce qui
        -- vient d'etre enleve : on voit l'effet des coups portes.
        if frac < bar.shown then
            if bar.chip < bar.shown then bar.chip = bar.shown end
            bar.chipAt = now
        end
        bar.shown = Lerp(FrameTime() * 8, bar.shown, frac)
        if now - (bar.chipAt or 0) > 0.5 then
            bar.chip = Lerp(FrameTime() * 3, bar.chip, bar.shown)
        end

        surface.SetDrawColor(KURAMA_COL_BORDER)
        surface.DrawRect(x - 3, y - 3, w + 6, h + 6)
        surface.SetDrawColor(KURAMA_COL_BG)
        surface.DrawRect(x, y, w, h)

        if bar.chip > bar.shown then
            surface.SetDrawColor(KURAMA_COL_CHIP)
            surface.DrawRect(x, y, w * bar.chip, h)
        end
        surface.SetDrawColor(KURAMA_COL_FILL)
        surface.DrawRect(x, y, w * bar.shown, h)

        surface.SetDrawColor(255, 255, 255, 28)
        surface.DrawRect(x, y, w * bar.shown, 3)

        draw.SimpleText("KURAMA", "ArkKuramaName", sw * 0.5, y - 8,
            KURAMA_COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

        -- Le porteur est nomme : sur un serveur, savoir QUI s'est transforme
        -- compte autant que la barre elle-meme.
        local nom = bar.ply:Nick()
        draw.SimpleText(string.format("%s   ·   %d / %d", nom, bar.hp, bar.max),
            "ArkKuramaHP", sw * 0.5, y + h + 5,
            KURAMA_COL_HPTXT,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        y = y + 62
    end
end)

hook.Add("CalcView", "Ark_Kurama_Camera_" .. JUTSU_ID, function(ply, pos, angles, fov)
    if ply ~= LocalPlayer() or not IsKurama(ply) then return end

    local scale = ply:GetNWFloat("Ark_KuramaScale", 5.0)

    local baseDistance = 200
    local distance = baseDistance * scale * 0.6

    local baseHeight = 100
    local heightOffset = baseHeight * scale * 0.5

    local view = {}
    view.origin = pos - angles:Forward() * distance + Vector(0, 0, heightOffset)
    view.angles = angles
    view.fov = (ARK_CamFov and ARK_CamFov(fov) or fov)
    -- INDISPENSABLE : en vue externe, le moteur ne dessine pas le joueur local
    -- sans ce drapeau. Or c'est PrePlayerDraw qui affiche la transformation :
    -- sans lui, le porteur ne voyait rien du tout, alors que les autres le
    -- voyaient normalement. Meme reglage que les autres transformations
    -- geantes du projet (cf. sub_isobu_invoc).
    view.drawviewer = true

    local tr = util.TraceLine({
        start = pos + Vector(0, 0, heightOffset * 0.8),
        endpos = view.origin,
        filter = ply
    })

    if tr.Hit then
        view.origin = tr.HitPos + tr.HitNormal * 10
    end

    return view
end)

end


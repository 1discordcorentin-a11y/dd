-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/double_saut/cl_jump_client.lua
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

-- Double saut, course de chakra, dash en l'air : permis hors mode combat si le panel le dit (ARK_DeplacementsLibres,
-- sh_equilibrage.lua, 22/11/2026) ; sans lui, la regle d'avant (mode combat ou porte celeste).
local function DeplacementsLibres(ply)
    if ARK_DeplacementsLibres then return ARK_DeplacementsLibres(ply) end
    return ply:GetNWBool("InCombatMode", false) or ply.Gate_Active ~= nil and ply.Gate_Active ~= false
end

net.Receive("NRP_DoubleJumpEffect", function()
    local ply = net.ReadEntity()
    local seqName = net.ReadString()
    local reverseFlip = net.ReadBool()
    if not IsValid(ply) then return end

    -- Réarme le relâchement local de Ark_DoubleJumping (DoubleSautActif,
    -- sh_movement_anims.lua) : chez un client qui a raté le dernier passage
    -- à false, le drapeau est déjà à vrai et aucun front ne se verrait.
    ply._arkDjDepuis = CurTime()
    ply._arkDjLache  = nil

    if ply == LocalPlayer() then
        -- double saut que ce client n'avait pas predit (recharge conservatrice) : il part d'ici. Predit, il garde
        -- l'heure de l'appui : c'est le MEME double saut (sh_movement_anims.lua, DjPredit)
        if not ply.Ark_PredictDoubleJumping or CurTime() - (ply.Ark_PredictDoubleJumpT0 or -1000) > 1 then
            ply.Ark_PredictDoubleJumpT0 = CurTime()
        end
        ply.Ark_PredictDoubleJumping = true
        ply.Ark_PredictDoubleJumpAnim = seqName
        ply.Ark_PredictDoubleJumpReverse = reverseFlip
        local seqIdx = ply:LookupSequence(seqName)
        local seqDur = (seqIdx >= 0 and ply:SequenceDuration(seqIdx)) or 0
        if seqDur <= 0 then seqDur = 0.65 end
        ply.Ark_PredictDoubleJumpEnd = CurTime() + seqDur
    end

    if ply:GetNWBool("Ark_Invisible", false) or ply:GetNWBool("Ark_EclaireurInvisible", false) then return end
    local pos = ply:GetPos() + Vector(0, 0, 10)
    local ok, err = pcall(function()
        ParticleEffect("arkaia_smoke_jump_2", pos, Angle(0, 0, 0), nil)
    end)

    if not ok then
        local effect = EffectData()
        effect:SetOrigin(pos)
        util.Effect("GlassImpact", effect)
    end
end)

-- ───────────────────────────────────────────────────────────────
-- Prédiction CLIENT du double saut : déclenche l'anim de salto INSTANTANÉMENT
-- pour le joueur local, sans attendre l'aller-retour réseau de NRP_DoubleJumpEffect
-- (qui causait le délai "il met du temps à se lancer"). Le serveur reste autoritaire
-- pour la vélocité et l'effet vu par les autres. Le cooldown est mirroré de façon
-- CONSERVATRICE (cooldown plein + marge) -> jamais de faux salto.
-- ───────────────────────────────────────────────────────────────
local _djLastPressed   = false
local _djHasJumped     = false
local _djCdEnd         = 0
local _djLastPressTime = 0

local DJ_FLIP_CANDIDATES = {
    "arkaia_base_doublejump", "arkaia_flip", "base_doublejump",
    "arkaia_m_doublejump", "arkaia_flip_seq", "arkaia_female_flip_seq", "arkaia_wallflip_back",
}

hook.Add("StartCommand", "ARK_DoubleJump_ClientPredict", function(ply, ucmd)
    if ply ~= LocalPlayer() then return end
    if ucmd:IsForced() or not IsValid(ply) or not ply:Alive() then return end

    if not ucmd:KeyDown(IN_JUMP) then _djLastPressed = false return end
    if _djLastPressed then return end
    _djLastPressed = true

    local now = CurTime()
    -- double-tap rapide -> double saut même si le 2e appui est encore au sol (immobile)
    local quickTap = (now - _djLastPressTime) <= (NRP_JUMP and NRP_JUMP.DOUBLE_TAP_TIME or 0.3)
    _djLastPressTime = now

    -- au sol apres un double saut : meme recharge que le serveur (sv_jump_server.lua,
    -- Atterrir), sinon l'appui au sol effacait le salto predit sans recharge
    if ply:OnGround() and _djHasJumped then
        _djHasJumped = false
        _djCdEnd = now + (NRP_JUMP and NRP_JUMP.DOUBLE_COOLDOWN or 3) + 0.3
    end
    if ply:OnGround() and not quickTap then return end
    if not DeplacementsLibres(ply) then return end   -- 22/11 : plus besoin du mode combat (panel)
    if ARK_KOMYO_VOL and ARK_KOMYO_VOL[ply] then return end
    if ply:GetNWBool("Ark_KamiFaucheuseFly", false) then return end
    if (ply.Ark_CorpsInerte or 0) > CurTime() then return end
    -- meme refus que le serveur (sv_jump_server.lua) : pas d'anim de double saut predite pour rien
    if hook.Run("Ark_DeplacementRefuse", ply, "double_saut") == true then return end
    if _djHasJumped then return end
    if now < _djCdEnd then return end   -- cooldown conservateur

    _djHasJumped = true

    local seqName = "arkaia_base_doublejump"
    for _, name in ipairs(DJ_FLIP_CANDIDATES) do
        if ply:LookupSequence(name) >= 0 then seqName = name break end
    end

    -- déclenche l'anim tout de suite (le reste suit via le net serveur)
    ply.Ark_PredictDoubleJumping     = true
    ply.Ark_PredictDoubleJumpAnim    = seqName
    ply.Ark_PredictDoubleJumpReverse = ply:GetVelocity():Dot(ply:GetForward()) < 0
    ply.Ark_PredictDoubleJumpEnd     = CurTime() + 5
    -- heure de l'appui : numero et phase du double saut (sh_movement_anims.lua, DjPredit, ARK_ANIM_DoubleSaut)
    ply.Ark_PredictDoubleJumpT0      = CurTime()
end)

hook.Add("Think", "ARK_DoubleJump_ClientReset", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if ply:OnGround() and _djHasJumped then
        _djHasJumped = false
        -- cooldown plein + marge (le serveur le pose à l'atterrissage) -> on reste
        -- plus restrictif que lui pour ne jamais prédire un salto qu'il refuserait.
        _djCdEnd = CurTime() + (NRP_JUMP and NRP_JUMP.DOUBLE_COOLDOWN or 3) + 0.3
    end
end)


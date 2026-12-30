-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/stun/cl_stun.lua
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

local function GetStunEnd()
    local ply = LocalPlayer()
    if not IsValid(ply) then return 0 end
    return ply:GetNWFloat("Ark_StunEnd", 0)
end

local function IsStunned()
    return CurTime() < GetStunEnd()
end

hook.Add("StartCommand", "ARK_Stun_BlockControls", function(ply, cmd)
    if ply ~= LocalPlayer() then return end
    if not IsStunned() then return end

    cmd:ClearMovement()

    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_JUMP)
    cmd:RemoveKey(IN_DUCK)
    cmd:RemoveKey(IN_RELOAD)
    cmd:RemoveKey(IN_SPEED)
end)

hook.Add("CreateMove", "ARK_BlockMouseDuringStun", function(cmd)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not IsStunned() then return end

    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_RELOAD)
end)

-- (hook Think ARK_Stun_AnimLoop supprime : code mort — ARK_ANIM.Play est
-- server-only, le guard en tete faisait return a CHAQUE frame cote client ;
-- les anims stun/genjutsu arrivent par le net ARK_PlayAnimation.)

-- ─── Effet "étourdi" au-dessus de la tête ──────────────────────
-- Une particule ne peut pas flotter librement ET suivre un os en même temps :
-- on l'attache donc à un cube clientside invisible dont on recale la position
-- (lissée) sur l'os de tête de chaque joueur stun, à chaque frame.
local STUN_FX  = "arkaia_rope_head"   -- effet étourdi (étoiles tournantes)
local stunFX   = {}                    -- [entIndex] = { orb = CSModel, lerp = Vector }

local function RemoveStunFX(idx)
    local d = stunFX[idx]
    if not d then return end
    if IsValid(d.orb) then d.orb:Remove() end
    stunFX[idx] = nil
end

local function IsPlayerStunned(p)
    return IsValid(p) and p:Alive() and p:GetNWFloat("Ark_StunEnd", 0) > CurTime()
end

-- Active Set (scan 5Hz via ARK_FxScan) : le hook de rendu ne balaye plus
-- player.GetAll() + GetNWFloat par joueur CHAQUE frame — early-out total
-- quand personne n'est stun (le cas ~99% du temps).
local stunnedSet = {}
if ARK_FxScan and ARK_FxScan.RegisterFloatEnd then
    ARK_FxScan.RegisterFloatEnd("Ark_StunEnd", stunnedSet, nil, function(p)
        if IsValid(p) then RemoveStunFX(p:EntIndex()) end
    end)
end

hook.Add("PostDrawTranslucentRenderables", "ARK_Stun_HeadFX", function(_, bSky)
    if bSky then return end
    if next(stunnedSet) == nil and next(stunFX) == nil then return end

    -- Purge : joueurs qui ne sont plus stun / invalides
    for idx in pairs(stunFX) do
        if not IsPlayerStunned(Entity(idx)) then RemoveStunFX(idx) end
    end

    for p in pairs(stunnedSet) do
        -- check par frame conserve : fin de stun exacte, pas au prochain scan
        if not IsPlayerStunned(p) then continue end

        -- index du bone tete cache par (joueur, model)
        local mdl = p:GetModel()
        if p._ArkStunBoneModel ~= mdl then
            p._ArkStunBoneModel = mdl
            p._ArkStunBone = p:LookupBone("ValveBiped.Bip01_Head1") or false
        end
        local bone = p._ArkStunBone
        if bone == false then continue end

        local m = p:GetBoneMatrix(bone)
        if not m then continue end

        local pos = m:GetTranslation()
        pos.z = pos.z + 12
        local idx = p:EntIndex()
        local d   = stunFX[idx]

        if not d then
            local orb = ClientsideModel("models/hunter/blocks/cube025x025x025.mdl")
            if not IsValid(orb) then continue end
            orb:SetNoDraw(true)
            ParticleEffectAttach(STUN_FX, PATTACH_ABSORIGIN_FOLLOW, orb, 0)
            d = { orb = orb, lerp = pos }
            stunFX[idx] = d
        end

        d.lerp = LerpVector(FrameTime() * 10, d.lerp, pos)
        d.orb:SetPos(d.lerp)
    end
end)

hook.Add("EntityRemoved", "ARK_Stun_HeadFX_Cleanup", function(ent)
    if ent:IsPlayer() then RemoveStunFX(ent:EntIndex()) end
end)

hook.Add("PlayerBindPress", "ARK_Stun_BlockMouse", function(ply, bind, pressed)
    if ply ~= LocalPlayer() then return end
    if not IsStunned() then return end

    bind = string.lower(bind)
    -- Une roue de selection est ouverte : on laisse la chaine de hooks
    -- continuer (return nil) pour que le hook de la roue puisse confirmer.
    -- Sans ca, l'ordre d'iteration des hooks decidait qui gagne le clic.
    if (ARK_POLICE_WHEEL and ARK_POLICE_WHEEL.IsOpen and ARK_POLICE_WHEEL.IsOpen())
        or (ARK_STAFF_MODEWHEEL and ARK_STAFF_MODEWHEEL.IsOpen and ARK_STAFF_MODEWHEEL.IsOpen()) then
        return
    end


    if string.find(bind, "attack")
    or string.find(bind, "attack2")
    or string.find(bind, "reload") then
        return true
    end
end)

-- Table réutilisée : éviter une allocation de table par frame pendant le genjutsu
local genjutsuColorModify = {
    ["$pp_colour_inv"] = 0,
    ["$pp_colour_addr"] = 0,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1.1,
    ["$pp_colour_colour"] = 0.1,
}

hook.Add("RenderScreenspaceEffects", "ARK_Genjutsu_Effects", function()
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local t = ply:GetNWFloat("ArkGenjutsuEnd", 0)
    if t < CurTime() then return end

    local remaining = t - CurTime()
    local alpha = math.Clamp(remaining / 4, 0.2, 0.6)

    genjutsuColorModify["$pp_colour_brightness"] = -0.5 * alpha
    DrawColorModify(genjutsuColorModify)

    DrawMotionBlur(0.1, alpha, 0.02)

    local shake = 2 * alpha
    LocalPlayer():SetEyeAngles(
        LocalPlayer():EyeAngles() +
        Angle(math.Rand(-shake, shake), math.Rand(-shake, shake), 0)
    )
end)

hook.Add("HUDPaint", "ARK_Genjutsu_Shadow", function()
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local t = ply:GetNWFloat("ArkGenjutsuEnd", 0)
    if t < CurTime() then return end

    local alpha = 80 + math.sin(CurTime() * 8) * 30

    surface.SetDrawColor(0, 0, 0, alpha)
    surface.DrawRect(0, 0, ScrW(), ScrH())
end)


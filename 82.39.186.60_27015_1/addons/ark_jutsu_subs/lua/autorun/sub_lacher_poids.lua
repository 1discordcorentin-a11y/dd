-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_lacher_poids.lua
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
    util.AddNetworkString("Ark_LacherPoids_Toggle")
    util.PrecacheSound("slayn/arkaia/arkaia_physics_metal/metal_box_impact_hard1.wav")
    util.PrecacheModel("models/arkaia/slayn/418/taijutsuweights/taijutsuweights.mdl")
end

local JUTSU_ID    = "sub_lacher_poids"
local WEIGHTS_MDL = "models/arkaia/slayn/418/taijutsuweights/taijutsuweights.mdl"
local PCF_BURST   = "arkaia_auraburst_settle_2"
local LAYER_KEY   = "lacher_poids"

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

-- ─── SERVER ─────────────────────────────────────────────────────

local function RemoveWeights(ply)
    if IsValid(ply.Ark_LacherPoids_WeightsEnt) then
        ply.Ark_LacherPoids_WeightsEnt:Remove()
        ply.Ark_LacherPoids_WeightsEnt = nil
    end
end

local function EndLacherPoids(ply)
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_LacherPoids_Active") then return end

    local sid64 = ply:SteamID64()

    ARK_StopDuration(ply, JUTSU_ID)
    ply:SetNWBool("Ark_LacherPoids_Active", false)

    if ply.Ark_Runtime then
        if ply.Ark_Runtime.SpeedLayers then
            ply.Ark_Runtime.SpeedLayers[LAYER_KEY] = nil
            if ARK_RecalculateFinalSpeed then
                ARK_RecalculateFinalSpeed(ply)
            end
        end
        local bonus = ply.Ark_LacherPoids_AtkBonus or 0
        ply.Ark_Runtime.AttackSpeedBonus = math.max(0, (ply.Ark_Runtime.AttackSpeedBonus or 0) - bonus)
        -- Retire EXACTEMENT ce qui a ete pose (la valeur panel a pu changer
        -- entre-temps : soustraire la valeur de config actuelle desyncrait).
        ply.Ark_Runtime.MeleeDamageBonus = math.max(0,
            (ply.Ark_Runtime.MeleeDamageBonus or 0) - (ply.Ark_LacherPoids_DmgBonus or 0))
        ply.Ark_LacherPoids_DmgBonus = nil
        ply.Ark_LacherPoids_AtkBonus = nil
    end

    timer.Remove("Ark_LacherPoids_End_" .. sid64)
    RemoveWeights(ply)

    net.Start("Ark_LacherPoids_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(false)
    net.SendPVS(ply:GetPos())
end

local function SpawnWeightsAtFeet(ply)
    local prop = ents.Create("prop_physics")
    if not IsValid(prop) then return nil end

    prop:SetModel(WEIGHTS_MDL)
    prop:SetPos(ply:GetPos() + Vector(0, 0, 4))
    prop:SetAngles(Angle(0, ply:GetAngles().y + math.random(-30, 30), 0))
    prop:Spawn()
    prop:Activate()

    local phys = prop:GetPhysicsObject()
    if IsValid(phys) then
        phys:Wake()
        phys:SetVelocity(Vector(math.random(-50, 50), math.random(-50, 50), 20))
        prop:SetCollisionGroup(COLLISION_GROUP_WORLD)
    end

    return prop
end

local function ActivateLacherPoids(ply, stats)
    if not IsValid(ply) then return end

    local speedBonus = stats.move_speed_bonus  or 0.20
    local atkBonus   = stats.attack_speed_bonus or 0.20
    local dmgBonus   = tonumber(stats.melee_damage_bonus) or 0
    local duration   = stats.duration           or 15
    local sid64      = ply:SteamID64()

    ply.Ark_Runtime = ply.Ark_Runtime or {}
    ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
    ply.Ark_Runtime.SpeedLayers[LAYER_KEY] = 1 + speedBonus
    if ARK_RecalculateFinalSpeed then
        ARK_RecalculateFinalSpeed(ply)
    end

    ply.Ark_Runtime.AttackSpeedBonus = (ply.Ark_Runtime.AttackSpeedBonus or 0) + atkBonus

    -- Degats de MELEE pur (M1/M2 uniquement — les jutsus taijutsu ne passent
    -- pas par ce bonus). Reglable au panel : melee_damage_bonus (fraction).
    ply.Ark_LacherPoids_DmgBonus = dmgBonus
    ply.Ark_Runtime.MeleeDamageBonus = (ply.Ark_Runtime.MeleeDamageBonus or 0) + dmgBonus
    ply.Ark_LacherPoids_AtkBonus = atkBonus

    ply:SetNWBool("Ark_LacherPoids_Active", true)
    ply.Ark_LacherPoids_WeightsEnt = SpawnWeightsAtFeet(ply)
    -- 19/12 : filet. Le crochet de depart ne retire pas les poids (il recoit un joueur deja invalide) : ils
    -- restaient sur la map. La fin normale les retire a `duration` ; ce retrait differe ne sert qu'au depart.
    if IsValid(ply.Ark_LacherPoids_WeightsEnt) then
        SafeRemoveEntityDelayed(ply.Ark_LacherPoids_WeightsEnt, duration + 1)
    end

    net.Start("Ark_LacherPoids_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(true)
    net.WriteFloat(duration)
    net.SendPVS(ply:GetPos())

    ARK_StartDuration(ply, JUTSU_ID, "Lâcher de Poids", duration, {220, 180, 60})

    timer.Create("Ark_LacherPoids_End_" .. sid64, duration, 1, function()
        EndLacherPoids(ply)
    end)
end

hook.Add("PlayerDeath", "Ark_LacherPoids_Death", function(ply)
    if IsValid(ply) and ply:GetNWBool("Ark_LacherPoids_Active") then
        timer.Remove("Ark_LacherPoids_End_" .. ply:SteamID64())
        EndLacherPoids(ply)
    end
end)

hook.Add("PlayerDisconnected", "Ark_LacherPoids_DC", function(ply)
    if IsValid(ply) and ply:GetNWBool("Ark_LacherPoids_Active") then
        timer.Remove("Ark_LacherPoids_End_" .. ply:SteamID64())
        EndLacherPoids(ply)
    end
end)

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_LacherPoids_Active") then return end
    if ARK_IsOnCooldown(ply, JUTSU_ID) then return end

    local lvl   = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig and ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return end

    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then return end
    ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)

    local castDur = 0.6
    if ARK_ANIM and ARK_ANIM.Play then
        castDur = ARK_ANIM:Play(ply, "ark_senju") or castDur
    end
    ply.Ark_AnimLocked = CurTime() + castDur

    timer.Simple(castDur, function()
        if IsValid(ply) and ply:Alive() then
            ActivateLacherPoids(ply, stats)
        end
    end)
end

if SERVER then return end   -- tout ce qui suit est client uniquement

-- ─── CLIENT ─────────────────────────────────────────────────────

local _lacherActive = false
local _lacherFov    = 0

net.Receive("Ark_LacherPoids_Toggle", function()
    local ply    = net.ReadEntity()
    local enable = net.ReadBool()
    local duration = enable and net.ReadFloat() or nil

    if not IsValid(ply) then return end

    if enable then
        ply:EmitSound("slayn/arkaia/arkaia_physics_metal/metal_box_impact_hard1.wav", 80, 95, 1, CHAN_WEAPON)

        ParticleEffectAttach(PCF_BURST, PATTACH_ABSORIGIN_FOLLOW, ply, 0)
        timer.Simple(0.45, function()
            if IsValid(ply) then
                if ply.StopParticlesNamed then
                    ply:StopParticlesNamed(PCF_BURST)
                else
                    ply:StopParticles()
                end
            end
        end)

        if ply == LocalPlayer() then
            _lacherActive = true
        end
    else
        ply:EmitSound("slayn/arkaia/arkaia_physics_metal/metal_box_impact_hard1.wav", 65, 80, 0.7, CHAN_WEAPON)

        if ply == LocalPlayer() then
            _lacherActive = false
        end
    end
end)

-- Effet FOV vitesse : élargit progressivement le champ de vision pendant la technique.
-- IMPORTANT : ne JAMAIS renvoyer une vue { origin = origin } brute ici. CalcView
-- s'arrête au premier hook qui renvoie une vue ; renvoyer l'origine œil écrase la
-- caméra 3e personne (ArkCam_CalcView) et bascule en 1re personne. On récupère donc
-- la vue TPS custom et on n'ajuste QUE le FOV. Si un camMode spécial est actif
-- (naruto run, dragon, susano…), on laisse la main à ArkCam_CalcView (on skip).
hook.Add("CalcView", "Ark_LacherPoids_SpeedFOV", function(ply, origin, angles, fov)
    if ply ~= LocalPlayer() then return end

    local targetFov = _lacherActive and (fov + 20) or fov
    if _lacherFov == 0 then _lacherFov = fov end
    _lacherFov = Lerp(FrameTime() * 5, _lacherFov, targetFov)

    if math.abs(_lacherFov - fov) < 0.05 then return end

    -- Ne pas interférer avec les caméras spéciales (elles gèrent leur propre vue).
    if ply:GetNWString("ArkCameraMode", "normal") ~= "normal" then return end
    if ply:GetNWBool("IsNarutoRunning", false) then return end

    if ARK_GetArkCameraTPSView then
        -- `.fov` rendu tel quel : il porte deja l'effet ET le champ de vision choisi par le joueur
        local v = ARK_GetArkCameraTPSView(ply, angles, _lacherFov)
        if v then return v end
    end
end)


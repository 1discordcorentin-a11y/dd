-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_voie_du_fer.lua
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

local JID = "sub_voie_du_fer"

PrecacheParticleSystem("arkaia_shoton_sword_2")
PrecacheParticleSystem("arkaia_swordhit_pi_2")
PrecacheParticleSystem("arkaia_stun_ground_2")

if CLIENT then

    local RH_BONE_NAME = "ValveBiped.Bip01_R_Hand"

    -- LA PARTICULE VA SUR LA LAME, PAS SUR LE POIGNET. Elle suivait
    -- `_swordCSM`, un modele que la plupart des armes n'utilisent pas : le
    -- katana dessine l'arme elle-meme ou son modele de skin, les armes uniques
    -- leurs propres modeles. Presque toujours, elle retombait sur l'os de la
    -- main — « fait en sorte que la particule soit bien sur le katana ou
    -- l'arme unique », 25 septembre 2026. Les armes de kenjutsu marquent
    -- maintenant le modele qu'elles dessinent (SWEP:ArkMarquerDessin) ; on
    -- s'accroche au milieu de ce modele-la.
    local function CentreModele(ent)
        local mdl = ent:GetModel()
        if ent._vdfCentreModele ~= mdl then
            local mins, maxs = ent:GetModelBounds()
            ent._vdfCentre = (mins and maxs) and (mins + maxs) * 0.5 or Vector()
            ent._vdfCentreModele = mdl
        end
        return ent._vdfCentre
    end

    --- Position et angle du milieu de la lame en main, ou nil.
    function ARK_VDF_PoseLame(wep)
        if not IsValid(wep) then return nil end
        local ent = wep._arkDrawnEnt
        -- La marque doit etre fraiche : une lame rangee n'est plus dessinee.
        if not IsValid(ent) or FrameNumber() - (wep._arkDrawnFrame or -100) > 2 then return nil end
        local centre = CentreModele(ent) * ent:GetModelScale()
        if ent ~= wep then
            -- Modele client : pose par SetPos/SetAngles avant d'etre dessine.
            return ent:LocalToWorld(centre), ent:GetAngles()
        end
        -- L'arme elle-meme suit la main par son squelette : son origine
        -- d'entite n'est pas celle du rendu, son premier os l'est.
        local m = ent:GetBoneMatrix(0)
        if not m then return nil end
        return LocalToWorld(centre, angle_zero, m:GetTranslation(), m:GetAngles())
    end

    local function MakeSwordProxy(ply)
        local proxy = ClientsideModel("models/props_junk/PopCan01a.mdl", RENDERGROUP_NONE)
        if not IsValid(proxy) then return nil end
        proxy:SetNoDraw(true)
        proxy:DrawShadow(false)
        local id = "VDF_SwordProxy_" .. proxy:EntIndex()
        hook.Add("Think", id, function()
            if not IsValid(proxy) then hook.Remove("Think", id) return end
            if not IsValid(ply)   then proxy:Remove() hook.Remove("Think", id) return end

            local pos, ang = ARK_VDF_PoseLame(ply:GetActiveWeapon())
            if pos then
                proxy:SetPos(pos)
                proxy:SetAngles(ang)
                return
            end

            ply:SetupBones()
            local bone = ply:LookupBone(RH_BONE_NAME)
            if not bone then return end
            local m = ply:GetBoneMatrix(bone)
            if not m then return end
            proxy:SetPos(m:GetTranslation())
            proxy:SetAngles(m:GetAngles())
        end)
        return proxy
    end

    local function StopAllFx(ply)
        if IsValid(ply._VDF_SwordFx)   then pcall(function() ply._VDF_SwordFx:StopEmission(false, true) end) end
        if IsValid(ply._VDF_GroundFx)  then pcall(function() ply._VDF_GroundFx:StopEmission(false, true) end) end
        if IsValid(ply._VDF_SwordProxy) then ply._VDF_SwordProxy:Remove() end
        ply._VDF_SwordFx    = nil
        ply._VDF_GroundFx   = nil
        ply._VDF_SwordProxy = nil
    end

    local function StartAllFx(ply)
        if not IsValid(ply) then return end
        StopAllFx(ply)

        ply._VDF_GroundFx = CreateParticleSystem(ply, "arkaia_stun_ground_2", PATTACH_ABSORIGIN_FOLLOW, 0)

        local proxy = MakeSwordProxy(ply)
        if not IsValid(proxy) then return end
        ply._VDF_SwordProxy = proxy
        ply._VDF_SwordFx    = CreateParticleSystem(proxy, "arkaia_shoton_sword_2", PATTACH_ABSORIGIN_FOLLOW, 0)
    end

    -- Polling 5Hz : scanner tous les joueurs à chaque frame est inutile,
    -- le démarrage des FX a déjà un délai de 0.1s
    local vdfNextScan = 0
    hook.Add("Think", "Ark_VoieDuFer_ClientFx", function()
        -- Technique retiree du jeu (meme drapeau que le serveur, plus bas) : personne ne peut la lancer, ce crochet
        -- s'enleve des la premiere image. Lu ici et non au chargement : la config est alors chargee a coup sur.
        local fiche = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
        if fiche and fiche.hide_from_inventory then
            hook.Remove("Think", "Ark_VoieDuFer_ClientFx")
            return
        end

        local now = CurTime()
        if now < vdfNextScan then return end
        vdfNextScan = now + 0.2

        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) then continue end
            local want = ply:GetNWBool("Ark_VoieDuFer_Active", false)
            if want then
                if not IsValid(ply._VDF_SwordFx) and not ply._VDF_FxPending then
                    ply._VDF_FxPending = true
                    timer.Simple(0.1, function()
                        if not IsValid(ply) then return end
                        ply._VDF_FxPending = nil
                        if not ply:GetNWBool("Ark_VoieDuFer_Active", false) then return end
                        StartAllFx(ply)
                    end)
                end
            else
                if IsValid(ply._VDF_SwordFx) or IsValid(ply._VDF_GroundFx) or ply._VDF_SwordProxy or ply._VDF_FxPending then
                    StopAllFx(ply)
                    ply._VDF_FxPending = nil
                end
            end
        end
    end)

    hook.Add("EntityRemoved", "Ark_VoieDuFer_EntityRemoved", function(ent)
        if ent:IsPlayer() then StopAllFx(ent) end
    end)

end

if not SERVER then return end


ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local function ApplyWepBonus(ply, rangeBns, hullBns)
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or not wep.IsArkKenjutsu then return end
    if wep._VDF_Applied then return end
    wep._VDF_OrigRange = wep.Range    or 80
    wep._VDF_OrigHull  = wep.HullSize or 16
    wep.Range          = wep._VDF_OrigRange + rangeBns
    wep.HullSize       = wep._VDF_OrigHull  + hullBns
    wep._VDF_Applied   = true
end

local function RestoreWepBonus(wep)
    if not IsValid(wep) or not wep._VDF_Applied then return end
    wep.Range     = wep._VDF_OrigRange
    wep.HullSize  = wep._VDF_OrigHull
    wep._VDF_OrigRange = nil
    wep._VDF_OrigHull  = nil
    wep._VDF_Applied   = nil
end

hook.Add("PlayerSwitchWeapon", "Ark_VoieDuFer_SwitchWep", function(ply, oldWep, newWep)
    if not IsValid(ply) or not ply.Ark_VoieDuFer_Active then return end
    RestoreWepBonus(oldWep)
    local cfg  = ply.Ark_VoieDuFer_Cfg
    local rBns = tonumber(cfg and cfg.range_bonus) or 20
    local hBns = tonumber(cfg and cfg.hull_bonus)  or 6
    timer.Simple(0, function()
        if IsValid(ply) and ply.Ark_VoieDuFer_Active then
            ApplyWepBonus(ply, rBns, hBns)
        end
    end)
end)

-- ─── Particule sur coup (patch ProcessOnHit après chargement complet) ─────────

hook.Add("InitPostEntity", "Ark_VoieDuFer_PatchOnHit", function()
    if not ARK_WEAPON_EFFECTS then return end
    local _orig = ARK_WEAPON_EFFECTS.ProcessOnHit
    ARK_WEAPON_EFFECTS.ProcessOnHit = function(attacker, target, damage, weapon)
        if _orig then _orig(attacker, target, damage, weapon) end

        if not IsValid(attacker) or not attacker:IsPlayer() then return end
        if not attacker.Ark_VoieDuFer_Active then return end
        -- (l'etincelle du coup vaut aussi sur un mannequin d'entrainement)
        if not ARK_EstCibleCombat(target) or not target:Alive() then return end

        local pent = ents.Create("info_particle_system")
        if not IsValid(pent) then return end
        pent:SetKeyValue("effect_name", "arkaia_swordhit_pi_2")
        pent:SetPos(target:GetPos() + Vector(0, 0, 40))
        pent:Spawn()
        pent:Activate()
        pent:Fire("Start")
        timer.Simple(0.3, function() if IsValid(pent) then pent:Remove() end end)
    end
end)


local function VoieDuFer_Disable(ply)
    if not IsValid(ply) or not ply.Ark_VoieDuFer_Active then return end

    timer.Remove("Ark_VoieDuFer_Drain_" .. ply:EntIndex())

    RestoreWepBonus(ply:GetActiveWeapon())

    ply.Ark_VoieDuFer_Active = nil
    ply.Ark_VoieDuFer_Cfg    = nil
    ply:SetNWBool("Ark_VoieDuFer_Active", false)

    if ply.Ark_Runtime then
        if ply.Ark_Runtime.SpeedLayers then
            ply.Ark_Runtime.SpeedLayers.voie_du_fer = nil
        end
        if ply.Ark_Runtime.DamageLayers and ply.Ark_Runtime.DamageLayers.physical then
            ply.Ark_Runtime.DamageLayers.physical["voie_du_fer"] = nil
        end
        if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
    end

    if ARK_StopDuration then ARK_StopDuration(ply, JID) end
    ply:EmitSound("ambient/energy/weld1.wav", 60, 80, 0.4)
end


local function VoieDuFer_Enable(ply, cfg)
    ARK_InitDamageLayers(ply)
    ply.Ark_Runtime             = ply.Ark_Runtime or {}
    ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
    ply.Ark_Runtime.DamageLayers.physical = ply.Ark_Runtime.DamageLayers.physical or {}

    local spd  = tonumber(cfg.speed_bonus)   or 40
    local dmgB = tonumber(cfg.damage_bonus)  or 0.15
    local rBns = tonumber(cfg.range_bonus)   or 20
    local hBns = tonumber(cfg.hull_bonus)    or 6

    ply.Ark_Runtime.SpeedLayers.voie_du_fer                  = spd
    ply.Ark_Runtime.DamageLayers.physical["voie_du_fer"]     = dmgB

    if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end

    ply.Ark_VoieDuFer_Active = true
    ply.Ark_VoieDuFer_Cfg    = cfg
    ply:SetNWBool("Ark_VoieDuFer_Active", true)

    ApplyWepBonus(ply, rBns, hBns)

    ply:EmitSound("slayn/arkaia/arkaia_jutsu_kenjutsu/ken02_boost.wav", 75, 115, 0.8)

    if ARK_StartDuration then
        ARK_StartDuration(ply, JID, "Voie du Fer", 9999, {200, 200, 255})
    end

    local ei       = ply:EntIndex()
    local drainKey = "Ark_VoieDuFer_Drain_" .. ei
    timer.Remove(drainKey)
    timer.Create(drainKey, 1, 0, function()
        if not IsValid(ply) or not ply.Ark_VoieDuFer_Active then
            timer.Remove(drainKey)
            return
        end
        local lvl  = ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID) or 1
        local ccfg = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig and ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
        local rate = tonumber(ccfg and ccfg.chakra_per_second) or 5
        if not ARK_TryConsumeChakra or not ARK_TryConsumeChakra(ply, rate, "sub_jutsu") then
            VoieDuFer_Disable(ply)
            timer.Remove(drainKey)
        end
    end)
end


ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end

    -- Toggle off : TOUJOURS possible, meme technique retiree. Sinon quelqu'un
    -- qui l'avait active au moment du retrait garderait ses bonus a vie.
    if ply.Ark_VoieDuFer_Active then
        VoieDuFer_Disable(ply)
        return
    end

    -- RETIREE DU JEU (28 septembre 2026) : le Kenjutsu Expert a la sienne.
    -- Le drapeau vit dans la config, avec le reste — pas en dur ici : le jour
    -- ou on la remet, une seule ligne a defaire.
    local fiche = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    if fiche and fiche.hide_from_inventory then return end

    -- Vérification : technique apprise
    local lvl = ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID) or 0
    if lvl <= 0 then
        ply:ChatPrint("[Voie du Fer] Technique non apprise.")
        return
    end

    local cfg = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig and ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
    if not cfg then
        ply:ChatPrint("[Voie du Fer] Configuration introuvable.")
        return
    end

    local cost = tonumber(cfg.chakra_cost) or 30
    if not ARK_TryConsumeChakra or not ARK_TryConsumeChakra(ply, cost, "sub_jutsu") then
        -- Le refus se voit (barre de chakra), ARK_TryConsumeChakra l'a signale.
        return
    end

    -- Sort l'épée automatiquement si pas déjà en mode kenjutsu
    if not ply:GetNWBool("InKenjutsu", false) then
        if not ARK_EnsureKenjutsuActive or not ARK_EnsureKenjutsuActive(ply) then
            ply:ChatPrint("[Voie du Fer] Aucune épée disponible dans l'inventaire.")
            ARK_AddChakra(ply, cost)  -- remboursement
            return
        end
    end

    VoieDuFer_Enable(ply, cfg)
end

-- ─── Nettoyage ───────────────────────────────────────────────────────────────

hook.Add("PlayerDeath",        "Ark_VoieDuFer_Death",      function(ply) VoieDuFer_Disable(ply) end)
hook.Add("PlayerDisconnected", "Ark_VoieDuFer_Disconnect",  function(ply) VoieDuFer_Disable(ply) end)


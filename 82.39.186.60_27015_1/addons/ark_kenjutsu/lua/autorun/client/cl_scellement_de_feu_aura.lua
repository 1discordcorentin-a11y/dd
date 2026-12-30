-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/client/cl_scellement_de_feu_aura.lua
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

-- Offset de rotation appliqué à la particule (à ajuster si besoin)
local AURA_ANGLE_OFFSET = Angle(0, 180, 0)

local function MakeBoneProxy(ply, boneIdx)
    local proxy = ClientsideModel("models/props_junk/PopCan01a.mdl", RENDERGROUP_NONE)
    if not IsValid(proxy) then return nil end
    proxy:SetNoDraw(true)
    proxy:DrawShadow(false)

    local id = "SDF_BoneProxy_" .. proxy:EntIndex()
    hook.Add("Think", id, function()
        if not IsValid(proxy) then hook.Remove("Think", id) return end
        if not IsValid(ply)   then proxy:Remove() hook.Remove("Think", id) return end
        local bPos, bAng = ply:GetBonePosition(boneIdx)
        if bPos then
            proxy:SetPos(bPos)
            proxy:SetAngles(bAng + AURA_ANGLE_OFFSET)
        end
    end)

    return proxy
end

function SDF_CleanAura(ply)
    if IsValid(ply._SDF_AuraL)  then ply._SDF_AuraL:StopEmission()  ply._SDF_AuraL  = nil end
    if IsValid(ply._SDF_AuraR)  then ply._SDF_AuraR:StopEmission()  ply._SDF_AuraR  = nil end
    if IsValid(ply._SDF_ProxyL) then ply._SDF_ProxyL:Remove()        ply._SDF_ProxyL = nil end
    if IsValid(ply._SDF_ProxyR) then ply._SDF_ProxyR:Remove()        ply._SDF_ProxyR = nil end
end

function SDF_CreateAura(ply)
    SDF_CleanAura(ply)

    local lhBone = ply:LookupBone("ValveBiped.Bip01_L_Hand")
    local rhBone = ply:LookupBone("ValveBiped.Bip01_R_Hand")

    if lhBone then ply._SDF_ProxyL = MakeBoneProxy(ply, lhBone) end
    if rhBone then ply._SDF_ProxyR = MakeBoneProxy(ply, rhBone) end

    local lTarget = IsValid(ply._SDF_ProxyL) and ply._SDF_ProxyL or ply
    local rTarget = IsValid(ply._SDF_ProxyR) and ply._SDF_ProxyR or ply

    ply._SDF_AuraL = CreateParticleSystem(lTarget, "arkaia_aura_demon_2", PATTACH_ABSORIGIN_FOLLOW, 0)
    ply._SDF_AuraR = CreateParticleSystem(rTarget, "arkaia_aura_demon_2", PATTACH_ABSORIGIN_FOLLOW, 0)
end

-- Pour les autres joueurs qui voient l'aura de quelqu'un d'autre
net.Receive("ARK_ScellementDeFeu_Aura", function()
    local ply    = net.ReadEntity()
    local active = net.ReadBool()
    if not IsValid(ply) then return end

    if active then
        SDF_CreateAura(ply)
    else
        SDF_CleanAura(ply)
    end
end)

hook.Add("EntityRemoved", "SDF_AuraCleanup", function(ent)
    if not ent:IsPlayer() then return end
    SDF_CleanAura(ent)
end)


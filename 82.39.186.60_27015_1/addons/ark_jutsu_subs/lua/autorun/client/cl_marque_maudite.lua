-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_marque_maudite.lua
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

if SERVER then AddCSLuaFile() return end

local IsValid = IsValid
local LocalPlayer = LocalPlayer
local FrameTime = FrameTime
local Lerp = Lerp
local LocalToWorld = LocalToWorld
local render_GetBlend = render.GetBlend
local render_SetBlend = render.SetBlend

-- ── Gestion de la peau Spéciale (même système que Poing Hache Destructeur) ───

local SPECIAL_SKIN_PATH = "models/ark_characters/ark_skincolor/ark_skincolor_staff"
local SPECIAL_SKIN_VEC  = Vector(0.392, 0.357, 0.345)

net.Receive("Ark_MarqueCiel_Skin", function()
    local ply    = net.ReadEntity()
    local enable = net.ReadBool()
    if not IsValid(ply) then return end

    local cached = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]
    if enable then
        if cached then
            cached._marqueCielOrigSkin = cached.skin
            cached.skin = SPECIAL_SKIN_PATH
        end
        if ARK_ApplyBodySkinColor then ARK_ApplyBodySkinColor(ply, SPECIAL_SKIN_VEC) end
    else
        if cached and cached._marqueCielOrigSkin ~= nil then
            cached.skin = cached._marqueCielOrigSkin
            cached._marqueCielOrigSkin = nil
            if ARK_ApplyBodySkinColor and ARK_ToVector then
                ARK_ApplyBodySkinColor(ply, ARK_ToVector(cached.skin))
            end
        end
    end
end)

net.Receive("Ark_MarqueTerre_Skin", function()
    local ply    = net.ReadEntity()
    local enable = net.ReadBool()
    if not IsValid(ply) then return end

    local cached = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]
    if enable then
        if cached then
            cached._marqueTerreOrigSkin = cached.skin
            cached.skin = SPECIAL_SKIN_PATH
        end
        if ARK_ApplyBodySkinColor then ARK_ApplyBodySkinColor(ply, SPECIAL_SKIN_VEC) end
    else
        if cached and cached._marqueTerreOrigSkin ~= nil then
            cached.skin = cached._marqueTerreOrigSkin
            cached._marqueTerreOrigSkin = nil
            if ARK_ApplyBodySkinColor and ARK_ToVector then
                ARK_ApplyBodySkinColor(ply, ARK_ToVector(cached.skin))
            end
        end
    end
end)

net.Receive("Ark_EveilTerre_Skin", function()
    local ply    = net.ReadEntity()
    local enable = net.ReadBool()
    if not IsValid(ply) then return end

    local cached = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]
    if enable then
        if cached then
            cached._eveilTerreOrigSkin = cached.skin
            cached.skin = SPECIAL_SKIN_PATH
        end
        if ARK_ApplyBodySkinColor then ARK_ApplyBodySkinColor(ply, SPECIAL_SKIN_VEC) end
    else
        if cached and cached._eveilTerreOrigSkin ~= nil then
            cached.skin = cached._eveilTerreOrigSkin
            cached._eveilTerreOrigSkin = nil
            if ARK_ApplyBodySkinColor and ARK_ToVector then
                ARK_ApplyBodySkinColor(ply, ARK_ToVector(cached.skin))
            end
        end
    end
end)

local tModelOffset = {
    ["models/slayn/arkaia/arkaia_ailes01/arkaia_ailes01.mdl"] = {
        vec = Vector(0, 0, 0),
        ang = Angle(0, 0, 0),
        bBoneMerge = false,
        bTranslucent = true,
    },
    ["models/slayn/arkaia/arkaia_marque_maudite_terre/arkaia_marque_maudite_terre.mdl"] = {
        vec = Vector(-52, 10, 0),
        ang = Angle(0, -10, 0),
        bBoneMerge = false,
        bTranslucent = false,
    },
}

-- ── Cull distance ────────────────────────────────────────────────
-- 1732 u, la meme pour tous : jamais la convar ark_cosmetic_cull_dist (16/12/2026 : l'ULTRA la
-- met a 800, il perdait donc l'indicateur plus tot que les autres), ni ARK_CosmeticCulled, qui rend
-- aussi true quand ark_hide_cosmetics = 1 (mode ULTRA), ce qui effacerait les
-- ailes d'un joueur transforme. Or l'Eveil Ciel est un etat de combat (bonus
-- de degats et de vitesse) : les ailes sont l'indicateur visuel pour
-- l'adversaire, pas un chapeau. On ne coupe donc qu'a la distance, jamais au
-- drapeau. Au-dela, les deux ClientsideModel restent en SetNoDraw(true) sans
-- etre detruits : au retour en portee ils reapparaissent tels quels, iLerp
-- compris, donc pas de re-fondu.
local iCullSqr = 1732 * 1732

-- EyePos hoiste par frame et decompose en scalaires : zero alloc par porteur.
local FrameNumber = FrameNumber
local EyePos = EyePos
local iEyeFrame = -1
local fEyeX, fEyeY, fEyeZ = 0, 0, 0

local function MarqueCulled(ply)
    local iFrame = FrameNumber()
    if iFrame ~= iEyeFrame then
        iEyeFrame = iFrame
        local v = EyePos()
        fEyeX, fEyeY, fEyeZ = v.x, v.y, v.z
    end
    local vPos = ply:GetPos()
    local dx, dy, dz = vPos.x - fEyeX, vPos.y - fEyeY, vPos.z - fEyeZ
    return (dx * dx + dy * dy + dz * dz) > iCullSqr
end

-- ── Cache de l'os d'ancrage ──────────────────────────────────────
-- LookupBone(string) est un scan lineaire des chaines du squelette : interdit
-- par frame et par joueur rendu. L'id est memorise sur le joueur et invalide
-- quand son modele change. Anti-empoisonnement : pendant la fenetre de
-- chargement d'un modele client, GetModel() rend deja le nom final alors que
-- le squelette peut encore etre un placeholder ; on ne memorise l'id qu'apres
-- avoir verifie que GetBoneName(id) est bien Spine4. Un rate est memorise en
-- `false` et retente une fois par seconde, jamais chaque frame : un modele
-- sans Spine4 ne coute plus rien, et un placeholder n'empoisonne pas le cache.
local SPINE_BONE = "ValveBiped.Bip01_Spine4"
local SPINE_BONE_LOWER = string.lower(SPINE_BONE)
local CurTime = CurTime

local function GetSpineBone(ply)
    local sModel = ply:GetModel()
    local iBone = ply._ArkMMSpineBone
    if ply._ArkMMSpineModel == sModel then
        if iBone then return iBone end
        if ply._ArkMMSpineRetry > CurTime() then return nil end
    end

    iBone = ply:LookupBone(SPINE_BONE)
    if iBone then
        local sName = ply:GetBoneName(iBone)
        if sName and string.lower(sName) == SPINE_BONE_LOWER then
            ply._ArkMMSpineModel = sModel
            ply._ArkMMSpineBone  = iBone
            return iBone
        end
        -- squelette pas encore le bon : on ne memorise rien, on reessaie
        -- la frame suivante (fenetre de quelques frames seulement).
        return nil
    end

    ply._ArkMMSpineModel = sModel
    ply._ArkMMSpineBone  = false
    ply._ArkMMSpineRetry = CurTime() + 1
    return nil
end

-- ── Matrice de fondu ─────────────────────────────────────────────
-- EnableMatrix peut REFERENCER la matrice : une Matrix par entite, reutilisee
-- (Identity() avant Scale() car Scale multiplie), posee seulement quand le
-- lerp change. Snap a 1 au-dela de 0,99 : une fois le fondu fini, ce bloc ne
-- coute plus rien a vie. La scratch Vector est mutee en place, jamais
-- allouee par frame.
local SCALE_VEC = Vector(1, 1, 1)

local function ApplyLerpMatrix(ent)
    local iLerp = ent.iLerp
    if iLerp > 0.99 then
        iLerp = 1
        ent.iLerp = 1
    end
    if iLerp == ent._appliedLerp then return end
    ent._mtx = ent._mtx or Matrix()
    ent._mtx:Identity()
    SCALE_VEC:SetUnpacked(iLerp, iLerp, iLerp)
    ent._mtx:Scale(SCALE_VEC)
    ent:EnableMatrix("RenderMultiply", ent._mtx)
    ent._appliedLerp = iLerp
end

hook.Add("PostPlayerDraw", "Ark_MarqueMaudite_PostPlayerDraw", function(ply)
    if not IsValid(ply) then return end

    local bCiel  = ply:GetNWBool("Ark_EveilCielActive",  false)
    local bTerre = ply:GetNWBool("Ark_MarqueTerreActive", false)

    if not bCiel then
        if IsValid(ply._ArkEveilCielWings) then
            ply._ArkEveilCielWings:Remove()
            ply._ArkEveilCielWings = nil
        end
    end
    if not bTerre then
        if IsValid(ply._ArkMarqueTerreModel) then
            ply._ArkMarqueTerreModel:Remove()
            ply._ArkMarqueTerreModel = nil
        end
    end
    if not bCiel and not bTerre then return end

    -- Trop loin pour qu'ailes ou marque fassent plus que quelques pixels :
    -- on ne paie ni les os, ni le DrawModel. Les modeles restent en place.
    if MarqueCulled(ply) then return end

    local iBoneId = GetSpineBone(ply)
    if not iBoneId then return end
    local oMatrix = ply:GetBoneMatrix(iBoneId)
    if not oMatrix then return end

    -- Extraits une seule fois : partages par les deux modeles quand les deux
    -- techniques sont actives en meme temps.
    local vBonePos = oMatrix:GetTranslation()
    local aBoneAng = oMatrix:GetAngles()

    local ft = FrameTime()

    if bCiel then
        local sModel = ply:GetNWString("Ark_EveilCielModel", "")
        local cfg = sModel ~= "" and tModelOffset[sModel]
        if cfg then
            local wings = ply._ArkEveilCielWings
            if not IsValid(wings) then
                wings = ClientsideModel(sModel)
                if IsValid(wings) then
                    wings:SetNoDraw(true)
                    wings.iLerp = 0
                    ply._ArkEveilCielWings = wings
                    wings._mtx = Matrix()
                    wings:EnableMatrix("RenderMultiply", wings._mtx)
                end
            elseif sModel ~= wings:GetModel() then
                wings:SetModel(sModel)
                wings.iLerp = 0
            end
            if IsValid(wings) then
                if not ARK_LissageCetteImage or ARK_LissageCetteImage(wings, "ailes") then wings.iLerp = Lerp(ft * 5, wings.iLerp or 0, 1) end  -- une fois par image
                local pos, ang = LocalToWorld(cfg.vec, cfg.ang, vBonePos, aBoneAng)
                ang:RotateAroundAxis(ang:Forward(), 90)
                ang:RotateAroundAxis(ang:Right(), -90)
                if not cfg.bBoneMerge then
                    wings:SetPos(pos)
                    wings:SetAngles(ang)
                end
                if cfg.bTranslucent and ply == LocalPlayer() then
                    local oldBlend = render_GetBlend()
                    render_SetBlend(0.25)
                    wings:DrawModel()
                    render_SetBlend(oldBlend)
                else
                    wings:DrawModel()
                end
                -- Pas de SetupBones ici : DrawModel vient de poser les os.
                wings:FrameAdvance()
                -- Meme ordre qu'avant (matrice posee apres le dessin, lue a
                -- la frame suivante) : le fondu reste identique a l'image pres.
                ApplyLerpMatrix(wings)
            end
        end
    end

    if bTerre then
        local sModel = "models/slayn/arkaia/arkaia_marque_maudite_terre/arkaia_marque_maudite_terre.mdl"
        local cfg = tModelOffset[sModel]
        if cfg then
            local mdl = ply._ArkMarqueTerreModel
            if not IsValid(mdl) then
                mdl = ClientsideModel(sModel)
                if IsValid(mdl) then
                    mdl:SetNoDraw(true)
                    mdl.iLerp = 0
                    ply._ArkMarqueTerreModel = mdl
                    mdl._mtx = Matrix()
                    mdl:EnableMatrix("RenderMultiply", mdl._mtx)
                end
            end
            if IsValid(mdl) then
                if not ARK_LissageCetteImage or ARK_LissageCetteImage(mdl, "marque") then mdl.iLerp = Lerp(ft * 5, mdl.iLerp or 0, 1) end  -- une fois par image
                local pos, ang = LocalToWorld(cfg.vec, cfg.ang, vBonePos, aBoneAng)
                ang:RotateAroundAxis(ang:Forward(), 90)
                ang:RotateAroundAxis(ang:Right(), -90)
                mdl:SetPos(pos)
                mdl:SetAngles(ang)
                mdl:DrawModel()
                mdl:FrameAdvance()
                ApplyLerpMatrix(mdl)
            end
        end
    end
end)

hook.Add("EntityRemoved", "Ark_MarqueMaudite_Cleanup", function(ent)
    if not ent:IsPlayer() then return end

    if IsValid(ent._ArkEveilCielWings) then
        ent._ArkEveilCielWings:Remove()
        ent._ArkEveilCielWings = nil
    end

    if IsValid(ent._ArkMarqueTerreModel) then
        ent._ArkMarqueTerreModel:Remove()
        ent._ArkMarqueTerreModel = nil
    end

end)

print("[ARK SUBJUTSU] Marque Maudite client-side rendering loaded")


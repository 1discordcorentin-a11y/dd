-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_fakeplayermodel.lua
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

local SIT_SEQUENCES = {
    "arkaia_lobby_etc_emotion_sitting_pattern_01_loop",
    "arkaia_sit_aura",
    "sit_rollercoaster",
    "idle_all_01",
}

-- Le faux corps repeignait ses sous-materiaux a la main : il ratait donc tout
-- ce qui est arrive depuis dans la porte unique (les cicatrices, l'iris regle,
-- les pupilles speciales du proprietaire). On passe par elle.
local function ApplyHeadVisuals(head, body, cached, ownerEnt)
    if not IsValid(head) or not cached then return end

    ARK_HabillerTete(head, body, {
        subMats  = cached.subMats,
        skin     = cached.skin,
        -- Copie obligatoire : ARK_DrawFakePlayer invalide son index de flexes en
        -- comparant l'IDENTITE de la table. Partager la table du cache figerait
        -- cet index sur la toute premiere pose.
        flexes   = cached.flexes and table.Copy(cached.flexes) or nil,
        hairBG   = cached.hairBG,
        bodySkin = cached.bodySkin,
        owner    = ownerEnt,
    })

    -- Hors porte unique : la tete est bonemergee sur un corps clientside qu'on
    -- dessine nous-memes, son squelette doit etre pose des maintenant.
    head:InvalidateBoneCache()
    head:SetupBones()
end

-- CE QUI CACHE LE VISAGE SUIT LE CORPS DE REMPLACEMENT (16/12/2026, Slayn : « les masques [...] il faut laisser au
-- visage, parce que sinon ca devoile l'identite »). Cadavre, joueur porte, monture, clone : le vrai joueur n'est plus
-- dessine, son PostPlayerDraw non plus, et le faux corps n'avait que la tete nue.
--
-- Masque, chapeau et accessoires de visage sont rejoues par LEUR PROPRE code, les os du joueur se lisant sur le faux
-- corps le temps de l'appel (meme modele, donc memes index ; meme principe que ark_toshi/cl_ark_toshi_equipement.lua).
-- ARK_SUR_REMPLACANT, pose pendant le rejeu, leur dit de ne pas s'arreter a « mort » ni a « NoDraw ».
-- Rien de porte au visage (presque tout le monde) : deux lectures de table et on sort.
local DESSINS_VISAGE = { "ArkInventory_DrawMask", "ArkInventory_DrawHat", "ArkAccessories:PlayerDrawAccessories" }
local META = FindMetaTable("Entity")
local porteur, remplacant
local vraiGBM, vraiGBP, vraiSB
local function LireMatrice(e, i) if e == porteur then e = remplacant end return vraiGBM(e, i) end
local function LirePosition(e, i) if e == porteur then e = remplacant end return vraiGBP(e, i) end
local function PoserOs(e, ...) if e == porteur then return end return vraiSB(e, ...) end
local function JamaisVu() return false end
local tSignales = {}

local function CouvreSonVisage(ply)
    if ply:GetNWString("ArkMaskModel", "") ~= "" or ply:GetNWString("ArkHatModel", "") ~= "" then return true end
    return ArkAccessories ~= nil and ArkAccessories.PorteUnGarde ~= nil and ArkAccessories.PorteUnGarde(ply)
end

function ARK_DessinerVisageCouvert(fp)
    if porteur or not fp or not IsValid(fp.body) then return end
    local ply = fp.owner
    if not IsValid(ply) or not ply:IsPlayer() or ply:GetModel() ~= fp.body:GetModel() then return end
    if not CouvreSonVisage(ply) or ply:GetNWBool("ARK_InStaffMode", false) then return end

    -- Le repartiteur du dessin (cl_ark_dessin_joueur.lua) sort ces dessins de la table des hooks : il les tient dans repris.
    local tHooks, tRepris = hook.GetTable().PostPlayerDraw or {}, ARK_DESSIN and ARK_DESSIN.repris or {}
    local vu, cacheOs = ARK_UneFoisParVue, ply._ArkAccBoneCache
    porteur, remplacant = ply, fp.body
    vraiGBM, vraiGBP, vraiSB = META.GetBoneMatrix, META.GetBonePosition, META.SetupBones
    META.GetBoneMatrix, META.GetBonePosition, META.SetupBones = LireMatrice, LirePosition, PoserOs
    if vu then ARK_UneFoisParVue = JamaisVu end   -- le faux corps n'est pas un second passage du joueur
    ARK_SUR_REMPLACANT = fp.body
    ply._ArkAccBoneCache = fp._cacheOs             -- os memorises par image : ceux du faux corps, a part
    for i = 1, #DESSINS_VISAGE do
        local sNom = DESSINS_VISAGE[i]
        local f = tRepris[sNom] or tHooks[sNom]
        if f then
            local ok, err = pcall(f, ply)
            if not ok and not tSignales[sNom] then
                tSignales[sNom] = true
                ErrorNoHalt("[ARK] " .. sNom .. " sur un corps de remplacement : " .. tostring(err) .. "\n")
            end
        end
    end
    fp._cacheOs, ply._ArkAccBoneCache = ply._ArkAccBoneCache, cacheOs
    ARK_SUR_REMPLACANT = nil
    if vu then ARK_UneFoisParVue = vu end
    META.GetBoneMatrix, META.GetBonePosition, META.SetupBones = vraiGBM, vraiGBP, vraiSB
    porteur, remplacant = nil, nil
end

function ARK_CreateFakePlayer(plyTarget)
    if not IsValid(plyTarget) then return nil end

    -- Sa derniere tenue attend peut-etre son retour (cl_characters_ui.lua) : le double se fait avec elle, pas avec l'ancienne.
    if ARK_PoserTenueEnAttente then ARK_PoserTenueEnAttente(plyTarget) end
    local bodyModel = plyTarget:GetModel()
    if not bodyModel or bodyModel == "" then return nil end

    local cached = _G.ArkPlayerModels and _G.ArkPlayerModels[plyTarget:EntIndex()]

    local body = ClientsideModel(bodyModel)
    if not IsValid(body) then return nil end

    body:SetNoDraw(true)

    if cached and cached.bodySkin then
        body:SetSkin(cached.bodySkin)
    else
        body:SetSkin(plyTarget:GetSkin())
    end

    if cached and cached.skin and ARK_ToVector then
        local colBody = ARK_ToVector(cached.skin) or Vector(1, 1, 1)
        if ARK_ResolveEffectiveSkin then colBody = ARK_ResolveEffectiveSkin(plyTarget, colBody) end
        ARK_ApplyBodySkinColor(body, colBody)
    end

    local scale = cached and cached.scale or plyTarget:GetModelScale() or 1
    if scale and scale ~= 1 then
        body:SetModelScale(scale, 0)
    end

    local head = nil
    local headModel = cached and cached.head or nil
    if headModel and headModel ~= "" then
        head = ClientsideModel(headModel, RENDERGROUP_OPAQUE)
        if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
        if IsValid(head) then
            head:SetNoDraw(true)
            head:SetParent(body)
            head:AddEffects(EF_BONEMERGE)
            -- Tete du MONDE, bien que montee sur un corps client : les marques
            -- du visage la classent a la distance, pas comme un portrait
            -- (voir Eloignement dans cl_creator_marques.lua).
            head._ArkMqMonde = true

            ApplyHeadVisuals(head, body, cached, plyTarget)
        else
            head = nil
        end
    end

    if cached and cached.hairBG then
        -- Au-dela de la 184e coiffure, la valeur est un index GLOBAL et pas un
        -- bodygroup : SetBodygroup l'ignore en silence et le corps garderait la
        -- coupe 0 pendant que la tete est au crane nu. Meme repli qu'ailleurs.
        local bgCorps = ARK_BodygroupCraneNu(cached.hairBG)
        for i = 0, body:GetNumBodyGroups() - 1 do
            local bgName = body:GetBodygroupName(i)
            if bgName and bgName:lower():find("headgear") then
                body:SetBodygroup(i, bgCorps)
                break
            end
        end
    end

    return {
        body = body,
        head = head,
        owner = plyTarget,
        ownerIndex = plyTarget:EntIndex(),
        modelName = bodyModel,
    }
end

function ARK_ApplyFakePlayerVisuals(fp)
    if not fp or not IsValid(fp.body) then return end

    local cached = _G.ArkPlayerModels and _G.ArkPlayerModels[fp.ownerIndex]
    if not cached then return end

    local owner = Entity(fp.ownerIndex)

    if cached.bodySkin then
        fp.body:SetSkin(cached.bodySkin)
    end
    if cached.skin and ARK_ToVector then
        local colBody = ARK_ToVector(cached.skin) or Vector(1, 1, 1)
        if ARK_ResolveEffectiveSkin then colBody = ARK_ResolveEffectiveSkin(owner, colBody) end
        ARK_ApplyBodySkinColor(fp.body, colBody)
    end
    if cached.scale then
        fp.body:SetModelScale(cached.scale, 0)
    end

    if IsValid(fp.head) then
        ApplyHeadVisuals(fp.head, fp.body, cached, owner)
    end
end

function ARK_DrawFakePlayer(fp, pos, angles, sequenceName)
    if not fp or not IsValid(fp.body) then return end
    if ARK_PoserTenueEnAttente then ARK_PoserTenueEnAttente(fp.owner) end   -- tenue changee pendant qu'il est double

    fp.body:SetPos(pos)
    fp.body:SetAngles(angles)

    -- cache des lookups de sequence, keye par nom (false = introuvable)
    fp._seqCache = fp._seqCache or {}
    local key = sequenceName or "__auto"
    local seq = fp._seqCache[key]
    if seq == nil then
        if sequenceName == "auto_sit" or sequenceName == nil then
            for _, name in ipairs(SIT_SEQUENCES) do
                local s = fp.body:LookupSequence(name)
                if s and s >= 0 then seq = s break end
            end
        else
            seq = fp.body:LookupSequence(sequenceName)
        end
        fp._seqCache[key] = seq or false
    end

    if seq and seq >= 0 and fp.body:GetSequence() ~= seq then
        fp.body:ResetSequence(seq)
    end

    fp.body:FrameAdvance()
    if ARK_ApplyOutfitShape then ARK_ApplyOutfitShape(fp.body, Entity(fp.ownerIndex or -1)) end
    fp.body:DrawModel()

    if IsValid(fp.head) then
        fp.head:SetupBones()

        if fp.head.ARK_Flexes then
            -- table index->poids construite UNE fois (zero GetFlexName/frame)
            local idx = fp.head.ARK_FlexIdx
            if not idx or idx.src ~= fp.head.ARK_Flexes then
                idx = { src = fp.head.ARK_Flexes, n = fp.head:GetFlexNum() - 1 }
                for i = 0, idx.n do
                    idx[i] = fp.head.ARK_Flexes[fp.head:GetFlexName(i)] or 0
                end
                fp.head.ARK_FlexIdx = idx
            end
            for i = 0, idx.n do
                fp.head:SetFlexWeight(i, idx[i])
            end
        end

        fp.head:DrawModel()
        if ARK_DessinerCheveux then ARK_DessinerCheveux(fp.head) end
        ARK_DessinerVisageCouvert(fp)
    end
end

function ARK_RemoveFakePlayer(fp)
    if not fp then return end
    if IsValid(fp.head) then fp.head:Remove() end
    if IsValid(fp.body) then fp.body:Remove() end
    fp.head = nil
    fp.body = nil
end

function ARK_IsFakePlayerValid(fp)
    return fp ~= nil and IsValid(fp.body)
end


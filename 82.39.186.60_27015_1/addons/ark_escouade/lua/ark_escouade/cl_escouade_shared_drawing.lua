-- oink.industries
-- lua source: addons/ark_escouade/lua/ark_escouade/cl_escouade_shared_drawing.lua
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

if not _G.ArkPlayerModels then _G.ArkPlayerModels = {} end

local PreviewCache = {}

-- Tout l'habillage part vers la porte commune : ce bloc repeignait ses
-- sous-materiaux dans son coin, il ignorait donc les cicatrices et l'iris
-- regle, et il posait la plaque de bandeau sur la bande de tissu (6 au lieu
-- de 7). Une seule fonction sait habiller une tete, l'apercu ne decide plus.
local function ApplyVisuals(bodyEnt, headEnt, data, owner)
    if not IsValid(headEnt) or not data then return end

    -- LES MARQUES DU VISAGE N'ENTRENT PAS DANS CETTE VIGNETTE.
    --
    -- Une tete marquee reclame une des cibles de rendu d'ARK_MARQUES (six a la
    -- finesse par defaut). Celle-ci est montee sur un corps client, pas sur un
    -- joueur : elle passe donc pour une tete d'INTERFACE, prioritaire sur tout
    -- le monde et jamais delogee. Or elle n'est dessinee qu'une fois, dans la
    -- vignette, avant meme que la cuisson ait tourne (la cuisson attend le
    -- Think suivant, la vignette non) : elle ne montrait jamais le tatouage.
    -- Et elle vit jusqu'a la deconnexion du joueur montre, escouade quittee ou
    -- pas. Quatre membres marques, ou le menu ouvert au milieu du village, et
    -- les places partaient toutes a des vignettes : plus personne n'avait de
    -- tatouage dans le monde, les coequipiers compris.
    --
    -- Copie superficielle, jamais la table du cache global : les autres
    -- lecteurs d'ArkPlayerModels gardent les marques.
    local subMats = data.subMats
    -- Celles du corps non plus : la vignette se dessine une seule fois, avant que leur maillage soit pret.
    if istable(subMats) and ((subMats.marques or "") ~= "" or (subMats.marques_corps or "") ~= "") then
        local copie = {}
        for k, v in pairs(subMats) do copie[k] = v end
        copie.marques, copie.marques_corps = nil, nil
        subMats = copie
    end

    -- Table recopiee plutot que `data` tel quel : c'est l'entree du cache
    -- global ArkPlayerModels, on n'y ecrit pas un `owner` que les autres
    -- lecteurs n'attendent pas.
    ARK_HabillerTete(headEnt, bodyEnt, {
        subMats  = subMats,
        skin     = data.skin,
        flexes   = data.flexes,
        hairBG   = tonumber(data.hairBG) or 0,
        bodySkin = data.bodySkin,
        owner    = owner,
    })
end

-- Signature legere des visuels : si elle change (skin, sub-mats, flexes,
-- bodygroup), on re-rend la texture. Sinon la texture cachee reste valide.
local function VisualSig(data)
    if not data then return "" end
    local sm = data.subMats or {}
    local eyes = sm.eyes
    if istable(eyes) then eyes = tostring(eyes[1]) .. "|" .. tostring(eyes[2]) end
    return table.concat({
        tostring(data.body), tostring(data.head), tostring(data.hairBG),
        tostring(data.skin), tostring(sm.hair), tostring(eyes), tostring(sm.bandeau),
    }, "~")
end

-- Budget de reconstructions par image. A l'ouverture du menu escouade au
-- milieu d'une foule, jusqu'a 16 lignes visibles peuvent demander leur apercu
-- dans la MEME image : 16 x (2 ClientsideModel + 2 materiaux neufs + un rendu
-- RT), soit un a-coup d'une image. On etale : au-dela de BUILDS_PAR_IMAGE, la
-- ligne garde son fond et sa tete arrive a l'image suivante (invisible a
-- l'oeil). Ne compte que les reconstructions reellement faites : le HUD
-- escouade repasse ici chaque image pour des entrees deja en cache, il ne
-- doit pas consommer le budget. Remis a zero sur FrameNumber() et pas sur
-- CurTime(), qui ne bouge pas entre deux hooks de la meme image. Le rendu RT
-- n'a pas son propre compteur : une reconstruction en implique un dans la
-- meme image, et un rendu seul (changement de signature) est rare.
-- 19/12 : le HUD d'escouade repasse ici a chaque image pour chaque membre. La signature (7 tostring, une table,
-- une concatenation) n'est refaite que si une des valeurs qui la composent a change depuis la derniere fois. Une
-- valeur table ou userdata (tostring peut lire son contenu) fait toujours refaire la signature, comme avant.
local SIG_VIDE = {}
local function SigSimple(v)
    local t = type(v)
    return t ~= "table" and t ~= "userdata"
end

local BUILDS_PAR_IMAGE = 3
local buildsThisFrame = 0
local buildsFrame = -1

local function EnsurePreviewForPlayer(ply)
    if not IsValid(ply) then return nil end
    local data = _G.ArkPlayerModels[ply:EntIndex()]
    if not data or data.body == "" or data.head == "" then return nil end

    local entry = PreviewCache[ply]
    local needRebuild = (not entry)
        or (not IsValid(entry.body)) or (not IsValid(entry.head))
        or (entry.bodyModel ~= data.body) or (entry.headModel ~= data.head)

    if needRebuild then
        local frame = FrameNumber()
        if frame ~= buildsFrame then
            buildsFrame = frame
            buildsThisFrame = 0
        end
        if buildsThisFrame >= BUILDS_PAR_IMAGE then
            -- Budget epuise : on repasse a l'image suivante. Si un apercu
            -- perime (changement de modele) existe encore, on le montre
            -- plutot qu'un trou d'une image.
            if entry and entry.mat and IsValid(entry.body) and IsValid(entry.head) then
                return entry
            end
            return nil
        end
        buildsThisFrame = buildsThisFrame + 1

        if entry then
            if IsValid(entry.body) then entry.body:Remove() end
            if IsValid(entry.head) then entry.head:Remove() end
        end

        local body = ClientsideModel(data.body, RENDERGROUP_OPAQUE)
        if not IsValid(body) then return nil end
        body:SetNoDraw(true)
        body:ResetSequence("idle_all_01")

        local head = ClientsideModel(data.head, RENDERGROUP_OPAQUE)
        if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
        if not IsValid(head) then body:Remove() return nil end
        head:SetNoDraw(true)
        head:SetParent(body)
        head:AddEffects(EF_BONEMERGE)

        -- La coiffure part avec le reste : ARK_HabillerTete pose le meme
        -- bodygroup « headgear » sur le corps et sur la tete.
        ApplyVisuals(body, head, data, ply)

        entry = {
            body = body,
            head = head,
            bodyModel = data.body,
            headModel = data.head,
            rtDirty = true,       -- forcer un rendu vers la texture
            sig = VisualSig(data),
        }
        PreviewCache[ply] = entry
    else
        -- Modele inchange : on ne re-applique / re-rend QUE si les visuels
        -- ont bouge (skin, flexes, bandeau...). Sinon la texture reste valide.
        local sm = data.subMats or SIG_VIDE
        local eyes = sm.eyes
        local eyesT = istable(eyes)
        local e1, e2 = eyes, nil
        if eyesT then e1, e2 = eyes[1], eyes[2] end
        if not (entry.vOk and entry.vHairBG == data.hairBG and entry.vSkin == data.skin and entry.vHair == sm.hair
            and entry.vEyesT == eyesT and entry.vE1 == e1 and entry.vE2 == e2 and entry.vBandeau == sm.bandeau) then
            entry.vOk = SigSimple(data.hairBG) and SigSimple(data.skin) and SigSimple(sm.hair)
                and SigSimple(e1) and SigSimple(e2) and SigSimple(sm.bandeau)
            entry.vHairBG, entry.vSkin, entry.vHair, entry.vEyesT, entry.vE1, entry.vE2, entry.vBandeau =
                data.hairBG, data.skin, sm.hair, eyesT, e1, e2, sm.bandeau
            local sig = VisualSig(data)
            if sig ~= entry.sig then
                ApplyVisuals(entry.body, entry.head, data, ply)
                entry.sig = sig
                entry.rtDirty = true
            end
        end
    end

    return entry
end

-- ── Render-To-Texture : on rend le modele UNE fois dans une texture par
-- joueur, reutilisee tant que les visuels ne changent pas. Evite le
-- cam.Start3D + 2 DrawModel + FrameAdvance PAR FRAME (le vrai tueur de FPS
-- du scoreboard/HUD escouade).
local RT_SIZE = 128

local function EnsureRT(entry, ply)
    if entry.rt and entry.mat then return true end
    local key = "ArkSquadPrev_" .. ply:EntIndex()
    entry.rt = GetRenderTarget(key, RT_SIZE, RT_SIZE)
    if not entry.rt then return false end
    entry.mat = CreateMaterial(key .. "_mat", "UnlitGeneric", {
        -- Ni $translucent ni $vertexalpha : une cible de rendu posee avec ces deux parametres ressort environ 4 fois
        -- trop sombre (tetes presque noires, vu au banc et sur le stream du convoi le 19/12/2026). Le fond hors du
        -- visage est de toute facon masque par le rond (stencil) puis par le disque noir de l'anneau.
        ["$basetexture"] = entry.rt:GetName(),
        ["$vertexcolor"] = "1",
    })
    return entry.mat ~= nil
end

local function RenderEntryToRT(entry, ply)
    if not EnsureRT(entry, ply) then return false end
    local body, head = entry.body, entry.head
    if not (IsValid(body) and IsValid(head)) then return false end

    -- Pose idle figee (snapshot) : un FrameAdvance pour settler, pas d'anim continue.
    body:FrameAdvance(0)

    local lookAt = Vector(0, 0, 65)
    local bone = body:LookupBone("ValveBiped.Bip01_Head1")
    if bone then
        local pos = body:GetBonePosition(bone)
        if pos then lookAt = pos end
    end
    local camPos = lookAt + Vector(16, 0, 2)
    local viewAng = (lookAt - camPos):Angle()

    -- Le HUD figma appelle DrawHeadPreview sous son propre masque rond (ArkHUD.StencilCircle : stencil actif, test
    -- EQUAL 1). Dans la cible, render.Clear remet le stencil a 0 : sous ce test aucun pixel du modele ne passait, la
    -- texture restait vide et, marquee a jour, le portrait d'escouade restait vide jusqu'au prochain changement de
    -- visuel (06/12/2026). Le rendu dans la cible se fait donc sans stencil ; DrawHeadPreview repose tout son
    -- masque juste apres, comme avant.
    render.SetStencilEnable(false)

    render.PushRenderTarget(entry.rt)
        render.Clear(0, 0, 0, 0, true, true)
        cam.Start3D(camPos, viewAng, 90, 0, 0, RT_SIZE, RT_SIZE, 5, 4096)
            render.SuppressEngineLighting(true)
            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)
            render.SetAmbientLight(0.3, 0.3, 0.3)
            render.SetModelLighting(BOX_TOP, 1, 1, 1)
            render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
            render.SetModelLighting(BOX_RIGHT, 0.4, 0.4, 0.4)
            render.SetModelLighting(BOX_LEFT, 0.4, 0.4, 0.4)
            render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
            render.SetModelLighting(BOX_BACK, 0.2, 0.2, 0.2)
            body:DrawModel()
            head:DrawModel()
            if ARK_DessinerCheveux then ARK_DessinerCheveux(head) end
            render.SuppressEngineLighting(false)
        cam.End3D()
    render.PopRenderTarget()

    entry.rtDirty = false
    return true
end

local CircleCache = {}
local function GetCirclePoly(size)
    local key = math.floor(size)
    if CircleCache[key] then return CircleCache[key] end

    local cir = {}
    for i = 0, 64 do
        local a = math.rad(i / 64 * -360)
        table.insert(cir, { x = math.sin(a) * size * 0.5, y = math.cos(a) * size * 0.5 })
    end

    CircleCache[key] = cir
    return cir
end

-- Buffer de poly reutilise : GetCirclePoly rend toujours 65 points, on mute
-- les memes 65 tables in-place (zero alloc par membre par frame)
local transformedPoly = {}
for i = 1, 65 do transformedPoly[i] = { x = 0, y = 0 } end

function DrawHeadPreview(x, y, size, ply)
    local entry = EnsurePreviewForPlayer(ply)
    if not entry then return end

    -- Rendu 3D UNIQUEMENT si la texture est perimee (1er affichage ou visuel
    -- change). Le reste du temps : zero cam.Start3D, zero DrawModel.
    if entry.rtDirty or not entry.mat then
        if not RenderEntryToRT(entry, ply) then return end
    end
    if not entry.mat then return end

    -- Masque circulaire (stencil) + dessin de la texture cachee (2D, cheap).
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)

    surface.SetDrawColor(0, 0, 0, 1)
    draw.NoTexture()
    local poly = GetCirclePoly(size)
    for i = 1, #poly do
        local src = poly[i]
        local dst = transformedPoly[i]
        dst.x = x + src.x
        dst.y = y + src.y
    end
    surface.DrawPoly(transformedPoly)

    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)

    surface.SetMaterial(entry.mat)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(x - size / 2, y - size / 2, size, size)

    render.SetStencilEnable(false)
end

hook.Add("EntityRemoved", "ARK_SquadPreviewCleanup", function(ent)
    local entry = PreviewCache[ent]
    if entry then
        if IsValid(entry.body) then entry.body:Remove() end
        if IsValid(entry.head) then entry.head:Remove() end
        PreviewCache[ent] = nil
    end
end)


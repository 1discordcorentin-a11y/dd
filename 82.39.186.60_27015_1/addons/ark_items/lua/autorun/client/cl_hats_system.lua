-- oink.industries
-- lua source: addons/ark_items/lua/autorun/client/cl_hats_system.lua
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

if not CLIENT then return end

include("ark_items/sh_items.lua")

-- Un reload doit retrouver les modeles existants, pas perdre leurs poignées.
Ark_Hats_CL = Ark_Hats_CL or {}
Ark_Hats_CL.hats = Ark_Hats_CL.hats or {}
Ark_Hats_CL.backHats = Ark_Hats_CL.backHats or {}
Ark_Hats_CL.backpacks = Ark_Hats_CL.backpacks or {}
local playerHats = Ark_Hats_CL.hats
local playerBackHats = Ark_Hats_CL.backHats
local playerBackpacks = Ark_Hats_CL.backpacks

local ZERO_POS, ZERO_ANG = Vector(), Angle()
local BACKPACK_POS, BACKPACK_ANG = Vector(-8, 0, 0), Angle(0, 90, 0)

local function CleanPlayerHats(ply)
    if IsValid(playerHats[ply]) then
        playerHats[ply]:Remove()
    end
    playerHats[ply] = nil

    if IsValid(playerBackHats[ply]) then
        playerBackHats[ply]:Remove()
    end
    playerBackHats[ply] = nil

    if IsValid(playerBackpacks[ply]) then
        playerBackpacks[ply]:Remove()
    end
    playerBackpacks[ply] = nil
end

-- L'entite peut deja etre invalide : sa cle suffit pour retrouver les objets.
-- Un simple passage hors PVS ne retire pas l'entite et ne purge donc rien.
hook.Add("EntityRemoved", "ArkInventory_CleanPlayerHat", CleanPlayerHats)
hook.Remove("PlayerDisconnected", "ArkInventory_CleanPlayerHat")

-- Cache d'index de bone par joueur (invalidé au changement de modèle) : évite
-- LookupBone(string) par slot (chapeau/dos/sac) par joueur rendu par frame.
--
-- UN OS INTROUVABLE SE RETENTE, IL NE SE GRAVE PAS. Le premier LookupBone
-- tombe souvent avant que le modele du joueur soit charge chez CE client : il
-- rend nil, et le nil etait memorise jusqu'au prochain changement de modele —
-- c'est-a-dire jusqu'a ce que le joueur change de tenue. Entre-temps, ce
-- client ne dessinait pas le sac, ou pire : il l'accrochait au REPLI.
--
-- LE REPLI N'EST PLUS IMMEDIAT. `Spine2` absent une frame trop tot faisait
-- prendre `Spine`, et cet index de repli etait grave sous la cle du premier.
-- Le decalage du sac est calibre pour Spine2 (-47 unites) : parti de Spine, il
-- envoie l'objet aux pieds du porteur, pour ce client-la seulement — le
-- porteur, lui, le voit dans son dos. On ne prend le repli qu'apres deux
-- secondes d'absence continue du premier os, quand le modele a eu le temps
-- d'arriver et que l'os manque pour de vrai.
--
-- Meme remede que Ark_GetBoneIndex dans ark_accessories (cl_accessories.lua),
-- qui l'avait recu le 8 septembre ; ces deux renderers-ci ne l'avaient pas.
local function ArkHatBone(ply, primary, fallback, knownModel)
    local model = knownModel or ply:GetModel()
    local c = ply._ArkHatBoneCache
    if not c or c._model ~= model then
        c = { _model = model, _retry = {}, _depuis = {} }
        ply._ArkHatBoneCache = c
    end
    local key = fallback and (primary .. "|" .. fallback) or primary
    local idx = c[key]
    if idx == false and RealTime() >= (c._retry[key] or 0) then idx = nil end
    if idx == nil then
        idx = ply:LookupBone(primary)
        if idx == nil and fallback then
            local depuis = c._depuis[key] or RealTime()
            c._depuis[key] = depuis
            if RealTime() - depuis >= 2 then idx = ply:LookupBone(fallback) end
        end
        if idx == nil then
            c[key] = false
            c._retry[key] = RealTime() + 0.25
            return nil
        end
        c[key] = idx
        c._depuis[key] = nil
    end
    if idx == false then return nil end
    return idx
end

-- ── Objets portes au dos : le reglage de l'editeur fait autorite ──
--
-- Un sac, une cape (Hokage, Mizukage), une jarre, une marionnette ou le chapeau
-- range dans le dos se reglent au gizmo comme un accessoire, mais c'est CE
-- fichier qui les dessine, et il ne lisait que la config de l'objet. Le gizmo
-- deplacait donc un fantome pendant que la vraie cape restait figee, et
-- « Sauvegarder » ecrivait un reglage que personne ne relisait, ni le porteur
-- ni les autres. Les chapeaux avaient recu ce branchement le 16 septembre, pas
-- les deux blocs du dos.
--
-- Ordre : edition en cours (porteur seulement) > perso > global > config.
-- Jamais tMaskOffsets : ses entrees de capes et de jarres decrivent un autre
-- placement, y retomber deplacerait l'objet chez tout le monde. Seuls les
-- reglages marques `dos` sont lus (GetEffective(..., true)) : ceux enregistres
-- avant, a l'aveugle sur le fantome, ne font sauter aucune cape.
--
-- Composition brute, comme la config : position sans rapport de taille du
-- corps, taille posee sur l'objet. L'editeur compose exactement de meme.
local OS_DOS, OS_DOS_REPLI = "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine"
local tEditPos, tEditAng, tTaille = Vector(), Angle(), Vector()

-- Taille d'un objet de dos. Uniforme : SetModelScale, exactement comme avant
-- (un objet sans reglage garde son rendu au pixel pres). Differente par axe :
-- taille 1 et matrice de rendu. Chaque appel moteur n'a lieu que si la valeur
-- change : SetModelScale recalcule les bornes et invalide le cache d'os.
local function PoserTaille(ent, sx, sy, sz)
    local uniforme = sx == sy and sy == sz
    local k = uniforme and sx or 1
    if ent._ArkHatScale ~= k then
        ent:SetModelScale(k, 0)
        ent._ArkHatScale = k
    end
    if uniforme then
        if ent._ArkScaleX then
            ent:DisableMatrix("RenderMultiply")
            ent._ArkScaleX, ent._ArkScaleY, ent._ArkScaleZ = nil, nil, nil
        end
    elseif ent._ArkScaleX ~= sx or ent._ArkScaleY ~= sy or ent._ArkScaleZ ~= sz then
        local mat = ent._ArkScaleMat
        if not mat then mat = Matrix() ent._ArkScaleMat = mat end
        mat:Identity()
        tTaille:SetUnpacked(sx, sy, sz)
        mat:Scale(tTaille)
        ent:EnableMatrix("RenderMultiply", mat)
        ent._ArkScaleX, ent._ArkScaleY, ent._ArkScaleZ = sx, sy, sz
    end
end

-- Le reglage a appliquer a l'objet de dos `cle` (modele dessine), ou nil pour
-- garder la config. Rend pos, ang, taille x/y/z, nom d'os. Les vecteurs rendus
-- sont des tampons ou le cache du rendu : a lire tout de suite, jamais a garder.
local function ReglageDos(ply, ent, cle)
    local edit = ArkAccessoryOffsetEditing
    if edit and edit.cible == "dos" and edit.modelPath == cle and ply == LocalPlayer() then
        tEditPos:SetUnpacked(edit.pos.x or 0, edit.pos.y or 0, edit.pos.z or 0)
        tEditAng:SetUnpacked(edit.ang.p or 0, edit.ang.w or 0, edit.ang.r or 0)
        local s = edit.scale
        return tEditPos, tEditAng, s.x or 1, s.y or 1, s.z or 1, edit.bone
    end

    local offs = ArkAccessoryOffsets
    if not offs or not offs.GetEffective then return nil end
    local cache = ent._ArkOffsetCache
    if not cache then cache = {} ent._ArkOffsetCache = cache end
    local p, a, s, b = offs:GetEffective(ply, cle, cache, true)
    if not p and offs.GetDefaultVectors then
        p, a, s, b = offs:GetDefaultVectors(cle, true, cache)
    end
    if not (p and a and s) then return nil end
    return p, a, s.x, s.y, s.z, b
end

-- Os d'un objet de dos, et sa matrice. Sans os choisi a l'editeur (ou Spine2) :
-- le dos, repli Spine, et l'os deja lu par l'autre objet de dos dans CE dessin
-- (troisieme retour vrai : partageable). Un os choisi a l'editeur n'a pas de
-- repli : le decalage enregistre ne vaut que pour lui.
local function OsDos(ply, nomOs, playerModel, osPartage, matPartage)
    if nomOs and nomOs ~= OS_DOS then
        local b = ArkHatBone(ply, nomOs, nil, playerModel)
        return b, b and ply:GetBoneMatrix(b), false
    end
    local b = osPartage or ArkHatBone(ply, OS_DOS, OS_DOS_REPLI, playerModel)
    if not b then return nil, nil, true end
    return b, matPartage or ply:GetBoneMatrix(b), true
end

-- Une fois par vue : les passages suivants du meme joueur dans la meme vue
-- (translucide...) retomberaient sur les memes pixels (cl_ark_dessin_joueur.lua).
local _vuChapeaux = setmetatable({}, {__mode = "k"})
hook.Add("PostPlayerDraw", "ArkInventory_DrawHat", function(ply, flags)
    -- Reflet de l'eau : ce passage ne montre que les jambes du joueur, ce qui
    -- se dessine ici est au-dessus de la surface (cl_ark_refraction_legere.lua).
    if ARK_PasseRefraction then return end
    if ARK_UneFoisParVue and ARK_UneFoisParVue(_vuChapeaux, ply, flags) then return end
    -- Corps de remplacement (cadavre, monture, clone : ARK_DessinerVisageCouvert, ark_core) : le chapeau seul, sur le
    -- corps qu'on voit, meme si le vrai joueur est mort ou cache.
    local surCorps = ARK_SUR_REMPLACANT ~= nil
    if not IsValid(ply) or (not surCorps and (not ply:Alive() or ply:GetNoDraw())) then return end
    if not ArkItemConfig then return end

    -- Cull distance partage (convar ark_cosmetic_cull_dist, helper defini par
    -- ark_accessories) : au-dela, ni lectures NW ni SetupBones/DrawModel pour ce
    -- qui est au dos. Le chapeau SUR LA TETE reste, comme un masque.
    local teteSeule = false
    if surCorps or (ARK_CosmeticCulled and ARK_CosmeticCulled(ply)) then
        if not ARK_PorteCulled or ARK_PorteCulled(ply) then return end
        if ply:GetNWString("ArkHatModel", "") == "" then return end
        teteSeule = true
    end

    local hatID      = ply:GetNWString("ArkHatID", "")
    local hatModel   = ply:GetNWString("ArkHatModel", "")
    local backHatID  = ply:GetNWString("ArkBackHatID", "")
    local backpackID = ply:GetNWString("ArkBackpackID", "")
    if hatModel == "" and backHatID == "" and backpackID == "" then

        local currentEnt = playerHats[ply]
        if IsValid(currentEnt) then currentEnt:Remove(); playerHats[ply] = nil end
        local currentBackHat = playerBackHats[ply]
        if IsValid(currentBackHat) then currentBackHat:Remove(); playerBackHats[ply] = nil end
        local currentBack = playerBackpacks[ply]
        if IsValid(currentBack) then currentBack:Remove(); playerBackpacks[ply] = nil end
        return
    end

    local currentEnt = playerHats[ply]
    local playerModel = ply:GetModel()
    local backBone, backMatrix

    if hatModel == "" then
        if IsValid(currentEnt) then
            currentEnt:Remove()
            playerHats[ply] = nil
        end
    else
        if not IsValid(currentEnt) or currentEnt:GetModel() ~= hatModel then
            if IsValid(currentEnt) then currentEnt:Remove() end
            playerHats[ply] = ClientsideModel(hatModel, RENDERGROUP_OPAQUE)
            if IsValid(playerHats[ply]) then
                playerHats[ply]:SetNoDraw(true)
            end
        end

        local ent = playerHats[ply]
        if IsValid(ent) then
            local cfg = ArkItemConfig[hatID]
            local posOffset = (cfg and cfg.hatPos) or ZERO_POS
            local angOffset = (cfg and cfg.hatAng) or ZERO_ANG

            local offsetScale, offsetBone
            if ArkAccessoryOffsets and ArkAccessoryOffsets.GetEffective then
                ent._ArkOffsetCache = ent._ArkOffsetCache or {}
                local cache = ent._ArkOffsetCache
                if ArkAccessoryOffsets.GetRenderCache then cache = ArkAccessoryOffsets:GetRenderCache(ply, hatModel, cache) end
                local p, a, s, b = ArkAccessoryOffsets:GetEffective(ply, hatModel, cache)
                if p and a then
                    posOffset, angOffset, offsetScale, offsetBone = p, a, s, b
                end
            end
            -- Le chapeau utilise le meme placement que l'editeur d'accessoires.
            local edit = ArkAccessoryOffsetEditing
            if edit and edit.modelPath == hatModel and ply == LocalPlayer() then
                posOffset = Vector(edit.pos.x, edit.pos.y, edit.pos.z)
                angOffset = Angle(edit.ang.p, edit.ang.w, edit.ang.r)
                offsetScale = Vector(edit.scale.x, edit.scale.y, edit.scale.z)
                offsetBone = edit.bone
            end
            local ratio = ply:GetModelScale() / 0.85
            if offsetScale then posOffset = posOffset * ratio end
            local bIndex = ArkHatBone(ply, offsetBone or "ValveBiped.Bip01_Head1", nil, playerModel)
            if bIndex then
                local matrix = ply:GetBoneMatrix(bIndex)
                if matrix then
                    local bPos, bAng = matrix:GetTranslation(), matrix:GetAngles()
                    local pos, ang = LocalToWorld(posOffset, angOffset, bPos, bAng)

                    ent:SetPos(pos)
                    ent:SetAngles(ang)
                    -- SetModelScale recompute les bounds + invalide le bone cache : ne
                    -- l'appeler que si l'échelle change réellement (pas chaque frame).
                    local scale = offsetScale and 1 or ((cfg and cfg.scale) or 1)
                    if ent._ArkHatScale ~= scale then
                        ent:SetModelScale(scale, 0)
                        ent._ArkHatScale = scale
                    end
                    if offsetScale then
                        local x, y, z = offsetScale.x * ratio, offsetScale.y * ratio, offsetScale.z * ratio
                        if ent._ArkScaleX ~= x or ent._ArkScaleY ~= y or ent._ArkScaleZ ~= z then
                            local mat = Matrix()
                            mat:Scale(Vector(x, y, z))
                            ent:EnableMatrix("RenderMultiply", mat)
                            ent._ArkScaleX, ent._ArkScaleY, ent._ArkScaleZ = x, y, z
                        end
                    elseif ent._ArkScaleX then
                        ent:DisableMatrix("RenderMultiply")
                        ent._ArkScaleX, ent._ArkScaleY, ent._ArkScaleZ = nil, nil, nil
                    end
                    ent:SetupBones()
                    ent:DrawModel()
                end
            end
        end
    end

    if teteSeule then return end

    local backCfg = ArkItemConfig[backHatID]
    local backModel = (backCfg and backCfg.backModel) or ""
    local currentBackEnt = playerBackHats[ply]

    if backModel == "" then
        if IsValid(currentBackEnt) then
            currentBackEnt:Remove()
            playerBackHats[ply] = nil
        end
    else
        if not IsValid(currentBackEnt) or currentBackEnt:GetModel() ~= backModel then
            if IsValid(currentBackEnt) then currentBackEnt:Remove() end
            playerBackHats[ply] = ClientsideModel(backModel, RENDERGROUP_OPAQUE)
            if IsValid(playerBackHats[ply]) then
                playerBackHats[ply]:SetNoDraw(true)
            end
        end

        local ent = playerBackHats[ply]
        if IsValid(ent) then
            local posOffset = backCfg.backPos or ZERO_POS
            local angOffset = backCfg.backAng or ZERO_ANG
            local k = backCfg.backScale or backCfg.scale or 1
            local sx, sy, sz, nomOs = k, k, k, nil

            -- Chapeau range : le reglage vise son modele de dos, pas le chapeau.
            local p, a, rx, ry, rz, b = ReglageDos(ply, ent, backModel)
            if p then posOffset, angOffset, sx, sy, sz, nomOs = p, a, rx, ry, rz, b end

            local bIndex, matrix, partageable = OsDos(ply, nomOs, playerModel)
            if partageable and bIndex then backBone, backMatrix = bIndex, matrix end
            if matrix then
                local bPos, bAng = matrix:GetTranslation(), matrix:GetAngles()
                local pos, ang = LocalToWorld(posOffset, angOffset, bPos, bAng)

                ent:SetPos(pos)
                ent:SetAngles(ang)
                PoserTaille(ent, sx, sy, sz)
                ent:SetupBones()
                ent:DrawModel()
            end
        end
    end

    local backpackCfg = ArkItemConfig[backpackID]
    local backpackModel = (backpackCfg and (backpackCfg.backpackModel or backpackCfg.model)) or ""
    local currentBackpackEnt = playerBackpacks[ply]

    if backpackModel == "" then
        if IsValid(currentBackpackEnt) then
            currentBackpackEnt:Remove()
            playerBackpacks[ply] = nil
        end
    else
        if not IsValid(currentBackpackEnt) or currentBackpackEnt:GetModel() ~= backpackModel then
            if IsValid(currentBackpackEnt) then currentBackpackEnt:Remove() end
            playerBackpacks[ply] = ClientsideModel(backpackModel, RENDERGROUP_OPAQUE)
            if IsValid(playerBackpacks[ply]) then
                playerBackpacks[ply]:SetNoDraw(true)
            end
        end

        local ent = playerBackpacks[ply]
        if IsValid(ent) then
            local posOffset = (backpackCfg and backpackCfg.backpackPos) or BACKPACK_POS
            local angOffset = (backpackCfg and backpackCfg.backpackAng) or BACKPACK_ANG
            local k = (backpackCfg and backpackCfg.scale) or 1
            local sx, sy, sz, nomOs = k, k, k, nil

            -- Sac, cape, jarre : le reglage vise le modele dessine ici.
            local p, a, rx, ry, rz, b = ReglageDos(ply, ent, backpackModel)
            if p then posOffset, angOffset, sx, sy, sz, nomOs = p, a, rx, ry, rz, b end

            -- Reutilisation bornee a CE dessin, jamais entre deux vues, et
            -- seulement quand les deux objets pendent au meme os du dos.
            local _, matrix = OsDos(ply, nomOs, playerModel, backBone, backMatrix)
            if matrix then
                local bPos, bAng = matrix:GetTranslation(), matrix:GetAngles()
                local pos, ang = LocalToWorld(posOffset, angOffset, bPos, bAng)

                ent:SetPos(pos)
                ent:SetAngles(ang)
                PoserTaille(ent, sx, sy, sz)
                ent:SetupBones()
                ent:DrawModel()
            end
        end
    end
end)


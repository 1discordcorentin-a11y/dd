-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/hozuki_clone_eau.lua
﻿-- ───────────────────────────────────────────────────────────────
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

if SERVER then AddCSLuaFile() end

if SERVER then
    util.AddNetworkString("Ark_HozukiClone_HPUpdate")
end

local JUTSU_ID = "hozuki_clone_eau"
local CLONE_MAT = "models/arkaia/slayn/83/megalodon/sharkeau"
local cvClonesMat = CreateConVar("ark_clones_matiere_legere", "1", FCVAR_REPLICATED, "1 = tete des clones : SetMaterial seulement quand la matiere differe (0 = reposee a chaque image)")

if SERVER then include("ark_sv_blocs/autorun/hozuki_clone_eau.lua")(JUTSU_ID, CLONE_MAT) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/hozuki_clone_eau.lua, plus envoyee aux joueurs

if CLIENT then

    local hozukiCloneCache = {}
    timer.Create("Ark_HozukiClone_CacheRefresh", 1, 0, function()
        -- Aucun clone en jeu (compteur global serveur) : pas de scan des prop_dynamic
        if GetGlobalInt("Ark_HozukiCloneCount", 0) == 0 then
            if #hozukiCloneCache > 0 then hozukiCloneCache = {} end
            return
        end
        hozukiCloneCache = {}
        for _, ent in ipairs(ents.FindByClass("prop_dynamic")) do
            if IsValid(ent) and ent:GetNWBool("IsArkHozukiClone", false) then
                hozukiCloneCache[#hozukiCloneCache + 1] = ent
                -- Peau du corps (posee dans le Think plus bas) : un retour de PVS remet le
                -- sous-materiau du serveur, on la repose ici, une fois par seconde au plus.
                local sub = ent._arkPeauSub
                if sub and ent:GetSubMaterial(0) ~= sub then
                    ARK_ApplyBodySkinColor(ent, ent._arkSkinColor)
                    if ent._ArkBodySkinMatName then ent._arkPeauSub = "!" .. ent._ArkBodySkinMatName end
                end
            end
        end
    end)

    hook.Add("Think", "Ark_HozukiClone_Visuals", function()
        local ct = CurTime()
        for _, ent in ipairs(hozukiCloneCache) do
            if IsValid(ent) then

                ent:FrameAdvance(FrameTime())

                if not ent._arkNwCached then
                    ent._arkSkinColor = ent:GetNWVector("Ark_SkinColor", Vector(1,1,1))
                    ent._arkHeadMdl   = ARK_CORPS.Texte(ent, "Ark_HeadModel")
                    ent._arkEyeL      = ARK_CORPS.Texte(ent, "Ark_EyeSubMatL")
                    ent._arkEyeR      = ARK_CORPS.Texte(ent, "Ark_EyeSubMatR")
                    ent._arkFace      = ARK_CORPS.Texte(ent, "Ark_FaceSubMat")
                    ent._arkHair      = ARK_CORPS.Texte(ent, "Ark_HairSubMat")
                    ent._arkFlexJSON  = ARK_CORPS.Flexes(ent)
                    ent._arkHairBG    = ARK_CORPS.Entier(ent, "Ark_HairBodygroup", -1)
                    -- Leurre du clone d'Amaterasu : tout noir (matiere + couleur posees par le serveur)
                    ent._arkLeurreNoir = ent:GetNWBool("IsArkUchihaAmaCloneDummy", false)
                    -- Le visage (NW2) peut arriver apres le corps : on relit tant que la tete manque, 3 s au plus.
                    ent._arkNwDepuis  = ent._arkNwDepuis or ct
                    ent._arkNwCached  = ent._arkHeadMdl ~= "" or ct > ent._arkNwDepuis + 3
                end

                if not ent.GetPlayerColor then
                    local skinVec = ent._arkSkinColor
                    ent.GetPlayerColor = function() return skinVec end
                end

                local headMdl = ent._arkHeadMdl
                if headMdl ~= "" then
                    if not IsValid(ent.ArkCsHead) then
                        local head = ClientsideModel(headMdl, RENDERGROUP_OPAQUE)
                        if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
                        if IsValid(head) then
                            head:SetParent(ent)
                            head:AddEffects(EF_BONEMERGE)
                            head:SetNoDraw(false)

                            ent.ArkCsHead = head

                            ent:CallOnRemove("Ark_CleanupHead", function(e)
                                if IsValid(e.ArkCsHead) then e.ArkCsHead:Remove() end
                            end)
                        end
                    elseif ent.ArkCsHead:GetModel() ~= headMdl then
                        ent.ArkCsHead:SetModel(headMdl)
                    end

                    if IsValid(ent.ArkCsHead) then
                        local head = ent.ArkCsHead
                        local sv = ent._arkSkinColor

                        -- LA TETE : une seule porte. ARK_HabillerTete pose la
                        -- coiffure, le bandeau, les cheveux, les yeux, les cicatrices,
                        -- la peau et les flexes. Le clone herite ainsi de toute
                        -- nouveaute du createur sans qu'on ait a y repenser ici.
                        --
                        -- On ne lui passe PAS de corps : la peau du corps est posee
                        -- a part, plus bas (ARK_ApplyBodySkinColor seul, sans le reste
                        -- de l'habillage du corps).
                        --
                        -- Garde par modele : cette boucle tourne a chaque frame pour
                        -- chaque clone. L'habillage n'a de raison de rejouer qu'au
                        -- changement de modele, ou SetModel a remis les sous-materiaux
                        -- et les bodygroups a zero.
                        if head._ArkHozukiHabille ~= headMdl then
                            head._ArkHozukiHabille = headMdl

                            local eyeL = ent._arkEyeL
                            local eyeR = ent._arkEyeR
                            local hair = ent._arkHair

                            local flexes
                            local flexJson = ent._arkFlexJSON
                            if flexJson ~= "" then flexes = util.JSONToTable(flexJson) end

                            local hairBG = ent._arkHairBG

                            ARK_HabillerTete(head, nil, {
                                subMats = {
                                    eyes = (eyeL ~= "" or eyeR ~= "") and { eyeL, eyeR } or nil,
                                    hair = hair,
                                },
                                skin   = sv,
                                flexes = flexes,
                                -- -1 signifie "aucune coiffure networkee" : la fonction
                                -- commune poserait le bodygroup pour toute valeur non nil.
                                hairBG = hairBG >= 0 and hairBG or nil,
                                -- owner reste nil : le clone est un prop_dynamic, aucun
                                -- joueur cote client d'ou lire les pupilles speciales.
                            })

                            -- Leurre d'Amaterasu : la tete prend le noir de son corps, comme
                            -- la tete du lanceur pendant le clone (Ark_UchihaAmaClone_HeadMat).
                            if ent._arkLeurreNoir then head:SetColor(ent:GetColor()) end
                        end

                        if not head:IsEffectActive(EF_BONEMERGE) then
                            head:AddEffects(EF_BONEMERGE)
                        end
                    end
                end

                -- LA PEAU DU CORPS, POSEE COMME CELLE DU JOUEUR (11/12/2026). Chez le
                -- joueur, c'est le sous-materiau 0 teinte la ou la texture marque la
                -- peau ($blendtintbybasealpha) : les vetements gardent leurs couleurs.
                -- Le serveur teignait avant TOUT le prop (SetColor), vetements compris ;
                -- il ne le fait plus. Le leurre d'Amaterasu garde sa matiere noire.
                -- Posee une fois ; le retour de PVS (le moteur remet alors le
                -- sous-materiau du serveur) est rattrape par le tic d'une seconde plus haut.
                if not ent._arkPeauSub and not ent._arkLeurreNoir and ARK_ApplyBodySkinColor then
                    if not ent._arkPeauLancee then
                        ent._arkPeauLancee = true
                        -- attend seule le chargement du modele (sa propre chaine de reprise)
                        ARK_ApplyBodySkinColor(ent, ent._arkSkinColor)
                    end
                    if ent._ArkBodySkinMatName then
                        ent._arkPeauSub = "!" .. ent._ArkBodySkinMatName
                    end
                end
            end
        end
    end)

    -- LE CLONE PORTE LE MASQUE DE SON LANCEUR (16/12/2026). Sa tete est montee a part, nue : un lanceur masque montrait
    -- son visage sur le clone, et on reconnaissait le clone au premier regard. Aucun clone en jeu : une boucle vide.
    -- Le leurre d'Amaterasu, tout noir, ne montre pas de visage.
    hook.Add("PostDrawOpaqueRenderables", "Ark_HozukiClone_Visage", function(profondeur, _, ciel3d)
        if profondeur or ciel3d or ARK_KIRI_RENDU or not ARK_DessinerVisageCouvert then return end
        for i = 1, #hozukiCloneCache do
            local ent = hozukiCloneCache[i]
            if IsValid(ent) and not ent:IsDormant() and not ent:GetNoDraw() and not ent._arkLeurreNoir
                and IsValid(ent.ArkCsHead) then
                local fp = ent._arkVisage
                if not fp then fp = { body = ent } ent._arkVisage = fp end
                fp.head, fp.owner = ent.ArkCsHead, ent:GetOwner()
                ARK_DessinerVisageCouvert(fp)
            end
        end
    end)

    hook.Add("EntityRemoved", "Ark_HozukiClone_Cleanup", function(ent)
        if ent.ArkCsHead and IsValid(ent.ArkCsHead) then
            ent.ArkCsHead:Remove()
        end
    end)

    -- Materiau persistant : une fois par joueur et par image suffit (un joueur
    -- est dessine ~8 fois par image en foule).
    local _cloneEauImage = setmetatable({}, {__mode = "k"})
    hook.Add("PostPlayerDraw", "Ark_HozukiClone_PlayerWaterMaterial", function(ply)
        if ARK_OutlinePass then return end -- passe RT contour : effet invisible sous MaterialOverride
        local image = FrameNumber()
        if _cloneEauImage[ply] == image then return end
        _cloneEauImage[ply] = image
        if ply:GetNWBool("Ark_IsWaterClone", false) then
            local tete = ply.ARKHead
            if IsValid(tete) then
                -- 09/12 (FPS, choix de Slayn : « ce qui est le mieux pour les FPS, prends-le ») : plus aucune matiere
                -- posee sur la tete pendant le clone. CLONE_MAT n'existe dans aucun article (le materiau livre est
                -- slayn/arkaia/megalodon/sharkeau) : la tete gardait deja son allure normale, mais chaque SetMaterial
                -- relancait la recherche du fichier absent (~0,9 ms par appel au banc, a chaque image et pour chaque
                -- clone vu ; la garde de 5087c2418 comparait a CLONE_MAT et ne retenait donc jamais). L'eau translucide
                -- n'est pas remise : elle ajouterait du dessin chez tous ceux qui voient le clone.
                -- ark_clones_matiere_legere 0 : ancien chemin exact (matiere reposee a chaque image).
                if not cvClonesMat:GetBool() then
                    tete:SetMaterial(CLONE_MAT)
                    tete.Ark_HasWaterMat = true
                end
            end
        else

            if IsValid(ply.ARKHead) and ply.ARKHead.Ark_HasWaterMat then
                ply.ARKHead:SetMaterial("")
                ply.ARKHead.Ark_HasWaterMat = false
            end
        end
    end)

    _G.ARK_CloneHP = _G.ARK_CloneHP or {}

    net.Receive("Ark_HozukiClone_HPUpdate", function()
        local hp = net.ReadUInt(16)
        local maxHP = net.ReadUInt(16)

        _G.ARK_CloneHP.current = hp
        _G.ARK_CloneHP.max = maxHP
    end)
end


-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/client/cl_katana_offset_editor.lua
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

--
-- Éditeur de position du katana de base + skins (clic droit inventaire).
-- Branché sur le gizmo 3D ARK_GIZMO3D (flèches/anneaux, temps réel),
-- comme l'éditeur d'épées. État live ArkKatanaEditing lu par le SWEP
-- (main) et le rendu dos (cl_kenjutsu_back).
--
-- Sauvegarde PERSO par joueur (ARK_Katana_SaveOffsets -> PlayerOffsets[sid],
-- persisté DB + broadcast à tous). Ne nécessite AUCUNE skin équipée.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ArkKatanaEditing = nil

local KATANA_SWEP    = "ark_swep_katana"
local DEFAULT_MODEL  = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl"

function ArkKatana_OpenOffsetEditor()
    if not ARK_GIZMO3D or not ARK_GIZMO3D.Open then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- Fermer AVANT de construire l'état : ARK_GIZMO3D.Open commence par un
    -- Cleanup qui déclenche l'onClose de la session précédente, lequel remet
    -- ArkKatanaEditing à nil — l'état tout juste bâti était donc effacé et
    -- « Sauvegarder » n'envoyait plus rien.
    if ARK_GIZMO3D.IsOpen and ARK_GIZMO3D.IsOpen() then ARK_GIZMO3D.Close() end

    -- l'éditeur prend la main : on ferme l'inventaire
    if ArkInventory and ArkInventory.CloseMenu and IsValid(ArkInventory.frame) then
        ArkInventory.CloseMenu()
    end

    local sid       = ply:SteamID64()
    local skinModel = ply:GetNWString("Ark_KatanaSkinModel", "")
    local skinData  = (skinModel ~= "" and ArkKatanaSkins) and ArkKatanaSkins:GetByModel(skinModel) or nil
    local modelKey  = ArkKatanaSkins:GetModelKey(skinData)
    local ghostModel = (skinModel ~= "" and skinModel) or DEFAULT_MODEL

    -- offset PERSO du modèle courant (katana de base OU skin équipée), avec
    -- fallback sur l'ancien format plat (_legacy) pour les joueurs migrés
    local poAll   = (ArkKatanaSkins and ArkKatanaSkins.PlayerOffsets[sid]) or {}
    local current = poAll[modelKey] or poAll._legacy or {}

    local defHandPos, defHandAng = ArkKatanaSkins:GetHandOffsets(skinData)
    local defBackPos, defBackAng = ArkKatanaSkins:GetBackOffsets(skinData)

    local defHand = { x = defHandPos.x, y = defHandPos.y, z = defHandPos.z, p = defHandAng.p, w = defHandAng.y, r = defHandAng.r, s = 1 }
    local defBack = { x = defBackPos.x, y = defBackPos.y, z = defBackPos.z, p = defBackAng.p, w = defBackAng.y, r = defBackAng.r, s = 1 }

    -- LES DEUX LAMES DU KENJUTSU EXPERT ONT CHACUNE LEUR PLACE.
    --
    -- La seconde lame — celle de la main gauche, et celle qui double la
    -- premiere dans le dos — n'etait qu'un MIROIR de la premiere : bouger la
    -- droite emmenait la gauche avec elle, et rien ne permettait de la poser
    -- ailleurs. Elle a desormais ses deux modes a elle.
    --
    -- LE DEPART EST LE MIROIR, PAS L'ORIGINE. En ouvrant l'editeur pour la
    -- premiere fois, la lame gauche est exactement la ou elle etait : on part
    -- de ce qu'on voit, on ne le remet pas a zero.
    -- Les places par defaut de la seconde lame sont reglees a l'oeil, comme les
    -- deux premieres — plus un miroir calcule qui tombait a cote.
    local defH2Pos, defH2Ang = ArkKatanaSkins:GetHand2Offsets(skinData)
    local defB2Pos, defB2Ang = ArkKatanaSkins:GetBack2Offsets(skinData)
    local defHand2 = { x = defH2Pos.x, y = defH2Pos.y, z = defH2Pos.z,
                       p = defH2Ang.p, w = defH2Ang.y, r = defH2Ang.r, s = 1 }
    local defBack2 = { x = defB2Pos.x, y = defB2Pos.y, z = defB2Pos.z,
                       p = defB2Ang.p, w = defB2Ang.y, r = defB2Ang.r, s = 1 }

    -- état live consommé par le SWEP (main) + cl_kenjutsu_back (dos)
    ArkKatanaEditing = {
        hand = current.hand and table.Copy(current.hand) or table.Copy(defHand),
        back = current.back and table.Copy(current.back) or table.Copy(defBack),
    }
    ArkKatanaEditing.hand2 = current.hand2 and table.Copy(current.hand2)
        or table.Copy(defHand2)
    ArkKatanaEditing.back2 = current.back2 and table.Copy(current.back2)
        or table.Copy(defBack2)

    -- La taille ("s") doit exister dans l'état live AVANT le premier rendu : le
    -- SWEP et le rendu dos la lisent en direct pendant l'édition. Absente, ils
    -- retomberaient sur 1 et le katana reprendrait sa taille d'origine dès
    -- l'ouverture de l'éditeur — puis la sauvegarde l'effacerait pour de bon.
    ArkKatanaEditing.hand.s = tonumber(ArkKatanaEditing.hand.s) or 1
    ArkKatanaEditing.back.s = tonumber(ArkKatanaEditing.back.s) or 1
    ArkKatanaEditing.hand2.s = tonumber(ArkKatanaEditing.hand2.s) or 1
    ArkKatanaEditing.back2.s = tonumber(ArkKatanaEditing.back2.s) or 1

    if skinData and ArkBladeUnitGeometry and ArkBladeUnitGeometry[skinData.model] then
        local defaults = {hand = defHand, hand2 = defHand2, back = defBack, back2 = defBack2}
        for mode, defaut in pairs(defaults) do
            local ref = ArkKatanaSkins:Reference(skinData, mode)
            defaut.unitaire = ref ~= nil and ref.unitaire == true
            defaut.s = ArkKatanaSkins:GetReferenceScale(skinData, mode)
            if not current[mode] then
                ArkKatanaEditing[mode].unitaire = defaut.unitaire
                ArkKatanaEditing[mode].s = defaut.s
            end
        end
    end

    local ghost = nil

    ARK_GIZMO3D.Open({
        title = "Position : Katana" .. (skinData and (" — " .. (skinData.name or "")) or ""),

        modes = {
            {
                key = "back",
                label = "Dos",
                composition = "fru",
                freezeAnchor = true,
                defaults = defBack,
                getAnchor = function()
                    local lp = LocalPlayer()
                    if not IsValid(lp) then return end
                    lp:SetupBones(BONE_USED_BY_ANYTHING, 0)
                    local bone = lp:LookupBone("ValveBiped.Bip01_Spine2") or lp:LookupBone("ValveBiped.Bip01_Spine")
                    if not bone then return end
                    -- GetBoneMatrix : meme transforme que le renderer dos (fluide,
                    -- sans jitter) -> les poignees du gizmo collent au rendu reel.
                    local m = lp:GetBoneMatrix(bone)
                    if not m then return end
                    return m:GetTranslation(), m:GetAngles()
                end,
            },
            {
                key = "hand",
                label = "Main",
                composition = "l2w",
                freezeAnchor = true,
                defaults = defHand,
                getAnchor = function()
                    local lp = LocalPlayer()
                    if not IsValid(lp) then return end
                    lp:SetupBones(BONE_USED_BY_ANYTHING, 0)
                    local bone = lp:LookupBone("ValveBiped.Bip01_R_Hand")
                    if not bone then return end
                    local matrix = lp:GetBoneMatrix(bone)
                    if not matrix then return end
                    return matrix:GetTranslation(), matrix:GetAngles()
                end,
            },
            -- Les deux modes de la SECONDE lame (Kenjutsu Expert). Ancres sur
            -- ses propres os : la main gauche pour la lame tenue, la colonne
            -- pour celle qui double la premiere dans le dos.
            {
                key = "hand2",
                label = "Main gauche",
                composition = "l2w",
                freezeAnchor = true,
                defaults = defHand2,
                getAnchor = function()
                    local lp = LocalPlayer()
                    if not IsValid(lp) then return end
                    lp:SetupBones(BONE_USED_BY_ANYTHING, 0)
                    local bone = lp:LookupBone("ValveBiped.Bip01_L_Hand")
                    if not bone then return end
                    local matrix = lp:GetBoneMatrix(bone)
                    if not matrix then return end
                    return matrix:GetTranslation(), matrix:GetAngles()
                end,
            },
            {
                key = "back2",
                label = "Dos (2e lame)",
                composition = "fru",
                freezeAnchor = true,
                defaults = defBack2,
                getAnchor = function()
                    local lp = LocalPlayer()
                    if not IsValid(lp) then return end
                    lp:SetupBones(BONE_USED_BY_ANYTHING, 0)
                    local bone = lp:LookupBone("ValveBiped.Bip01_Spine2") or lp:LookupBone("ValveBiped.Bip01_Spine")
                    if not bone then return end
                    local m = lp:GetBoneMatrix(bone)
                    if not m then return end
                    return m:GetTranslation(), m:GetAngles()
                end,
            },
        },

        values = {
            hand  = ArkKatanaEditing.hand,  back  = ArkKatanaEditing.back,
            hand2 = ArkKatanaEditing.hand2, back2 = ArkKatanaEditing.back2,
        },

        -- Taille par mode : le dos et la main sont deux rendus séparés.
        -- Bornes alignées sur le clamp serveur (0.05-10).
        extras = {
            fields = {
                {
                    label    = "Taille",
                    field    = "s",
                    isScale  = true,
                    min      = 0.05,
                    max      = 10,
                    step     = 0.05,
                    decimals = 2,
                    color    = Color(255, 200, 90),
                },
            },
        },

        -- fantôme dans le mode dont le modèle réel est absent (toujours voir
        -- le katana) — Main : katana rangé / Dos : katana en main (kenjutsu)
        drawGhost = function(modeKey, pos, ang)
            local lp = LocalPlayer()
            if not IsValid(lp) then return end
            local wep = lp:GetActiveWeapon()
            local inHand = IsValid(wep) and wep:GetClass() == KATANA_SWEP

            -- Les modes de la seconde lame suivent la meme regle que leur
            -- jumeau : fantome quand le modele reel n'est pas la.
            local showGhost = ((modeKey == "hand" or modeKey == "hand2") and not inHand)
                or ((modeKey == "back" or modeKey == "back2") and inHand)
            if not showGhost then return end
            if not ghostModel or ghostModel == "" then return end

            if not IsValid(ghost) or ghost._path ~= ghostModel then
                if IsValid(ghost) then ghost:Remove() end
                ghost = ClientsideModel(ghostModel, RENDERGROUP_OPAQUE)
                if not IsValid(ghost) then return end
                ghost:SetNoDraw(true)
                ghost._path = ghostModel
            end

            ghost:SetPos(pos)
            ghost:SetAngles(ang)

            -- Le fantôme reflète la taille en cours d'édition, sinon on règle
            -- une valeur sans rien voir bouger. SetModelScale recompose les
            -- bones : rappelé seulement quand la valeur change.
            local src = ArkKatanaEditing and ArkKatanaEditing[modeKey]
            local wantScale = tonumber(src and src.s) or 1
            if ghost._arkScaleApplied ~= wantScale then
                ghost:SetModelScale(wantScale, 0)
                ghost._arkScaleApplied = wantScale
            end

            ghost:SetupBones()
            ArkKatanaSkins:DessinerPlace(ghost, skinData, modeKey, lp, src)
        end,

        onSave = function()
            if not ArkKatanaEditing then return end

            -- Sauvegarde PERSO (par joueur) : ne dépend d'AUCUNE skin (le katana
            -- de base marche aussi), persiste en DB (ark_katana_offsets) et est
            -- BROADCAST à tous via ARK_Katana_SyncOffsets -> visible par les autres.
            -- Chaque joueur a sa propre position, indépendante des autres.
            net.Start("ARK_Katana_SaveOffsets")
                net.WriteString(modelKey)
                net.WriteString(util.TableToJSON({
                    hand  = ArkKatanaEditing.hand,  back  = ArkKatanaEditing.back,
                    hand2 = ArkKatanaEditing.hand2, back2 = ArkKatanaEditing.back2,
                }))
            net.SendToServer()
            chat.AddText(Color(120, 220, 120),
                "[Position Katana] Position sauvegardée (perso, visible par tous).")
        end,

        onClose = function()
            if IsValid(ghost) then ghost:Remove() end
            ghost = nil
            ArkKatanaEditing = nil
        end,
    })
end


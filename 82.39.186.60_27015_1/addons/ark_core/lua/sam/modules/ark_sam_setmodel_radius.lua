-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_setmodel_radius.lua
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

if SAM_LOADED then return end

local sam, command = sam, sam.command

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    end
end

if SERVER then
    util.AddNetworkString("ARK_SAM_SetModelRadiusPreview")

    -- Changement de modèle "bodychange" : un SetModel brut ne rafraîchit pas
    -- l'overlay du personnage (tête ARKHead clientside, couleur de peau,
    -- submats, flexes) -> le joueur garde son ancienne tête/couleur. On
    -- réplique le pipeline éprouvé d'Ark_ChangeBodyModel : SetModel + SetSkin
    -- + maj runtime de Ark_CharacterData + ARK_SendCharacterUpdate (qui
    -- re-applique tout le visuel sur le nouveau corps). Override RUNTIME
    -- (pas de write DB) : revert au reload du perso / reconnexion.
    function ARK_AdminBodyChange(target, model, skin)
        if not IsValid(target) or not target:IsPlayer() then return false end

        model = tostring(model or ""):Trim()
        if model == "" then return false, "empty" end
        if not string.EndsWith(model:lower(), ".mdl") then model = model .. ".mdl" end
        if not util.IsValidModel(model) then return false, model end

        skin = tonumber(skin) or 0

        target:SetModel(model)
        target:SetSkin(skin)

        if target.Ark_CharacterData then
            target.Ark_CharacterData.ark_body_model = model
            target.Ark_CharacterData.ark_body_skin  = skin
            -- Decision du staff : le controle de corps au respawn (liste blanche
            -- + tenues, sv_character_apply) doit la laisser passer jusqu'au
            -- prochain chargement de la fiche, sans la remplacer ni l'ecrire.
            target.Ark_CharacterData.__ark_body_staff = model:lower()
            if ARK_SendCharacterUpdate then
                ARK_SendCharacterUpdate(nil, target, target.Ark_CharacterData, true, true)
            end
        end

        -- ré-attache les worldmodels d'équipement (arme/masque) au nouveau corps
        timer.Simple(0, function()
            if not IsValid(target) or not target.ark_char_id then return end
            if not ArkInventory or not ArkInventory.Get then return end
            local inv = ArkInventory.Get(target.ark_char_id)
            if not inv then return end
            target:SetNWString("ArkMainItem", inv.main or "")
            local maskID = inv.equipment and inv.equipment.masque
            target:SetNWString("ArkMaskModel",
                (maskID and ArkItemConfig and ArkItemConfig[maskID] and ArkItemConfig[maskID].model) or "")
        end)

        return true, model
    end
end

if CLIENT then
    net.Receive("ARK_SAM_SetModelRadiusPreview", function()
        local radius = net.ReadFloat()
        local duration = net.ReadFloat()
        if ARK_SAM_RADIUS_PREVIEW then
            ARK_SAM_RADIUS_PREVIEW.Flash(radius, duration)
        end
    end)
end

command.set_category("Arkaia")

command.new("setmodelradius")
    :Aliases("arksetmodelradius", "smradius", "setmodelrayon")
    :SetPermission("ark_setmodel_radius", "admin")
    :Help("Change le modele de tous les joueurs dans un rayon autour de vous.")
    :AddArg("text", { hint = "model" })
    :AddArg("ark_radius_preview", { hint = "rayon", round = true, min = 1, max = 2048, default = 256 })
    :OnExecute(function(ply, model, radius)
        if not SERVER then return end
        if not IsValid(ply) then return end

        model = tostring(model or ""):Trim()
        if model == "" then
            arkMsg(ply, "[ARK] Modele invalide.")
            return
        end

        if not string.EndsWith(model:lower(), ".mdl") then
            model = model .. ".mdl"
        end

        if not util.IsValidModel(model) then
            arkMsg(ply, "[ARK] Modele introuvable : " .. model)
            return
        end

        radius = math.Clamp(math.Round(tonumber(radius) or 0), 1, 2048)
        local origin = ply:GetPos()
        local radiusSqr = radius * radius
        local targets = {}

        -- Immunite SAM : un rang au-dessus du sien n'est pas touche.
        for _, target in ipairs(player.GetAll()) do
            if IsValid(target) and target:IsPlayer() and target:GetPos():DistToSqr(origin) <= radiusSqr
                and ply:CanTarget(target) then
                targets[#targets + 1] = target
            end
        end

        if #targets < 1 then
            arkMsg(ply, "[ARK] Aucun joueur dans le rayon.")
            return
        end

        for i = 1, #targets do
            ARK_AdminBodyChange(targets[i], model)
        end

        net.Start("ARK_SAM_SetModelRadiusPreview")
            net.WriteFloat(radius)
            net.WriteFloat(3)
        net.Send(ply)

        sam.player.send_message(nil, "{A} a defini le modele {V} pour {T} joueur(s) (rayon {M}).", {
            A = ply,
            T = targets,
            V = model,
            M = radius,
        })
    end)
:End()


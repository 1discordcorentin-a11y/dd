-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_katana.lua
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

SWEP.Base = "ark_swep_base_kenjutsu"
SWEP.PrintName = "Katana"
SWEP.ViewModel = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl"
SWEP.Spawnable = true
SWEP.Damage = 35

local DEFAULT_MODEL = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl"

-- Clic gauche (enchainement classique), clic droit (garde) et degainage
-- anime viennent de la base : ils sont les memes pour toutes les lames.

function SWEP:GetSkinModel()
    local ply = self:GetOwner()
    if not IsValid(ply) then return DEFAULT_MODEL end
    local skin = ply:GetNWString("Ark_KatanaSkinModel", "")
    return (skin ~= "") and skin or DEFAULT_MODEL
end

function SWEP:GetSkinData()
    local ply = self:GetOwner()
    if not IsValid(ply) or not ArkKatanaSkins then return nil end
    local skinModel = ply:GetNWString("Ark_KatanaSkinModel", "")
    if skinModel == "" then return nil end
    return ArkKatanaSkins:GetByBoutiqueId(ply:GetNWString('Ark_KatanaSkinID', '')) or ArkKatanaSkins:GetByModel(skinModel)
end

function SWEP:Initialize()
    local base = baseclass.Get("ark_swep_base_kenjutsu")
    if base and base.Initialize then
        base.Initialize(self)
    end
end

function SWEP:Deploy()
    if CLIENT then
        local mdl = self:GetSkinModel()
        local ply = self:GetOwner()
        if IsValid(ply) then
            local vm = ply:GetViewModel()
            if IsValid(vm) then
                vm:SetModel(mdl)
            end
        end
        self._curSkin = mdl
    end

    local base = baseclass.Get("ark_swep_base_kenjutsu")
    if base and base.Deploy then
        return base.Deploy(self)
    end
    return true
end

function SWEP:Holster()
    if CLIENT and IsValid(self._skinCSM) then
        self._skinCSM:Remove()
        self._skinCSM = nil
    end

    local base = baseclass.Get("ark_swep_base_kenjutsu")
    if base and base.Holster then
        return base.Holster(self)
    end
    return true
end

if CLIENT then

    -- SteamID64 mémorisé sur l'entité (convention ArkSID64, OPTIMISATION.md
    -- §2) : DrawWorldModel tourne à chaque frame pour chaque porteur de katana
    -- rendu, et SteamID64() est un appel C qui reconstruit une chaîne alors
    -- que l'identifiant ne change jamais pour une entité donnée. Un nil (bot,
    -- joueur pas encore authentifié) n'est pas mémorisé : on réessaie après.
    local function SID64(ply)
        local sid = ply.ArkSID64
        if not sid then
            sid = ply:SteamID64()
            if sid ~= "0" then ply.ArkSID64 = sid end   -- un "0" (joueur pas encore authentifie) n'est pas garde : on relit au prochain appel
        end
        return sid
    end

    -- Entrée d'offsets perso ({hand={...}, back={...}}) du porteur pour le
    -- modèle tenu, ou nil. UNE résolution par frame, partagée entre le test
    -- « katana de base sans offset -> rendu vanilla » et le chemin CSM, là où
    -- on payait la même recherche (et 2 à 3 SteamID64) dans chaque helper.
    local function HandEntry(ply, skinData)
        local po = ArkKatanaSkins.PlayerOffsets[SID64(ply)]
        if not po then return nil end
        local entry = po[ArkKatanaSkins:GetModelKey(skinData)] or po._legacy
        if entry and entry.hand then return entry end
        return nil
    end

    -- Vector/Angle construits UNE fois par jeu d'offsets ({x,y,z,p,w,r}) et
    -- non à chaque frame. Cache à clé faible sur la table `hand` elle-même,
    -- ce qui dispense de toute invalidation : une sync réseau remplace la
    -- table entière du joueur (SetPlayerOffsets) ou l'entrée du modèle
    -- (SetPlayerModelOffset), une valeur modifiée arrive donc toujours dans
    -- une table neuve, inconnue du cache, et l'ancienne part avec sa clé au
    -- ramasse-miettes. L'éditeur (ArkKatanaEditing) travaille sur une copie
    -- et reste sur son propre chemin, qui mute h.x en direct. Les valeurs
    -- rendues sont partagées : LocalToWorld les lit sans les muter, comme les
    -- défauts skinData.handPos / DefaultHandPos rendus par GetHandOffsets.
    local HandCache = setmetatable({}, { __mode = "k" })
    local function HandVectors(hand)
        local c = HandCache[hand]
        if not c then
            c = { Vector(hand.x or 0, hand.y or 0, hand.z or 0),
                  Angle(hand.p or 0, hand.w or 0, hand.r or 0) }
            HandCache[hand] = c
        end
        return c[1], c[2]
    end

    -- Résolution de l'os de la main droite, faite UNE fois par (porteur,
    -- modèle) puis mise en cache par DrawWorldModel. Anti-empoisonnement
    -- (§2 transposé aux os) : pendant la fenêtre de chargement d'un modèle
    -- client, LookupBone peut répondre sur un placeholder. On ne rend un id
    -- que si le nom de l'os correspond vraiment, et on ne rend la sentinelle
    -- `false` (modèle sans cet os, ne plus repayer le raté) que si le modèle
    -- est réellement chargé ; sinon nil, sans cache, et on réessaie.
    local HAND_BONE = "ValveBiped.Bip01_R_Hand"
    local HAND_BONE_LOWER = HAND_BONE:lower()
    local function LookupHandBone(ply)
        local id = ply:LookupBone(HAND_BONE)
        if id then
            local name = ply:GetBoneName(id)
            if isstring(name) and name:lower() == HAND_BONE_LOWER then
                return id
            end
            return nil
        end
        if ply:GetBoneCount() > 1 then
            return false
        end
        return nil
    end

    function SWEP:Think()
        local mdl = self:GetSkinModel()
        local skinData = self:GetSkinData()
        local skinIndex = skinData and skinData.skin or 0
        local owner = self:GetOwner()
        local vm = IsValid(owner) and owner:GetViewModel()
        if IsValid(vm) and vm:GetSkin() ~= skinIndex then vm:SetSkin(skinIndex) end
        if self._curSkin ~= mdl then
            self._curSkin = mdl

            local ply = self:GetOwner()
            if IsValid(ply) then
                local vm = ply:GetViewModel()
                if IsValid(vm) then
                    vm:SetModel(mdl)
                end
            end

            if IsValid(self._skinCSM) then
                self._skinCSM:Remove()
                self._skinCSM = nil
            end
        end

        local base = baseclass.Get("ark_swep_base_kenjutsu")
        if base and base.Think then
            return base.Think(self)
        end
    end

    function SWEP:DrawWorldModel()
        local owner=self:GetOwner()
        if IsValid(owner) then
            local at=owner:GetNWFloat("ArkClassicSwordSwapAt",0)
            if at>0 then
                local drawing=owner:GetNWBool("ArkClassicSwordDrawing",true)
                if (drawing and CurTime()<at) or (not drawing and CurTime()>=at) then return end
            end
        end
        if self.ArkMarquerDessin then self:ArkMarquerDessin(self) end
        local mdl = self:GetSkinModel()

        local ply = self:GetOwner()
        if not IsValid(ply) then
            self:DrawModel()
            return
        end

        local skinData = self:GetSkinData()
        local handEntry = ArkKatanaSkins and HandEntry(ply, skinData) or nil

        -- Katana de BASE (c_katana) : garder le rendu moteur vanilla TANT
        -- QU'aucun offset main perso n'est défini et qu'on n'édite pas, pour
        -- ne pas décaler le katana de base de tous les joueurs (zéro
        -- régression). Dès qu'un offset main existe -> pipeline CSM ci-dessous.
        if mdl == DEFAULT_MODEL then
            local editingLocal = ArkKatanaEditing and ply == LocalPlayer()
            if not editingLocal and not handEntry then
                self:DrawModel()
                return
            end
        end

        if not IsValid(self._skinCSM) or self._skinCSMPath ~= mdl then
            if IsValid(self._skinCSM) then self._skinCSM:Remove() end
            self._skinCSM = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
            if IsValid(self._skinCSM) then
                self._skinCSM:SetNoDraw(true)
            end
            self._skinCSMPath = mdl
        end

        if not IsValid(self._skinCSM) then
            self:DrawModel()
            return
        end

        local skinIndex = skinData and skinData.skin or 0
        if self._skinCSM:GetSkin() ~= skinIndex then self._skinCSM:SetSkin(skinIndex) end

        -- Index de l'os de la main mis en cache sur l'arme, gardé par (porteur,
        -- modèle du corps) : LookupBone par chaîne est un scan linéaire des os
        -- du modèle, interdit dans un chemin par frame (OPTIMISATION.md §2).
        -- C'est le pendant du cache de la base kenjutsu, dont ce fichier ne
        -- profite pas puisqu'il remplace DrawWorldModel en entier.
        local bodyModel = ply:GetModel()
        if self._arkHandOwner ~= ply or self._arkHandModel ~= bodyModel then
            self._arkHandOwner, self._arkHandModel = ply, bodyModel
            self._arkHandBone = nil
        end
        local boneIdx = self._arkHandBone
        if boneIdx == nil then
            boneIdx = LookupHandBone(ply)
            self._arkHandBone = boneIdx
        end
        if not boneIdx then
            self:DrawModel()
            return
        end

        local matrix = ply:GetBoneMatrix(boneIdx)
        if not matrix or ply == LocalPlayer() then
            -- Le corps du porteur a normalement déjà posé ses os en se
            -- dessinant. Repli nécessaire quand il ne l'a pas fait (joueur
            -- local en première personne, véhicule) : même règle que la base.
            -- L'ancien SetupBones inconditionnel avant ce point ne faisait
            -- rien de plus (ses arguments sont ignorés par le binding Lua).
            ply:SetupBones()
            matrix = ply:GetBoneMatrix(boneIdx)
        end
        if not matrix then
            self:DrawModel()
            return
        end

        local bonePos = matrix:GetTranslation()
        local boneAng = matrix:GetAngles()

        local handPos, handAng, handScale
        if ArkKatanaEditing and ply == LocalPlayer() then
            local h = ArkKatanaEditing.hand
            handPos = Vector(h.x or 0, h.y or 0, h.z or 0)
            handAng = Angle(h.p or 0, h.w or 0, h.r or 0)
            handScale = tonumber(h.s) or 1
        elseif handEntry then
            -- Même résolution que GetEffectiveHandOffsets / GetEffectiveHandScale
            -- (entrée du modèle tenu, sinon _legacy), mais depuis l'entrée déjà
            -- trouvée plus haut et avec le Vector/Angle mis en cache.
            handPos, handAng = HandVectors(handEntry.hand)
            handScale = tonumber(handEntry.hand.s) or 1
        else
            -- Sans réglage perso : la place de référence de la skin (et sa
            -- taille), sinon le défaut commun — voir sh_katana_skins.lua.
            handPos, handAng = ArkKatanaSkins:GetHandOffsets(skinData)
            handScale = ArkKatanaSkins.GetReferenceScale
                and ArkKatanaSkins:GetReferenceScale(skinData, "hand") or 1
        end

        local finalPos, finalAng = LocalToWorld(handPos, handAng, bonePos, boneAng)

        self._skinCSM:SetPos(finalPos)
        self._skinCSM:SetAngles(finalAng)
        -- Taille reglee dans l'editeur (cle "s"). Rappele uniquement si la
        -- valeur change : SetModelScale recompose les bones du modele.
        --
        -- On compare a la derniere valeur qu'on a POSEE, pas a celle relue du
        -- moteur : GetModelScale rend un float32 (1.15 revient en
        -- 1.1499999761581421), l'egalite avec le double Lua echouait donc
        -- presque toujours et le garde ne gardait rien. Le champ vit sur
        -- l'entite : il disparait de lui-meme quand le modele est recree.
        if self._skinCSM._arkScaleApplied ~= handScale then
            self._skinCSM:SetModelScale(handScale, 0)
            self._skinCSM._arkScaleApplied = handScale
        end
        if self.ArkMarquerDessin then self:ArkMarquerDessin(self._skinCSM) end
        self._skinCSM:SetupBones()
        ArkKatanaSkins:DessinerPlace(self._skinCSM, skinData, "hand", ply)
    end

    function SWEP:OnRemove()
        if IsValid(self._skinCSM) then
            self._skinCSM:Remove()
            self._skinCSM = nil
        end
    end
end


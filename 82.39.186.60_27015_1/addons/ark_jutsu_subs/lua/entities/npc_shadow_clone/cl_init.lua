-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/npc_shadow_clone/cl_init.lua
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

include("shared.lua")

local VEC_ONE = Vector(1, 1, 1) -- defaut NW hoiste, jamais mute par les consommateurs

function ENT:Draw()
    self:DrawModel()

    -- closure creee une fois, lecture live (comportement identique au proxy materiel)
    self.GetPlayerColor = self.GetPlayerColor or function()
        return self:GetNWVector("PlayerColor", VEC_ONE)
    end

    -- retour de PVS : le moteur peut reconstruire l'etat client -> forcer re-application
    local dormant = self:IsDormant()
    if self._wasDormant and not dormant then
        self._lookDirty = true
    end
    self._wasDormant = dormant

    local now = CurTime()
    local doCheck = self._lookDirty or now >= (self._nextLookCheck or 0)
    local headInvalid = not IsValid(self.ArkCsHead)

    -- entre deux checks 5Hz : juste le re-arm bonemerge (pas cher)
    if not doCheck and not headInvalid then
        if not self.ArkCsHead:IsEffectActive(EF_BONEMERGE) then
            self.ArkCsHead:AddEffects(EF_BONEMERGE + EF_BONEMERGE_FASTCULL)
        end
        return
    end

    if doCheck then self._nextLookCheck = now + 0.2 end

    local headMdl = ARK_CORPS.Texte(self, "Ark_HeadModel")
    if headMdl == "" then return end

    -- branche creation / changement de modele : repasse toujours en entier
    local recreated = false
    if not IsValid(self.ArkCsHead) then
        local head = ClientsideModel(headMdl, RENDERGROUP_OPAQUE)
        if IsValid(head) then
            head:SetParent(self)
            -- FASTCULL avec le bonemerge, comme la tete des joueurs
            -- (cl_characters_ui.lua:73) et les accessoires
            -- (cl_accessories.lua:397). Sans lui, le moteur recalcule les os de
            -- la tete meme quand le clone est HORS ECRAN — et les clones se
            -- comptent par dizaines en guerre (multiclonage).
            head:AddEffects(EF_BONEMERGE + EF_BONEMERGE_FASTCULL)
            head:SetNoDraw(false)

            self.ArkCsHead = head

            self:CallOnRemove("Ark_CleanupHead", function(e)
                if IsValid(e.ArkCsHead) then e.ArkCsHead:Remove() end
            end)
            recreated = true
        end
    elseif self.ArkCsHead:GetModel() ~= headMdl then
        self.ArkCsHead:SetModel(headMdl)
        recreated = true
    end

    if not IsValid(self.ArkCsHead) then return end
    local head = self.ArkCsHead

    local sv   = self:GetNWVector("Ark_SkinColor", VEC_ONE)
    local eyeL = ARK_CORPS.Texte(self, "Ark_EyeSubMatL")
    local eyeR = ARK_CORPS.Texte(self, "Ark_EyeSubMatR")
    local hair = ARK_CORPS.Texte(self, "Ark_HairSubMat")

    -- Les flexes se lisent AVANT l'habillage pour partir dans le meme appel.
    -- La garde "une seule fois" reste : la valeur NW peut arriver apres la
    -- tete, donc on continue de la guetter a chaque check tant qu'elle manque.
    local flexes
    if not head.ArkFlexApplied then
        local flexJson = ARK_CORPS.Flexes(self)
        if flexJson ~= "" then
            flexes = util.JSONToTable(flexJson)
            if flexes then head.ArkFlexApplied = true end
        end
    end

    -- L'INDEX DE COIFFURE SE LIT ICI, ET PART DANS LE MEME APPEL. Il etait pose
    -- a la main plus bas, en brut : au-dela de la 184e coiffure la valeur est un
    -- index GLOBAL, pas un bodygroup, et SetBodygroup l'ignorait en silence — le
    -- clone portait alors le sous-modele 0, une coupe qui n'etait pas la sienne.
    -- La porte commune, elle, sait mettre le crane nu et monter le modele.
    local hairBGnw = ARK_CORPS.Entier(self, "Ark_HairBodygroup", -1)
    local hairBG = hairBGnw >= 0 and hairBGnw or nil

    -- dirty-guard : re-appliquer teinte + submaterials uniquement si une valeur NW a change
    -- (les flexes fraichement recues forcent aussi le passage : elles n'ont
    -- qu'une seule occasion d'etre posees)
    if recreated or self._lookDirty
        or self._svCache ~= sv
        or self._eyeLCache ~= eyeL or self._eyeRCache ~= eyeR
        or self._hairCache ~= hair
        or self._hairBGCache ~= hairBG
        or flexes then

        -- Porte unique : le clone est repeint par le meme code que la tete de
        -- son proprietaire, sinon chaque nouveaute (cicatrices, iris) serait a
        -- reporter ici a la main.
        -- Pas de corps : celui du clone est deja habille cote serveur (skin,
        -- bodygroups et sous-materiaux copies du joueur), lui passer le corps
        -- ecraserait cette copie par la teinte de peau.
        -- Pas d'owner non plus : le client n'a pas le joueur d'origine sous la
        -- main ici, donc ni pupille speciale ni teinte effective.
        ARK_HabillerTete(head, nil, {
            subMats = { eyes = { eyeL, eyeR }, hair = hair },
            skin    = sv,
            flexes  = flexes,
            hairBG  = hairBG,
        })

        self._svCache, self._eyeLCache, self._eyeRCache, self._hairCache = sv, eyeL, eyeR, hair
        self._hairBGCache = hairBG
        self._lookDirty = nil
    end

    if not head:IsEffectActive(EF_BONEMERGE) then
        head:AddEffects(EF_BONEMERGE + EF_BONEMERGE_FASTCULL)
    end
end


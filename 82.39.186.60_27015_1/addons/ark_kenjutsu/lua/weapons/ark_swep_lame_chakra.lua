-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_lame_chakra.lua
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
SWEP.PrintName = "Lame de Chakra"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_ninjapoing_1_2/arkaia_ninjapoing_1_2.mdl"
SWEP.Spawnable = true
SWEP.Damage = 40

if SERVER then
    util.AddNetworkString("Ark_ChakraBlades_Toggle")

    function SWEP:Deploy()
        local ply = self:GetOwner()
        if not IsValid(ply) then return true end

        net.Start("Ark_ChakraBlades_Toggle")
            net.WriteEntity(ply)
            net.WriteBool(true)
        net.SendPVS(ply:GetPos())

        ply:EmitSound("slayn/arkaia/arkaia_miscellaneous/chakra1.wav", 80, 100)

        ARK_ANIM:Play(ply, "ark_lame_chakra_deploy")

        return true
    end

    function SWEP:Holster()
        local ply = self:GetOwner()
        if IsValid(ply) then
            net.Start("Ark_ChakraBlades_Toggle")
                net.WriteEntity(ply)
                net.WriteBool(false)
            net.SendPVS(ply:GetPos())
        end
        return true
    end

    function SWEP:OnRemove()
        local ply = self:GetOwner()
        if IsValid(ply) then
            net.Start("Ark_ChakraBlades_Toggle")
                net.WriteEntity(ply)
                net.WriteBool(false)
            net.SendPVS(ply:GetPos())
        end
    end
end

if CLIENT then

    net.Receive("Ark_ChakraBlades_Toggle", function()
        local ply = net.ReadEntity()
        local enable = net.ReadBool()

        if not IsValid(ply) then return end

        if enable then
            local rhID = ply:LookupAttachment("anim_attachment_RH")
            if rhID and rhID > 0 then
                ParticleEffectAttach("arkaia_chakrablades", PATTACH_POINT_FOLLOW, ply, rhID)
            end

            local lhID = ply:LookupAttachment("anim_attachment_LH")
            if lhID and lhID > 0 then
                ParticleEffectAttach("arkaia_chakrablades", PATTACH_POINT_FOLLOW, ply, lhID)
            end
        else
            ply:StopParticles()
        end
    end)

    -- Placement d'une lame sur l'os de sa main (miroir pour la gauche).
    local function poseLame(pos, ang, mirror)
        local r = mirror and -1 or 1
        pos = pos + ang:Forward() * 3 + ang:Right() * (1 * r) + ang:Up() * -5
        ang:RotateAroundAxis(ang:Right(), 280)
        if mirror then
            ang:RotateAroundAxis(ang:Up(), 180)
        end

        return pos, ang
    end

    -- Lame DROITE : rendu sans reglage, et point de depart de l'editeur de
    -- position, qui l'evalue sur un os neutre (cf. ArkPlacementMain).
    function SWEP.ArkPoseMain(pos, ang)
        return poseLame(pos, ang, false)
    end

    -- Rend aussi la taille : celle reglee dans l'editeur pour la droite (qui
    -- passe par ArkPlacementMain), 1 pour la gauche, sans reglage propre.
    local function drawBladeAtHand(swep, owner, boneName, mirror)
        local boneid = owner:LookupBone(boneName)
        if not boneid then return end
        local matrix = owner:GetBoneMatrix(boneid)
        if not matrix then return end

        if not mirror then
            return swep:ArkPlacementMain(owner, matrix:GetTranslation(), matrix:GetAngles())
        end
        local pos, ang = poseLame(matrix:GetTranslation(), matrix:GetAngles(), true)
        return pos, ang, 1
    end

    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()

        if not IsValid(owner) then
            self:DrawModel()
            return
        end

        local rpos, rang, taille = drawBladeAtHand(self, owner, "ValveBiped.Bip01_R_Hand", false)
        if rpos then
            self:SetRenderOrigin(rpos)
            self:SetRenderAngles(rang)
            self:ArkPoserTaille(self, taille)
        end
        self:DrawModel()

        if not IsValid(self._lameChakraLeftCSM) or self._lameChakraLeftPath ~= self.WorldModel then
            if IsValid(self._lameChakraLeftCSM) then self._lameChakraLeftCSM:Remove() end
            self._lameChakraLeftCSM = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
            if IsValid(self._lameChakraLeftCSM) then
                self._lameChakraLeftCSM:SetNoDraw(true)
                -- lame de la main gauche : sa propre marque de dessin (catalyseurs)
                self._lameChakraLeftCSM._arkLameGauche = true
            end
            self._lameChakraLeftPath = self.WorldModel
        end

        local lpos, lang = drawBladeAtHand(self, owner, "ValveBiped.Bip01_L_Hand", true)
        if IsValid(self._lameChakraLeftCSM) and lpos then
            self._lameChakraLeftCSM:SetPos(lpos)
            self._lameChakraLeftCSM:SetAngles(lang)
            -- La lame gauche prend la meme taille que la droite.
            self:ArkPoserTaille(self._lameChakraLeftCSM, taille or 1)
            self._lameChakraLeftCSM:SetupBones()
            self._lameChakraLeftCSM:DrawModel()
        end
    end

    function SWEP:OnRemove()
        if IsValid(self._lameChakraLeftCSM) then
            self._lameChakraLeftCSM:Remove()
            self._lameChakraLeftCSM = nil
        end
        self._lameChakraLeftPath = nil
        return self.BaseClass.OnRemove(self)
    end
end


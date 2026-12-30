-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_eventail.lua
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
-- Ses clics font autre chose que frapper : pas d'enchainement ni de garde classiques.
SWEP.ArkClassicKenjutsu = false
SWEP.PrintName = "Eventail"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_arme_epouventail/arkaia_arme_epouventail.mdl"
SWEP.Spawnable = true
SWEP.Damage = 45

SWEP.HandOffsetForward  = 3
SWEP.HandOffsetRight    = 1
SWEP.HandOffsetUp       = -5
SWEP.HandRotRight       = 280
SWEP.HandRotUp          = 0
SWEP.HandRotForward     = 0

if CLIENT then
    -- Placement d'origine (champs HandOffset* / HandRot* ci-dessus). `t` est la
    -- table de l'arme : l'entite au rendu, la table enregistree pour l'editeur
    -- de position, qui l'evalue sur un os neutre.
    function SWEP.ArkPoseMain(pos, ang, t)
        pos = pos + ang:Forward() * t.HandOffsetForward
                  + ang:Right()   * t.HandOffsetRight
                  + ang:Up()      * t.HandOffsetUp

        ang:RotateAroundAxis(ang:Right(),   t.HandRotRight)
        ang:RotateAroundAxis(ang:Up(),      t.HandRotUp)
        ang:RotateAroundAxis(ang:Forward(), t.HandRotForward)
        return pos, ang
    end

    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()

        if IsValid(owner) then
            local boneid = owner:LookupBone("ValveBiped.Bip01_R_Hand")
            if boneid then
                local matrix = owner:GetBoneMatrix(boneid)
                if matrix then
                    -- Position et taille reglees dans l'editeur, sinon le
                    -- placement d'origine ci-dessus.
                    local pos, ang, taille = self:ArkPlacementMain(owner,
                        matrix:GetTranslation(), matrix:GetAngles())

                    self:SetRenderOrigin(pos)
                    self:SetRenderAngles(ang)
                    self:ArkPoserTaille(self, taille)
                end
            end
        end

        self:DrawModel()
    end
end

function SWEP:PrimaryAttack()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    if not ply:GetNWBool("InKenjutsu", false) then return end
    if self:ArkPorteurEntrave(ply) then return end

    -- Cooldown cote JOUEUR : survit au holster/redraw (self.NextAttack, lui, est
    -- remis a zero par Deploy -> reset exploitable) et empeche le spam.
    if CurTime() < (ply.Ark_Eventail_NextPrimary or 0) then return end

    local cfg = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig("ark_swep_eventail") or nil
    local cd  = (cfg and cfg.primaryCooldown) or 2

    local delay = self.AttackDelay
    if ply.Ark_Runtime and ply.Ark_Runtime.AttackSpeedBonus then
        delay = delay * (1 - math.min(ply.Ark_Runtime.AttackSpeedBonus, 0.8))
    end

    ply.Ark_Eventail_NextPrimary = CurTime() + cd
    self:SetNextPrimaryFire(CurTime() + cd)
    self:SetNextSecondaryFire(CurTime() + delay)
    self.NextAttack = CurTime() + delay

    ply:SetAnimation(PLAYER_ATTACK1)
    self:SendWeaponAnim(ACT_VM_HITCENTER)

    if SERVER then

        if ARK_ANIM and ARK_ANIM.Play then
            ARK_ANIM:Play(ply, "ark_eventail_atk1")
        end
        local rawSeq = ARK_ANIM and ARK_ANIM.Sequences and ARK_ANIM.Sequences["ark_eventail_atk1"]
        if rawSeq then
            local seqId = ply:LookupSequence(rawSeq)
            if seqId and seqId >= 0 then
                local dur = ply:SequenceDuration(seqId)
                ply:SetNWString("Ark_AttackAnim", rawSeq)
                ply:SetNWFloat("Ark_AttackEnd", CurTime() + (dur or 0.8))
            end
        end

        ply:EmitSound("slayn/arkaia/arkaia_futon/futon2.wav", 80, 100)

        local startPos = ply:GetShootPos()
        local aim = ply:GetAimVector()
        local projPos = startPos + aim * 50

        local proj = ents.Create("info_particle_system")
        if IsValid(proj) then
            proj:SetKeyValue("effect_name", "arkaia_futon_slash_2")
            proj:SetPos(projPos)
            proj:SetAngles(ply:GetAngles())
            proj:Spawn()
            proj:Activate()
            proj:Fire("Start")

            local speed = 1500
            local maxDist = 800
            local traveled = 0
            local hitTargets = {}
            local tickRate = 0.05

            -- Capturé AVANT le timer : le SWEP (self) peut devenir NULL en cours de vol
            -- (holster/switch/drop) -> self:GetClass() crashait dans le callback.
            local swepClass = self:GetClass()
            local baseDmg   = self.Damage or 250

            timer.Create("Ark_FutonSlash_" .. ply:SteamID() .. "_" .. CurTime(), tickRate, math.ceil(maxDist / (speed * tickRate)), function()
                if not IsValid(proj) then return end
                if not IsValid(ply) then proj:Remove() return end

                local move = aim * speed * tickRate
                traveled = traveled + speed * tickRate
                proj:SetPos(proj:GetPos() + move)

                local nearby = ents.FindInSphere(proj:GetPos(), 80)
                for _, ent in ipairs(nearby) do
                    if IsValid(ent) and ent ~= ply and (ent:IsPlayer() or ent:IsNPC()) and not hitTargets[ent] then
                        hitTargets[ent] = true

                        local liveCfg = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig(swepClass) or nil
                        local dmg = (liveCfg and liveCfg.damage) or baseDmg
                        if CombatDamage and CombatDamage.ApplyKenjutsu then
                            CombatDamage:ApplyKenjutsu(ply, ent, dmg)
                        else
                            local d = DamageInfo()
                            d:SetDamage(dmg)
                            d:SetAttacker(ply)
                            d:SetInflictor(IsValid(self) and self or proj)
                            d:SetDamageType(DMG_SLASH)
                            ent:TakeDamageInfo(d)
                        end

                        local dir = aim * 400
                        dir.z = 100
                        -- 19/12 : poussee commune (camp, joueur interdit, immunite au recul)
                        if ARK_ApplyKnockback then ARK_ApplyKnockback(ent, dir, ply) end
                    end
                end

                if traveled >= maxDist then
                    proj:Fire("Stop")
                    proj:Remove()
                end
            end)

            timer.Simple(3, function()
                if IsValid(proj) then proj:Remove() end
            end)
        end
    end
end

function SWEP:SecondaryAttack()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    if ply:GetNWInt("Ark_SelectedSlot", 0) > 0 then return end
    if not ply:GetNWBool("InKenjutsu", false) then return end
    if self:ArkPorteurEntrave(ply) then return end

    -- Cooldown cote JOUEUR : survit au holster/redraw + empeche le spam de l'AoE.
    if CurTime() < (ply.Ark_Eventail_NextSecondary or 0) then return end

    local cfg = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig("ark_swep_eventail") or nil
    local cd  = (cfg and cfg.secondaryCooldown) or 5

    local delay = self.AttackDelay
    if ply.Ark_Runtime and ply.Ark_Runtime.AttackSpeedBonus then
        delay = delay * (1 - math.min(ply.Ark_Runtime.AttackSpeedBonus, 0.8))
    end

    ply.Ark_Eventail_NextSecondary = CurTime() + cd
    self:SetNextSecondaryFire(CurTime() + cd)
    self:SetNextPrimaryFire(CurTime() + delay)
    self.NextAttack = CurTime() + delay

    ply:SetAnimation(PLAYER_ATTACK1)
    self:SendWeaponAnim(ACT_VM_HITCENTER)

    if SERVER then

        if ARK_ANIM and ARK_ANIM.Play then
            ARK_ANIM:Play(ply, "ark_eventail_atk2")
        end
        local rawSeq = ARK_ANIM and ARK_ANIM.Sequences and ARK_ANIM.Sequences["ark_eventail_atk2"]
        if rawSeq then
            local seqId = ply:LookupSequence(rawSeq)
            if seqId and seqId >= 0 then
                local dur = ply:SequenceDuration(seqId)
                ply:SetNWString("Ark_AttackAnim", rawSeq)
                ply:SetNWFloat("Ark_AttackEnd", CurTime() + (dur or 0.8))
            end
        end

        ply:EmitSound("slayn/arkaia/arkaia_futon/futon4.wav", 85, 100)

        local hurricane = ents.Create("info_particle_system")
        if IsValid(hurricane) then
            hurricane:SetKeyValue("effect_name", "arkaia_futon_ouragan_2")
            hurricane:SetPos(ply:GetPos())
            hurricane:SetParent(ply)
            hurricane:Spawn()
            hurricane:Activate()
            hurricane:Fire("Start")

            timer.Simple(2.5, function()
                if IsValid(hurricane) then
                    hurricane:Fire("Stop")
                    hurricane:Remove()
                end
            end)
        end

        local radius = 350
        local damage = 100
        local targets = ents.FindInSphere(ply:GetPos(), radius)

        for _, ent in ipairs(targets) do
            if IsValid(ent) and ent ~= ply and (ent:IsPlayer() or ent:IsNPC()) then

                if CombatDamage and CombatDamage.ApplyKenjutsu then
                    CombatDamage:ApplyKenjutsu(ply, ent, damage)
                else
                    local d = DamageInfo()
                    d:SetDamage(damage)
                    d:SetAttacker(ply)
                    d:SetInflictor(self)
                    d:SetDamageType(DMG_SLASH)
                    ent:TakeDamageInfo(d)
                end

                local dir = (ent:GetPos() - ply:GetPos()):GetNormalized()
                dir.z = 0.4
                dir:Normalize()
                -- 19/12 : poussee commune (camp, joueur interdit, immunite au recul)
                if ARK_ApplyKnockback then ARK_ApplyKnockback(ent, dir * 800 + Vector(0, 0, 300), ply) end
            end
        end
    end
end


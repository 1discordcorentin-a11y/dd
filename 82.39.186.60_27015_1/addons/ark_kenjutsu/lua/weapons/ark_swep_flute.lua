-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_flute.lua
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
SWEP.PrintName = "Flûte à Son"
SWEP.WorldModel = "models/arkaia/slayn/1124/music/flute/woodflute.mdl"
SWEP.Spawnable = true
SWEP.Damage = 250

SWEP.HandOffsetForward  = 5
SWEP.HandOffsetRight    = 2
SWEP.HandOffsetUp       = 0
SWEP.HandRotRight       = 90
SWEP.HandRotUp          = 0
SWEP.HandRotForward     = 0

SWEP.ModelScale = 1.5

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
        local taille = 1

        if IsValid(owner) then
            local boneid = owner:LookupBone("ValveBiped.Bip01_R_Hand")
            if boneid then
                local matrix = owner:GetBoneMatrix(boneid)
                if matrix then
                    -- Position et taille reglees dans l'editeur, sinon le
                    -- placement d'origine ci-dessus.
                    local pos, ang
                    pos, ang, taille = self:ArkPlacementMain(owner,
                        matrix:GetTranslation(), matrix:GetAngles())

                    self:SetRenderOrigin(pos)
                    self:SetRenderAngles(ang)
                end
            end
        end

        -- Taille propre de la flute, multipliee par celle de l'editeur.
        self:ArkPoserTaille(self, (self.ModelScale or 1) * taille)

        self:DrawModel()
    end
end

function SWEP:PrimaryAttack()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    if not ply:GetNWBool("InKenjutsu", false) then return end
    if self:ArkPorteurEntrave(ply) then return end

    -- Cooldown cote JOUEUR : survit au holster/redraw (self.NextAttack est remis
    -- a zero par Deploy -> reset exploitable) et empeche le spam.
    if CurTime() < (ply.Ark_Flute_NextPrimary or 0) then return end

    local cfg = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig("ark_swep_flute")
    local liveDamage = (cfg and cfg.damage) or self.Damage or 250
    local liveRange = (cfg and cfg.range) or self.Range or 300
    local liveDelay = (cfg and cfg.attackDelay) or self.AttackDelay or 1.2
    local cd = (cfg and cfg.primaryCooldown) or 2

    local delay = liveDelay
    if ply.Ark_Runtime and ply.Ark_Runtime.AttackSpeedBonus then
        delay = delay * (1 - math.min(ply.Ark_Runtime.AttackSpeedBonus, 0.8))
    end

    ply.Ark_Flute_NextPrimary = CurTime() + cd
    self:SetNextPrimaryFire(CurTime() + cd)
    self:SetNextSecondaryFire(CurTime() + delay)
    self.NextAttack = CurTime() + delay

    ply:SetAnimation(PLAYER_ATTACK1)
    self:SendWeaponAnim(ACT_VM_HITCENTER)

    if SERVER then

        if ARK_ANIM and ARK_ANIM.Play then
            ARK_ANIM:Play(ply, "arkaia_act_flute")
        end

        ply:EmitSound("slayn/arkaia/arkaia_raimei/raimei2.wav", 85, math.random(90, 120))

        for _, fx in ipairs({"arkaia_raimei_sound_5", "arkaia_1_sound_slash"}) do
            local p = ents.Create("info_particle_system")
            if IsValid(p) then
                p:SetKeyValue("effect_name", fx)
                p:SetPos(ply:GetPos())
                p:SetParent(ply)
                p:Spawn()
                p:Activate()
                p:Fire("Start")
                timer.Simple(2, function()
                    if IsValid(p) then p:Remove() end
                end)
            end
        end

        local startPos = ply:GetShootPos()
        local aim = ply:GetAimVector()
        local range = liveRange
        local damage = liveDamage

        local targets = ents.FindInSphere(startPos + aim * (range / 2), range)
        for _, ent in ipairs(targets) do
            if ent == ply then continue end
            if not (ent:IsPlayer() or ent:IsNPC()) then continue end

            local dir = (ent:GetPos() - ply:GetPos()):GetNormalized()
            if dir:Dot(aim) < 0.5 then continue end

            -- 08/12 (Toshi) : degats de jutsu, plus physiques (kenjutsu). jutsu_id pose : jamais compte comme la
            -- derniere technique lancee (sv_damage.lua, reroute du type et bonus par technique).
            if CombatDamage and CombatDamage.ApplyJutsu then
                CombatDamage:ApplyJutsu(ply, ent, damage, nil, { jutsu_id = "ark_swep_flute" })
            else
                local d = DamageInfo()
                d:SetDamage(damage)
                d:SetAttacker(ply)
                d:SetInflictor(self)
                d:SetDamageType(DMG_SONIC)
                ent:TakeDamageInfo(d)
            end

            local pushDir = (ent:GetPos() - ply:GetPos()):GetNormalized()
            pushDir.z = 0.2
            pushDir:Normalize()
            -- 19/12 : poussee commune (camp, joueur interdit, immunite au recul)
            if ARK_ApplyKnockback then ARK_ApplyKnockback(ent, pushDir * 300, ply) end
        end

    end
end

-- Le clic droit lance aussi la technique selectionnee. Une fois cette technique
-- partie (elle est en recharge), il redevient celui de la flute, sans avoir a
-- ranger la technique.
local function TechniqueLancee(ply)
    if SERVER then
        local cle = ply.CurrentSelectedJutsu
        return cle ~= nil and cle ~= "" and ARK_IsOnCooldown ~= nil and ARK_IsOnCooldown(ply, cle) == true
    end
    local C = ARK_COMBAT
    local slot = C and C.SelectedSlot or 0
    local cle = slot > 0 and C.EquippedJutsus and C.EquippedJutsus[slot]
    local fin = cle and C.Cooldowns and C.Cooldowns[cle]
    -- 08/12/2026 : sans emplacement choisi cote client, `fin` vaut false (pas nil) : comparer false a un nombre
    -- plantait le clic droit (erreur client ligne 176). On ne compare qu'un vrai horaire de recharge.
    return isnumber(fin) and fin > CurTime()
end

function SWEP:SecondaryAttack()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    if ply:GetNWInt("Ark_SelectedSlot", 0) > 0 and not TechniqueLancee(ply) then return end
    if not ply:GetNWBool("InKenjutsu", false) then return end
    if self:ArkPorteurEntrave(ply) then return end

    -- Cooldown cote JOUEUR : survit au holster/redraw + empeche le spam de l'AoE.
    if CurTime() < (ply.Ark_Flute_NextSecondary or 0) then return end

    local cfg = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig("ark_swep_flute")
    local liveDelay = (cfg and cfg.attackDelay) or self.AttackDelay or 1.2
    local liveRadius = (cfg and cfg.secondaryRadius) or 250
    local liveDamage = (cfg and cfg.secondaryDamage) or 200
    local cd = (cfg and cfg.secondaryCooldown) or 4

    local delay = liveDelay * 1.5
    if ply.Ark_Runtime and ply.Ark_Runtime.AttackSpeedBonus then
        delay = delay * (1 - math.min(ply.Ark_Runtime.AttackSpeedBonus, 0.8))
    end

    ply.Ark_Flute_NextSecondary = CurTime() + cd
    self:SetNextSecondaryFire(CurTime() + cd)
    self:SetNextPrimaryFire(CurTime() + delay)
    self.NextAttack = CurTime() + delay

    ply:SetAnimation(PLAYER_ATTACK1)
    self:SendWeaponAnim(ACT_VM_HITCENTER)

    if SERVER then

        if ARK_ANIM and ARK_ANIM.Play then
            ARK_ANIM:Play(ply, "arkaia_act_flute")
        end

        ply:EmitSound("slayn/arkaia/arkaia_raimei/raimei6.wav", 90, 70)

        local p = ents.Create("info_particle_system")
        if IsValid(p) then
            p:SetKeyValue("effect_name", "arkaia_raimei_sound_5")
            p:SetPos(ply:GetPos())
            p:SetParent(ply)
            p:Spawn()
            p:Activate()
            p:Fire("Start")
            timer.Simple(2, function()
                if IsValid(p) then p:Remove() end
            end)
        end

        local radius = liveRadius
        local damage = liveDamage

        local targets = ents.FindInSphere(ply:GetPos(), radius)
        for _, ent in ipairs(targets) do
            if ent == ply then continue end
            if not (ent:IsPlayer() or ent:IsNPC()) then continue end

            -- 08/12 (Toshi) : degats de jutsu, plus physiques (kenjutsu). jutsu_id pose : jamais compte comme la
            -- derniere technique lancee (sv_damage.lua, reroute du type et bonus par technique).
            if CombatDamage and CombatDamage.ApplyJutsu then
                CombatDamage:ApplyJutsu(ply, ent, damage, nil, { jutsu_id = "ark_swep_flute" })
            else
                local d = DamageInfo()
                d:SetDamage(damage)
                d:SetAttacker(ply)
                d:SetInflictor(self)
                d:SetDamageType(DMG_SONIC)
                ent:TakeDamageInfo(d)
            end

            local dir = (ent:GetPos() - ply:GetPos()):GetNormalized()
            dir.z = 0.3
            dir:Normalize()
            -- 19/12 : poussee commune (camp, joueur interdit, immunite au recul)
            if ARK_ApplyKnockback then ARK_ApplyKnockback(ent, dir * 500 + Vector(0, 0, 150), ply) end
        end

    end
end


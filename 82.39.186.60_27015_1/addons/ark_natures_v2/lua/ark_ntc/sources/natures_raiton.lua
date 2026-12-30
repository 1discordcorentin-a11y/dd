-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sources/natures_raiton.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- FICHIER GENERE, ne pas modifier a la main : texte de ark_ntc/natures/Raiton.lua, lu par ARK_NTC.LireSource.
-- Un client de serveur dedie ne relit pas par file.Read un fichier recu par AddCSLuaFile : il recoit ce module.
-- Regenerer apres tout changement du source : natures_lab/outils/generer_sources_ntc.py (Labo_GMod).
return [=[
-- ───────────────────────────────────────────────────────────────
-- © Copyright Arkaïa — Tous droits réservés
-- Hébergé par Safehost — arkaia-community.com
-- Toute reproduction, distribution ou modification de ce code est
-- strictement interdite sans autorisation écrite préalable de Slayn.
-- ───────────────────────────────────────────────────────────────

-- Raiton stack system is now handled by RaitonStack passif
-- See: Shared/modules/passif/passifs/raiton_stack.lua
-- Use pVictim:AddRaitonStack(nAmount, pAttacker, oSkill) to add stacks

NW.AddNWString("Raiton_10::Camera")
NW.AddNWString("Raiton_10::Control")

BaseSkill("Raiton_01")
    :SetTags({"SKILL", "NINJUTSU", "NATURE", "RAITON"})
    :SetName("None")
    :SetIcon("./assets/arkaia/skills/T_Skills_006_bt.png")
    :SetDescription("None")
    :SetRequirements({})
    :SetRank("D")
    :SetX(0)
    :SetY(3)
    :SetParents({ "Taijutsu_03" })
    :SetMudras({ "serpent", "lievre" })
    :RegisterStats({
        DamagePerTick = {sLabel = "Dégâts/tick", sDescription = "Dégâts par tick du rayon", aDefault = 20},
        HitCooldown = {sLabel = "CD entre hits", sDescription = "Cooldown entre hits sur une même cible (ms)", aDefault = 200},
        RaitonStacks = {sLabel = "Stacks Raiton", sDescription = "Stacks Raiton appliquées par déclenchement", aDefault = 1},
    })
    :SetSkill(function(SKILL)
        if Server then
            function SKILL:Execute()
                local pOwner = self:GetOwner()
                pOwner:Anim("arkaia-game::Defend_CustomMan_Ninjutsu_DLCNJ05_Start", { sSlot = "DynamicAK", nBlendOut = 0.4 })
                pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Raiton_Impact__ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_01_ASD", {nDelay = 0.3})

                Wait(0.5, function()
                    pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_D_Rayon_Instantane__ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_02_ASD", {bLoop = true, nTime = 0.7})

                    local oBP = Blueprint(Vector(), Rotator(), "arkaia-game::BP_Parent", CollisionType.NoCollision)
                    oBP:SetDimension(pOwner:GetDimension())
                    oBP:CallBlueprintEvent("SetLocation", Vector(1000, 0, 0))
                    oBP:CallBlueprintEvent("SetBone", "LeftHand")
                    oBP:SetValue("Character", pOwner, true)
                    oBP.GM_pOwner = pOwner

                    Wait(1, function()
                        oBP:Destroy()
                    end)

                    local eHitBox = pOwner:AOIHitBox({
                        tPos = Vector(0, 0, 0),
                        tRot = Rotator(),
                        tSize = Vector(1000, 20, 20),
                        nTime = 1,  -- matches oBP lifetime (Wait(1, function() oBP:Destroy() end))
                        bWorld = true,
                        eAttachEntity = oBP,
                        bCheckOcclusion = true,
                    })
                    pOwner:Particle("arkaia-game::Ns_Raiton_Rang_D_start", { tPos = Vector(15, -15, 0), sBone = "LeftHand" })
                    oBP:Particle("arkaia-game::Ns_Raiton_Rang_D", { tPos = Vector(-1000, 0, 0), tAng = Rotator(0, 90, 0) })

                    pOwner:ScreenShake(2)

                    eHitBox.OnHit = function(_, pVictim, tPos, tResult)
                        if tResult.bIsOccluded then
                            return
                        end
                        if _.tHits[pVictim] and _.tHits[pVictim] >= Server.GetTime() then return end
                        _.tHits[pVictim] = Server.GetTime() + self:GetStat("HitCooldown")

                        self:Hit(pVictim)
                    end

                    eHitBox:Launch()

                    -- Cleanup quand oBP meurt prématurément
                    oBP:Subscribe("Destroy", function()
                        if eHitBox:IsValid() then eHitBox:Destroy() end
                    end)

                    self.GM_tHits = {}

                    Wait(0.5, function()
                        self:End()
                    end)
                end)
            end

            function SKILL:OnGuardDamage()
                return self:GetStat("DamagePerTick")
            end

            function SKILL:OnHit(pVictim)
                self:Damage(pVictim, self:GetStat("DamagePerTick"))
                if not pVictim:IsValidTimer("Raiton_01_Hit") then
                    pVictim:Particle("arkaia-game::NS_Raiton_Rang_C_Hit", { tPos = Vector(0, 0, -80), sID = "Raiton_01_Hit", nTime = -1 })
                end

                pVictim:CreateTimer("Raiton_01_Hit", 1, 1, function()
                    pVictim:StopParticle("Raiton_01_Hit")
                end)

                self.GM_tHits[pVictim] = self.GM_tHits[pVictim] or 0
                self.GM_tHits[pVictim] = self.GM_tHits[pVictim] + 1

                if self.GM_tHits[pVictim] == 1 or self.GM_tHits[pVictim] == 5 then
                    pVictim:AddRaitonStack(self:GetStat("RaitonStacks"), self:GetOwner(), self)
                end
            end
        end
    end)

if Client then
    BindClassValueChange("Blueprint", "Character", function(self, _, eCharacter)
        self:CallBlueprintEvent("SetCharacter", eCharacter)
        self:CallBlueprintEvent("SetLocal", true or eCharacter:HasNetworkAuthority())
    end)
end

BaseSkill("Raiton_02")
    :SetTags({"SKILL", "NINJUTSU", "NATURE", "RAITON"})
    :SetName("None")
    :SetIcon("./assets/arkaia/skills/T_Skills_006_bt.png")
    :SetDescription("None")
    :SetRequirements({})
    :SetRank("D")
    :SetX(0)
    :SetY(3)
    :SetParents({ "Taijutsu_03" })
    :SetMudras({ "dragon", "serpent" })
    :RegisterStats({
        Damage = {sLabel = "Dégâts", sDescription = "Dégâts infligés à l'impact", aDefault = 100},
        LaunchSpeed = {sLabel = "Vitesse", sDescription = "Vitesse du projectile", aDefault = 3000},
        AoERadius = {sLabel = "Rayon AoE", sDescription = "Rayon de la zone d'impact", aDefault = 150},
        RaitonStacks = {sLabel = "Stacks Raiton", sDescription = "Stacks Raiton appliquées", aDefault = 1},
    })
    :SetSkill(function(SKILL)
        if Server then
            function SKILL:Execute()
                local pOwner = self:GetOwner()
                pOwner:Anim("arkaia-game::Shoot_CustomMan_Ninjutsu_LightningStrike", { sSlot = "DynamicAK", nBlendOut = 1 })

                Wait(0.15, function()
                    pOwner:Particle("arkaia-game::NS_Raiton_Hand_Rang_B_Start", { tPos = Vector(0, 0, 0), sBone = "LeftHand", nTime = 0.5, bInstantDestroy = true })
                end)

                Wait(0.5, function()
                    pOwner:ScreenShake(4)
                    pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_D_Boule_Fulgurante__DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_01_ASD", {nStart = 0.2})

                    local eHitBox = pOwner:AOIHitBox({
                        tPos = Vector(100, 0, 40),
                        tRot = Rotator(),
                        tSize = Vector(60, 60, 60),
                        nTime = 5,
                        bNoAttach = true,
                        bWorld = true,
                    })
                    eHitBox:SetVelocity(pOwner:GetControlRotation():GetForwardVector() * self:GetStat("LaunchSpeed"))
                    eHitBox:AttachParticle("arkaia-game::NS_Raiton_Hand_Rang_D", { nTime = -1, tAng = Rotator(0, 90, 0), bInstantDestroy = true, bDetachOnDestroy = true })

                    eHitBox.OnHit = function(_, pVictim, tPos, tResult)
                        _:OnHitWorld(tPos, tResult, true)
                    end
                    eHitBox.OnHitWorld = function(_, tPos, tResult, bPlayer)
                        GM:ApplyZone(pOwner, tPos, self:GetStat("AoERadius"), nil, function(pVictim)
                            self:Hit(pVictim)
                        end)

                        if not bPlayer then
                            local tAng = tResult.tTrace.Normal:ToOrientationRotator()
                            tAng:RotateArroundAxis(Vector(0, 1, 0), 90)
                            _:Particle("arkaia-game::NS_Raiton_Decal_01", { bNoRelative = true, tPos = tResult.tTrace.ImpactPoint, tAng = tAng, nTime = 3, tParameters = { Duration = 3 } })
                        end

                        _:Particle("arkaia-game::VFX__Gryfs__VFX__Natures__Raiton_02__Rang_D__NS_Raiton_Rang_D_Hit", { nTime = 0.1, tPos = tResult.tTrace.ImpactPoint + tResult.tTrace.Normal:ToOrientationRotator():GetForwardVector() * 20, bNoRelative = true, bNoAttach = true })
                        _:Destroy()
                    end
                    eHitBox.OnDestroy = function(_)
                        _:Sound("arkaia-game::ArkaiaSFX__Raiton__Raiton_Impact__ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_07_ASD", {bNoAttach = true, nStart = 0.2})
                    end

                    eHitBox:Launch()

                    Wait(0.5, function()
                        self:End()
                    end)
                end)
            end

            function SKILL:OnHit(pVictim)
                self:Damage(pVictim, self:GetStat("Damage"))
                pVictim:AddRaitonStack(self:GetStat("RaitonStacks"), self:GetOwner(), self)
                pVictim:Particle("arkaia-game::VFX__Gryfs__VFX__Natures__Raiton_02__Rang_D__NS_Raiton_Rang_D_Hit",{ tPos = Vector(0, 0, -80), sID = "Raiton_02_Hit", nTime = 1 })
                --pVictim:Sound("katon_impact", {nVolume = 0.5})
                --pVictim:Burn(self:GetOwner(), {nTime = 3})
            end
        end
    end)

BaseSkill("Raiton_03")
    :SetTags({"SKILL", "NINJUTSU", "NATURE", "RAITON"})
    :SetName("None")
    :SetIcon("./assets/arkaia/skills/T_Skills_006_bt.png")
    :SetDescription("None")
    :SetRequirements({})
    :SetRank("D")
    :SetX(0)
    :SetY(3)
    :SetParents({ "Taijutsu_03" })
    :SetMudras({ "serpent", "rat", "chien" })
    :RegisterStats({
        Damage = {sLabel = "Dégâts", sDescription = "Dégâts infligés dans la zone", aDefault = 50},
        AoERadius = {sLabel = "Rayon AoE", sDescription = "Rayon de la zone d'impact", aDefault = 600},
        RaitonStacks = {sLabel = "Stacks Raiton", sDescription = "Stacks Raiton appliquées", aDefault = 1},
    })
    :SetSkill(function(SKILL)
        if Server then
            function SKILL:CanExecute()
                return not self:GetOwner():IsFalling()
            end

            function SKILL:Execute()
                local pOwner = self:GetOwner()
                pOwner:Anim("arkaia-game::Attack_CustomMan_Ninjutsu_LightningBlade_Charge_Lv1", { sSlot = "DynamicAK" })
                pOwner:Particle("arkaia-game::NS_Raiton_Hand_Rang_C", { sBone = "RightHand", nTime = 0.3 })
                --pOwner:Sound("arkaia-game::zone_fulg_loop", {bNoAttach = true, nVolume = 1.5, bLoop = true, nTime = 2.5, nDelay = 0.3})
                Wait(0.3, function()
                    pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_C_Zone_Fulgurante__DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_03_ASD", {bNoAttach = true})
                    pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_D_Rayon_Instantane__ELECZap_Magic_Energy_Beam_Spell__Electricity__Zap__Start__Run__Stop_02_ASD", {bNoAttach = true, nTime = 1.5, nPitch = 1.1})
                    pOwner:ScreenShake(5)
                    pOwner:Particle("arkaia-game::VFX__Gryfs__VFX__Natures__Raiton__Raiton_Rang_C__NS_Raiton_Rang_C", { bNoAttach = true })
                    pOwner:Particle("arkaia-game::NS_Raiton_Decal_02", { tPos = Vector(0, 0, -50), tAng = Rotator(), bNoAttach = true, nTime = 3, tParameters = {Size = 1, Duration = 3} })
                    pOwner:ApplyZone(self:GetStat("AoERadius"), nil, function(pVictim)
                        self:Hit(pVictim)
                    end)
                    self:End()
                end)
            end

            function SKILL:OnHit(pVictim)
                self:Damage(pVictim, self:GetStat("Damage"))
                pVictim:Particle("arkaia-game::NS_Raiton_Rang_C_Hit",{ tPos = Vector(0, 0, -80), sID = "Raiton_03_Hit", nTime = 1 })
                pVictim:AddRaitonStack(self:GetStat("RaitonStacks"), self:GetOwner(), self)
                pVictim:ScreenShake(5)
            end
        end
    end)

BaseSkill("Raiton_04")
    :SetTags({"SKILL", "NINJUTSU", "NATURE", "RAITON"})
    :SetName("None")
    :SetIcon("./assets/arkaia/skills/T_Skills_006_bt.png")
    :SetDescription("None")
    :SetRequirements({})
    :SetRank("D")
    :SetX(0)
    :SetY(3)
    :SetParents({ "Taijutsu_03" })
    :SetMudras({ "singe", "cheval", "serpent" })
    :RegisterStats({
        FirstHitDamage = {sLabel = "Dégâts 1er hit", sDescription = "Dégâts infligés au premier tick sur une cible", aDefault = 15},
        DamagePerTick = {sLabel = "Dégâts/tick", sDescription = "Dégâts par tick de la ruée", aDefault = 5},
        HitCooldown = {sLabel = "CD entre hits", sDescription = "Cooldown entre hits sur une même cible (ms)", aDefault = 200},
        HitsPerStack = {sLabel = "Hits par stack", sDescription = "Nombre de hits nécessaires pour appliquer une stack", aDefault = 4},
        RaitonStacks = {sLabel = "Stacks Raiton", sDescription = "Stacks Raiton appliquées par déclenchement", aDefault = 1},
    })
    :SetSkill(function(SKILL)
        if Server then
            function SKILL:Execute()
                local pOwner = self:GetOwner()
                pOwner:Anim("arkaia-game::Attack_CustomMan_Attack_SSp_MDRFan_cmb_04",
                    { sSlot = "DynamicAK", nBlendOut = 0.6 })

                self.GM_tHits = {}

                Wait(0.3, function()
                    local eHitBox = pOwner:AOIHitBox({
                        tPos = Vector(950, 0, 40),
                        tRot = Rotator(),
                        tSize = Vector(950, 200, 110),
                        nTime = 2,
                        bNoAttach = true,
                        bCheckOcclusion = true,
                    })
                    -- Loop sound attaché (continue tant que le hitbox vit)
                    eHitBox:AttachSound("arkaia-game::ArkaiaSFX__Raiton__Rang_S_Revetement_De_Foudre__DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD", {bLoop = true, nPitch = 1.1, nVolume = 1.5})

                    eHitBox.OnHit = function(_, pVictim, tPos, tResult)
                        if tResult.bIsOccluded then
                            return
                        end
                        
                        if _.tHits[pVictim] and _.tHits[pVictim] >= Server.GetTime() then return end
                        _.tHits[pVictim] = Server.GetTime() + self:GetStat("HitCooldown")

                        self.GM_tHits[pVictim] = (self.GM_tHits[pVictim] or 0) + 1
                        self:Hit(pVictim)
                    end

                    eHitBox:Launch()
                    -- Zap sound one-shot au spawn (après Launch pour que _tAOIPlayers soit set)
                    eHitBox:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_C_Ruee_Fulgurante__ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_03_ASD")

                    pOwner:ScreenShake(4)
                    pOwner:Particle("arkaia-game::VFX__Gryfs__VFX__Natures__Raiton_02__raiton_Rang_C__NS_Raiton_Rang_C", { tPos = Vector(80, 0, -50), tAng = Rotator(0, -90, 0), bNoAttach = true })
                    self:End()
                end)
            end

            function SKILL:OnGuardDamage(pVictim)
                local bFirstHit = self.GM_tHits[pVictim] == 1
                return bFirstHit and self:GetStat("FirstHitDamage") or self:GetStat("DamagePerTick")
            end

            function SKILL:OnHit(pVictim)
                local bFirstHit = self.GM_tHits[pVictim] == 1
                local nDamage = bFirstHit and self:GetStat("FirstHitDamage") or self:GetStat("DamagePerTick")
                self:Damage(pVictim, nDamage)
                pVictim:ScreenShake(5)
                if not pVictim:IsValidTimer("Raiton_04_Hit") then
                    pVictim:Particle("arkaia-game::NS_Raiton_Rang_C_Hit", { tPos = Vector(0, 0, -80), sID = "Raiton_04_Hit", nTime = -1 })
                end

                pVictim:CreateTimer("Raiton_04_Hit", 1, 1, function()
                    pVictim:StopParticle("Raiton_04_Hit")
                end)

                if self.GM_tHits[pVictim] % self:GetStat("HitsPerStack") == 1 then
                    pVictim:AddRaitonStack(self:GetStat("RaitonStacks"), self:GetOwner(), self)
                end
            end
        end
    end)

BaseSkill("Raiton_05")
    :SetTags({"SKILL", "NINJUTSU", "NATURE", "RAITON"})
    :SetName("None")
    :SetIcon("./assets/arkaia/skills/T_Skills_006_bt.png")
    :SetDescription("None")
    :SetRequirements({})
    :SetRank("D")
    :SetX(0)
    :SetY(3)
    :SetParents({ "Taijutsu_03" })
    :SetMudras({ "serpent", "chevre", "coq", "cochon" })
    :RegisterStats({
        Damage = {sLabel = "Dégâts", sDescription = "Dégâts par projectile à l'impact", aDefault = 30},
        LaunchSpeed = {sLabel = "Vitesse", sDescription = "Vitesse des projectiles", aDefault = 3000},
        AoERadius = {sLabel = "Rayon AoE", sDescription = "Rayon de la zone d'impact", aDefault = 500},
        ProjectileRadius = {sLabel = "Rayon projectile", sDescription = "Rayon de collision du projectile", aDefault = 100},
        RaitonStacks = {sLabel = "Stacks Raiton (1er hit)", sDescription = "Stacks Raiton au premier hit", aDefault = 1},
        RaitonStacksSecond = {sLabel = "Stacks Raiton (2e hit)", sDescription = "Stacks Raiton au deuxième hit", aDefault = 2},
    })
    :SetSkill(function(SKILL)
        if Server then
            function SKILL:Execute()
                local pOwner = self:GetOwner()

                local function Exec()
                    pOwner:Anim("arkaia-game::Shoot_CustomMan_Ninjutsu_FlameControl",
                        { sSlot = "DynamicAK", nBlendOut = 0.6 })

                        pOwner:Particle("arkaia-game::NS_Raiton_Hand_Rang_B_Start", { tPos = Vector(0, 0, 0), sBone = "LeftHand", nTime = 0.5, bInstantDestroy = true })

                    Wait(0.4, function()
                        pOwner:ScreenShake(4)
                        --pOwner:Particle("arkaia-game::NS_Suiton_Rang_A_Start_02", {tPos = Vector(0, 0, 0), tAng = Rotator(0, 0, 0)})

                        --local eProjectile = CharacterSimple(pOwner:GetLocation() + pOwner:GetRotation():GetForwardVector() * 100 + Vector(0, 0, 100), pOwner:GetRotation() + Rotator(90, 0, 0), "arkaia-game::ArkaiaCore__ArkaiaChara__Items__Baseball__Meshes__SK_ITM_Baseball", "arkaia-game::ABP_Child_BaseProjectile", CollisionType.Normal)
                        --eProjectile:SetScale(Vector(1, 1, 1))
                        --eProjectile:CallAnimationBlueprintEvent("SetHeightStep", 0, 0)
                        --eProjectile:CallAnimationBlueprintEvent("SetOrientRotationToMovement", false)
                        --eProjectile:CallAnimationBlueprintEvent("SetMoveDirection", Vector(0, 1, 0))
                        --eProjectile:CallAnimationBlueprintEvent("SetDriveMode", 3)
                        --eProjectile:SetValue("Target", tResult.Entity, true)

                        --eProjectile:CallAnimationBlueprintEvent("SetTotalControlRotation", false)
                        --eProjectile:CallAnimationBlueprintEvent("SetRotationSpeed", 200)
                        --eProjectile:CallAnimationBlueprintEvent("SetFly", true)
                        --eProjectile:CallAnimationBlueprintEvent("SetSpeed", 5000)
                        --eProjectile:SetValue("Owner", pOwner, true)

                        --eProjectile:SetMaterial("arkaia-game::M_Shark1")
                        --eProjectile:Particle("arkaia-game::NS_Raiton_Rang_B", {tPos = Vector(0, 0, 0), tAng = Rotator(0, 90, 0), nTime = -1})
                        --eProjectile.GM_bProjectile = true
                        --eProjectile:CreateTimer("Suiton_08_LifeTime", 10, 1, function()
                        --    eProjectile:Destroy()
                        --end)
                        --eProjectile:Subscribe("Destroy", function()
                        --    eProjectile:Particle("arkaia-game::VFX__Gryfs__VFX__Natures__Suiton__Rang_A__NS_Suiton_Rang_A_Hit", {tPos = Vector(285, 0, -2), nTime = 1, bNoAttach = true})
                        --end)

                        --[[local eProjectile = Blueprint(pOwner:GetLocation() + pOwner:GetRotation():GetForwardVector() * 100 + Vector(0, 0, 100), pOwner:GetRotation() + Rotator(90, 0, 0), "arkaia-game::BP_Fly_Projectile")
                        eProjectile.GM_pOwner = pOwner
                        eProjectile:CallBlueprintEvent("SetSpeed", 3000)
                        eProjectile:CallBlueprintEvent("SetRotationSpeed", 50)
                        eProjectile:SetValue("Target", tResult.Entity, true)
                        eProjectile.GM_bProjectile = true
                        eProjectile:SetValue("Owner", pOwner, true)
                        eProjectile:Particle("arkaia-game::NS_Raiton_Rang_B", {tPos = Vector(0, 0, 0), tAng = Rotator(0, 90, 0), nTime = -1})]]

                        --[[local eHitBox = pOwner:HitBox(Vector(0, 0, 0), Rotator(), {nTime = -1, tSize = Vector(500, 200, 100)})
                        eHitBox:AttachTo(eProjectile, AttachmentRule["SnapToTarget"], nil, 0)
                        eHitBox:SetRelativeLocation(Vector(450, 0, 150)/20)
                        eHitBox.StartHit = function(_, pVictim, tPos, tResult)
                            _:OnHitWorld(tPos, tResult)
                        end
                        eHitBox.OnHitWorld = function(_, tPos, tResult)
                            GM:ApplyZone(pOwner, tPos, 600, nil, function(pVictim)
                                self:Hit(pVictim)
                            end)
                            eProjectile:Destroy()
                        end]]

                        pOwner:ScreenShake(2)
                        pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Raiton_Impact__DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_06_ASD", {nVolume = 1})

                        local eHitBox = pOwner:AOISphereBox({
                            tPos = Vector(100, 0, 40),
                            nRadius = self:GetStat("ProjectileRadius"),
                            nTime = 3,
                            bNoAttach = true,
                            bWorld = true,
                        })
                        eHitBox:SetVelocity(pOwner:GetControlRotation():GetForwardVector() * self:GetStat("LaunchSpeed"))
                        eHitBox:AttachParticle("arkaia-game::NS_Raiton_Rang_B", { nTime = -1, tAng = Rotator(0, 90, 0), bDetachOnDestroy = true })
                        eHitBox:AttachSound("arkaia-game::ArkaiaSFX__Raiton__Rang_B_Frappes_Pourfendeuse__DSGNRise_Magic_Energy_Spell__Electricity__Large__Cast__Charge__Projectile_02_ASD", {nStart = 1.5, nTime = -1, bLoop = true, nVolume = 1.2, nMaxDistance = 8000})

                        -- Capture location pour l'AoE au destroy (oHB n'a pas GetLocation serveur-side)
                        eHitBox.OnHit = function(_, pVictim, tPos, tResult)
                            _:OnHitWorld(tPos, tResult)
                        end
                        eHitBox.OnHitWorld = function(_, tPos, tResult)
                            local tAng = tResult.tTrace.Normal:ToOrientationRotator()
                            tAng:RotateArroundAxis(Vector(0, 1, 0), 90)
                            _:Particle("arkaia-game::NS_Raiton_Decal_02", { bNoRelative = true, tPos = tResult.tTrace.ImpactPoint, tAng = tAng, nTime = 3, tParameters = { Duration = 3 } })

                            -- Capture la position d'impact pour l'AoE dans OnDestroy
                            _.GM_vLastHit = tResult.tTrace.ImpactPoint
                            _:Destroy()
                        end
                        eHitBox.OnDestroy = function(_)
                            _:Particle("arkaia-game::NS_Raiton_Rang_B_Hit", { bNoAttach = true })
                            _:Sound("arkaia-game::ArkaiaSFX__Raiton__Raiton_Impact__DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD", {nMaxDistance = 8000, nVolume = 1.2, bNoAttach = true})

                            -- AoE au point d'impact (fallback pOwner location si timeout sans hit)
                            local vAoECenter = _.GM_vLastHit or pOwner:GetLocation()
                            GM:ApplyZone(pOwner, vAoECenter, self:GetStat("AoERadius"), nil, function(pVictim)
                                self:Hit(pVictim)
                            end)
                        end

                        eHitBox:Launch()
                    end)
                end

                Exec()
                Wait(0.8, Exec)
                Wait(1.2, function()
                    self:End()
                end)

                self.GM_tHits = {}
            end

            function SKILL:OnHit(pVictim)
                self:Damage(pVictim, self:GetStat("Damage"))
                pVictim:ScreenShake(5)
                pVictim:Particle("arkaia-game::NS_Raiton_Rang_C_Hit",{ tPos = Vector(0, 0, -80), sID = "Raiton_05_Hit", nTime = 1 })
                pVictim:AddRaitonStack(self.GM_tHits[pVictim] and self:GetStat("RaitonStacksSecond") or self:GetStat("RaitonStacks"), self:GetOwner(), self)
                self.GM_tHits[pVictim] = true
            end
        end
    end)

if Client then
    BindClassValueChange("Blueprint", "Target", function(self, _, pTarget)
        self:CallBlueprintEvent("SetTarget", pTarget)
    end)
end

BaseSkill("Raiton_06")
    :SetTags({"SKILL", "NINJUTSU", "NATURE", "RAITON"})
    :SetName("None")
    :SetIcon("./assets/arkaia/skills/T_Skills_006_bt.png")
    :SetDescription("None")
    :SetRequirements({})
    :SetRank("D")
    :SetX(0)
    :SetY(3)
    :SetParents({ "Taijutsu_03" })
    :SetMudras({ "tigre", "dragon", "singe", "serpent" })
    :RegisterStats({
        Damage = {sLabel = "Dégâts", sDescription = "Dégâts infligés dans la zone", aDefault = 50},
        AoERadius = {sLabel = "Rayon AoE", sDescription = "Rayon de la zone d'impact", aDefault = 600},
        RaitonStacks = {sLabel = "Stacks Raiton", sDescription = "Stacks Raiton appliquées", aDefault = 1},
    })
    :SetSkill(function(SKILL)
        if Server then
            function SKILL:CanExecute(tPos)
                return not tPos:IsNearlyZero()
            end

            function SKILL:Execute(tPos)
                local pOwner = self:GetOwner()

                Wait(0.2, function()
                    pOwner:Particle("arkaia-game::NS_Raiton_B_Start", { tPos = tPos + Vector(0, 0, 1600), bNoRelative = true })
                    Wait(0.5, function()
                        pOwner:Anim("arkaia-game::Heal_CustomMan_Ninjutsu_D51NJ2_Start", { sSlot = "DynamicAK" })
                    end)
                    Wait(0.8, function()
                        pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_A_Lariat__LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD", {tPos = tPos, nMaxDistance = 8000, nVolume = 1, bNoAttach = true})
                        pOwner:Particle("arkaia-game::NS_Raiton_B", { tPos = tPos, bNoRelative = true })
                        pOwner:ScreenShake(4)
                        GM:ApplyZone(pOwner, tPos, self:GetStat("AoERadius"), nil, function(pVictim)
                            self:Hit(pVictim)
                        end)
                        self:End()
                    end)
                end)
            end

            function SKILL:OnHit(pVictim)
                self:Damage(pVictim, self:GetStat("Damage"))
                pVictim:Particle("arkaia-game::NS_Raiton_Rang_C_Hit",{ tPos = Vector(0, 0, -80), sID = "Raiton_06_Hit", nTime = 1 })
                pVictim:AddRaitonStack(self:GetStat("RaitonStacks"), self:GetOwner(), self)
                pVictim:ScreenShake(5)
            end
        else
            function SKILL:Execute()
                local nCollide = CollisionChannel.WorldStatic | CollisionChannel.WorldDynamic
                local tTrace = Trace.LineSingle(
                    LP:GetCameraLocation(),
                    LP:GetCameraLocation() + LP:GetCameraRotation():GetForwardVector() * 5000,
                    nCollide, TraceMode["TraceOnlyVisibility"]| TraceMode["TraceComplex"],
                    { self:GetOwner() }
                )
                if not tTrace.Success then
                    tTrace.Location = LP:GetCameraLocation() + LP:GetCameraRotation():GetForwardVector() * 5000
                end
                local tTrace2 = Trace.LineSingle(
                    tTrace.Location,
                    tTrace.Location - Vector(0, 0, 2000),
                    nCollide, TraceMode["TraceOnlyVisibility"]| TraceMode["TraceComplex"],
                    { self:GetOwner() }
                )
                local tTrace3 = Trace.LineSingle(
                    tTrace.Location + tTrace.Normal:ToOrientationRotator():GetForwardVector() * 100,
                    tTrace.Location + tTrace.Normal:ToOrientationRotator():GetForwardVector() * 100 - Vector(0, 0, 2000),
                    nCollide, TraceMode["TraceOnlyVisibility"]| TraceMode["TraceComplex"],
                    { self:GetOwner() }
                )

                return tTrace3.Location
            end
        end
    end)

BaseSkill("Raiton_07")
    :SetTags({"SKILL", "NINJUTSU", "NATURE", "RAITON"})
    :SetName("None")
    :SetIcon("./assets/arkaia/skills/T_Skills_006_bt.png")
    :SetDescription("None")
    :SetRequirements({})
    :SetRank("D")
    :SetX(0)
    :SetY(3)
    :SetParents({ "Taijutsu_03" })
    :SetMudras({ "serpent", "lievre", "rat", "chien", "cheval" })
    :RegisterStats({
        Damage = {sLabel = "Dégâts", sDescription = "Dégâts infligés à l'impact", aDefault = 30},
        ChargeSpeed = {sLabel = "Vitesse de charge", sDescription = "Vitesse de la charge", aDefault = 3000},
        StunDuration = {sLabel = "Durée stun", sDescription = "Durée du stun à l'impact", aDefault = 2},
        ProjectionForce = {sLabel = "Force projection", sDescription = "Force horizontale de la projection", aDefault = 1200},
        ProjectionUp = {sLabel = "Projection verticale", sDescription = "Force verticale de la projection", aDefault = 600},
        LandStunDuration = {sLabel = "Durée stun atterrissage", sDescription = "Durée du stun après atterrissage", aDefault = 1},
        RaitonStacks = {sLabel = "Stacks Raiton", sDescription = "Stacks Raiton appliquées après atterrissage", aDefault = 1},
    })
    :SetSkill(function(SKILL)
        if Server then
            function SKILL:Execute()
                local pOwner = self:GetOwner()

                pOwner:Canalisation(1)
                pOwner:Anim("arkaia-game::Attack_CustomMan_Ninjutsu_Lariat_Start")
                pOwner:Particle("arkaia-game::Ns_Raiton_Rang_A_start", { sBone = "RightHand", nTime = 0.9 })
                pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_A_Lariat__raiton__8_", {bLoop = true, nTime = 3.5, sID = "Raiton_07"})
                Wait(0.9, function()
                    pOwner:ScreenShake(5)
                    pOwner:Anim("arkaia-game::Attack_CustomMan_Ninjutsu_Lariat_Loop", { bLoop = true })
                    pOwner:Particle("arkaia-game::Ns_Raiton_Rang_A", { sID = "Raiton_07", nTime = -1 })
                    pOwner:Charge(Vector(1, 0, 0), self:GetStat("ChargeSpeed"))
                    pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_A_Lariat__LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD", {nMaxDistance = 6000})
                    pOwner:SetCameraDistance(2500, true)

                    local bEnd = false
                    local function End(bHit)
                        if bEnd then return end
                        bEnd = true

                        if bHit then
                            pOwner:Anim("arkaia-game::Attack_CustomMan_Ninjutsu_Lariat_End", { sSlot = "DynamicAK", nBlendIn = 0.2 })
                        else
                            pOwner:ResetAnim()
                        end
                        pOwner:StopCharge()
                        pOwner:StopParticle("Raiton_07")
                        pOwner:SetVelocity()
                        pOwner:StopSound("Raiton_07", 0.4)
                        pOwner:SetCameraDistance(0, false)
                        self:End()
                    end

                    local tHits = {}
                    local bHits = false
                    local eHitBox = pOwner:AOIHitBox({
                        tPos = Vector(100, 0, 0),
                        tRot = Rotator(),
                        tSize = Vector(200, 200, 200),
                        nTime = 2,
                    })
                    eHitBox.StartHit = function(_, pVictim)
                        if tHits[pVictim] then return end
                        tHits[pVictim] = true

                        if not bHits then
                            End(true)
                            bHits = true
                            pOwner:CreateTimer("Raiton_07_End", 0.1, 1, function()
                                if not _:IsValid() then return end
                                _:Destroy()
                            end)
                        end

                        self:Hit(pVictim)
                    end
                    eHitBox:Launch()

                    Wait(2, End)
                end)
            end

            function SKILL:OnHit(pVictim)
                local pOwner = self:GetOwner()
                self:Damage(pVictim, self:GetStat("Damage"))
                --pVictim:Charge(Vector(-1, 0, 0), 1000, 1)
                if pVictim:CanBeAffectBy(pOwner, {tEffects = self:GetTags("STUN")}) then
                    pVictim:Stun(self:GetStat("StunDuration"))
                    pVictim:CancelMudra()
                end
                pVictim:Sound("Touche_6")
                pVictim:Sound("arkaia-game::ArkaiaSFX__Raiton__Raiton_Impact__ELECZap_Magic_Energy_Spell__Electricity__Medium__Zap__Impact__Heavy__Buzzy_Ramp__Short_02_ASD", {nMaxDistance = 5000, nStart = 0.2, nVolume = 1, bNoAttach = true})
                pOwner:ScreenShake(6)
                pVictim:ScreenShake(6)
                pVictim:Particle("arkaia-game::NS_Raiton_Rang_C_Hit",{ tPos = Vector(0, 0, -80), sID = "Raiton_06_Hit", nTime = 1 })
                pVictim:Particle("arkaia-game::NS_Raiton_Rang_A_Hit", {tAng = Rotator(180, 0, 0)})

                if pVictim:CanBeAffectBy(pOwner, {tEffects = self:GetTags("PROJECTION")}) then
                    pVictim:Anim("arkaia-game::Beaten_CustomMan_Beaten_SpinBlowOff", nil, function(nTime)
                        if nTime >= 1.3 then
                            pVictim:Anim("arkaia-game::Beaten_CustomMan_Beaten_Fall_Behind_Loop", {bLoop = true, nBlendIn = 0.5})
                        end
                    end)
                    local tPos = pOwner:GetLocation()
                    tPos.Z = pVictim:GetLocation().Z + 50
                    pVictim:SetLookAt(tPos)
                    pVictim:ScreenShake(6)
                    pVictim:Projection(Vector(0, 0, self:GetStat("ProjectionUp")) + pVictim:GetRotation():GetForwardVector() * -self:GetStat("ProjectionForce"), nil, function()
                        pVictim:Anim("arkaia-game::Beaten_CustomMan_Beaten_Aerial_DownToFloor_Conect_toStand", {
                            nRate = 1.2,
                        })
                        if pVictim:CanBeAffectBy(pOwner, {tEffects = self:GetTags("STUN")}) then
                            pVictim:Stun(self:GetStat("LandStunDuration"))
                        end
                        pVictim:Particle("arkaia-game::NS_Landing_Smoke_higher_OP", {bNoAttach = true, nTime = 2})
                        pVictim:AddRaitonStack(self:GetStat("RaitonStacks"), self:GetOwner(), self)
                    end)
                end
            end
        end
    end)

BaseSkill("Raiton_08")
    :SetTags({"SKILL", "NINJUTSU", "NATURE", "RAITON"})
    :SetName("None")
    :SetIcon("./assets/arkaia/skills/T_Skills_006_bt.png")
    :SetDescription("None")
    :SetRequirements({})
    :SetRank("D")
    :SetX(0)
    :SetY(3)
    :SetParents({ "Taijutsu_03" })
    :SetMudras({ "dragon", "coq", "cochon", "tigre", "serpent" })
    :RegisterStats({
        Damage = {sLabel = "Dégâts", sDescription = "Dégâts par éclair à l'impact", aDefault = 50},
        BoltCount = {sLabel = "Nombre d'éclairs", sDescription = "Nombre d'éclairs invoqués", aDefault = 20},
        SpreadRadius = {sLabel = "Rayon de dispersion", sDescription = "Rayon de dispersion aléatoire des éclairs", aDefault = 1500},
        AoERadius = {sLabel = "Rayon AoE", sDescription = "Rayon de la zone d'impact par éclair", aDefault = 800},
        RaitonStacks = {sLabel = "Stacks Raiton", sDescription = "Stacks Raiton appliquées par éclair", aDefault = 1},
    })
    :SetSkill(function(SKILL)
        if Server then
            function SKILL:CanExecute(tPos)
                return not tPos:IsNearlyZero()
            end

            function SKILL:Execute(tPos)
                local pOwner = self:GetOwner()
                pOwner:Anim("arkaia-game::Heal_CustomMan_Ninjutsu_D41NJ1", { sSlot = "DynamicAK" })

                Wait(0.6, function()
                    pOwner:ScreenShake(8)
                    pOwner:Particle("arkaia-game::NS_Raiton_Rang_A_effect", { tPos = tPos + Vector(0, 0, 2500), bNoRelative = true, nTime = 6, tParameters = { ["Shape"] = 0.5} })
                    pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_A_Lariat__LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD", {tPos = tPos, nMaxDistance = 18000, nVolume = 1, bNoAttach = true, nTime = 4})
                    Wait(0.7, function()
                        pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_A_Pluie_Foudroyante__ELECZap_Magic_Energy_Texture__Electricity__Zap__Sparks__Short_minus_Circuit__Low__Sweetener_02_ASD", {tPos = tPos, nMaxDistance = 18000, nVolume = 1.5, bNoAttach = true, nTime = 4})
                    end)

                    Wait(0, function()
                        for i = 1, self:GetStat("BoltCount") do
                            --[[Wait(math.random(0, 300) / 100, function()
                                local tPos = tPos + Vector(math.random(-1500, 1500), math.random(-1500, 1500), 0)
                                pOwner:Particle("arkaia-game::NS_Raiton_Rang_A_final",
                                    { tPos = tPos + Vector(0, 0, 2500), bNoRelative = true, tParameters = { ["Size_Zone"] = 0, ["Spawn_Projectile"] = 1 } })
                                Wait(1.3, function()
                                    GM:ApplyZone(pOwner, tPos, 500, nil, function(pVictim)
                                        self:Hit(pVictim)
                                    end)
                                end)
                            end)]]

                            Wait(math.random(0, 300) / 100, function()
                                local tPos = tPos + Vector(math.random(-self:GetStat("SpreadRadius"), self:GetStat("SpreadRadius")), math.random(-self:GetStat("SpreadRadius"), self:GetStat("SpreadRadius")), 0)
                                pOwner:Particle("arkaia-game::NS_Raiton_Rang_A_final", { tPos = tPos + Vector(0, 0, 2500), bNoRelative = true, tParameters = { ["Emissive"] = 0.5, ["Size_Zone"] = 0, ["Spawn_Projectile"] = 1 } })
                                Wait(0.8, function()
                                    local vSpawnPos = tPos + Vector(0, 0, 2500)
                                    local eHitBox = pOwner:AOISphereBox({
                                        vWorldPos = vSpawnPos,
                                        tRot = Rotator(),
                                        nRadius = 100,
                                        nTime = 3,
                                        bWorld = true,
                                    })
                                    eHitBox:SetVelocity(Vector(0, 0, -6000))

                                    eHitBox.OnHit = function(_, pVictim, tPos, tResult)
                                        _:OnHitWorld(tPos, tResult)
                                    end
                                    eHitBox.OnHitWorld = function(_, tPos, tResult)
                                        local tAng = tResult.tTrace.Normal:ToOrientationRotator()
                                        tAng:RotateArroundAxis(Vector(0, 1, 0), 90)
                                        tAng:RotateArroundAxis(Vector(0, 0, 1), math.random(360))
                                        _:Particle("arkaia-game::NS_Raiton_Decal_02", { bNoRelative = true, tPos = tResult.tTrace.ImpactPoint, tAng = tAng, nTime = 3, tParameters = { Duration = 3, Size = 1 + (math.random() - 0.5) * 0.5 } })

                                        _.GM_vLastHit = tResult.tTrace.ImpactPoint
                                        _:Destroy()
                                    end
                                    eHitBox.OnDestroy = function(_)
                                        _:Particle("arkaia-game::NS_Raiton_Rang_B_Hit", { bNoAttach = true, tPos = Vector(0, 0, 50) })

                                        -- AoE au point d'impact ou au spawn pos (fallback si timeout)
                                        local vAoECenter = _.GM_vLastHit or vSpawnPos
                                        GM:ApplyZone(pOwner, vAoECenter, self:GetStat("AoERadius"), nil, function(pVictim)
                                            self:Hit(pVictim)
                                        end)
                                    end

                                    eHitBox:Launch()
                                end)
                            end)
                        end
                    end)

                    self:End()
                end)
            end

            function SKILL:OnHit(pVictim)
                self:Damage(pVictim, self:GetStat("Damage"))
                pVictim:Particle("arkaia-game::NS_Raiton_Rang_C_Hit",{ tPos = Vector(0, 0, -80), sID = "Raiton_08_Hit", nTime = 1 })
                pVictim:AddRaitonStack(self:GetStat("RaitonStacks"), self:GetOwner(), self)
            end
        else
            function SKILL:Execute()
                local nCollide = CollisionChannel.WorldStatic | CollisionChannel.WorldDynamic
                local tTrace = Trace.LineSingle(
                    LP:GetCameraLocation(),
                    LP:GetCameraLocation() + LP:GetCameraRotation():GetForwardVector() * 10000,
                    nCollide, TraceMode["TraceOnlyVisibility"]| TraceMode["TraceComplex"],
                    { self:GetOwner() }
                )
                if not tTrace.Success then
                    tTrace.Location = LP:GetCameraLocation() + LP:GetCameraRotation():GetForwardVector() * 10000
                end
                local tTrace2 = Trace.LineSingle(
                    tTrace.Location,
                    tTrace.Location - Vector(0, 0, 10000),
                    nCollide, TraceMode["TraceOnlyVisibility"]| TraceMode["TraceComplex"],
                    { self:GetOwner() }
                )
                local tTrace3 = Trace.LineSingle(
                    tTrace.Location + tTrace.Normal:ToOrientationRotator():GetForwardVector() * 100,
                    tTrace.Location + tTrace.Normal:ToOrientationRotator():GetForwardVector() * 100 - Vector(0, 0, 10000),
                    nCollide, TraceMode["TraceOnlyVisibility"]| TraceMode["TraceComplex"],
                    { self:GetOwner() }
                )

                return tTrace3.Location
            end
        end
    end)

BaseSkill("Raiton_09")
    :SetTags({"SKILL", "NINJUTSU", "NATURE", "RAITON"})
    :SetName("None")
    :SetIcon("./assets/arkaia/skills/T_Skills_006_bt.png")
    :SetDescription("None")
    :SetRequirements({})
    :SetRank("D")
    :SetX(0)
    :SetY(3)
    :SetParents({ "Taijutsu_03" })
    :SetMudras({ "serpent", "dragon", "rat", "chevre", "singe", "cheval" })
    :RegisterStats({
        Duration = {sLabel = "Durée", sDescription = "Durée totale du revêtement de foudre", aDefault = 10},
        DashCount = {sLabel = "Nombre de dashs", sDescription = "Nombre de téléportations disponibles", aDefault = 3},
        DashRange = {sLabel = "Portée du dash", sDescription = "Distance maximale de téléportation", aDefault = 5000},
        DamageBoost = {sLabel = "Boost dégâts (%)", sDescription = "Pourcentage de boost de dégâts pendant le revêtement", aDefault = 20},
        SpeedBoost = {sLabel = "Boost vitesse (%)", sDescription = "Pourcentage de boost de vitesse", aDefault = 15},
    })
    :SetSkill(function(SKILL)
        if Server then
            function SKILL:CanExecute(tPos)
                local pOwner = self:GetOwner()
                if pOwner.GM_aRaiton_09 and (not tPos or tPos:IsNearlyZero()) then
                    return false
                elseif pOwner.GM_aRaiton_09 and pOwner.GM_aRaiton_09 <= 0 then
                    return false
                end

                return true
            end

            function SKILL:Execute(tPos)
                local pOwner = self:GetOwner()

                local Cast
                local End
                local nTime = self:GetStat("Duration")
                local nDashCount = self:GetStat("DashCount")
                function Cast()
                    if not pOwner.GM_aRaiton_09 then return end
                    self:End()
                    self:SetRecast(true)
                    self:StartCD(0.5)
                    pOwner:EditDisplay("Raiton_09", {sName = "Revêtement de foudre : " .. pOwner.GM_aRaiton_09 .. "/" .. nDashCount .. " dashs"})
                end

                function End()
                    if not pOwner.GM_aRaiton_09 then return end
                    pOwner.GM_aRaiton_09 = nil
                    pOwner.GM_bRaiton_09_Starting = nil
                    pOwner:StopParticle("Raiton_09")
                    pOwner:RemoveTimer("Raiton_09")
                    pOwner:RemoveDisplay("Raiton_09")
                    pOwner:SetPrivateValue("GM_bRaiton_09", false)
                    pOwner:StopSound("Raiton_09", 0.5)
                    -- Remove boosts
                    pOwner:RemovePassif("RaitonCloak")
                    pOwner:RemoveStatID("Raiton_09_Speed")
                    self:End()
                    self:SetRecast(false)
                    self:StartCD()
                end

                -- Block if currently in startup phase
                if pOwner.GM_bRaiton_09_Starting then
                    self:End()
                    return
                end

                if not pOwner.GM_aRaiton_09 then
                    pOwner.GM_aRaiton_09 = nDashCount
                    pOwner.GM_bRaiton_09_Starting = true -- Block during startup
                    pOwner:Anim("arkaia-game::Lobby_CustomMan_etc_Emotion_Pose_Type11_Start", { nBlendOut = 0.8 })
                    pOwner:Canalisation(2.7)
                    pOwner:Particle("arkaia-game::NS_Raiton_Rang_S_Start", { tPos = Vector(0, 0, -75), nTime = 2 })
                    pOwner:SetPrivateValue("GM_bRaiton_09", true)
                    pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_S_Revetement_De_Foudre__DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD", {bLoop = true, sID = "Raiton_09", nTime = -1})

                    Wait(1.7, function()
                        if not IsValid(pOwner) then return end
                        pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_A_Lariat__LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD")
                        pOwner:Sound("Saut_dash")
                        pOwner:Particle("arkaia-game::VFX__Gryfs__VFX__Natures__Raiton__Raiton_Rang_S__NS_Raiton_Rang_S", { tPos = Vector(0, 0, -75), tAng = Rotator(0, 90, 0), nTime = -1, sID = "Raiton_09" })
                        pOwner:ScreenShake(10)
                        Wait(1, function()
                            if not IsValid(pOwner) then return end
                            pOwner.GM_bRaiton_09_Starting = nil
                            pOwner.GM_aRaiton_09_StartTime = Server.GetTime()
                            pOwner:AddDisplay("Raiton_09", "Revêtement de foudre : " .. pOwner.GM_aRaiton_09 .. "/" .. nDashCount .. " dashs", Color(0, 0, 1), (pOwner.GM_aRaiton_09_StartTime + nTime * 1000 - Server.GetTime()) / 1000)
                            pOwner:CreateTimer("Raiton_09", nTime, 1, End)

                            -- Apply damage + speed boosts
                            local nDmgBoost = self:GetStat("DamageBoost")
                            local nSpdBoost = self:GetStat("SpeedBoost")
                            pOwner:AddPassif("RaitonCloak", 1, function(oPassif)
                                oPassif.nDamageBoost = nDmgBoost
                            end)
                            if nSpdBoost and nSpdBoost > 0 then
                                pOwner:MultiStatID("Raiton_09_Speed", "Speed", 1 + nSpdBoost / 100)
                            end

                            Cast()
                        end)
                    end)
                    return -- Don't call Cast() at the end during startup
                elseif pOwner.GM_aRaiton_09 > 0 then
                    --local tAng = (tPos - pOwner:GetLocation()):ToOrientationRotator()
                    --tAng:RotateArroundAxis(Vector(0, 0, 1), 90)
                    --tAng:RotateArroundAxis(Vector(0, 1, 1), 90)
                    --pOwner:Particle("arkaia-game::NS_Raiton_Rang_S_trail",{ tPos = pOwner:GetLocation(), tAng = Rotator(0, 0, 0), bNoRelative = true, bNoAttach = true })
                    pOwner:Sound("S_PL_SE_robo_foot_00")
                    pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Raiton_Impact__DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Sharp_02_ASD", {nStart = 0.1})
                    --pOwner:Anim("arkaia-game::Base_CustomMan_Hand_DashStep_Front", { nBlendOut = 1, nRate = 1.4 })
                    pOwner.GM_aRaiton_09 = pOwner.GM_aRaiton_09 - 1
                    --[[pOwner:Charge(Vector(1, 0, 0), 4000, 0.2, {
                        bAirControl = true,
                        bControlRotation = true,
                    })]]
                    pOwner:SetCharacterVisibility(false)
                    pOwner:SetCameraLag(true, 6, 2000)
                    pOwner:Particle("arkaia-game::NS_Disparition_Final", {bNoAttach = true})
                    pOwner:ScreenShake(2)

                    Wait(0.2, function()
                        pOwner:SetVelocity(Vector())
                        pOwner:SetLocation(tPos)
                        Wait(0.2, function()
                            pOwner:SetCharacterVisibility(true)
                            pOwner:SetCameraLag(false)
                        end)
                    end)
                end

                if pOwner.GM_aRaiton_09 then
                    Cast()
                end
            end
        else
            function SKILL:Execute()
                if not self:GetOwner():GetValue("GM_bRaiton_09") then
                    return
                end

                local tInputs = LC:GetInputs()
                local tDir = Vector()
                if tInputs["f"] then
                    tDir = tDir + Vector(1, 0, 0)
                end
                if tInputs["b"] then
                    tDir = tDir + Vector(-1, 0, 0)
                end
                if tInputs["l"] then
                    tDir = tDir + Vector(0, -1, 0)
                end
                if tInputs["r"] then
                    tDir = tDir + Vector(0, 1, 0)
                end
                if tInputs["j"] then
                    tDir = tDir + Vector(0, 0, 1)
                end
                if tInputs["c"] then
                    tDir = tDir + Vector(0, 0, -1)
                end

                if tDir:IsNearlyZero() then
                    tDir = Vector(1, 0, 0)
                else
                    tDir:Normalize()
                end

                local nDashRange = 5000
                local tRot = LC:GetControlRotation()
                local tPos = LC:GetLocation() + tRot:GetForwardVector() * nDashRange * tDir.X + tRot:GetRightVector() * nDashRange * tDir.Y + tRot:GetUpVector() * nDashRange * tDir.Z
                local tTrace = Trace.LineSingle(
                    LC:GetLocation(),
                    tPos,
                    CollisionChannel.WorldStatic | CollisionChannel.WorldDynamic, TraceMode["TraceOnlyVisibility"]| TraceMode["TraceComplex"],
                    { self:GetOwner() }
                )

                if tTrace.Success then
                    tPos = tTrace.Location + tTrace.Normal * 100
                end

                return tPos
            end
        end
    end)

BaseSkill("Raiton_10")
    :SetTags({"SKILL", "NINJUTSU", "NATURE", "RAITON"})
    :SetName("None")
    :SetIcon("./assets/arkaia/skills/T_Skills_006_bt.png")
    :SetDescription("None")
    :SetRequirements({})
    :SetRank("D")
    :SetX(0)
    :SetY(3)
    :SetParents({ "Taijutsu_03" })
    :SetMudras({ "coq", "cochon", "chien", "lievre", "tigre", "serpent" })
    :RegisterStats({
        FirstHitDamage = {sLabel = "Dégâts 1er hit", sDescription = "Dégâts au premier hit sur une cible", aDefault = 15},
        DamagePerTick = {sLabel = "Dégâts/tick", sDescription = "Dégâts par tick du rayon", aDefault = 5},
        Duration = {sLabel = "Durée", sDescription = "Durée maximale du maintien", aDefault = 2.5},
        HitCooldown = {sLabel = "CD entre hits", sDescription = "Cooldown entre hits sur une même cible (ms)", aDefault = 200},
        RaitonStacks = {sLabel = "Stacks Raiton", sDescription = "Stacks Raiton appliquées (toutes les 2 hits)", aDefault = 1},
    })
    :SetSkill(function(SKILL)
        if Server then
            function SKILL:Execute()
                local pOwner = self:GetOwner()
                local pPlayer = pOwner:GetPlayer()

                self.GM_tHits = {}

                pOwner:Anim("arkaia-game::Defend_CustomMan_Ninjutsu_SuperSharkBomb",{ nStart = 1, sSlot = "DynamicAK" })

                local fMove = pOwner:Canalisation()

                pOwner:AddAimOffset()
                -- Immunités Raiton_10:
                -- - AA: toutes les auto-attacks
                -- - NINJUTSU sauf Suiton_04 (prison aqueuse)
                -- - TAIJUTSU sauf rang A/S/S+
                pOwner:AddHimunities({
                    "AA",
                    "NINJUTSU&!PRISON",
                    "SKILL&TAIJUTSU&!A&!S&!S+"
                })

                Wait(0.5, function()
                    pOwner:Anim("arkaia-game::Defend_CustomMan_Ninjutsu_SuperSharkBomb",{ nStart = 2, sSlot = "DynamicAK", nRate = 0.00001 })
                    pOwner:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_A_Lariat__LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD", {nMaxDistance = 8000, nVolume = 1})

                    local tHits = {}
                    local eHitBox = pOwner:HitBox(Vector(2200, 0, 40), Rotator(), { nTime = -1, bNoAttach = true, tSize = Vector(2000, 800, 800) })
                    eHitBox:SetNetworkAuthorityAutoDistributed(false)
                    eHitBox:SetNetworkAuthority(self:GetPlayerNetwork())
                    eHitBox:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_S_Foudre_Devastatrice__raiton__8_", {nMaxDistance = 8000, nVolume = 1})
                    eHitBox:Sound("arkaia-game::raiton__9_", {nMaxDistance = 8000, nVolume = 1})
                    eHitBox.OnHit = function(_, pVictim)
                        if tHits[pVictim] and tHits[pVictim] >= Server.GetTime() then return end
                        tHits[pVictim] = Server.GetTime() + self:GetStat("HitCooldown")
                        self:Hit(pVictim)
                    end

                    local tPlayers, sID = pOwner:Particle("arkaia-game::VFX__Gryfs__VFX__Natures__Raiton_02__Rang_S__NS_Raiton_Rang_S", { tAng = Rotator(0, 0, 0), tPos = Vector(100, 0, 40), nTime = -1, sID = "Raiton_10_1" })
                    pOwner:ScreenShake(5)

                    if IsValid(pPlayer) then
                        NW.Call("Raiton_10::Camera", pPlayer, true)
                    end

                    if tPlayers then
                        NW.Call("Raiton_10::Control", tPlayers, sID, true, eHitBox)
                    end

                    pOwner:SetForcedRotationMode(false)
                    pOwner:AddDisplay("Raiton_10", "Éclair suprême", Color(0.2, 0.6, 1), self:GetStat("Duration"))

                    -- Cleanup function (called on release OR if affected by CC)
                    local bEnded = false
                    local function fEndSkill()
                        if bEnded then return end
                        bEnded = true

                        -- Remove the OnEffected hook
                        pOwner:RemoveHook("OnEffected", "Raiton_10::Cancel")

                        -- Stop Control pour tous
                        if tPlayers then
                            NW.Call("Raiton_10::Control", tPlayers, sID, false)
                        end

                        -- Stop Camera pour le joueur
                        if IsValid(pPlayer) then
                            NW.Call("Raiton_10::Camera", pPlayer, false)
                        end

                        pOwner:StopParticle("Raiton_10_1", {bDetach = true})
                        pOwner:RemoveDisplay("Raiton_10")
                        pOwner:RemoveAimOffset()
                        pOwner:RemoveHimunities({
                            "AA",
                            "NINJUTSU&!PRISON",
                            "SKILL&TAIJUTSU&!A&!S&!S+"
                        })
                        pOwner:ResetAnim(0.5)

                        pOwner:SetForcedRotationMode(nil)
                        fMove()

                        if IsValid(eHitBox) then
                            eHitBox:Destroy()
                        end

                        self:End()
                    end

                    -- Cancel spell if owner gets affected by CC (stun, silence, etc.)
                    pOwner:AddHook("OnEffected", "Raiton_10::Cancel", function(sEffectType)
                        fEndSkill()
                    end)
                    pOwner:OnSkillReleased("Raiton_10", fEndSkill, self:GetStat("Duration"))
                    if pOwner:IsEffected() then
                        fEndSkill()
                    end
                end)
            end

            function SKILL:OnGuardDamage()
                return self:GetStat("DamagePerTick")
            end

            function SKILL:OnGuardDamage(pVictim)
                local bFirstHit = not self.GM_tHits[pVictim] or self.GM_tHits[pVictim] == 0
                return bFirstHit and self:GetStat("FirstHitDamage") or self:GetStat("DamagePerTick")
            end

            function SKILL:OnHit(pVictim)
                local pOwner = self:GetOwner()
                local bFirstHit = not self.GM_tHits[pVictim] or self.GM_tHits[pVictim] == 0
                local nDamage = bFirstHit and self:GetStat("FirstHitDamage") or self:GetStat("DamagePerTick")
                self:Damage(pVictim, nDamage)
                self.GM_tHits[pVictim] = (self.GM_tHits[pVictim] or 0) + 1

                if not pVictim:IsValidTimer("Raiton_10_Hit") then
                    pVictim:Particle("arkaia-game::NS_Raiton_Rang_C_Hit", { tPos = Vector(0, 0, -80), sID = "Raiton_10_Hit", nTime = -1 })
                end

                pVictim:CreateTimer("Raiton_10_Hit", 1, 1, function()
                    pVictim:StopParticle("Raiton_10_Hit")
                end)

                pVictim:ScreenShake(4)
                pOwner:ScreenShake(4)

                if self.GM_tHits[pVictim]%2 == 1 then
                    pVictim:AddRaitonStack(self:GetStat("RaitonStacks"), self:GetOwner(), self)
                end
            end
        end
    end)

if Client then
    -- ============================================================================
    -- EVENT 1: Camera - Rotation du personnage (YAW) - owning player only
    -- ============================================================================
    NW.Subscribe("Raiton_10::Camera", function(bBool)
        if not bBool then
            if LP.GM_fCamera_Raiton_10 then
                Client.Unsubscribe("Tick", LP.GM_fCamera_Raiton_10)
                LP.GM_fCamera_Raiton_10 = nil
                if IsValid(LC) then
                    LC:RotateTo(LC:GetRotation(), 0)
                end
            end
            GM.bNoCameraScroll = false
            return
        end

        local ROTATION_SPEED = 30

        local fTick = Client.Subscribe("Tick", function(nDelta)
            if not IsValid(LC) then
                Client.Unsubscribe("Tick", LP.GM_fCamera_Raiton_10)
                LP.GM_fCamera_Raiton_10 = nil
                return
            end

            local tRot = LP:GetCameraRotation()
            local tCharRot = LC:GetRotation()

            -- Calculer la différence d'angle (wrap-around -180 à 180)
            local angleDiff = tRot.Yaw - tCharRot.Yaw
            if angleDiff > 180 then
                angleDiff = angleDiff - 360
            elseif angleDiff < -180 then
                angleDiff = angleDiff + 360
            end

            -- Rotation smooth
            if math.abs(angleDiff) > 0.1 then
                local rotationStep = ROTATION_SPEED * nDelta

                if math.abs(angleDiff) < rotationStep then
                    tCharRot.Yaw = tRot.Yaw
                else
                    if angleDiff > 0 then
                        tCharRot.Yaw = tCharRot.Yaw + rotationStep
                    else
                        tCharRot.Yaw = tCharRot.Yaw - rotationStep
                    end
                end

                LC:RotateTo(tCharRot, 0.01)
            end

            LC:CallAnimationBlueprintEvent("CameraDistance", 3000)
        end)

        LP.GM_fCamera_Raiton_10 = fTick
        GM.bNoCameraScroll = true
    end)

    -- ============================================================================
    -- EVENT 2: Control - Rotation particle/hitbox (PITCH) - all players
    -- ============================================================================
    NW.Subscribe("Raiton_10::Control", function(sID, bBool, eHitBox)
        local eParticle = GM.tParticlesIDs[sID]

        -- Arrêt
        if not bBool then
            if eParticle and eParticle.GM_fTick_Raiton_10 then
                Client.Unsubscribe("Tick", eParticle.GM_fTick_Raiton_10)
                eParticle.GM_fTick_Raiton_10 = nil
            end
            return
        end

        if not IsValid(eParticle) then return end

        local pOwner = eParticle:GetAttachedTo()
        if not IsValid(pOwner) then return end

        eParticle:Detach()

        local ROTATION_SPEED = 10

        local fTick
        fTick = Client.Subscribe("Tick", function(nDelta)
            if not IsValid(eParticle) or not IsValid(pOwner) then
                Client.Unsubscribe("Tick", fTick)
                if IsValid(eParticle) then
                    eParticle.GM_fTick_Raiton_10 = nil
                end
                return
            end

            local tControlRot = pOwner:GetControlRotation()
            local tCurrentRot = eParticle:GetRotation()
            local tRotChar = pOwner:GetRotation()

            -- Calculer la différence d'angle pour le Pitch
            local pitchDiff = tControlRot.Pitch - tCurrentRot.Roll

            -- Normaliser l'angle entre -180 et 180
            if pitchDiff > 180 then
                pitchDiff = pitchDiff - 360
            elseif pitchDiff < -180 then
                pitchDiff = pitchDiff + 360
            end

            -- Appliquer la rotation smooth
            local rotationStep = ROTATION_SPEED * nDelta

            local newPitch = tCurrentRot.Roll
            if math.abs(pitchDiff) < rotationStep then
                newPitch = tControlRot.Pitch
            else
                if pitchDiff > 0 then
                    newPitch = tCurrentRot.Roll + rotationStep
                else
                    newPitch = tCurrentRot.Roll - rotationStep
                end
            end

            -- Rotation de la particule
            eParticle:RotateTo(Rotator(0, tRotChar.Yaw + 90, newPitch), 0.001)
            eParticle:TranslateTo(pOwner:GetLocation() + tRotChar:GetForwardVector() * 100 + tRotChar:GetUpVector() * 30, 0.001)

            -- Rotation de la hitbox (seulement pour le joueur local)
            if IsValid(eHitBox) and pOwner == LC then
                eHitBox:RotateTo(Rotator(newPitch, tRotChar.Yaw, tRotChar.Roll), 0.001)
                eHitBox:TranslateTo(pOwner:GetLocation() + eHitBox:GetRotation():GetForwardVector() * 2000 + eHitBox:GetRotation():GetUpVector() * 40, 0.001)
            end
        end)

        eParticle.GM_fTick_Raiton_10 = fTick
    end)
end

BaseSkill("Raiton_11")
    :SetTags({"SKILL", "NINJUTSU", "NATURE", "RAITON"})
    :SetName("None")
    :SetIcon("./assets/arkaia/skills/T_Skills_006_bt.png")
    :SetDescription("None")
    :SetRequirements({})
    :SetRank("D")
    :SetX(0)
    :SetY(3)
    :SetParents({ "Taijutsu_03" })
    :SetMudras({ "serpent", "rat", "dragon", "chevre", "singe", "cheval", "chien" })
    :RegisterStats({
        Duration = {sLabel = "Durée", sDescription = "Durée de vie de la cage", aDefault = 7},
        DamagePerTick = {sLabel = "Dégâts/tick", sDescription = "Dégâts par tick (mur et sphère)", aDefault = 10},
        SphereRadius = {sLabel = "Rayon sphère", sDescription = "Rayon de la sphère d'éclairs", aDefault = 2000},
        HitCooldown = {sLabel = "CD entre hits", sDescription = "Cooldown entre hits sphère sur une même cible (ms)", aDefault = 200},
        WallRaitonStacks = {sLabel = "Stacks Raiton (mur)", sDescription = "Stacks Raiton appliquées par contact avec un mur", aDefault = 4},
        RaitonStacks = {sLabel = "Stacks Raiton (sphère)", sDescription = "Stacks Raiton appliquées par la sphère (toutes les 2 hits)", aDefault = 1},
    })
    :SetSkill(function(SKILL)
        if Server then
            function SKILL:Execute()
                local pOwner = self:GetOwner()
                pOwner:Anim("arkaia-game::Attack_CustomMan_Ninjutsu_D63NJ3_Change", {sSlot = "DynamicAK"})

                local nDuration = self:GetStat("Duration")

                self.GM_tHits = {}

                Wait(0.5, function()
                    local nHalfW = 4500
                    local nHalfD = 4500
                    local nHalfH = 4000
                    local nZCenter = 3300
                    local nThick = 500

                    -- VFX
                    pOwner:Particle("arkaia-game::NS_Raiton_Rang_S_plus__Cage", { nTime = nDuration, tPos = Vector(0, 0, 6030), bNoAttach = true, tParameters = { Duration = nDuration + 2 } })
                    pOwner:ScreenShake(10)
                    -- 6 hitboxes (murs de la cage)
                    local tWalls = {
                        { pos = Vector(nHalfW, 0, nZCenter),              size = Vector(nThick, nHalfD, nHalfH) },   -- Mur avant (+X)
                        { pos = Vector(-nHalfW, 0, nZCenter),             size = Vector(nThick, nHalfD, nHalfH) },   -- Mur arrière (-X)
                        { pos = Vector(0, nHalfD, nZCenter),              size = Vector(nHalfW, nThick, nHalfH) },   -- Mur droit (+Y)
                        { pos = Vector(0, -nHalfD, nZCenter),             size = Vector(nHalfW, nThick, nHalfH) },   -- Mur gauche (-Y)
                        { pos = Vector(0, 0, nZCenter + nHalfH),          size = Vector(nHalfW, nHalfD, nThick) },   -- Plafond
                        { pos = Vector(0, 0, nZCenter - nHalfH),          size = Vector(nHalfW, nHalfD, nThick) },   -- Sol
                    }

                    local tWallHitBoxes = {}
                    for _, tWall in ipairs(tWalls) do
                        local eWall = pOwner:AOIHitBox({
                            tPos = tWall.pos,
                            tRot = Rotator(),
                            tSize = tWall.size,
                            nTime = nDuration,
                            bNoAttach = true,
                        })

                        eWall.StartHit = function(_, pVictim)
                            self:Hit(pVictim, nil, true)
                            pVictim:CreateTimer("Raiton_11_WallHit", 2, 0, function()
                                self:Hit(pVictim, nil, true)
                            end)
                        end

                        eWall.EndHit = function(_, pVictim)
                            pVictim:RemoveTimer("Raiton_11_WallHit")
                        end

                        tWallHitBoxes[#tWallHitBoxes + 1] = eWall
                    end
                    -- 6 murs en 1 seul packet Create
                    AOIHitBox_LaunchBatch(tWallHitBoxes)

                    self:End()

                    local vSphereCenter = pOwner:GetLocation() + Vector(0, 0, 1500)
                    local eSphereBox = pOwner:AOISphereBox({
                        vWorldPos = vSphereCenter,
                        tRot = Rotator(),
                        nRadius = self:GetStat("SphereRadius"),
                        nTime = nDuration,
                    })
                    eSphereBox:AttachParticle("arkaia-game::NS_Raiton_Rang_S_plus__Sphere", { nTime = -1, tPos = Vector(0, 0, 0), bDetachOnDestroy = true })
                    -- Son looping attaché (le 2ème loop + le zap sont émis après Launch)
                    eSphereBox:AttachSound("arkaia-game::ArkaiaSFX__Raiton__Rang_S_Revetement_De_Foudre__DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Grainy_ASD", {nTime = -1, bLoop = true, nMaxDistance = 30000, nVolume = 1.4})

                    eSphereBox.OnHit = function(_, pVictim)
                        if _.tHits[pVictim] and _.tHits[pVictim] >= Server.GetTime() then return end
                        _.tHits[pVictim] = Server.GetTime() + self:GetStat("HitCooldown")

                        self:Hit(pVictim)
                        _:Particle("arkaia-game::NS_Raiton_Rang_S_plus__Hit")
                    end

                    eSphereBox:Launch()
                    -- Sons supplémentaires après Launch
                    eSphereBox:Sound("arkaia-game::DSGNMisc_Magic_Energy_Beam_Spell__Complex__Motion__Sparks__Choir_02_ASD", {nTime = -1, bLoop = true, nMaxDistance = 30000, nVolume = 1})
                    eSphereBox:Sound("arkaia-game::ArkaiaSFX__Raiton__Rang_S_plus__Cage_Foudroyante__LASRImpt_Magic_Energy_Spell__Complex__Large__Projectile__Thunder_04_ASD", {nMaxDistance = 30000, nVolume = 1})

                    -- Sphère se déplace toutes les 1s via TranslateTo runtime
                    pOwner:CreateTimer("Raiton_11_Move", 1, 0, function()
                        if not eSphereBox:IsValid() then
                            pOwner:RemoveTimer("Raiton_11_Move")
                            return
                        end

                        eSphereBox:TranslateTo(vSphereCenter + Vector(math.random(-2500, 2500), math.random(-2500, 2500), 0), 1, 0)
                    end)
                    eSphereBox:TranslateTo(vSphereCenter + Vector(math.random(-2500, 2500), math.random(-2500, 2500), 0), 1, 0)
                end)
            end

            function SKILL:OnGuardDamage()
                return self:GetStat("DamagePerTick")
            end

            function SKILL:OnHit(pVictim, bWall)
                local pOwner = self:GetOwner()

                if bWall then
                    pVictim:AddRaitonStack(self:GetStat("WallRaitonStacks"), self:GetOwner(), self)
                    pVictim:Sound("arkaia-game::DSGNMisc_Magic_Energy_Impact__Electricity__Large__Projectile__Fire_Ramp__Thunder_01_ASD", {nVolume = 1.5, nStart = 0.5})
                    pVictim:ScreenShake(10)
                    self:Damage(pVictim, self:GetStat("DamagePerTick"))
                else
                    self.GM_tHits[pVictim] = self.GM_tHits[pVictim] or 0
                    self.GM_tHits[pVictim] = self.GM_tHits[pVictim] + 1

                    self:Damage(pVictim, self:GetStat("DamagePerTick"))

                    if self.GM_tHits[pVictim]%2 == 1 then
                        pVictim:AddRaitonStack(self:GetStat("RaitonStacks"), self:GetOwner(), self)
                    end
                end
                
                if not pVictim:IsValidTimer("Raiton_11_Hit") then
                    pVictim:Particle("arkaia-game::NS_Raiton_Rang_C_Hit", { tPos = Vector(0, 0, -80), sID = "Raiton_11_Hit", nTime = -1 })
                end

                pVictim:CreateTimer("Raiton_11_Hit", 1, 1, function()
                    pVictim:StopParticle("Raiton_11_Hit")
                end)
            end
        end
    end)
]=]


-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_propulseurs_chakra.lua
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

if SERVER then
    util.AddNetworkString("Ark_PropulseursChakra_Toggle")
end

-- Precache centralise dans ark_particules (liste PrecachedParticles), plus de
-- hook precache par-tech : util.PrecacheParticleSystem est SERVER-only et un
-- hook mal garde plantait cote client ("PrecacheParticleSystem a nil value").

local JID = "sub_propulseurs_chakra"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
-- 19/12 : la traînee du lanceur et la poussiere de la cible sont sur des porteurs : la fin du combo n'eteint
-- qu'elles (avant, un StopParticles() general coupait toutes les auras du lanceur ET de la cible).
local AURA_CLE = "Ark_PropulseursPorteur"
local AURA_NOMS = { "arkaia_projectile_juugo_2", "arkaia_shuriken_aura_01_add_01x_2" }
local POUSSIERE_CLE = "Ark_PropulseursPoussiere"
local function AuraTient(p) return p.Ark_PropulseursActive == true end

local function CleanupAttacker(ply)
    if not IsValid(ply) then return end
    ply.Ark_PropulseursActive = false
    ply.Ark_CombatFrozen      = false
    ply.Ark_IsCasting         = false
    ply.bPreventFallDamage    = false
    ply:SetGravity(1)
    ply:SetCollisionGroup(COLLISION_GROUP_PLAYER)
    ARK_PorteurRetirer(ply, AURA_CLE)
end

local function CleanupTarget(target)
    if not IsValid(target) then return end
    -- Point de passage unique du relachement de la cible : la barre tombe avec
    -- le stun, quelle que soit la raison (fin normale, mort, interruption).
    if ARK_StopDuration then ARK_StopDuration(target, JID) end
    if ARK_CC then
        if ARK_CC.Remove then
            ARK_CC.Remove(target, "stun", JID .. "_aerial")
        end
    end
    target.Ark_CombatFrozen   = false
    target.bPreventFallDamage = false
    target:SetGravity(1)
    target:SetCollisionGroup(COLLISION_GROUP_PLAYER)
    if target:GetMoveType() == MOVETYPE_NONE then
        target:SetMoveType(MOVETYPE_WALK)
    end
    ARK_PorteurRetirer(target, POUSSIERE_CLE)
end

local function FaceHorizontal(ply, toward)
    if not IsValid(ply) or not IsValid(toward) then return end
    local dir = toward:GetPos() - ply:GetPos()
    dir.z = 0
    if dir:LengthSqr() < 1 then return end
    ply:SetAngles(Angle(0, dir:Angle().y, 0))
end

ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if not ARK_CLAN_JUGO or not ARK_CLAN_JUGO.IsWhitelisted(ply) then
        ply:ChatPrint("[Clan Jûgo] Cette technique est réservée aux membres du clan Jûgo.")
        return
    end
    if ply.Ark_PropulseursActive then return end

    local lvl  = ARK_GetSubJutsuLevel(ply, JID) or 1
    local data = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
    if not data then return end

    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JID) then return end

    -- Verrouillage : cible la plus proche du crosshair dans le cône de vision
    local lockRange = data.lock_range or 1200
    local aimVec    = ply:GetAimVector()
    local eyePos    = ply:EyePos()
    local target, bestDot = nil, 0.5  -- seuil minimum : ~60° du crosshair

    for _, ent in ipairs(ents.FindInSphere(eyePos, lockRange)) do
        -- 19/12 : la visee ecarte son camp (escouade, lien, interdits) et un joueur invisible : la prise ne se pose
        -- jamais sur eux, et un coequipier devant l'ennemi ne le masque plus.
        if IsValid(ent) and ent:IsPlayer() and ent ~= ply and ent:Alive()
           and not (ARK_AlliesProteges and ARK_AlliesProteges(ply, ent))
           and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(ent)) then
            local dir = (ent:GetPos() + Vector(0, 0, 40) - eyePos):GetNormalized()
            local dot = aimVec:Dot(dir)
            -- LE CONE NE TRAVERSE PLUS LES MURS : seul le decor du monde bloque.
            if dot > bestDot and not util.TraceLine({
                start = eyePos, endpos = ent:WorldSpaceCenter(),
                filter = { ply, ent }, mask = MASK_SOLID_BRUSHONLY,
            }).Hit then
                bestDot = dot
                target  = ent
            end
        end
    end
    if not IsValid(target) then return end
    -- LE COMBO EST UNE PRISE POSEE A LA MAIN (gravite, velocite, SetPos,
    -- MOVETYPE_NONE) : seul son etourdissement passait par ARK_CC. Staff en
    -- moderation, autre dimension, anti-CC ou immunite absolue : pas de prise,
    -- et refus avant tout cout, comme la Main de Shukaku.
    if (ARK_HyugaHorsDeVue and ARK_HyugaHorsDeVue(target))
       or (ARK_IsCCImmune and ARK_IsCCImmune(target)) then
        return
    end

    if not ARK_TryConsumeChakra(ply, data.chakra_cost) then return end
    ARK_SetJutsuCooldown(ply, JID, data.cooldown)

    ply.Ark_PropulseursActive = true
    ply.Ark_CombatFrozen      = true
    ply.Ark_IsCasting         = true
    ply.bPreventFallDamage    = true

    local dashSpeed       = data.dash_speed            or 1200
    local dmg1            = data.damage1               or 100
    local dmg2            = data.damage2               or 80
    local dmg3            = data.damage3               or 200
    local uppercutVel     = data.uppercut_velocity     or 1000
    local finisherVel     = data.finisher_velocity     or 2800
    local suspensionDur   = data.suspension_duration   or 1.5
    local freezeDur       = data.combo_freeze_duration or 2
    local groundStunDur   = data.ground_stun_duration  or 3

    -- Particule chakra propulseurs + aura de charge
    ARK_PorteurParticule(ply, AURA_CLE, AURA_NOMS, AuraTient)

    ply:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    target.bPreventFallDamage = true

    -- Animation de charge (looping, vitesse normale)
    if ARK_ANIM then
        ARK_ANIM:Play(ply, "ark_propulseurs_charge", true, 1.0)
    end

    ply:EmitSound("slayn/arkaia/arkaia_jutsu_jiton_spell05/jiton_fist_impact01.wav", 80, 100)
    ply:EmitSound("slayn/arkaia/arkaia_x/dj.wav", 75, 95)

    net.Start("Ark_PropulseursChakra_Toggle")
        net.WriteEntity(ply)
        net.WriteBool(true)
    net.SendPVS(ply:GetPos())

    local dashTimerID = "Ark_Propulseurs_Dash_" .. ply:EntIndex()
    local hasHit      = false

    -- ── Phase 1 : Charge continue vers la cible ──────────────────────────────
    timer.Create(dashTimerID, 0.05, 40, function()
        if not IsValid(ply) or not ply:Alive() or hasHit then
            timer.Remove(dashTimerID)
            return
        end

        if not IsValid(target) or not target:Alive() then
            timer.Remove(dashTimerID)
            CleanupAttacker(ply)
            net.Start("Ark_PropulseursChakra_Toggle")
                net.WriteEntity(ply)
                net.WriteBool(false)
            net.SendPVS(ply:GetPos())
            return
        end

        -- Velocity corrigée vers la cible (SetVelocity est additif sur les joueurs)
        local dir    = (target:GetPos() - ply:GetPos()):GetNormalized()
        local needed = dir * dashSpeed
        ply:SetVelocity(needed - ply:GetVelocity())
        ply:SetEyeAngles(dir:Angle())

        if ply:GetPos():Distance(target:GetPos()) >= 80 then return end

        -- Contact a travers une cloison mince : pas un contact. Le combo pose
        -- ensuite le lanceur a 55 u de la cible par SetPos, il passait le mur.
        if util.TraceLine({
            start = ply:WorldSpaceCenter(), endpos = target:WorldSpaceCenter(),
            filter = { ply, target }, mask = MASK_SOLID_BRUSHONLY,
        }).Hit then
            return
        end

        -- Cible devenue intouchable pendant la charge (immunite prise en
        -- route) : la prise ne se pose pas.
        if target:GetNWBool("ARK_InStaffMode", false)
           or (ARK_IsCCImmune and ARK_IsCCImmune(target)) then
            hasHit = true
            timer.Remove(dashTimerID)
            CleanupAttacker(ply)
            net.Start("Ark_PropulseursChakra_Toggle")
                net.WriteEntity(ply)
                net.WriteBool(false)
            net.SendPVS(ply:GetPos())
            return
        end

        -- ── Contact ! ────────────────────────────────────────────────────────
        hasHit = true
        timer.Remove(dashTimerID)

        ply:SetVelocity(-ply:GetVelocity())

        -- Trail aérien : attaché au joueur, suit ses déplacements, stoppé par CleanupAttacker
        -- (reposer le porteur retire d'abord l'ancien : meme effet que l'arret puis la pose d'avant)
        ARK_PorteurParticule(ply, AURA_CLE, AURA_NOMS, AuraTient)

        -- Stun ARK pour toute la phase aérienne
        target.Ark_CombatFrozen = true
        target:SetCollisionGroup(COLLISION_GROUP_WEAPON)
        if ARK_CC and ARK_CC.Add then
            ARK_CC.Add(target, "stun", JID .. "_aerial", freezeDur + suspensionDur + 1.5, ply)
        end

        -- Barre sur la VICTIME : elle est saisie et emportee en l'air, sans
        -- reprendre la main avant la fin de la phase aerienne.
        if ARK_StartDuration then
            ARK_StartDuration(target, JID, "Emporte en l'air",
                freezeDur + suspensionDur + 1.5, Color(150, 220, 255))
        end

        -- Face à face — orientation horizontale forcée
        local hitDir = (ply:GetPos() - target:GetPos()):GetNormalized()
        ply:SetPos(target:GetPos() - hitDir * 55)
        FaceHorizontal(ply, target)
        -- Cible orientée dans le sens du knockback
        local awayDir = (target:GetPos() - ply:GetPos())
        awayDir.z = 0
        if awayDir:LengthSqr() > 1 then
            target:SetAngles(Angle(0, awayDir:Angle().y, 0))
        end

        timer.Simple(freezeDur, function()
            if IsValid(target) then target.Ark_CombatFrozen = false end
        end)

        -- ── Phase 2 : Préparation uppercut ───────────────────────────────────
        if ARK_ANIM then ARK_ANIM:Play(ply, "ark_propulseurs_prep") end

        -- ── Phase 3 : Uppercut ───────────────────────────────────────────────
        timer.Simple(0.3, function()
            if not IsValid(ply) or not IsValid(target) then
                CleanupAttacker(ply)
                CleanupTarget(target)
                return
            end

            FaceHorizontal(ply, target)
            if ARK_ANIM then
                ARK_ANIM:Play(ply,    "ark_propulseurs_uppercut")
                ARK_ANIM:Play(target, "ark_chute_victim_spin")
            end

            if CombatDamage and CombatDamage.ApplyPhysical then
                CombatDamage:ApplyPhysical(ply, target, dmg1)
            end

            local hitPos = target:GetPos() + Vector(0, 0, 50)
            ParticleEffect("arkaia_12_hitpack_2", hitPos, Angle(0, 0, 0))
            ParticleEffect("arkaia_14_hitpack_2", hitPos, Angle(0, 0, 0))
            ParticleEffect("arkaia_17_hitpack_3", hitPos, Angle(0, 0, 0))
            ParticleEffect("arkaia_hit10",                    hitPos, Angle(0, 0, 0))

            util.ScreenShake(target:GetPos(), 15, 15, 0.5, 500)
            ply:EmitSound("slayn/arkaia/arkaia_battle/taijutsu5.wav", 75, 100 + math.random(-20, 20))

            -- Propulser la cible vers le haut
            target:SetVelocity(Vector(0, 0, uppercutVel) - target:GetVelocity())

            -- Attaquant suit (léger délai pour que l'anim joue)
            timer.Simple(0.05, function()
                if not IsValid(ply) then return end
                ply:SetVelocity(Vector(0, 0, uppercutVel + 100) - ply:GetVelocity())
                ply:SetGravity(0.001)
            end)

            -- ── Phase 4 : Second impact aérien ───────────────────────────────
            timer.Simple(0.35, function()
                if not IsValid(ply) or not IsValid(target) then
                    CleanupAttacker(ply)
                    CleanupTarget(target)
                    return
                end

                FaceHorizontal(ply, target)
                if ARK_ANIM then ARK_ANIM:Play(ply, "ark_propulseurs_aerial") end

                -- Téléporter l'attaquant près de la cible en l'air
                ply:SetPos(target:GetPos() + Vector(0, 0, -40))
                ply:SetGravity(0.00001)
                ply:SetVelocity(-ply:GetVelocity())
                target:SetGravity(0.00001)
                target:SetVelocity(-target:GetVelocity())

                if CombatDamage and CombatDamage.ApplyPhysical then
                    CombatDamage:ApplyPhysical(ply, target, dmg2)
                end

                ParticleEffect("arkaia_17_hitpack_3", target:GetPos() + Vector(0, 0, 50), Angle(0, 0, 0))
                util.ScreenShake(target:GetPos(), 10, 10, 0.3, 400)
                ply:EmitSound("slayn/arkaia/arkaia_battle/taijutsu4.wav", 75, 100 + math.random(-20, 20))

                -- Propulser légèrement vers le haut avant la suspension
                target:SetVelocity(Vector(0, 0, 200))

                if ARK_ANIM then ARK_ANIM:Play(target, "ark_chute_victim_spin") end

                -- ── Phase 5 : Suspension aérienne (1.5s) ─────────────────────
                timer.Simple(0.4, function()
                    if not IsValid(ply) or not IsValid(target) then
                        CleanupAttacker(ply)
                        CleanupTarget(target)
                        return
                    end

                    -- Geler les deux en l'air
                    ply:SetPos(target:GetPos() + Vector(0, 0, -50))
                    ply:SetGravity(0.00001)
                    ply:SetVelocity(-ply:GetVelocity())
                    target:SetGravity(0.00001)
                    target:SetVelocity(-target:GetVelocity())

                    -- Orienter l'attaquant horizontalement pour l'animation aérienne
                    local faceDir = (target:GetPos() - ply:GetPos())
                    faceDir.z = 0
                    if faceDir:LengthSqr() < 1 then faceDir = ply:GetForward() faceDir.z = 0 end
                    ply:SetEyeAngles(faceDir:GetNormalized():Angle())

                    if ARK_ANIM then
                        ARK_ANIM:Play(ply,    "ark_propulseurs_suspension")
                        ARK_ANIM:Play(target, "ark_chute_victim_spin", true)
                    end

                    -- ── Phase 6 : Finisher ────────────────────────────────────
                    timer.Simple(suspensionDur, function()
                        if not IsValid(ply) or not IsValid(target) then
                            CleanupAttacker(ply)
                            CleanupTarget(target)
                            return
                        end

                        FaceHorizontal(ply, target)
                        if ARK_ANIM then ARK_ANIM:Play(ply, "ark_propulseurs_finisher") end

                        -- Attaquant au-dessus de la cible
                        ply:SetPos(target:GetPos() + Vector(0, 0, 60))
                        ply:SetGravity(1)
                        target:SetGravity(1)

                        -- Particules du coup final au moment de l'impact
                        local kickPos = target:GetPos() + Vector(0, 0, 50)
                        ParticleEffect("arkaia_7_hitpack_2", kickPos, Angle(0, 0, 0))
                        ParticleEffect("arkaia_martialhit_glow_2",          kickPos, Angle(0, 0, 0))
                        util.ScreenShake(target:GetPos(), 20, 20, 0.5, 600)
                        ply:EmitSound("slayn/arkaia/arkaia_battle/taijutsu5.wav", 75, 100 + math.random(-20, 20))

                        -- Restaurer la collision avant le vol pour que la trace soit exacte
                        target:SetCollisionGroup(COLLISION_GROUP_PLAYER)

                        -- Trace vers le sol pour calculer la hauteur réelle
                        local traceDown = util.TraceLine({
                            start  = target:GetPos() + Vector(0, 0, 5),
                            endpos = target:GetPos() - Vector(0, 0, 8192),
                            filter = target,
                            mask   = MASK_PLAYERSOLID,
                        })
                        local distToGround = traceDown.Hit
                            and math.max(10, target:GetPos().z - traceDown.HitPos.z)
                            or 600

                        -- Temps de chute : h = v0*t + 0.5*g*t²  →  t = (sqrt(v0²+2gh) - v0) / g
                        local v0       = finisherVel
                        local grav     = 600  -- sv_gravity par défaut GMod
                        local fallTime = (math.sqrt(v0 * v0 + 2 * grav * distToGround) - v0) / grav
                        fallTime = math.Clamp(fallTime + 0.06, 0.08, 2.5)

                        -- Écraser vers le sol
                        target:SetVelocity(Vector(0, 0, -finisherVel)        - target:GetVelocity())
                        ply:SetVelocity(Vector(0, 0, -(finisherVel - 600))   - ply:GetVelocity())

                        ply:EmitSound("slayn/arkaia/arkaia_x/dj.wav", 75, 100)

                        -- ── Impact au sol (temps calculé depuis la distance réelle) ──
                        timer.Simple(fallTime, function()
                            if not IsValid(target) then
                                CleanupAttacker(ply)
                                return
                            end

                            local groundPos = target:GetPos()

                            if target:Alive() then
                                if CombatDamage and CombatDamage.ApplyPhysical then
                                    CombatDamage:ApplyPhysical(ply, target, dmg3)
                                end
                            end

                            ParticleEffect("arkaia_1_rockdome_around_impact", groundPos, Angle(0, 0, 0))
                            -- comme avant, CleanupTarget la retire plus bas dans la meme image
                            ARK_PorteurParticule(target, POUSSIERE_CLE, "arkaia_dust_roll_2_2")
                            util.ScreenShake(groundPos, 30, 30, 1.2, 1000)
                            sound.Play("slayn/arkaia/arkaia_jutsu_doton/earth14.wav", groundPos, 80, 100, 1)

                            if ARK_ANIM then ARK_ANIM:Play(target, "ark_chute_victim_ground") end

                            -- Stun au sol via ARK_CC + MOVETYPE_NONE
                            if ARK_CC and ARK_CC.Add then
                                ARK_CC.Add(target, "stun", JID .. "_ground", groundStunDur, ply)
                            end
                            -- Immunite prise pendant le combo : pas de clouage au sol.
                            local clouer = not (target:GetNWBool("ARK_InStaffMode", false)
                                or (ARK_IsCCImmune and ARK_IsCCImmune(target)))
                            if clouer then target:SetMoveType(MOVETYPE_NONE) end
                            target:SetVelocity(-target:GetVelocity())
                            timer.Simple(groundStunDur, function()
                                if IsValid(target) then
                                    if target:GetMoveType() == MOVETYPE_NONE then
                                        target:SetMoveType(MOVETYPE_WALK)
                                    end
                                    target.Ark_CombatFrozen = false
                                end
                            end)

                            -- Séparer les deux joueurs (anti-clipping)
                            if IsValid(ply) then
                                ply:SetVelocity(-ply:GetVelocity())
                                local sep = (ply:GetPos() - groundPos)
                                sep.z = 0
                                if sep:LengthSqr() < 1 then sep = ply:GetForward() sep.z = 0 end
                                local destXY = groundPos + sep:GetNormalized() * 80
                                local tr = util.TraceLine({
                                    start  = destXY + Vector(0, 0, 300),
                                    endpos = destXY - Vector(0, 0, 100),
                                    filter = ply,
                                    mask   = MASK_PLAYERSOLID,
                                })
                                ply:SetPos(tr.Hit and (tr.HitPos + Vector(0, 0, 2)) or destXY)
                                ply:SetVelocity(-ply:GetVelocity())
                            end

                            CleanupAttacker(ply)
                            CleanupTarget(target)

                            -- Silence pendant le stun au sol (CleanupTarget a remis CombatFrozen à false)
                            if IsValid(target) then
                                target.Ark_CombatFrozen = true
                            end

                            if IsValid(ply) then
                                net.Start("Ark_PropulseursChakra_Toggle")
                                    net.WriteEntity(ply)
                                    net.WriteBool(false)
                                net.SendPVS(groundPos)
                            end
                        end)
                    end)
                end)
            end)
        end)
    end)

    -- Timeout si aucun contact (2 secondes max de charge)
    timer.Simple(2.05, function()
        if hasHit or not IsValid(ply) then return end
        CleanupAttacker(ply)
        net.Start("Ark_PropulseursChakra_Toggle")
            net.WriteEntity(ply)
            net.WriteBool(false)
        net.SendPVS(ply:GetPos())
    end)
end

if SERVER then
    hook.Add("PlayerDeath", "Ark_PropulseursChakra_CleanDeath", function(ply)
        if IsValid(ply) and ply.Ark_PropulseursActive then
            CleanupAttacker(ply)
        end
    end)

    hook.Add("PlayerDisconnected", "Ark_PropulseursChakra_CleanDC", function(ply)
        if IsValid(ply) and ply.Ark_PropulseursActive then
            CleanupAttacker(ply)
        end
    end)

    return
end

-- ─── CLIENT ───────────────────────────────────────────────────────────────────

net.Receive("Ark_PropulseursChakra_Toggle", function()
    local ply    = net.ReadEntity()
    local enable = net.ReadBool()
    if not IsValid(ply) then return end

    if enable then
        if ply == LocalPlayer() then
            local flash = vgui.Create("DPanel")
            flash:SetSize(ScrW(), ScrH())
            flash:SetPos(0, 0)
            flash.StartTime = CurTime()
            flash.Paint = function(self, w, h)
                local alpha = math.max(0, 160 - (CurTime() - self.StartTime) * 320)
                draw.RoundedBox(0, 0, 0, w, h, Color(180, 80, 0, alpha))
                if alpha <= 0 then self:Remove() end
            end
            timer.Simple(0.5, function() if IsValid(flash) then flash:Remove() end end)
        end
    end
end)



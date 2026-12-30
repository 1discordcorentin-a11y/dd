-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/sh_sword_passives.lua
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

if CLIENT then

    net.Receive("ARK_GunbaiBlur", function()
        local duration = net.ReadFloat() or 2

        hook.Add("RenderScreenspaceEffects", "ARK_GunbaiBlurToyTown", function()
            DrawToyTown(2, ScrH() / 2)
            DrawMotionBlur(0.1, 0.5, 0.05)
        end)

        util.ScreenShake(LocalPlayer():GetPos(), 5, 5, duration, 100)

        timer.Create("ARK_StopGunbaiBlur", duration, 1, function()
            hook.Remove("RenderScreenspaceEffects", "ARK_GunbaiBlurToyTown")
        end)
    end)

    net.Receive("ARK_FluteBlur", function()
        local duration = net.ReadFloat() or 4

        hook.Add("RenderScreenspaceEffects", "ARK_FluteBlurEffect", function()
            DrawToyTown(3, ScrH() / 2)
            DrawMotionBlur(0.15, 0.6, 0.04)
        end)

        util.ScreenShake(LocalPlayer():GetPos(), 8, 8, duration, 150)

        timer.Create("ARK_StopFluteBlur", duration, 1, function()
            hook.Remove("RenderScreenspaceEffects", "ARK_FluteBlurEffect")
        end)
    end)

    return
end

util.AddNetworkString("ARK_GunbaiBlur")
util.AddNetworkString("ARK_FluteBlur")

local KIBA_CHAIN_RADIUS = 400
local KIBA_STUN_DURATION = 3.5
local KIBA_CHAIN_DAMAGE = 150
local KIBA_FIRST_DAMAGE = 200
local KIBA_PARTICLE_DURATION = 4

-- 19/12 : chaque eclair est sur un porteur, retire au bout de `delay`. Avant, un StopParticles() 4 s apres effacait
-- TOUTES les particules du porteur de Kiba et de chaque cible de la chaine (auras de leurs autres techniques comprises).
-- Retire seulement si c'est encore le meme : une foudre suivante a pu le remplacer.
local function KibaEclair(ent, cle, nom, delay)
    local p = ARK_PorteurParticule(ent, cle, nom)
    timer.Simple(delay, function()
        if IsValid(ent) and ent[cle] == p then ARK_PorteurRetirer(ent, cle) end
    end)
end

-- vrai stun du projet (IsStunned) : bloque aussi le lancement de jutsus,
-- pas seulement le déplacement — un Freeze moteur laissait la cible caster
local function ARK_KibaApplyStun(target, duration, attacker)
    if not ARK_EstCibleCombat(target) then return end
    if target.Ark_Stun then
        target:Ark_Stun(duration, attacker)
    elseif ARK_ApplyStun then
        ARK_ApplyStun(target, duration)
    end
end

--- La foudre blesse par `CombatDamage` quand la cible est un joueur.
---
--- LE `TakeDamageInfo` BRUT D'AVANT NE FAISAIT RIEN AUX JOUEURS — ou pire.
--- ark_core annule tout degat moteur sur un joueur (sh_death.lua,
--- ARK_TEMP_INVINCIBLE) : les PV Ark ne vivent que dans `CombatDamage:Apply`.
--- Et ce chemin brut avait un second effet, celui-la visible : il passait par
--- le hook `EntityTakeDamage` ou vit le PASSIF de Kiba — 20 % de chance de
--- relancer la foudre a chaque degat. La foudre reveillait donc son propre
--- passif, qui relancait la foudre, qui... A trois joueurs a portee, ca ne
--- s'arretait plus. C'est ce que Slayn voyait comme « le E a l'infini ».
--- `CombatDamage` ne passe pas par `EntityTakeDamage` : la boucle est coupee
--- a la source. Les PNJ gardent le chemin brut, c'est le leur.
local function Foudroyer(owner, cible, degats)
    -- Un mannequin d'entrainement aussi : CombatDamage le route vers son compteur.
    if ARK_EstCibleCombat(cible) and CombatDamage and CombatDamage.ApplyKenjutsu then
        CombatDamage:ApplyKenjutsu(owner, cible, degats)
        return
    end
    local inflictor = owner:GetActiveWeapon()
    if not IsValid(inflictor) then inflictor = owner end
    local dmg = DamageInfo()
    dmg:SetDamage(degats)
    dmg:SetAttacker(owner)
    dmg:SetInflictor(inflictor)
    dmg:SetDamageType(DMG_SHOCK)
    cible:TakeDamageInfo(dmg)
end

--- Tant qu'une foudre court pour ce porteur, le passif ne peut pas en
--- relancer une autre. Second verrou, independant du premier : si un jour un
--- degat brut revient dans la chaine, la boucle reste fermee quand meme.
local KIBA_CHAINE_DUREE = 4

-- 18/12 (relais, point 4) : un rebond de la foudre exige la vue, du point de rebond precedent au centre de la cible. Meme test
-- que la cible de repli de Kiba (sv_kiba.lua, KibaAVue) : rayon du monde seul (MASK_SOLID_BRUSHONLY), les joueurs ne cachent rien.
local function KibaRebondAVue(depuis, cible)
    local tr = util.TraceLine({ start = depuis:WorldSpaceCenter(), endpos = cible:WorldSpaceCenter(), mask = MASK_SOLID_BRUSHONLY })
    return not tr.Hit
end

function ARK_KibaChainLightning(owner, firstTarget)
    if not IsValid(owner) or not IsValid(firstTarget) then return end
    owner.Ark_KibaChainJusqua = CurTime() + KIBA_CHAINE_DUREE

    KibaEclair(owner, "Ark_KibaFrappePorteur", "arkaia_8_lightning_strike_main", KIBA_PARTICLE_DURATION)
    owner:EmitSound("ambient/energy/zap1.wav", 85, 100, 1)

    timer.Simple(0.3, function()
        if not IsValid(owner) then return end
        -- meme fin qu'avant : KIBA_PARTICLE_DURATION apres le debut de la foudre
        KibaEclair(owner, "Ark_KibaEclairPorteur", "arkaia_8_lightning", KIBA_PARTICLE_DURATION - 0.3)

    end)

    timer.Simple(0.5, function()
        if not IsValid(owner) or not IsValid(firstTarget) then return end
        if not ARK_EstCibleCombat(firstTarget) or not firstTarget:Alive() then return end

        ARK_KibaApplyStun(firstTarget, KIBA_STUN_DURATION, owner)
        firstTarget:EmitSound("ambient/energy/zap1.wav", 75, 120, 0.8)
        KibaEclair(firstTarget, "Ark_KibaFoudreCible", "arkaia_explosion_building_lightning_2_2", KIBA_PARTICLE_DURATION)

        Foudroyer(owner, firstTarget, KIBA_FIRST_DAMAGE)

        util.ScreenShake(firstTarget:GetPos(), 10, 5, KIBA_STUN_DURATION, 300)

        local stunned = { [firstTarget] = true, [owner] = true }
        local chainQueue = { firstTarget }
        local chainDelay = 0

        local function ProcessChain()
            if #chainQueue == 0 then return end

            local current = table.remove(chainQueue, 1)
            if not IsValid(current) then
                ProcessChain()
                return
            end

            chainDelay = chainDelay + 0.3

            for _, nearby in ipairs(ARK_CiblesCombat()) do
                if ARK_EstModeStaff and ARK_EstModeStaff(nearby) then continue end   -- mode staff : hors du monde
                if IsValid(nearby) and nearby:Alive() and not stunned[nearby] then
                    local dist = current:GetPos():Distance(nearby:GetPos())
                    -- 18/12 (relais, point 4) : plus de rebond a travers un mur, ni sur un allie du porteur (escouade, lien,
                    -- interdits). Une cible cachee de ce point reste prenable par un rebond suivant qui la voit.
                    if dist <= KIBA_CHAIN_RADIUS and KibaRebondAVue(current, nearby)
                        and not (ARK_AlliesProteges and ARK_AlliesProteges(owner, nearby)) then
                        stunned[nearby] = true
                        table.insert(chainQueue, nearby)

                        local delay = chainDelay
                        timer.Simple(delay, function()
                            if not IsValid(nearby) or not IsValid(owner) then return end
                            if not ARK_EstCibleCombat(nearby) or not nearby:Alive() then return end

                            ARK_KibaApplyStun(nearby, KIBA_STUN_DURATION, owner)
                            nearby:EmitSound("ambient/energy/zap1.wav", 75, 130, 0.7)
                            KibaEclair(nearby, "Ark_KibaFoudreCible", "arkaia_explosion_building_lightning_2_2", KIBA_PARTICLE_DURATION)

                            Foudroyer(owner, nearby, KIBA_CHAIN_DAMAGE)

                            util.ScreenShake(nearby:GetPos(), 8, 5, KIBA_STUN_DURATION, 200)
                        end)
                    end
                end
            end

            if #chainQueue > 0 then
                timer.Simple(0.3, ProcessChain)
            end
        end

        ProcessChain()
    end)
end

hook.Add("EntityTakeDamage", "ARK_SwordPassives", function(target, dmginfo)
    local attacker = dmginfo:GetAttacker()

    if not IsValid(attacker) or not attacker:IsPlayer() then return end

    local wep = attacker:GetActiveWeapon()
    if not IsValid(wep) then return end

    local class = wep:GetClass()

    if class == "ark_swep_gunbai" then
        if math.random(1, 5) == 1 then
            -- Sur une arme qui frappe vite, ce brouillage se rearme en boucle.
            -- Une perception assez forte n'est pas atteinte.
            if target:IsPlayer() and not (ARK_IsPerceptionImmune and ARK_IsPerceptionImmune(target)) then
                net.Start("ARK_GunbaiBlur")
                net.WriteFloat(2)
                net.Send(target)

                attacker:ChatPrint("🌪️ Gunbai : Vision troublée !")
            end
        end
    end

    if class == "ark_swep_kiba" then
        -- Une foudre a la fois : la sienne ne peut pas se relancer elle-meme.
        if (attacker.Ark_KibaChainJusqua or 0) > CurTime() then return end
        -- LE PASSIF NE DOUBLE PAS LE COUP SPECIAL. Il lance la meme foudre :
        -- pendant la recharge du coup special, on aurait dit que celui-ci se
        -- relancait tout seul (« des fois elle lance plusieurs fois le coup
        -- spe », 7 octobre 2026).
        local cfgKiba = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig("ark_swep_kiba")
        local nomSpe = cfgKiba and cfgKiba.ability and cfgKiba.ability.name
        if nomSpe and ARK_SWORD_ABILITIES and ARK_SWORD_ABILITIES.IsOnCooldown
            and ARK_SWORD_ABILITIES:IsOnCooldown(attacker, nomSpe) then return end
        if math.random(1, 5) == 1 then
            if ARK_EstCibleCombat(target) then
                ARK_KibaChainLightning(attacker, target)
            end
        end
    end

    if class == "ark_swep_samehada" then
        if math.random(1, 5) == 1 then
            if target:IsPlayer() then

                local stealAmount = 50
                local targetChakra = target:GetNWInt("Chakra", 0)
                local myChakra = attacker:GetNWInt("Chakra", 0)

                if targetChakra > 0 then
                    local stolen = math.min(targetChakra, stealAmount)
                    target:SetNWInt("Chakra", targetChakra - stolen)
                    attacker:SetNWInt("Chakra", myChakra + stolen)

                    attacker:ChatPrint("🦈 Samehada : " .. stolen .. " Chakra absorbé !")
                    target:EmitSound("npc/barnacle/barnacle_gulp1.wav")
                end
            end
        end
    end

    if class == "ark_swep_faux_saiya" then
        if target:IsPlayer() then
            local bleedCfg = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig("ark_swep_faux_saiya")
            local bleed = bleedCfg and bleedCfg.bleed or {}
            local tickDmg = bleed.damagePerTick or 15
            local tickRate = bleed.tickRate or 1
            local duration = bleed.duration or 8
            local ticks = math.floor(duration / tickRate)

            local bleedID = "Ark_FauxSaiya_Bleed_" .. attacker:SteamID64() .. "_" .. target:SteamID64() .. "_" .. math.Round(CurTime() * 100)

            target:EmitSound("slayn/arkaia/arkaia_physics_flesh/flesh_bloody_break.wav", 60, 120, 0.4)

            timer.Create(bleedID, tickRate, ticks, function()
                if not IsValid(target) or not target:Alive() or not IsValid(attacker) then
                    timer.Remove(bleedID)
                    return
                end

                if CombatDamage and CombatDamage.ApplyKenjutsu then
                    -- Amplification de saignement de l'equipement (Talisman) et
                    -- marqueur DoT : ce saignement les ignorait tous les deux.
                    local amp = attacker.Ark_EquipBleedDamageMult or 1
                    if ARK_RunDoTTick then
                        ARK_RunDoTTick(function()
                            CombatDamage:ApplyKenjutsu(attacker, target, tickDmg * amp)
                        end)
                    else
                        CombatDamage:ApplyKenjutsu(attacker, target, tickDmg * amp)
                    end
                else
                    local bleedDmg = DamageInfo()
                    bleedDmg:SetDamage(tickDmg)
                    bleedDmg:SetAttacker(attacker)
                    bleedDmg:SetInflictor(attacker:GetActiveWeapon() or attacker)
                    bleedDmg:SetDamageType(DMG_SLASH)
                    target:TakeDamageInfo(bleedDmg)
                end
            end)
        end
    end

    -- 19/12/2026 : seulement le coup de SA lame (inflicteur = l'arme). Un coup de sabre sur un joueur ne passe pas par
    -- ce crochet (CombatDamage:ApplyKenjutsu, sans TakeDamageInfo : l'effet de Shibuki sur les joueurs est l'eclat du
    -- coup final, sh_weapon_hit_effects.lua). Ici n'arrivaient que des degats moteur : coups sur une cible non joueur,
    -- mais aussi n'importe quel degat moteur inflige pendant qu'on tient Shibuki (une technique, par exemple), qu'un
    -- tirage doublait. Le x2 reste donc celui de la lame sur ce qui n'est pas un joueur.
    -- report-bug #46 (Kanban #1209), 22/12 : « l'arme semble avoir un passif qui double les degats des jutsus » (staff).
    -- L'inflicteur seul ne suffisait pas : des techniques posent l'arme tenue comme inflicteur (golem doton, main du
    -- Shukaku, flaque Deiton, combat d'ark_toshi sur un PNJ...) et etaient doublees sur un PNJ ou un mannequin. Ici,
    -- seulement le coup d'epee du SWEP (DoSlash : DMG_SLASH, inflicteur = l'arme) sur ce qui n'est ni joueur ni
    -- mannequin. Joueurs et mannequins : fnPreHit de Shibuki (sh_weapon_hit_effects.lua), un seul tirage par coup.
    if class == "ark_swep_shibuki" and dmginfo:GetInflictor() == wep and dmginfo:IsDamageType(DMG_SLASH)
        and not (ARK_EstCibleCombat and ARK_EstCibleCombat(target)) then
        if math.random(1, 5) == 1 then

            dmginfo:ScaleDamage(2)

            local effectdata = EffectData()
            effectdata:SetOrigin(target:GetPos() + Vector(0, 0, 40))
            util.Effect("Explosion", effectdata)

            attacker:ChatPrint("💥 Shibuki : Explosion critique (x2 Dégâts) !")
        end
    end
end)

hook.Add("DoPlayerDeath", "ARK_KubikiribochoHeal", function(victim, attacker, dmginfo)
    if IsValid(attacker) and attacker:IsPlayer() and attacker != victim then
        local wep = attacker:GetActiveWeapon()
        if IsValid(wep) and wep:GetClass() == "ark_swep_kubikiribocho" then

            -- 19/12 : soin par le point de passage commun, meme montant : plafond au maximum reel (Ark_MaxHP), vraie vie
            -- (Ark_HP), soins refuses ou reduits. Avant, SetHealth brut : des PV au-dessus du maximum, Ark_HP inchange.
            if ARK_AddHP then
                ARK_AddHP(attacker, 500)
            else
                local currentHP = attacker:Health()
                attacker:SetHealth(math.min(currentHP + 500, attacker:GetNWInt("Ark_MaxHP", attacker:GetMaxHealth())))
            end

            attacker:EmitSound("npc/antlion/shell_impact4.wav")
            attacker:ChatPrint("🩸 Kubikiribocho : Sang drainé (+500 HP) !")
        end
    end
end)


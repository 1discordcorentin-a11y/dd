-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/hyuga_tourbillon.lua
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

-- ── Marcher pendant la toupie ───────────────────────────────────────────────
--
-- La part de vitesse laissee au lanceur etait lue, puis aussitot annulee : le
-- lancer pose Ark_CombatFrozen, et sh_stun.lua traduit ce drapeau en
-- SetMaxSpeed(0) dans SetupMove. Quelle que soit la valeur du panel, on restait
-- plante au sol.
--
-- Le gel de combat reste pose : il coupe dash, double saut, saut de chakra,
-- taijutsu et capacites de sabre pendant l'invulnerabilite. On demande
-- seulement a sh_stun de laisser la MARCHE (Ark_GelMarcheJusqua), et c'est ce
-- crochet qui la borne.
--
-- Il tourne des deux cotes : borne sur le serveur seul, le client predisait sa
-- marche a pleine vitesse et se faisait tirer en arriere a chaque correction.
-- Le client lit les deux valeurs reseau posees au lancer.
local BOUTONS_MARCHE = bit.bor(IN_FORWARD, IN_BACK, IN_MOVELEFT, IN_MOVERIGHT)

hook.Add("SetupMove", "Hyuga_Tourbillon_BlockMove", function(ply, mv)
    local part
    if SERVER then
        if not ply.Hyuga_TourbillonFrozen then return end
        part = ply.Hyuga_TourbillonVitesse or 0
    else
        if not ply:GetNWBool("Hyuga_TourbillonActive", false) then return end
        part = ply:GetNWFloat("Hyuga_TourbillonVitesse", 0)
    end

    if part <= 0 then
        mv:SetMaxSpeed(0)
        mv:SetMaxClientSpeed(0)
        mv:SetForwardSpeed(0)
        mv:SetSideSpeed(0)
    else
        -- Plafond CLIENT seulement : le moteur retient le plus petit des deux
        -- plafonds, un gel pose par ailleurs (SetMaxSpeed(0)) garde le dessus.
        local vitesse = (ply:GetWalkSpeed() or 200) * part
        mv:SetMaxClientSpeed(vitesse)
        mv:SetForwardSpeed(math.Clamp(mv:GetForwardSpeed(), -vitesse, vitesse))
        mv:SetSideSpeed(math.Clamp(mv:GetSideSpeed(), -vitesse, vitesse))
    end

    -- Ni saut, ni accroupi, ni sprint : la toupie tient au sol. Le gel de
    -- sh_stun coupait deja toutes les touches ; on ne rend que la marche.
    mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), BOUTONS_MARCHE))
end)

if not SERVER then return end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local JUTSU_ID = "hyuga_tourbillon"

local function GetTourbillonStats(ply)
    local lvl = ARK_GetClanJutsuLevel(ply, JUTSU_ID) or 1
    local cfg = ARK_CLANS_SV.GetJutsuConfig("Hyuga", JUTSU_ID, lvl)
    return cfg
end

local TourbillonActivePlayers = {}

hook.Add("PlayerDisconnected", "Hyuga_Tourbillon_TrackingCleanup", function(ply)
    TourbillonActivePlayers[ply] = nil
end)

local function ResetTourbillon(ply)
    if not IsValid(ply) then return end

    ply.TourbillonActive = false
    ply.Hyuga_TourbillonFrozen = false
    ply.Hyuga_TourbillonVitesse = nil
    ply.Ark_GelMarcheJusqua = nil
    ply.Hyuga_TourbillonNextAnim = nil
    TourbillonActivePlayers[ply] = nil

    ply:SetNWBool("Hyuga_TourbillonActive", false)

    ply:GodDisable()

    hook.Remove("Solve.Naruto:PreventStun", "Hyuga_Tourbillon_StunImmune_" .. ply:EntIndex())

    if IsValid(ply.Hyuga_TourbillonFX) then
        ply.Hyuga_TourbillonFX:Remove()
        ply.Hyuga_TourbillonFX = nil
    end
end

local function StopTourbillon(ply)
    if not IsValid(ply) then return end
    if not ply.TourbillonActive then return end

    ARK_StopDuration(ply, JUTSU_ID)

    local eidx = ply:EntIndex()
    local tDuration = "Hyuga_Tourbillon_Duration_" .. eidx
    local tDamage = "Hyuga_Tourbillon_Damage_" .. eidx

    if timer.Exists(tDuration) then timer.Remove(tDuration) end
    if timer.Exists(tDamage) then timer.Remove(tDamage) end

    ply.Ark_CombatFrozen = false

    ply:EmitSound("hyuga/tourbillon_end.wav", 75, 100)

    -- ark_tourbillon_end retire : cle jamais declaree dans ARK_ANIM.Sequences
    -- (aucune sequence "tourbillon end" dans les mdl) -> evite le spam "Sequence not found"

    ResetTourbillon(ply)
end

local function PerformJutsu(ply, cfg)
    if not IsValid(ply) then return end
    if ply.TourbillonActive then return end

    local eidx = ply:EntIndex()

    ARK_SetJutsuCooldown(ply, JUTSU_ID, cfg.cooldown)

    local duration = cfg.duration or 3
    local ticks = cfg.ticks or 3
    local damage = cfg.damage or 50
    local push = cfg.push or 200
    -- Rayon de l'aura, reglable au panel (300 en dur avant d'etre expose).
    local rayon = tonumber(cfg.radius) or 300

    ply.TourbillonActive = true
    TourbillonActivePlayers[ply] = true
    ply.Hyuga_TourbillonFrozen = true
    -- Part de la vitesse de marche laissee au lanceur pendant le tourbillon.
    -- Zero = fige sur place, comme avant ; le saut reste interdit.
    ply.Hyuga_TourbillonVitesse = math.Clamp(tonumber(cfg.walk_share) or 0, 0, 1)
    ply:SetNWFloat("Hyuga_TourbillonVitesse", ply.Hyuga_TourbillonVitesse)
    ply.Ark_CombatFrozen = true
    -- Le gel de combat coupe les actions ; il ne coupe plus la marche quand le
    -- panel en laisse une part. Borne a la duree de la technique : un
    -- nettoyage manque s'eteint seul au lieu de laisser marcher sous un autre gel.
    if ply.Hyuga_TourbillonVitesse > 0 then
        ply.Ark_GelMarcheJusqua = CurTime() + duration
    end

    ply:GodEnable()

    hook.Add("Solve.Naruto:PreventStun", "Hyuga_Tourbillon_StunImmune_" .. eidx, function(pPlayer)
        if pPlayer ~= ply then return end
        return true
    end)

    ARK_StartDuration(ply, JUTSU_ID, "Tourbillon Divin", duration, {141, 156, 253})

    ply:SetNWBool("Hyuga_TourbillonActive", true)

    ply:EmitSound("slayn/arkaia/arkaia_jutsu_raiton/raiton7.wav", 80, 100)

    if ARK_ANIM and ARK_ANIM.PlayOverride then
        ARK_ANIM:PlayOverride(ply, "ark_tourbillonhyuga")
    end

    timer.Simple(0.2, function()
        if not IsValid(ply) or not ply.TourbillonActive then return end

        ply:EmitSound("slayn/arkaia/arkaia_jutsu_futon/futon3.wav", 80, 100)

        if ARK_ANIM and ARK_ANIM.PlayOverride then
            local dur = ARK_ANIM:PlayOverride(ply, "ark_tourbillonhyuga") or 1
            ply.Hyuga_TourbillonNextAnim = CurTime() + dur * 0.95
        end

        local tickInterval = duration / ticks
        timer.Create("Hyuga_Tourbillon_Damage_" .. eidx, tickInterval, ticks, function()
            if not IsValid(ply) or not ply.TourbillonActive then return end

            util.ScreenShake(ply:GetPos(), 6, 6, 1, 600)

            ply:EmitSound("eljaunito/solve/jutsu/hyuga/hyuga" .. math.random(3, 5) .. ".wav", 75, 100)

            for _, ent in ipairs(ents.FindInSphere(ply:GetPos(), rayon)) do
                -- 19/12 : son camp (escouade, lien, joueur interdit) n'est ni pousse, ni tenu, ni ralenti
                if ARK_AlliesProteges and ARK_AlliesProteges(ply, ent) then continue end
                if ent == ply then continue end
                if ent == ply.Hyuga_TourbillonFX then continue end

                -- Mannequin d'entrainement compris : ses coups montent dans son compteur.
                if ARK_EstCibleCombat(ent) and ent:Alive() then

                    if ent:EyePos().z < ply:GetPos().z then continue end

                    local dmgTick = damage
                    -- 19/12/2026 : tenketsu rendus si le coup ne passe pas (ARK_Melee_PhotoHyuga, sv_melee.lua)
                    local photoHyuga = ARK_Melee_PhotoHyuga and ARK_Melee_PhotoHyuga(ply, ent)
                    if ARK_Hyuga_Byakugan_ApplyTenketsuMeleeStyle then
                        dmgTick = ARK_Hyuga_Byakugan_ApplyTenketsuMeleeStyle(ply, ent, dmgTick)
                    end
                    local inflige = dmgTick
                    if CombatDamage and CombatDamage.ApplyTaijutsu then
                        inflige = tonumber(CombatDamage:ApplyTaijutsu(ply, ent, dmgTick)) or 0
                    else
                        ent:TakeDamage(dmgTick, ply)
                    end
                    if photoHyuga and inflige <= 0 and ARK_Melee_RendreHyuga then ARK_Melee_RendreHyuga(ent, photoHyuga) end

                    local direction = (ent:GetPos() - ply:GetPos()):GetNormalized()
                    local force = Vector(0, 0, push) + (direction * push)
                    ent:SetVelocity(force)

                    ent:EmitSound("slayn/arkaia/arkaia_ab_battle/landingse_heavy.wav", 75, 100)
                    ParticleEffect("arkaia_dust_conquer_ring_2", ent:GetPos(), Angle(0, 0, 0), nil)
                    util.ScreenShake(ent:GetPos(), 5, 5, 1, 300)
                end
                -- Aspiration/renvoi des ENTITES retire : le tourbillon re-parentait a lui
                -- toute entite jutsu_* du rayon (SetOwner) -> vol de golem/susano/projectiles
                -- + detournement des kills. On ne touche plus qu'aux joueurs (aura ci-dessus).
            end
        end)

        local fx = ents.Create("jutsu_hyuga_tourbillon")
        fx:SetOwner(ply)
        fx:SetPos(ply:GetPos())
        fx:Spawn()
        ply.Hyuga_TourbillonFX = fx
    end)

    timer.Create("Hyuga_Tourbillon_Duration_" .. eidx, duration, 1, function()
        if IsValid(ply) then
            StopTourbillon(ply)
        end
    end)
end

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end
    if ply.TourbillonActive then return end

    if not ARK_HyugaVisionActive(ply) then
        return
    end

    if ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end

    local stats = GetTourbillonStats(ply)
    if not stats then return end

    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then
        return
    end

    PerformJutsu(ply, stats)
end

-- PLUS DE RACCOURCI CLIC DROIT COTE SERVEUR.
--
-- Un KeyPress IN_ATTACK2 appelait ce handler directement quand le tourbillon
-- etait le slot selectionne. Il doublait le chemin normal (le HUD de combat
-- envoie deja ArkCombat_TriggerActiveJutsu sur ce meme clic droit) et sautait
-- tous ses gardes : stun, silence, sceau d'entrave, actions bloquees, verrous de
-- mission ou de soins, CanPlayerUseJutsu. Un joueur entrave lancait ainsi une
-- invulnerabilite complete. Le lancement passe desormais par le dispatcher seul.
-- Retrait de la version precedente, pour un rechargement a chaud.
hook.Remove("KeyPress", "Hyuga_Tourbillon_Input")

hook.Add("Think", "Hyuga_Tourbillon_Logic", function()
    for ply in pairs(TourbillonActivePlayers) do
        if IsValid(ply) and ply.TourbillonActive then
            if not ply:Alive() then
                StopTourbillon(ply)
            else

                if CurTime() >= (ply.Hyuga_TourbillonNextAnim or 0) then
                    local d = ARK_ANIM:PlayOverride(ply, "ark_tourbillonhyuga")
                    ply.Hyuga_TourbillonNextAnim = CurTime() + d * 0.95
                end

                local ang = ply:EyeAngles()
                ply:SetAngles(Angle(0, ang.y, 0))
            end
        end
    end
end)

timer.Simple(0, function()
    if ARK_DMG and ARK_DMG.Register then
        ARK_DMG.Register("Hyuga_Tourbillon_Protection", 12, function(target, dmg, ctx)
            if not target.TourbillonActive then return end

            if ctx.attacker ~= target then
                dmg:SetDamage(0)
                dmg:ScaleDamage(0)
                if (target._NextKaitenBlockSound or 0) < CurTime() then
                    target:EmitSound("physics/metal/metal_solid_impact_bullet" .. math.random(1, 4) .. ".wav", 70, 110)
                    target._NextKaitenBlockSound = CurTime() + 0.1
                end
                -- Renvoi de degats RETIRE (dangereux) : le tourbillon BLOQUE seulement.
                return true
            end
        end)
    else
        hook.Add("EntityTakeDamage", "Hyuga_Tourbillon_Protection", function(target, dmg)
            if not IsValid(target) or not target:IsPlayer() then return end
            if not target.TourbillonActive then return end
            if dmg:GetAttacker() ~= target then
                dmg:SetDamage(0)
                dmg:ScaleDamage(0)
                -- Renvoi de degats RETIRE : blocage seul.
                return true
            end
        end)
    end
end)

hook.Add("PlayerDeath", "Hyuga_Tourbillon_Death", function(ply)
    if not IsValid(ply) then return end
    if ply.TourbillonActive then
        StopTourbillon(ply)
    else
        ResetTourbillon(ply)
    end
end)


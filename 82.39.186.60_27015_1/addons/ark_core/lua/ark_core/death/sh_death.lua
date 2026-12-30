-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/death/sh_death.lua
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
    hook.Add("PlayerDeath", "ARK_ResetCooldownsOnDeath", function(victim)
        if not IsValid(victim) then return end
        if ARK_ClearAllPlayerCooldowns then
            ARK_ClearAllPlayerCooldowns(victim)
        end
    end)
end

hook.Add("CanPlayerDie", "ARK_StaffImmortal", function(ply)
    if ply:GetNWBool("ARK_InStaffMode", false) then
        return false
    end
end)

if SERVER then
    util.AddNetworkString("ARK_ClientForceCombatHUD")
    util.AddNetworkString("ARK_DeathClone")
    util.AddNetworkString("ARK_DeathClone_Remove")

    hook.Add("PlayerDeath", "ARK_DeathClone_Broadcast", function(victim)
        if not IsValid(victim) then return end

        net.Start("ARK_DeathClone")
            net.WriteEntity(victim)
            net.WriteVector(victim:GetPos())
            net.WriteAngle(Angle(0, victim:EyeAngles().y, 0))
        net.SendPVS(victim:GetPos())
    end)

    -- 23/11/2026 (fps) : plus de ragdoll du moteur a la mort. Le clone de mort remplace le corps et le ragdoll etait cache
    -- des sa creation (CreateClientsideRagdoll, plus bas) : il coutait quand meme sa creation a chaque joueur qui voyait
    -- la mort (10 a 27 ms au banc : les modeles joueur ont 17 921 sequences, contre 0,5 ms pour un PNJ).
    -- DMG_REMOVENORAGDOLL : le DoPlayerDeath du gamemode de base saute alors ply:CreateRagdoll(). Kusamaru
    -- (kusamaru_cycle.lua) retombe sur la position du joueur. Coupe-circuit : console serveur `ark_mort_sans_ragdoll 0`.
    local cvSansRagdoll = CreateConVar("ark_mort_sans_ragdoll", "1", FCVAR_NONE,
        "1 = pas de ragdoll du moteur a la mort (le clone de mort le remplace, le ragdoll etait cache)", 0, 1)
    hook.Add("DoPlayerDeath", "ARK_DeathClone_SansRagdoll", function(ply, attacker, dmginfo)
        if cvSansRagdoll:GetBool() then
            dmginfo:SetDamageType(bit.bor(dmginfo:GetDamageType(), DMG_REMOVENORAGDOLL))
        end
    end)

    hook.Add("PlayerSpawn", "ARK_DeathClone_Cleanup", function(ply)
        if not IsValid(ply) then return end

        net.Start("ARK_DeathClone_Remove")
            net.WriteEntity(ply)
        net.SendPVS(ply:GetPos())
    end)
end

if CLIENT then

    local DeathClones = {}

    local DEATH_SEQUENCES = {
        "m_beaten_bellydown_large_start",
        "arkaia_m_beaten_downtofloor",
    }
    local DEATH_LOOP_SEQUENCES = {
        "arkaia_m_beaten_bellydown_large_loop",
    }

    local function FindSequence(mdl, list)
        for _, name in ipairs(list) do
            local seq = mdl:LookupSequence(name)
            if seq and seq >= 0 then return seq, name end
        end
        return nil, nil
    end

    net.Receive("ARK_DeathClone", function()
        local ply = net.ReadEntity()
        local pos = net.ReadVector()
        local ang = net.ReadAngle()
        if not IsValid(ply) then return end

        -- Tete retiree et non plus seulement cachee : CreateClientsideRagdoll (plus bas) la retirait, mais sans ragdoll du
        -- moteur (ark_mort_sans_ragdoll) ce hook ne passe plus. ARK_ApplyVisuals ne recree au respawn qu'une tete absente,
        -- et une tete encore valide mais cachee le restait. Le clone de mort a sa propre tete (cache des visuels).
        if IsValid(ply.ARKHead) then
            ply.ARKHead:Remove()
            ply.ARKHead = nil
        end

        if DeathClones[ply] then
            ARK_RemoveFakePlayer(DeathClones[ply].fp)
            DeathClones[ply] = nil
        end

        timer.Simple(0, function()
            if not IsValid(ply) then return end

            local fp = ARK_CreateFakePlayer and ARK_CreateFakePlayer(ply)
            if not fp then return end

            local deathSeq, deathName = FindSequence(fp.body, DEATH_SEQUENCES)
            local loopSeq             = FindSequence(fp.body, DEATH_LOOP_SEQUENCES)

            local deathDuration = 2.0
            if deathSeq then
                deathDuration = fp.body:SequenceDuration(deathSeq) or 2.0
                fp.body:SetSequence(deathSeq)
                fp.body:SetPlaybackRate(1)
                fp.body:SetCycle(0)
            end

            DeathClones[ply] = {
                fp            = fp,
                pos           = pos,
                ang           = ang,
                deathSeq      = deathSeq,
                loopSeq       = loopSeq,
                startTime     = CurTime(),
                deathDuration = deathDuration,
                phase         = "dying",
            }
        end)

        timer.Simple(0.05, function()
            if not IsValid(ply) then return end
            local rag = ply:GetRagdollEntity()
            if IsValid(rag) then
                rag:SetNoDraw(true)
                rag:SetRenderMode(RENDERMODE_NONE)
            end
        end)

        timer.Simple(0.2, function()
            if not IsValid(ply) then return end
            local rag = ply:GetRagdollEntity()
            if IsValid(rag) then
                rag:SetNoDraw(true)
                rag:SetRenderMode(RENDERMODE_NONE)
            end
        end)
    end)

    net.Receive("ARK_DeathClone_Remove", function()
        local ply = net.ReadEntity()
        if not IsValid(ply) then return end
        if DeathClones[ply] then
            ARK_RemoveFakePlayer(DeathClones[ply].fp)
            DeathClones[ply] = nil
        end
    end)

    hook.Add("CreateClientsideRagdoll", "ARK_DeathClone_HideRagdoll", function(ent, rag)
        if not IsValid(ent) or not ent:IsPlayer() then return end

        if IsValid(ent.ARKHead) then
            ent.ARKHead:Remove()
            ent.ARKHead = nil
        end

        if IsValid(rag) then
            rag:SetNoDraw(true)
            rag:SetRenderMode(RENDERMODE_NONE)
        end
    end)

    hook.Add("PostDrawOpaqueRenderables", "ARK_DeathClone_Render", function()
        for ply, data in pairs(DeathClones) do
            if not ARK_IsFakePlayerValid or not ARK_IsFakePlayerValid(data.fp) then
                DeathClones[ply] = nil
                continue
            end

            if IsValid(ply) and ply:Alive() and not ply:GetNWBool("Ark_KO", false) then
                ARK_RemoveFakePlayer(data.fp)
                DeathClones[ply] = nil
                continue
            end

            local fp = data.fp

            fp.body:SetPos(data.pos)
            fp.body:SetAngles(data.ang)

            if data.phase == "dying" then

                fp.body:FrameAdvance()

                if fp.body:GetCycle() >= 0.99 or (CurTime() - data.startTime) >= data.deathDuration then
                    data.phase = "dead"

                    if data.loopSeq then
                        fp.body:ResetSequence(data.loopSeq)
                        fp.body:SetPlaybackRate(1)
                    else

                        fp.body:SetPlaybackRate(0)
                        fp.body:SetCycle(1)
                    end
                end
            elseif data.phase == "dead" then

                if data.loopSeq then
                    -- gel anim au-dela de 2500u : la boucle d'un cadavre
                    -- lointain figee est invisible, de pres inchangee
                    if data.pos:DistToSqr(EyePos()) < 6250000 then
                        fp.body:FrameAdvance()
                    end
                end
            end

            fp.body:SetupBones()
            fp.body:DrawModel()

            if IsValid(fp.head) then
                fp.head:SetupBones()

                if fp.head.ARK_Flexes then
                    -- table index->poids construite UNE fois (GetFlexName
                    -- retourne une string par flex par frame sinon)
                    local idx = fp.head.ARK_FlexIdx
                    if not idx or idx.src ~= fp.head.ARK_Flexes then
                        idx = { src = fp.head.ARK_Flexes, n = fp.head:GetFlexNum() - 1 }
                        for i = 0, idx.n do
                            idx[i] = fp.head.ARK_Flexes[fp.head:GetFlexName(i)] or 0
                        end
                        fp.head.ARK_FlexIdx = idx
                    end
                    for i = 0, idx.n do
                        fp.head:SetFlexWeight(i, idx[i])
                    end
                end

                fp.head:DrawModel()
                if ARK_DessinerCheveux then ARK_DessinerCheveux(fp.head) end
                if ARK_DessinerVisageCouvert then ARK_DessinerVisageCouvert(fp) end
            end
        end
    end)

    hook.Add("EntityRemoved", "ARK_DeathClone_EntityCleanup", function(ent)
        if DeathClones[ent] then
            ARK_RemoveFakePlayer(DeathClones[ent].fp)
            DeathClones[ent] = nil
        end
    end)

    hook.Add("PlayerSpawn", "ARK_CheckHeadAfterRespawn", function(ply)
        if ply == LocalPlayer() then
            timer.Simple(0.5, function()
                if not IsValid(ply) then return end
                if not IsValid(ply.ARKHead) then
                    -- Avant : Ark_RequestCharacters — le serveur repondait avec la
                    -- LISTE COMPLETE des persos (~7KB) que le client JETAIT (guard
                    -- selection-completed) : cout par-respawn pur, et ca ne reparait
                    -- meme pas la tete. Le vrai chemin de reparation = re-demander
                    -- les visuels du joueur (ARK_ApplyVisuals recree ARKHead).
                    net.Start("Ark_RequestSingleVisuals")
                    net.WriteUInt(ply:EntIndex(), 16)
                    net.SendToServer()
                end
            end)
        end
    end)

    hook.Add("HUDShouldDraw", "ARK_HideDefaultDeathNotice", function(name)
        if name == "CHudDeathNotice" then return false end
    end)
end

hook.Add("PlayerDeath", "ARK_HideHUDOnDeath", function(ply)
    if not IsValid(ply) then return end
    net.Start("ARK_ClientForceCombatHUD")
    net.WriteBool(false)
    net.Send(ply)
end)

ARK_TEMP_INVINCIBLE = true

hook.Add("EntityTakeDamage", "ARK_TempInvincible_AllPlayers", function(ent, dmginfo)
    if not ARK_TEMP_INVINCIBLE then return end
    if not ent:IsPlayer() then return end

    if dmginfo:GetDamageType() == DMG_FALL then
        return
    end

    dmginfo:SetDamage(0)
    dmginfo:ScaleDamage(0)
    return true
end)


-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/uchiha_susano_parfait.lua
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

local JUTSU_ID = "uchiha_susano_parfait"

-- ─────────────────────────────────────────────────────────────
-- SERVEUR
-- ─────────────────────────────────────────────────────────────
if SERVER then

    -- Valeurs par défaut (utilisées si la config clan n'est pas disponible)
    local DEFAULTS = {
        sp_chakra_cost   = 200,
        sp_duration      = 60,
        sp_cooldown      = 30,
        sp_dmg_air       = 500,
        sp_dmg_sol       = 350,
        sp_hit_radius    = 900,
        sp_resistance    = 0.5,
        sp_fly_speed     = 280,
        sp_fleche_dmg    = 300,
        sp_fleche_radius = 400,
        sp_fleche_cd     = 8,
        sp_fleche_burn   = 12,
    }

    local FLECHE_CD_KEY = "susano_parfait_fleche"

    local ALLOWED = {
        ["76561198731961845"] = true,
        ["76561199618786492"] = true,
    }

    util.AddNetworkString("SusanooParfait_StartWave")
    util.AddNetworkString("SusanooParfait_FlecheR")
    util.AddNetworkString("SusanooParfait_CinematicFX")

    local function GetData()
        if ARK_CLANS_SV and ARK_CLANS_SV.GetJutsu then
            local tree = ARK_CLANS_SV.GetJutsu("Uchiha", JUTSU_ID)
            if tree and tree.levels and tree.levels[1] then
                return tree.levels[1]
            end
        end
        return DEFAULTS
    end

    -- ─── Helpers mode ──────────────────────────────────────────────

    local function SetAirMode(ply)
        ply:SetMoveType(MOVETYPE_FLY)
        ply:SetGravity(0)
        ply:SetNWString("SusanooParfaitMode", "air")
    end

    local function SetSolMode(ply)
        ply:SetLocalVelocity(Vector(0, 0, 0))
        ply:SetGravity(1)
        ply:SetMoveType(MOVETYPE_WALK)
        ply:SetNWString("SusanooParfaitMode", "sol")
    end

    -- ─── Désactivation ─────────────────────────────────────────────

    local function DisableSusanoParfait(ply)
        if not IsValid(ply) then return end

        local sid = ply:SteamID64()
        hook.Remove("KeyPress",    "ARK_SusanooParfait_Mode_"  .. sid)
        hook.Remove("PlayerDeath", "ARK_SusanooParfait_Death_" .. sid)

        ARK_StopDuration(ply, JUTSU_ID)

        ply:SetNWBool("SusanooParfaitActive", false)
        ply:SetNWString("SusanooParfaitMode", "air")
        ply:SetNWString("ArkCameraMode", "normal")

        -- Restaurer physique immédiatement
        ply:SetGravity(1)
        ply:SetMoveType(MOVETYPE_WALK)
        ply:SetLocalVelocity(Vector(0, 0, 0))

        if ply.Ark_Runtime and ply.Ark_Runtime.ResistanceLayers then
            if ply.Ark_Runtime.ResistanceLayers.physical then
                ply.Ark_Runtime.ResistanceLayers.physical.susano_parfait = nil
            end
            if ply.Ark_Runtime.ResistanceLayers.jutsu then
                ply.Ark_Runtime.ResistanceLayers.jutsu.susano_parfait = nil
            end
            ARK_RecalculateFinalResistance(ply)
        end

        local ent = ply.SusanooParfaitEntity
        if IsValid(ent) then
            -- StartDispawn joue l'anim et restaure le joueur à la fin
            ent:StartDispawn(ply)
        else
            ply:SetNoDraw(false)
        end
        ply.SusanooParfaitEntity = nil
    end

    -- ─── Flèche d'Amaterasu ────────────────────────────────────────

    local function FireFlecheAmaterasu(ply, data)
        if ARK_IsOnCooldown(ply, FLECHE_CD_KEY) then return end
        ARK_SetJutsuCooldown(ply, FLECHE_CD_KEY, data.sp_fleche_cd or DEFAULTS.sp_fleche_cd)

        local susEnt = ply.SusanooParfaitEntity
        if IsValid(susEnt) and not susEnt.AnimLocked then
            susEnt:PlayAnim("merzsusanooskill1")
        end

        ply:EmitSound("slayn/arkaia/arkaia_x/fast_mudra.wav", 75, 100)

        local arrow = ents.Create("jutsu_amaterasu_arrow")
        if IsValid(arrow) then
            arrow:SetOwner(ply)
            arrow:SetPos(ply:GetShootPos() + ply:GetAimVector() * 64)
            arrow:Spawn()
            arrow.Damage          = data.sp_fleche_dmg    or DEFAULTS.sp_fleche_dmg
            arrow.DamageRadius    = data.sp_fleche_radius  or DEFAULTS.sp_fleche_radius
            arrow.BurnDuration    = 3
            arrow.BurnDamage      = data.sp_fleche_burn    or DEFAULTS.sp_fleche_burn
            arrow.StunDuration    = 1.0
            arrow.ProjectileSpeed = 1650
            arrow:SetAngles(ply:GetAimVector():Angle())
            arrow:LaunchFrom(ply)
            SafeRemoveEntityDelayed(arrow, 5)
        end
    end

    -- Receveur du projet (filet anti-spam + pcall), comme tous les autres : un
    -- net.Receive brut n'a aucun filet. La vraie garde reste ici : Susano
    -- Parfait actif (drapeau serveur) et recharge serveur de la fleche.
    local SafeNetReceive = ARK_SafeNetReceive or include("ark_core/net/sv_safe_receive.lua")

    -- La fleche ne passe pas par le lanceur de techniques et n'heritait d'aucun
    -- de ses refus : KO, etourdi ou sous controle, elle partait quand meme. Memes
    -- refus que lui (et que PeutLancerHemo du Chinoike), crochet
    -- CanPlayerUseJutsu compris (menottes, garde a vue, soins...). Refus muet.
    local function PeutTirerFleche(ply)
        if ply:GetNWBool("Ark_KO", false) or ply:GetNWBool("IsStunned", false) then return false end
        if ply:GetNWBool("Ark_BlockActions", false) then return false end
        if ply:GetNWBool("Ark_ChakraBlock", false) then return false end
        if ply:GetNWBool("Ark_Jutsu_Silenced", false) then return false end
        if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "jutsu") then return false end
        if ARK_POSSESSION and ARK_POSSESSION.IsInvolved and ARK_POSSESSION.IsInvolved(ply) then
            return false
        end
        if hook.Run("CanPlayerUseJutsu", ply, JUTSU_ID) == false then return false end
        return true
    end

    SafeNetReceive("SusanooParfait_FlecheR", function(_, ply)
        if not IsValid(ply) or not ply:Alive() then return end
        if not ply:GetNWBool("SusanooParfaitActive", false) then return end
        if not PeutTirerFleche(ply) then return end
        FireFlecheAmaterasu(ply, GetData())
    end)

    -- ─── Activation ────────────────────────────────────────────────

    local function PerformJutsu(ply, data)
        ply:SetNWBool("SusanooParfaitActive", true)
        ply:SetNWString("ArkCameraMode", "susano_parfait")
        ply:SetNoDraw(true)

        SetAirMode(ply)

        ARK_InitResistanceLayers(ply)
        ply.Ark_Runtime.ResistanceLayers.physical.susano_parfait = data.sp_resistance or DEFAULTS.sp_resistance
        ply.Ark_Runtime.ResistanceLayers.jutsu.susano_parfait    = data.sp_resistance or DEFAULTS.sp_resistance
        ARK_RecalculateFinalResistance(ply)

        ply.SusanoParfait_EndTime = CurTime() + (data.sp_duration or DEFAULTS.sp_duration)
        ARK_StartDuration(ply, JUTSU_ID, "Susano Parfait", data.sp_duration or DEFAULTS.sp_duration, {161, 0, 255})

        local ent = ents.Create("jutsu_uchiha_susano_parfait")
        ent:SetOwner(ply)
        ent:Spawn()
        -- Transmettre la vitesse de vol depuis la config
        ent:SetNWFloat("FlightSpeed", data.sp_fly_speed or DEFAULTS.sp_fly_speed)
        ply.SusanooParfaitEntity = ent

        -- Animation de spawn jouée après Spawn() pour garantir que l'entité est finalisée
        ent:PlayAnim("merzsusanoospawn")

        ply:EmitSound("slayn/arkaia/arkaia_uchiha/susanoo_lvl3_start.wav", 80, 100)

        net.Start("SusanooParfait_StartWave")
        net.WriteEntity(ply)
        net.SendPVS(ply:GetPos())

        -- Cinématique : one-shot borné (caméra 2 s, flou 10 s), donc PVS suffit,
        -- le lanceur étant dans son propre PVS. Le Broadcast d'origine était un vestige
        -- du modèle d'invocation, qui lui joue un son 2D chez tout le monde ; ici rien
        -- n'est joué au loin, un client à l'autre bout de la map n'a rien à recevoir.
        net.Start("SusanooParfait_CinematicFX")
        net.WriteEntity(ply)
        net.SendPVS(ply:GetPos())

        ply:ScreenFade(SCREENFADE.IN, Color(0, 0, 0), 0.25, 0)
        ply._ArkSusanoParfaitCinematic_End = CurTime() + 2

        local sLockHook = "Ark.SusanoParfait.CinematicLock:" .. ply:SteamID64()
        hook.Add("StartCommand", sLockHook, function(p, cmd)
            if p ~= ply then return end
            if not ply._ArkSusanoParfaitCinematic_End or CurTime() >= ply._ArkSusanoParfaitCinematic_End then
                hook.Remove("StartCommand", sLockHook)
                return
            end
            cmd:ClearMovement()
        end)

        timer.Simple(2, function()
            if not IsValid(ply) then return end
            ply:ScreenFade(SCREENFADE.IN, Color(0, 0, 0), 0.75, 0.25)
            hook.Remove("StartCommand", sLockHook)
            ply._ArkSusanoParfaitCinematic_End = nil
        end)

        local sid = ply:SteamID64()

        -- E : bascule Air ↔ Sol
        hook.Add("KeyPress", "ARK_SusanooParfait_Mode_" .. sid, function(pPlayer, key)
            if pPlayer ~= ply then return end
            if key ~= IN_USE then return end
            if not IsValid(ply) or not ply:Alive() then return end
            if not ply:GetNWBool("SusanooParfaitActive", false) then return end

            if ply:GetNWString("SusanooParfaitMode", "air") == "air" then
                SetSolMode(ply)
            else
                SetAirMode(ply)
            end

            local e = ply.SusanooParfaitEntity
            if IsValid(e) and not e.AnimLocked then
                e.CurrentBaseAnim = nil
                e.WasOnGround     = nil
            end
        end)

        hook.Add("PlayerDeath", "ARK_SusanooParfait_Death_" .. sid, function(victim)
            if victim ~= ply then return end
            DisableSusanoParfait(ply)
        end)
    end

    -- ─── Handler ───────────────────────────────────────────────────

    ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
        if not IsValid(ply) then return end

        if not ALLOWED[ply:SteamID64()] then
            ply:ChatPrint("[Susano Parfait] Vous n'avez pas accès à cette technique.")
            return
        end

        if ply:GetNWBool("SusanooParfaitActive", false) then
            DisableSusanoParfait(ply)
            return
        end

        local data = GetData()

        if ARK_IsOnCooldown(ply, JUTSU_ID) then return end
        if ARK_GetChakra(ply) < (data.sp_chakra_cost or DEFAULTS.sp_chakra_cost) then return end
        if not ARK_TryConsumeChakra(ply, data.sp_chakra_cost or DEFAULTS.sp_chakra_cost) then return end
        ARK_SetJutsuCooldown(ply, JUTSU_ID, data.sp_cooldown or DEFAULTS.sp_cooldown)

        PerformJutsu(ply, data)
    end

    -- ─── Attaque (appelée par sv_melee.lua via M1) ─────────────────

    function PerformSusanoParfaitAttack(ply)
        if not IsValid(ply) then return end

        local ent = ply.SusanooParfaitEntity
        if not IsValid(ent) or ent.AnimLocked then return end

        local data    = GetData()
        local mode    = ply:GetNWString("SusanooParfaitMode", "air")
        local seqName, dmg

        if mode == "air" then
            if CurTime() < (ent.LastAirAttack or 0) + 1.0 then return end
            ent.LastAirAttack  = CurTime()
            ent.AirAttackIndex = ((ent.AirAttackIndex or 0) % 5) + 1
            seqName = "merzsusanooattaque" .. ent.AirAttackIndex
            dmg     = data.sp_dmg_air or DEFAULTS.sp_dmg_air
        else
            if CurTime() < (ent.LastSolAttack or 0) + 1.0 then return end
            ent.LastSolAttack  = CurTime()
            ent.SolAttackIndex = ((ent.SolAttackIndex or 0) % 2) + 1
            seqName = "merzsusanoodebout_atk" .. ent.SolAttackIndex
            dmg     = data.sp_dmg_sol or DEFAULTS.sp_dmg_sol
        end

        ent:PlayAnim(seqName)

        local hitRadius = data.sp_hit_radius or DEFAULTS.sp_hit_radius
        for _, target in ipairs(ents.FindInSphere(ply:GetPos(), hitRadius)) do
            if (target:IsPlayer() or target:IsNPC()) and target ~= ply then
                if CombatDamage and CombatDamage.Apply then
                    CombatDamage:Apply(target, dmg, "physical", ply)
                else
                    local dmgInfo = DamageInfo()
                    dmgInfo:SetDamage(dmg)
                    dmgInfo:SetAttacker(ply)
                    dmgInfo:SetInflictor(ent)
                    dmgInfo:SetDamageType(DMG_SLASH)
                    target:TakeDamageInfo(dmgInfo)
                end
            end
        end

        ply:EmitSound("slayn/arkaia/arkaia_uchiha/susanoo_lvl2_3_atack.wav", 90, 100)
    end

    -- ─── Timer de durée ────────────────────────────────────────────

    timer.Create("SusanoParfait_Duration", 0.5, 0, function()
        for _, ply in ipairs(player.GetAll()) do
            if ply:GetNWBool("SusanooParfaitActive", false) then
                if ply.SusanoParfait_EndTime and CurTime() >= ply.SusanoParfait_EndTime then
                    DisableSusanoParfait(ply)
                end
            end
        end
    end)

end

-- ─────────────────────────────────────────────────────────────
-- CLIENT
-- ─────────────────────────────────────────────────────────────
if CLIENT then

    local susanoParfait_FX_blur = 0

    -- Au-delà de cette distance, un témoin ne subit ni secousse, ni flou, ni prise de
    -- caméra : les joueurs sont toujours répliqués, donc sans cette garde la caméra de
    -- tout le serveur partait à 700u devant le lanceur, même en plein combat ailleurs.
    local CINEMATIC_DIST_SQR = 2500 * 2500

    local function StartSusanoParfaitCinematic(pTarget)
        if not IsValid(pTarget) then return end

        local fStart    = CurTime()
        local fDuration = 2.0

        local vecPlayerPos    = pTarget:GetPos()
        local angPlayerAngles = pTarget:EyeAngles()
        angPlayerAngles.p = 0

        local vecStartPos      = vecPlayerPos + angPlayerAngles:Forward() * 700 + Vector(0, 0, 350)
        local vecEndPos        = vecStartPos  + angPlayerAngles:Forward() * 500 + Vector(0, 0, 200)
        local angLookAtPlayer  = (vecPlayerPos + Vector(0, 0, 50) - vecStartPos):Angle()
        local vecDirFromPlayer = (vecEndPos - vecPlayerPos):GetNormalized()
        local vecFinalBackPos  = vecEndPos + vecDirFromPlayer * 700

        hook.Add("CalcView", "Ark.SusanoParfait.Cinematic", function(p, origin, angles, fov)
            local fElapsed = CurTime() - fStart
            if fElapsed >= fDuration then
                hook.Remove("CalcView", "Ark.SusanoParfait.Cinematic")
                return
            end

            local fProgress        = fElapsed / fDuration
            local fSmoothProgress  = fProgress * fProgress * (3 - 2 * fProgress)
            local fTransitionPoint = 0.6

            local vecCurrentPos, angCurrentAngle, fCurrentFOV

            if fSmoothProgress <= fTransitionPoint then
                local fPhase = fSmoothProgress / fTransitionPoint
                vecCurrentPos = LerpVector(fPhase, vecStartPos, vecEndPos)

                local fShakeIntensity = 4 * (1 - fPhase)
                local fShakeOffset    = math.sin(CurTime() * 25) * fShakeIntensity
                angCurrentAngle = Angle(
                    angLookAtPlayer.p + fShakeOffset,
                    angLookAtPlayer.y + fShakeOffset * 0.5,
                    angLookAtPlayer.r
                )
                fCurrentFOV = Lerp(fPhase, 75, 85)
            else
                local fPhase = (fSmoothProgress - fTransitionPoint) / (1 - fTransitionPoint)
                vecCurrentPos = LerpVector(fPhase, vecEndPos, vecFinalBackPos)

                local angLookAtFromCur = (vecPlayerPos + Vector(0, 0, 50) - vecCurrentPos):Angle()
                local angFlat = Angle(0, angLookAtFromCur.y, angLookAtFromCur.r)

                local fShakeIntensity = 2 * fPhase
                local fShakeOffset    = math.sin(CurTime() * 20) * fShakeIntensity
                angCurrentAngle = Angle(
                    angFlat.p + fShakeOffset,
                    angFlat.y + fShakeOffset * 0.7,
                    angFlat.r
                )
                fCurrentFOV = 85
            end

            return {
                origin     = vecCurrentPos,
                angles     = angCurrentAngle,
                fov        = fCurrentFOV,
                drawviewer = true,
            }
        end)
    end

    net.Receive("SusanooParfait_CinematicFX", function()
        local pTarget = net.ReadEntity()
        -- Lanceur inconnu ou trop loin : rien du tout (avant, la secousse et le flou
        -- partaient quand même, sans lanceur à regarder).
        if not IsValid(pTarget) then return end
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        if lp:GetPos():DistToSqr(pTarget:GetPos()) > CINEMATIC_DIST_SQR then return end

        util.ScreenShake(lp:GetPos(), 25, 12, 4, 0)
        susanoParfait_FX_blur = CurTime()
        StartSusanoParfaitCinematic(pTarget)
    end)

    hook.Add("RenderScreenspaceEffects", "Ark.SusanoParfait.InvocBlur", function()
        if susanoParfait_FX_blur == 0 then return end
        -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
        if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
        local elapsed = CurTime() - susanoParfait_FX_blur
        if elapsed > 10 then susanoParfait_FX_blur = 0 return end

        local intensity
        if elapsed < 2 then
            intensity = (elapsed / 2) * 8
        elseif elapsed < 7 then
            intensity = 8
        else
            intensity = 8 * (1 - (elapsed - 7) / 3)
        end
        DrawMotionBlur(0.2, intensity, 0.005)
    end)

end


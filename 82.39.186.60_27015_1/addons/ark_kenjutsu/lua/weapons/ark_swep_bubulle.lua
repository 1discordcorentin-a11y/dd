-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_bubulle.lua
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

CreateConVar("ark_bubulle_debug", "0", FCVAR_REPLICATED, "Affiche les infos de mouvement Bubulle (0=off, 1=on)")

SWEP.Base        = "ark_swep_base_kenjutsu"
-- Ses clics font autre chose que frapper : pas d'enchainement ni de garde classiques.
SWEP.ArkClassicKenjutsu = false
SWEP.PrintName   = "Bubulle"
SWEP.WorldModel  = "models/fire_model/arkaia/armes_perso/carmel_buble.mdl"
SWEP.ViewModel  = "models/fire_model/arkaia/armes_perso/carmel_buble.mdl"
SWEP.Spawnable   = true
SWEP.IsArkKenjutsu = true
SWEP.Damage      = 40

SWEP.HandOffsetForward  = 3
SWEP.HandOffsetRight    = 0
SWEP.HandOffsetUp       = -3
SWEP.HandRotRight       = 270
SWEP.HandRotUp          = 0
SWEP.HandRotForward     = 0

-- Taille propre du modèle en mode flûte (le réglage de l'éditeur la
-- multiplie) ; lue aussi par l'éditeur de position pour son fantôme.
SWEP.ModelScale = 1.5

-- Les stats d'équilibrage sont dans ARK_SWORD_CONFIG.Swords["ark_swep_bubulle"]
-- (sh_sword_config.lua) — RegisterSwords les expose automatiquement dans le panel EQ.

-- Forward declarations (assigned server-side below)
local BubulleActivate, BubulleDeactivate

-- ──────────────────────────────────────────
-- Client
-- ──────────────────────────────────────────
if CLIENT then
    -- Offsets flûte (mode normal / bubulle inactive)
    local OFF_FLUTE   = { fwd=5, right=2, up=0, rRight=90,  rUp=0, rFwd=0, scale=SWEP.ModelScale }
    -- Offsets bubulle active (sphère de protection)
    local OFF_BUBULLE = { fwd=3, right=0, up=-3, rRight=270, rUp=0, rFwd=0, scale=1.0 }

    local function PoserOffsets(pos, ang, off)
        pos = pos + ang:Forward() * off.fwd
                  + ang:Right()   * off.right
                  + ang:Up()      * off.up

        ang:RotateAroundAxis(ang:Right(),   off.rRight)
        ang:RotateAroundAxis(ang:Up(),      off.rUp)
        ang:RotateAroundAxis(ang:Forward(), off.rFwd)
        return pos, ang
    end

    -- Pose flûte (bulle inactive) : rendu sans réglage, et point de départ de
    -- l'éditeur de position, qui l'évalue sur un os neutre.
    function SWEP.ArkPoseMain(pos, ang)
        return PoserOffsets(pos, ang, OFF_FLUTE)
    end

    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()
        if not IsValid(owner) then self:DrawModel() return end

        local boneid = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        if not boneid then self:DrawModel() return end

        local matrix = owner:GetBoneMatrix(boneid)
        if not matrix then self:DrawModel() return end

        local pos, ang, scale
        if owner:GetNWBool("Ark_BububleActive", false) then
            -- Bulle active : la sphère garde sa pose et sa taille propres, le
            -- réglage de main ne concerne que la flûte.
            pos, ang = PoserOffsets(matrix:GetTranslation(), matrix:GetAngles(), OFF_BUBULLE)
            scale = OFF_BUBULLE.scale
        else
            -- Position et taille réglées dans l'éditeur, sinon la pose flûte.
            local taille
            pos, ang, taille = self:ArkPlacementMain(owner,
                matrix:GetTranslation(), matrix:GetAngles())
            scale = OFF_FLUTE.scale * taille
        end

        self:SetRenderOrigin(pos)
        self:SetRenderAngles(ang)
        self:ArkPoserTaille(self, scale)

        self:DrawModel()
    end
end

-- ──────────────────────────────────────────
-- Server
-- ──────────────────────────────────────────
if SERVER then

    local function GetCfg()
        return ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig("ark_swep_bubulle") or {}
    end
    local function GetAbil()
        return ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetAbility("ark_swep_bubulle") or {}
    end

    local FLOAT_SEQ = ARK_ANIM and ARK_ANIM.Sequences and ARK_ANIM.Sequences["ark_bubulle_float"]

    BubulleDeactivate = function(ply)
        if not IsValid(ply) then return end

        ply:SetNWBool("Ark_BububleActive", false)
        ply:SetNWFloat("Ark_BubulleHoverH", 0)

        -- Arrêt de l'animation flottante
        if ARK_ANIM and ARK_ANIM.Stop then
            ARK_ANIM:Stop(ply)
        end

        if IsValid(ply.Ark_BubulleEntity) then
            ply.Ark_BubulleEntity:Fire("Stop")
            local fx = ply.Ark_BubulleEntity
            timer.Simple(0.15, function()
                if IsValid(fx) then fx:Remove() end
            end)
            ply.Ark_BubulleEntity = nil
        end

        ply.Ark_Runtime = ply.Ark_Runtime or {}
        ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
        ply.Ark_Runtime.SpeedLayers.bubulle_sphere = nil
        if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end

        ply.Ark_BubulleDmgTaken = 0
        timer.Remove("Ark_Bubulle_Regen_"    .. ply:EntIndex())
        timer.Remove("Ark_Bubulle_FXLoop_"   .. ply:EntIndex())
        timer.Remove("Ark_Bubulle_Duration_" .. ply:EntIndex())
        if ARK_StopDuration then ARK_StopDuration(ply, "bubulle_sphere") end

        ply:SetMoveType(MOVETYPE_WALK)
        ply:SetGravity(1)
        if ARK_CC then ARK_CC.Remove(ply, "silence", "bubulle_sphere") end
    end
    ARK_Bubulle_Fin = BubulleDeactivate       -- sakin_vol.lua

    BubulleActivate = function(ply)
        if not IsValid(ply) then return end

        ply.Ark_BubulleDmgTaken = 0
        ply:SetNWBool("Ark_BububleActive", true)

        local ab = GetAbil()
        local particleZ   = ab.particleZ     or 36
        local speedBonus  = ab.speedBonus    or 200
        local hoverHeight = ab.hoverHeight   or 132
        local regenHP     = ab.regenHP       or 8
        local regenChakra = ab.regenChakra   or 15
        local interval    = ab.regenInterval or 1.0

        -- Particule de bulle géante surélévée, ancrée sur le joueur
        local bubbleFX = ents.Create("info_particle_system")
        if IsValid(bubbleFX) then
            bubbleFX:SetKeyValue("effect_name", "arkaia_suiton_bulle_2")
            bubbleFX:SetPos(ply:GetPos() + Vector(0, 0, particleZ))
            bubbleFX:SetParent(ply)
            bubbleFX:Spawn()
            bubbleFX:Activate()
            bubbleFX:Fire("Start")
            ply.Ark_BubulleEntity = bubbleFX
        end

        -- Refresh périodique de la particule bulle (évite la disparition spontanée)
        local fxTimer = "Ark_Bubulle_FXLoop_" .. ply:EntIndex()
        timer.Remove(fxTimer)
        timer.Create(fxTimer, 0.5, 0, function()
            if not IsValid(ply) or not ply:GetNWBool("Ark_BububleActive", false) then
                timer.Remove(fxTimer)
                return
            end
            if IsValid(ply.Ark_BubulleEntity) then
                ply.Ark_BubulleEntity:Fire("Start")
            end
        end)

        -- Animation flottante (en boucle)
        if ARK_ANIM and ARK_ANIM.Play then
            ARK_ANIM:Play(ply, "ark_bubulle_float", true)
        end

        -- Forcer la fermeture du menu jutsu s'il était déjà ouvert
        net.Start("ARK_COMBAT_Close")
        net.Send(ply)
        ply:SetNWBool("CombatMenuOpen", false)

        -- Bonus de vitesse via SpeedLayers
        ply.Ark_Runtime = ply.Ark_Runtime or {}
        ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
        ply.Ark_Runtime.SpeedLayers.bubulle_sphere = speedBonus
        if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end

        -- Déplacement en bulle : FLY + gravity 0, hauteur gérée dynamiquement
        -- par SetupMove (suivi du sol frame par frame)
        ply:SetNWFloat("Ark_BubulleHoverH", hoverHeight)
        ply:SetMoveType(MOVETYPE_FLY)
        ply:SetGravity(0)
        -- Élévation initiale : depuis la position actuelle vers le sol + hoverH
        local groundMask = bit.bor(MASK_SOLID_BRUSHONLY, CONTENTS_WATER)
        local initTr = util.TraceLine({
            start  = ply:GetPos() + Vector(0, 0, 5),
            endpos = ply:GetPos() - Vector(0, 0, 800),
            filter = ply,
            mask   = groundMask,
        })
        local groundPos = initTr.Hit and initTr.HitPos or ply:GetPos()
        ply:SetLocalVelocity(Vector(0, 0, 0))
        if initTr.Hit then
            ply:SetPos(Vector(ply:GetPos().x, ply:GetPos().y, groundPos.z + hoverHeight))
        else
            ply:SetPos(ply:GetPos() + Vector(0, 0, hoverHeight))
        end

        -- Silence : bloque l'utilisation des jutsus. Auteur = le porteur : un soin
        -- qui retire les silences (Katsuyu) laisse celui qu'il s'impose.
        if ARK_CC then ARK_CC.Add(ply, "silence", "bubulle_sphere", 86400, ply) end

        -- Particule de sol (ras du sol, pas à la position du joueur surélevé)
        local floorFX = ents.Create("info_particle_system")
        if IsValid(floorFX) then
            floorFX:SetKeyValue("effect_name", "arkaia_suiton_floor")
            floorFX:SetPos(groundPos)
            floorFX:Spawn()
            floorFX:Activate()
            floorFX:Fire("Start")
            timer.Simple(3, function() if IsValid(floorFX) then floorFX:Remove() end end)
        end

        ply:EmitSound("ambient/water/water_dive1.wav", 80, 100)

        -- Tick de régénération progressive (infini — arrêt sur désactivation)
        local regenTimer = "Ark_Bubulle_Regen_" .. ply:EntIndex()
        timer.Remove(regenTimer)
        timer.Create(regenTimer, interval, 0, function()
            if not IsValid(ply) or not ply:GetNWBool("Ark_BububleActive", false) then
                timer.Remove(regenTimer)
                return
            end
            if ARK_AddHP then
                ARK_AddHP(ply, regenHP)
            else
                ply:SetHealth(math.min(ply:GetMaxHealth(), ply:Health() + regenHP))
            end
            local maxChk = ply:GetNWInt("Ark_MaxChakra", 100)
            local chk    = ply:GetNWInt("Ark_Chakra", 0)
            ply:SetNWInt("Ark_Chakra", math.min(maxChk, chk + regenChakra))
        end)

        -- Duree de vie de la bulle. Avant, seul le seuil de degats pouvait la
        -- fermer : un joueur que personne ne touchait restait dedans
        -- indefiniment (soins et vitesse compris). 0 = illimite.
        local lifetime = tonumber(ab.duration) or 0
        local durTimer = "Ark_Bubulle_Duration_" .. ply:EntIndex()
        timer.Remove(durTimer)
        if lifetime > 0 then
            if ARK_StartDuration then
                ARK_StartDuration(ply, "bubulle_sphere", "Bulle Protectrice", lifetime, Color(90, 190, 255))
            end
            timer.Create(durTimer, lifetime, 1, function()
                if IsValid(ply) and ply:GetNWBool("Ark_BububleActive", false) then
                    BubulleDeactivate(ply)
                end
            end)
        end
    end

    hook.Add("KeyPress", "Ark_Bubulle_UseKey", function(ply, key)
        if key ~= IN_USE then return end
        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "ark_swep_bubulle" then return end
        if not ply:GetNWBool("InKenjutsu", false) then return end

        if ply:GetNWBool("Ark_BububleActive", false) then
            BubulleDeactivate(ply)
            return
        end

        -- Eteindre la bulle reste toujours permis ; l'allumer suit les memes gardes
        -- d'etat que l'attaque (IN_USE, lui, n'est retire par personne pendant un
        -- etourdissement).
        if wep:ArkPorteurEntrave(ply) then return end
        -- ni sous une prise (root des natures V2...) : meme regle que les autres coups speciaux (sv_sword_core.lua)
        if ARK_SWORD_ABILITIES and ARK_SWORD_ABILITIES.TenuParUnControle
            and ARK_SWORD_ABILITIES.TenuParUnControle(ply) then return end

        -- Le cooldown passe par le systeme d'epee partage. C'est SetCooldown qui
        -- pose Ark_Ability_End / Ark_Ability_Total, donc la barre "COMPETENCE (E)"
        -- au centre de l'ecran, celle de toutes les autres armes. Avant, la
        -- Bubulle tenait son verrou a la main (ply.Ark_BubulleCD) et publiait sa
        -- duree sur le HUD lateral des deplacements (double saut, dash) : mauvais
        -- endroit, et un cooldown qui ignorait les colliers de reinitialisation,
        -- les gants de reduction et le reset de la zone d'entrainement.
        --
        -- Le declencheur reste IN_USE : la Bubulle n'est PAS branchee sur
        -- ActivateAbility, dont les gardes CC refuseraient la fermeture de la
        -- bulle (elle se pose elle-meme un "silence"). Seul l'affichage change.
        local ab       = GetAbil()
        local abName   = ab.name or "Bulle Protectrice"
        local cooldown = tonumber(ab.cooldown) or 30

        if ARK_SWORD_ABILITIES then
            if ARK_SWORD_ABILITIES:IsOnCooldown(ply, abName) then return end
            -- SetCooldown applique ARK_ApplyCooldownStats et retourne la duree
            -- reellement posee (0 = collier de reinitialisation, aucun cooldown).
            ARK_SWORD_ABILITIES:SetCooldown(ply, abName, cooldown)
        else
            -- Repli si le coeur kenjutsu n'est pas charge : pas de barre, mais
            -- l'arme garde un cooldown au lieu de devenir spammable.
            if CurTime() < (ply.Ark_BubulleCD or 0) then return end
            ply.Ark_BubulleCD = CurTime() + cooldown
            print("[Bubulle] ARK_SWORD_ABILITIES absent : cooldown local, barre COMPETENCE (E) non alimentee.")
        end

        BubulleActivate(ply)
    end)

    -- Seuil de degats qui fait EXPLOSER la bulle.
    --
    -- Le comptage etait branche sur EntityTakeDamage. Or tout le combat du
    -- serveur passe par CombatDamage / ARK_SetHP, qui posent les PV en direct
    -- sans jamais declencher ce hook du moteur : le compteur restait a zero et
    -- la bulle ne cedait JAMAIS, quelles que soient les valeurs reglees.
    --
    -- ARK_PreDamageAbsorb est le point de passage commun (jutsu, taijutsu,
    -- kenjutsu, brulures, degats moteur). On COMPTE seulement — on ne renvoie
    -- rien, la bulle n'absorbe pas les degats, elle encaisse jusqu'a ceder.
    hook.Add("ARK_PreDamageAbsorb", "Ark_Bubulle_DmgTrack", function(ent, amount, attacker, dmginfo)
        if not IsValid(ent) or not ent:IsPlayer() then return end
        if not ent:GetNWBool("Ark_BububleActive", false) then return end

        -- Un degat venu du MOTEUR passe DEUX fois par ce hook : une premiere
        -- avec son DamageInfo, puis une seconde apres conversion en degat du
        -- projet. Compter les deux faisait ceder la bulle a la moitie du seuil
        -- sur ces sources-la, et au seuil complet sur les autres. On ignore la
        -- passe qui porte un DamageInfo : la seconde compte pour elle.
        if dmginfo ~= nil then return end

        amount = tonumber(amount) or 0
        if amount <= 0 then return end

        ent.Ark_BubulleDmgTaken = (ent.Ark_BubulleDmgTaken or 0) + amount

        local threshold = GetAbil().dmgThreshold or 300
        if ent.Ark_BubulleDmgTaken >= threshold then
            BubulleDeactivate(ent)
        end
    end)

    hook.Add("PlayerDeath", "Ark_Bubulle_Death", function(ply)
        if ply:GetNWBool("Ark_BububleActive", false) then
            BubulleDeactivate(ply)
        end
    end)

    -- L'arme RETIREE (StripWeapon) ne passe pas par Holster : le moteur appelle
    -- OnRemove. Rengainer le kenjutsu, quitter le mode combat ou lancer un
    -- jutsu non-kenjutsu retire l'arme par ce chemin — le joueur restait alors
    -- en vol plane, muet (CC "silence" pose pour 24 h) et sans arme en main
    -- pour couper la bulle. Filet de securite global : quel que soit le chemin,
    -- un joueur sans l'arme ne peut pas rester en bulle.
    timer.Create("Ark_Bubulle_OrphanGuard", 1, 0, function()
        for _, p in ipairs(player.GetAll()) do
            if not p:GetNWBool("Ark_BububleActive", false) then continue end
            local w = p:GetActiveWeapon()
            if not IsValid(w) or w:GetClass() ~= "ark_swep_bubulle" then
                BubulleDeactivate(p)
            end
        end
    end)

    hook.Add("PlayerDisconnected", "Ark_Bubulle_DC", function(ply)
        BubulleDeactivate(ply)
    end)

    -- Sécurité : relance l'animation flottante si elle s'est arrêtée
    hook.Add("PlayerThink", "Ark_Bubulle_AnimLoop", function(ply)
        if not ply:GetNWBool("Ark_BububleActive", false) then return end
        if (ply.Ark_BubulleAnimGuard or 0) > CurTime() then return end
        ply.Ark_BubulleAnimGuard = CurTime() + 1.0

        local currentSeq = ply:GetNWString("Ark_GestureAnimCurrent", "")
        local floatSeq   = FLOAT_SEQ or (ARK_ANIM and ARK_ANIM.Sequences and ARK_ANIM.Sequences["ark_bubulle_float"])
        if floatSeq and currentSeq ~= floatSeq then
            if ARK_ANIM and ARK_ANIM.Play then
                ARK_ANIM:Play(ply, "ark_bubulle_float", true)
            end
        end
    end)

end

-- ──────────────────────────────────────────
-- Suivi du sol en bulle
-- Shared (prediction client + physique serveur)
-- ──────────────────────────────────────────
hook.Add("SetupMove", "Ark_Bubulle_MoveBlock", function(ply, mv, cmd)
    if not ply:GetNWBool("Ark_BububleActive", false) then return end

    local buttons = mv:GetButtons()
    buttons = bit.band(buttons, bit.bnot(IN_JUMP))
    buttons = bit.band(buttons, bit.bnot(IN_DUCK))
    mv:SetButtons(buttons)

    local pos    = mv:GetOrigin()
    local hoverH = ply:GetNWFloat("Ark_BubulleHoverH", 132)
    local curVel = mv:GetVelocity()

    local groundMask = bit.bor(MASK_SOLID_BRUSHONLY, CONTENTS_WATER)

    -- Trace principale sous le joueur (sol + eau)
    local tr = util.TraceLine({
        start  = pos + Vector(0, 0, 5),
        endpos = pos - Vector(0, 0, 800),
        filter = ply,
        mask   = groundMask,
    })

    local targetZ = pos.z
    if tr.Hit then
        targetZ = tr.HitPos.z + hoverH
    end

    -- Trace anticipatoire (120u devant) : démarre la montée bien avant la frontière
    local vel2D = Vector(curVel.x, curVel.y, 0)
    if vel2D:LengthSqr() > 900 then
        local dir2D = vel2D:GetNormalized()
        local trFwd = util.TraceLine({
            start  = pos + dir2D * 120 + Vector(0, 0, 5),
            endpos = pos + dir2D * 120 - Vector(0, 0, 800),
            filter = ply,
            mask   = groundMask,
        })
        if trFwd.Hit then
            targetZ = math.max(targetZ, trFwd.HitPos.z + hoverH)
        end
    end

    --- Spring (k=10, lerp=0.4) : très réactif sur pentes et frontières
    local dz         = targetZ - pos.z
    local wantedVelZ = math.Clamp(dz * 10, -200, 450)
    local velZ       = curVel.z + (wantedVelZ - curVel.z) * 0.4
    -- Descente limitée pour ne pas clipper dans la géométrie des bords
    -- Montée déplafonnée pour sortir vite des frontières
    velZ = math.Clamp(velZ, -200, 450)

    -- Répulsion d'urgence : si trop proche du sol, montée forcée quelle que soit la direction
    if tr.Hit then
        local distToGround = pos.z - tr.HitPos.z
        if distToGround < hoverH * 0.55 then
            local urgency = math.Clamp(1 - distToGround / (hoverH * 0.55), 0, 1)
            velZ = math.max(velZ, 100 + urgency * 500)
        end
    end

    -- Direction yaw-only depuis les boutons (pas GetForwardSpeed)
    local origButtons = mv:GetButtons()
    local isForward = bit.band(origButtons, IN_FORWARD)   ~= 0
    local isBack    = bit.band(origButtons, IN_BACK)      ~= 0
    local isLeft    = bit.band(origButtons, IN_MOVELEFT)  ~= 0
    local isRight   = bit.band(origButtons, IN_MOVERIGHT) ~= 0

    local fwdMult  = (isForward and 1 or 0) - (isBack  and 1 or 0)
    local sideMult = (isRight   and 1 or 0) - (isLeft  and 1 or 0)

    local flatAng = Angle(0, ply:EyeAngles().y, 0)
    local fwd     = flatAng:Forward()
    local right   = flatAng:Right()

    local wantedX, wantedY = 0, 0
    if fwdMult ~= 0 or sideMult ~= 0 then
        local dir = Vector(
            fwd.x * fwdMult + right.x * sideMult,
            fwd.y * fwdMult + right.y * sideMult,
            0
        )
        dir:Normalize()
        local runSpeed = ply:GetRunSpeed()
        wantedX = dir.x * runSpeed
        wantedY = dir.y * runSpeed
    end

    local vel = Vector(
        curVel.x + (wantedX - curVel.x) * 0.2,
        curVel.y + (wantedY - curVel.y) * 0.2,
        velZ
    )
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetVelocity(vel)

    -- Debug overlay (ark_bubulle_debug 1)
    local dbg = GetConVar("ark_bubulle_debug")
    if dbg and dbg:GetBool() then
        if SERVER then
            if tr.Hit then
                debugoverlay.Cross(tr.HitPos, 10, 0.06, Color(0, 255, 0), false)
                debugoverlay.Line(pos, Vector(pos.x, pos.y, targetZ), 0.06, Color(255, 220, 0), false)
                debugoverlay.Cross(Vector(pos.x, pos.y, targetZ), 8, 0.06, Color(255, 220, 0), false)
            end
            debugoverlay.Text(pos + Vector(0, 0, 60),
                string.format("XYZ=(%.0f, %.0f, %.0f)  vZ=%.0f  dZ=%.1f  hoverH=%.0f",
                    pos.x, pos.y, pos.z,
                    velZ,
                    tr.Hit and (targetZ - pos.z) or 0,
                    hoverH),
                0.06, false)
        end
    end
end)

-- ──────────────────────────────────────────
-- M1 — Kenjutsu normal (bubulle inactive) ou jet d'eau (bubulle active)
-- ──────────────────────────────────────────
function SWEP:PrimaryAttack()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    if not ply:GetNWBool("InKenjutsu", false) then return end
    if self:ArkPorteurEntrave(ply) then return end

    if CurTime() < (self.NextAttack or 0) then return end

    local cfg   = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig("ark_swep_bubulle") or {}
    local delay = cfg.bulletFireDelay or 0.5
    if ply.Ark_Runtime and ply.Ark_Runtime.AttackSpeedBonus then
        delay = delay * (1 - math.min(ply.Ark_Runtime.AttackSpeedBonus, 0.8))
    end

    self:SetNextPrimaryFire(CurTime() + delay)
    self:SetNextSecondaryFire(CurTime() + delay)
    self.NextAttack = CurTime() + delay

    ply:SetAnimation(PLAYER_ATTACK1)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)

    if not SERVER then return end

    -- Animation de tir, puis reprise de la boucle flottante
    local shootDur = 0.6
    if ARK_ANIM and ARK_ANIM.Play then
        shootDur = ARK_ANIM:Play(ply, "ark_bubulle_shoot") or 0.6
    end
    local rawSeq = ARK_ANIM and ARK_ANIM.Sequences and ARK_ANIM.Sequences["ark_bubulle_shoot"]
    if rawSeq then
        local seqId = ply:LookupSequence(rawSeq)
        if seqId and seqId >= 0 then
            ply:SetNWString("Ark_AttackAnim", rawSeq)
            ply:SetNWFloat("Ark_AttackEnd", CurTime() + (ply:SequenceDuration(seqId) or shootDur))
        end
    end

    -- Restaure l'animation flottante après la fin du DERNIER tir : le geste dure 1,2 s pour une cadence de
    -- bulletFireDelay (0,5 s) ; la reprise du tir precedent tombait en plein tir suivant (report #50, saccade).
    if ply:GetNWBool("Ark_BububleActive", false) then
        local fin = CurTime() + shootDur
        ply.Ark_BubulleTirFin = fin
        timer.Simple(shootDur, function()
            if IsValid(ply) and ply.Ark_BubulleTirFin == fin and ply:GetNWBool("Ark_BububleActive", false)
                and ARK_ANIM and ARK_ANIM.Play then
                ARK_ANIM:Play(ply, "ark_bubulle_float", true)
            end
        end)
    end

    ply:EmitSound("ambient/water/water_splash1.wav", 75, 110)

    local damage      = cfg.bulletDamage      or 40
    local chakraDrain = cfg.bulletChakraDrain or 25
    local speed       = cfg.bulletSpeed       or 800
    local maxDist     = cfg.bulletMaxDist     or 2500
    local hitRadius   = cfg.bulletHitRadius   or 70
    local tickRate   = 0.05
    local aim        = ply:GetAimVector()
    -- Démarre 80u devant le joueur : le hull ne commence jamais dans le hitbox du tireur
    local projPos    = ply:GetShootPos() + aim * 80

    local proj = ents.Create("info_particle_system")
    if not IsValid(proj) then return end

    proj:SetKeyValue("effect_name", "arkaia_suiton_jet_bis_b_2")
    proj:SetPos(projPos)
    proj:SetAngles(aim:Angle())
    proj:Spawn()
    proj:Activate()
    proj:Fire("Start")

    local traveled   = speed * tickRate * 2  -- compensate 80u head-start in distance tracking
    local hitTargets = {}
    local tid        = "Ark_Bubulle_Proj_" .. ply:EntIndex() .. "_" .. SysTime()

    local function stop_proj()
        timer.Remove(tid)
        proj:Fire("Stop")
        timer.Simple(0.1, function() if IsValid(proj) then proj:Remove() end end)
    end

    local swep = self
    timer.Create(tid, tickRate, math.ceil(maxDist / (speed * tickRate)), function()
        if not IsValid(proj) then timer.Remove(tid) return end

        local oldPos = proj:GetPos()
        local step   = aim * speed * tickRate
        traveled     = traveled + speed * tickRate
        local newPos = oldPos + step
        proj:SetPos(newPos)
        -- Rafraîchit l'émission à chaque tick : évite la disparition prématurée
        proj:Fire("Start")

        local function applyHit(ent)
            if CombatDamage and CombatDamage.ApplyJutsu then
                CombatDamage:ApplyJutsu(ply, ent, damage)
            else
                local d = DamageInfo()
                d:SetDamage(damage)
                d:SetAttacker(ply)
                d:SetInflictor(IsValid(swep) and swep or proj)
                d:SetDamageType(DMG_GENERIC)
                ent:TakeDamageInfo(d)
            end

            if ent:IsPlayer() then
                -- Point de vol central : un bouclier peut refuser le siphon, et
                -- le retrait passe par ARK_SetChakra donc la victime voit sa
                -- barre bouger — le SetNWInt direct ne lui envoyait aucune mise
                -- a jour.
                if ARK_TryStealChakra then
                    ARK_TryStealChakra(ply, ent, chakraDrain)
                else
                    local cur     = ent:GetNWInt("Ark_Chakra", 0)
                    local drained = math.min(chakraDrain, cur)
                    if drained > 0 then ent:SetNWInt("Ark_Chakra", cur - drained) end
                end
            end

            local hitFX = ents.Create("info_particle_system")
            if IsValid(hitFX) then
                hitFX:SetKeyValue("effect_name", "arkaia_suiton_eclaboussures3")
                hitFX:SetPos(ent:GetPos() + Vector(0, 0, 36))
                hitFX:Spawn()
                hitFX:Activate()
                hitFX:Fire("Start")
                timer.Simple(1, function() if IsValid(hitFX) then hitFX:Remove() end end)
            end
        end

        -- Détection des joueurs/NPCs via sphère (fiable même sans hitbox précise)
        for _, ent in ipairs(ents.FindInSphere(newPos, hitRadius)) do
            if IsValid(ent) and ent ~= ply and ent ~= proj and not hitTargets[ent]
            and (ent:IsPlayer() or ent:IsNPC()) then
                hitTargets[ent] = true
                applyHit(ent)
                stop_proj()
                return
            end
        end

        -- Collision géométrie (trace uniquement géométrie solide, sans entités)
        local half = hitRadius * 0.5
        local tr = util.TraceHull({
            start  = oldPos,
            endpos = newPos,
            mins   = Vector(-half, -half, -half),
            maxs   = Vector( half,  half,  half),
            filter = {ply, proj},
            mask   = MASK_SOLID,
        })

        if tr.Hit then
            stop_proj()
            return
        end

        if traveled >= maxDist then stop_proj() end
    end)

    -- Sécurité : suppression forcée après 5 secondes
    timer.Simple(5, function()
        if IsValid(proj) then stop_proj() end
    end)
end

-- ──────────────────────────────────────────
-- Think : pas de strip tant que la bubulle est active
-- ──────────────────────────────────────────
function SWEP:Think()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_BububleActive", false) then return end

    if not ply:GetNWBool("InKenjutsu", false) then
        if SERVER then
            ply:StripWeapon(self:GetClass())
        end
        return
    end
end

-- ──────────────────────────────────────────
-- Nettoyage au rangement de l'arme
-- ──────────────────────────────────────────
function SWEP:Holster()
    if SERVER then
        local ply = self:GetOwner()
        if IsValid(ply) and ply:GetNWBool("Ark_BububleActive", false) then
            BubulleDeactivate(ply)
        end
    end
    return true
end


-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_bogoss_impact.lua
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

--
-- BOGOSS IMPACT — sub-jutsu de taijutsu (0 chakra).
--
-- Deroulement :
--   1. RISE     le joueur s'arrache du sol a la verticale (gravite reduite).
--   2. HOVER    a l'apex il est fige en l'air, ark_jawa1 part, il vise a la souris
--               pendant hover_duration secondes (un cercle au sol lui montre ou il
--               va tomber).
--   3. DESCENT  ark_jawa2 part et il redescend doucement en gardant la visee.
--   4. DIVE     il se jette sur le point vise. La vitesse du plongeon est calculee
--               a partir de la distance pour que l'impact tombe pile a fall_lead
--               secondes apres le debut de ark_jawa2 (le drop du son).
--   5. IMPACT   explosion de zone : degats avec falloff, knockback, stun, shake.
--
-- Toutes les valeurs viennent de levels[n] (donc tunables via le menu equilibrage).

if SERVER then AddCSLuaFile() end

local JID = "sub_bogoss_impact"

local FX_HOVER   = "arkaia_starrage_bigstar"
local FX_IMPACT  = "arkaia_katon_bigball_impact"
local FX_EXPLO   = "arkaia_katon_chute_celeste_explo_add"

local NET_AIM  = "Ark_BogossImpact_Aim"
local NET_HIT  = "Ark_BogossImpact_Hit"    -- flash a l'impact
local NET_CINE = "Ark_BogossImpact_Cine"   -- cinematique orbitale au lancement

-- Moment etoile : la camera recule pour cadrer le joueur et son etoile, exactement
-- comme "susano_complet". C'est le systeme de modes du projet : le serveur pose
-- ArkCameraMode, cl_ark_camera applique le recul et gere deja le clamp mur.
local CAM_MODE_STAR = "bogoss_etoile"

----------------------------------------------------------------------
-- CLIENT : cercle de visee au sol et effets d'ecran, pour le SEUL caster.
----------------------------------------------------------------------
if CLIENT then
    local aimActive, aimRange, aimRadius = false, 0, 0
    local SEGMENTS = 40

    local flashUntil = 0

    net.Receive(NET_HIT, function()
        flashUntil = CurTime() + 0.35
    end)

    -- Position/angle EXACTS de la camera "bogoss_etoile" (miroir du bloc de
    -- cl_ark_camera). Sert de cible pour raccorder l'orbite sans saut : si on
    -- change le recul la-bas, il faut le changer ici aussi.
    local function BogossTPSView(owner)
        local eyePos = owner:EyePos()
        local eyeAng = owner:EyeAngles()
        return eyePos - eyeAng:Forward() * 900 + Vector(0, 0, 300), eyeAng
    end

    -- Cinematique de lancement (caster uniquement), calquee sur celle du susano
    -- complet : la camera part devant le joueur, orbite jusqu'a l'arriere pendant
    -- qu'il s'arrache du sol, et se fond EXACTEMENT sur la vue "bogoss_etoile"
    -- dans les 30 derniers % — c'est ce mode qui prend le relais pour le moment
    -- etoile, donc aucun saut au raccord.
    net.Receive(NET_CINE, function()
        local duration = net.ReadFloat()
        local hookName = "ARK_BogossCine"

        hook.Remove("CalcView", hookName)
        if duration <= 0 then return end

        local owner  = LocalPlayer()
        local startT = CurTime()

        hook.Add("CalcView", hookName, function(_, _, _, fov)
            if not IsValid(owner) then hook.Remove("CalcView", hookName) return end

            local t = (CurTime() - startT) / duration
            if t >= 1 then hook.Remove("CalcView", hookName) return end

            local p = t * t * (3 - 2 * t)   -- smoothstep

            -- base suit le joueur : il MONTE pendant la cinematique, la camera
            -- l'accompagne au lieu de rester au niveau du sol de depart.
            local base   = owner:GetPos()
            local Y      = owner:EyeAngles().y
            local camYaw = Y + 180 * p              -- devant (p=0) -> arriere (p=1)
            local radius = Lerp(p, 420, 900)        -- s'ecarte en montant
            local height = Lerp(p, 120, 300)

            local dir      = Angle(0, camYaw, 0):Forward()
            local orbitPos = base + Vector(0, 0, height) + dir * radius
            local orbitAng = (base + Vector(0, 0, 60) - orbitPos):Angle()

            -- Fond sur la vue etoile exacte dans les 30 derniers %.
            local tpsPos, tpsAng = BogossTPSView(owner)
            local b      = math.Clamp((p - 0.7) / 0.3, 0, 1)
            local camPos = LerpVector(b, orbitPos, tpsPos)
            local camAng = LerpAngle(b, orbitAng, tpsAng)

            -- Anti-clip mur.
            local tr = util.TraceHull({
                start  = base + Vector(0, 0, 60), endpos = camPos,
                mins   = Vector(-8, -8, -8), maxs = Vector(8, 8, 8),
                filter = owner, mask = MASK_SOLID
            })
            if tr.Hit then camPos = tr.HitPos + tr.HitNormal * 8 end

            return {
                origin     = camPos,
                angles     = camAng,
                fov        = (ARK_CamFov and ARK_CamFov(fov) or fov),
                drawviewer = true,
            }
        end)
    end)

    -- Effet d'ecran : bords assombris pendant le moment etoile, flash blanc bref a
    -- l'impact. La vignette suit directement le mode camera, donc aucun message
    -- reseau dedie : elle s'allume et s'eteint avec la camera, meme si la technique
    -- est interrompue.
    local matVignette = Material("vgui/gradient-r")

    hook.Add("HUDPaint", "ARK_BogossImpact_Screen", function()
        -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
        if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        local now = CurTime()
        local star = lp:GetNWString("ArkCameraMode", "") == CAM_MODE_STAR

        if star then
            local w, h = ScrW(), ScrH()
            local edge = math.floor(w * 0.22)
            surface.SetDrawColor(10, 0, 20, 150)
            surface.SetMaterial(matVignette)
            surface.DrawTexturedRectRotated(edge / 2, h / 2, edge, h, 0)
            surface.DrawTexturedRectRotated(w - edge / 2, h / 2, edge, h, 180)
        end

        if now < flashUntil then
            local a = (flashUntil - now) / 0.35
            surface.SetDrawColor(255, 235, 245, math.floor(200 * a * a))
            surface.DrawRect(0, 0, ScrW(), ScrH())
        end
    end)

    -- Le point vise est recalcule au maximum 30 fois par seconde, pas a chaque
    -- frame : deux traces par frame pour un cercle qui bouge a peine, ca ne sert
    -- a rien.
    local cachedCenter, nextResolve = Vector(0, 0, 0), 0

    net.Receive(NET_AIM, function()
        aimActive = net.ReadBool()
        if aimActive then
            aimRange  = net.ReadUInt(16)
            aimRadius = net.ReadUInt(16)
            nextResolve = 0
        end
    end)

    -- Meme calcul que le serveur au moment du plongeon : on trace dans l'axe de
    -- visee, puis on retombe a la verticale pour trouver le sol.
    local function ResolveGroundTarget(ply)
        local start = ply:EyePos()
        local tr = util.TraceLine({
            start  = start,
            endpos = start + ply:GetAimVector() * aimRange,
            filter = ply,
            mask   = MASK_SOLID,
        })

        local down = util.TraceLine({
            start  = tr.HitPos,
            endpos = tr.HitPos - Vector(0, 0, 16384),
            filter = ply,
            mask   = MASK_SOLID,
        })

        return down.Hit and down.HitPos or tr.HitPos
    end

    hook.Add("PostDrawTranslucentRenderables", "ArkBogossImpact_Aim", function(depth, sky)
        if sky or depth then return end
        if not aimActive then return end

        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        if CurTime() >= nextResolve then
            nextResolve = CurTime() + 0.033
            cachedCenter = ResolveGroundTarget(ply)
        end

        local center = cachedCenter + Vector(0, 0, 4)

        render.SetColorMaterial()
        cam.IgnoreZ(true)

        local prev
        for i = 0, SEGMENTS do
            local ang = math.rad((i / SEGMENTS) * 360)
            local p = center + Vector(math.cos(ang) * aimRadius, math.sin(ang) * aimRadius, 0)
            if prev then
                render.DrawLine(prev, p, Color(190, 60, 255), true)
            end
            prev = p
        end

        -- croix centrale pour reperer le point exact
        render.DrawLine(center - Vector(60, 0, 0), center + Vector(60, 0, 0), Color(255, 90, 90), true)
        render.DrawLine(center - Vector(0, 60, 0), center + Vector(0, 60, 0), Color(255, 90, 90), true)

        cam.IgnoreZ(false)
    end)

    return
end

----------------------------------------------------------------------
-- SERVEUR
----------------------------------------------------------------------
if not SERVER then return end

util.AddNetworkString(NET_AIM)
util.AddNetworkString(NET_HIT)
util.AddNetworkString(NET_CINE)

-- Cinematique orbitale de lancement, au SEUL caster. duree <= 0 = coupure nette
-- (mort, deconnexion, interruption).
local function SendCine(ply, duration)
    if not IsValid(ply) then return end
    net.Start(NET_CINE)
        net.WriteFloat(duration or 0)
    net.Send(ply)
end

-- Camera du moment etoile : on pose le mode, cl_ark_camera fait le reste (recul,
-- hauteur, clamp contre les murs). La NWVar est propre au joueur, donc personne
-- d'autre ne subit sa camera. "normal" = retour a la vue de jeu.
local function SetStarCamera(ply, on)
    if not IsValid(ply) then return end
    ply:SetNWString("ArkCameraMode", on and CAM_MODE_STAR or "normal")
end

local function SendHitFlash(ply)
    if not IsValid(ply) then return end
    net.Start(NET_HIT)
    net.Send(ply)
end

local SND_APEX = "ark_slaynajaw/ark_jawa1.mp3"
local SND_FALL = "ark_slaynajaw/ark_jawa2.mp3"
-- Decollage : le depart etait muet, on n'entendait rien jusqu'a l'apex.
local SND_JUMP  = "slayn/arkaia/arkaia_movements/jump3.wav"
local SND_CHARGE = "slayn/arkaia/arkaia_sfx/chakra_jump_v2.wav"
-- L'impact etait MUET : que du screenshake et des particules. C'est pourtant le
-- moment fort de la technique, il lui fallait ses propres sons.
local SND_HIT_EARTH = "slayn/arkaia/arkaia_doton/earth19.wav"
local SND_HIT_BOOM  = "slayn/arkaia/arkaia_ark_sound_katon/katon_impact.wav"
util.PrecacheSound(SND_APEX)
util.PrecacheSound(SND_FALL)
util.PrecacheSound(SND_JUMP)
util.PrecacheSound(SND_CHARGE)
util.PrecacheSound(SND_HIT_EARTH)
util.PrecacheSound(SND_HIT_BOOM)

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local function TID(role, ply)
    return "Bogoss_" .. role .. "_" .. ply:EntIndex()
end

local function SendAim(ply, active, range, radius)
    if not IsValid(ply) then return end
    net.Start(NET_AIM)
        net.WriteBool(active)
        if active then
            net.WriteUInt(math.Clamp(math.floor(range or 0), 0, 65535), 16)
            net.WriteUInt(math.Clamp(math.floor(radius or 0), 0, 65535), 16)
        end
    net.Send(ply)
end

-- keepSound : sortie NORMALE apres l'impact. ark_jawa2 dure 14.8s et l'impact
-- tombe a 7s, il reste donc plus de 7s d'outro : la couper au cleanup donnait
-- l'impression que le son etait tranche net au moment du choc. On ne coupe les
-- sons que sur une INTERRUPTION (mort, deconnexion, changement de perso).
local function Cleanup(ply, keepSound)
    if not IsValid(ply) then return end

    timer.Remove(TID("Rise", ply))
    timer.Remove(TID("Hover", ply))
    timer.Remove(TID("Descent", ply))
    timer.Remove(TID("Guard", ply))
    timer.Remove(TID("Land", ply))

    ply:SetGravity(1)
    if ply:GetMoveType() == MOVETYPE_NONE then
        ply:SetMoveType(MOVETYPE_WALK)
    end
    ply:SetCollisionGroup(COLLISION_GROUP_PLAYER)
    -- 19/12 : plus d'arret de particule sur le joueur. Cote serveur, StopParticlesNamed n'existe pas : le test etait
    -- toujours faux et l'arret general effacait les auras des autres techniques. Rien n'est pose sur le joueur :
    -- l'etoile (FX_HOVER) vit sur son ancre, retiree juste en dessous.
    -- L'etoile vit sur une entite ancre parentee, pas sur le joueur : elle ne
    -- part pas avec StopParticles, il faut la retirer explicitement.
    if IsValid(ply.Ark_BogossStarFX) then
        ply.Ark_BogossStarFX:Remove()
    end
    ply.Ark_BogossStarFX = nil
    ply:StopSound(SND_CHARGE)
    if not keepSound then
        ply:StopSound(SND_APEX)
        ply:StopSound(SND_FALL)
    end

    ply.bPreventFallDamage = false
    -- 19/12 : le gel ne tombe que si aucun controle ne le tient encore (etourdissement d'un tiers...)
    if not ((ARK_CC and ARK_CC.Gele and ARK_CC.Gele(ply)) or ply.Ark_Stunned) then ply.Ark_CombatFrozen = false end
    -- 19/12 : ce fichier ne pose jamais Ark_AnimLocked ; le remettre a nil levait le verrou d'une autre technique.
    ply.Ark_BogossImpact_Active = false

    SendAim(ply, false)
    -- Rend la camera au joueur quoi qu'il arrive : on coupe l'orbite ET on remet
    -- le mode a normal. Sans ca, une interruption (mort, changement de perso,
    -- cleanup) le laisserait avec la camera reculee, voire en pleine rotation.
    SendCine(ply, 0)
    SetStarCamera(ply, false)

    if ARK_StopDuration then ARK_StopDuration(ply, JID) end
end

-- Le grade requis monte avec le niveau : un joueur qui a debloque le niveau 3 mais
-- qui est retombe Kakunin joue la version niveau 1 au lieu de se voir refuser la
-- technique (on bride, on ne bloque pas).
local function GetGradeIndex(grade)
    if not ARK_GRADES_ORDERED then return 0 end
    for i, g in ipairs(ARK_GRADES_ORDERED) do
        if g == grade then return i end
    end
    return 0
end

-- SANS CLAN, UN GRADE DE MOINS (08/10/2026) : la regle que le bot applique quand il
-- ouvre un suivi (subjutsuVerify.ts). Sans elle ici, un personnage sans clan apprendrait
-- un palier qu'il ne pourrait pas jouer. Jamais sous Genin (index 1).
local function SansClan(ply)
    local c = string.lower(string.Trim(ply:GetNWString("CharacterClan", "") or ""))
    return c == "" or c == "aucun" or c == "aucun clan" or c == "sans clan" or c == "none"
end

local function ClampLevelToGrade(ply, level)
    if not ARK_SUBJUTSU_SV or not ARK_SUBJUTSU_SV.GetJutsuConfig then return nil, nil end

    local playerGrade = GetGradeIndex(ply:GetNWString("CharacterGrade", "genin"))
    local sansClan = SansClan(ply)

    for lvl = level, 1, -1 do
        local cfg = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
        if cfg then
            -- Index dans ARK_GRADES_ORDERED, garde en NOMBRE pour rester reglable
            -- depuis le panel d'equilibrage (qui n'expose que le numerique).
            local needed = tonumber(cfg.required_grade_index) or 0
            if sansClan and needed > 1 then needed = needed - 1 end
            if needed <= 0 or playerGrade >= needed then
                return lvl, cfg
            end
        end
    end

    return nil, nil
end

-- Point d'impact : on suit l'axe de visee puis on retombe a la verticale pour
-- toujours viser un sol, meme si le joueur regarde le ciel.
local function ResolveGroundTarget(ply, range)
    local start = ply:EyePos()
    local tr = util.TraceLine({
        start  = start,
        endpos = start + ply:GetAimVector() * range,
        filter = ply,
        mask   = MASK_SOLID,
    })

    local down = util.TraceLine({
        start  = tr.HitPos,
        endpos = tr.HitPos - Vector(0, 0, 16384),
        filter = ply,
        mask   = MASK_SOLID,
    })

    return down.Hit and down.HitPos or tr.HitPos
end

local function DoImpact(ply, cfg, hitPos)
    if not IsValid(ply) then return end

    timer.Remove(TID("Land", ply))

    local radius = cfg.radius or 700
    local pos = hitPos or ply:GetPos()

    ParticleEffect(FX_IMPACT, pos, Angle(0, 0, 0))
    ParticleEffect(FX_EXPLO, pos + Vector(0, 0, 16), Angle(0, 0, 0))

    util.ScreenShake(pos, cfg.shake_amplitude or 22, 12, 1.1, cfg.shake_radius or 2200)

    -- Joues au POINT D'IMPACT et non sur le joueur : le cratere doit s'entendre
    -- depuis loin, y compris par ceux qui ne voient pas le lanceur.
    sound.Play(SND_HIT_BOOM,  pos, 140, 100, 1)
    sound.Play(SND_HIT_EARTH, pos, 140, 95,  1)

    -- Flash blanc au caster, et fin du plan etoile s'il tournait encore (cas d'un
    -- impact plus tot que prevu : plongeon court, sol proche).
    SendHitFlash(ply)

    -- Frappe puis sortie de posture : la seconde anim part apres la duree reelle
    -- de la premiere, jamais sur une duree devinee.
    if ARK_ANIM then
        local hitDur = ARK_ANIM:Play(ply, "ark_bogoss_impact") or 0.6
        timer.Simple(hitDur, function()
            if IsValid(ply) and ply:Alive() then
                ARK_ANIM:Play(ply, "ark_bogoss_landing")
            end
        end)
    end

    local dmg     = cfg.damage or 120
    local minMult = cfg.edge_damage_percent or 0.35
    -- DEGATS FIXES (27/11/2026, demande de Toshi) : toute cible prise dans la zone
    -- prend exactement `damage`, quelle que soit sa distance au point d'impact.
    -- Avant, les degats tombaient du centre (100 %) au bord (edge_damage_percent) :
    -- 300 au panel donnaient 120 a 60 % du rayon et 105 au bord, « un peu random ».
    -- `degats_degressifs` = 1 au panel rallume l'ancienne baisse ; 0 (defaut) = fixes.
    -- Le recul et l'etourdissement, eux, gardent leur baisse vers le bord.
    local degressif = (tonumber(cfg.degats_degressifs) or 0) > 0
    local kbPower = cfg.knockback_power or 700
    local kbUp    = cfg.knockback_up or 350
    local stunDur = cfg.stun_duration or 1.5

    for _, target in ipairs(ents.FindInSphere(pos, radius)) do
        -- Joueur ou mannequin d'entrainement (degats et etourdissement).
        if not ARK_EstCibleCombat(target) then continue end
        if target == ply or not target:Alive() then continue end

        -- recul et etourdissement degressifs vers le bord de la zone ; les degats
        -- seulement si `degats_degressifs` est allume au panel
        local dist = target:GetPos():Distance(pos)
        local mult = math.max(minMult, 1 - (dist / radius))
        local multDegats = degressif and mult or 1

        -- Degats PHYSIQUES : c'est du taijutsu pur (categorie Taijutsu, 0 chakra),
        -- le corps du lanceur est l'arme. Ils passaient en type "jutsu".
        --
        -- jutsu_id transmis EXPLICITEMENT, et c'est indispensable ici.
        -- CombatDamage:Apply peut rerouter le type via le panel d'equilibrage
        -- (cle <jutsu>_damage_type), mais sans jutsu_id il doit deviner la
        -- technique avec "le dernier jutsu lance", valable 10 secondes. Or cette
        -- technique frappe BIEN plus tard : montee (2.1 a 3.5 s) + pause en l'air
        -- (1 s) + descente lente (7 s) = 10 a 11,5 s selon le niveau. Le delai
        -- etait donc toujours depasse au moment de l'impact, la technique n'etait
        -- plus reconnue, et le reglage du panel etait ignore en silence — d'ou
        -- "le menu equilibrage n'arrive pas a modifier ca".
        if CombatDamage and CombatDamage.ApplyPhysical then
            CombatDamage:ApplyPhysical(ply, target, dmg * multDegats, { jutsu_id = JID })
        end

        -- 19/12 : son camp (escouade, lien, interdits) n'est ni projete, ni etourdi, ni couche ; les degats, eux, sont deja
        -- refuses par CombatDamage. Un mannequin n'a pas de camp (ARK_AlliesProteges rend faux).
        if IsValid(target) and target:Alive() and not (ARK_AlliesProteges and ARK_AlliesProteges(ply, target)) then
            local dir = target:GetPos() - pos
            dir.z = 0
            if dir:LengthSqr() < 1 then dir = ply:GetAimVector() * -1 end

            if ARK_ApplyKnockbackDir then
                ARK_ApplyKnockbackDir(target, dir:GetNormalized(), kbPower * mult, kbUp * mult, ply)
            end

            if stunDur > 0 and ARK_CC and ARK_CC.Add then
                ARK_CC.Add(target, "stun", JID, stunDur * mult, ply)
            end

            if ARK_ANIM then ARK_ANIM:Play(target, "ark_bogoss_victim_ground") end
        end
    end

    -- petit recul du caster une fois retombe, puis nettoyage
    timer.Simple(0.6, function()
        if IsValid(ply) then Cleanup(ply, true) end
    end)
end

local function StartDive(ply, cfg)
    if not IsValid(ply) or not ply:Alive() then Cleanup(ply) return end

    local range    = cfg.range or 4000
    local diveTime = math.max(0.2, cfg.dive_duration or 0.9)
    local target   = ResolveGroundTarget(ply, range)

    SendAim(ply, false)

    ply:SetMoveType(MOVETYPE_WALK)
    ply:SetGravity(0.001)
    ply:SetCollisionGroup(COLLISION_GROUP_WEAPON)

    local delta = target - ply:GetPos()
    local dist  = delta:Length()

    -- Cible confondue avec la position du joueur : on plonge droit en bas plutot
    -- que de normaliser un vecteur nul (vitesse nulle = joueur bloque en l'air).
    local dir = dist > 1 and (delta / dist) or Vector(0, 0, -1)

    -- La vitesse est deduite de la distance pour que l'impact tombe pile a
    -- fall_lead_duration secondes apres le debut de ark_jawa2, quelle que soit la portee.
    local speed = math.max(cfg.dive_speed_min or 1600, dist / diveTime)

    ply:SetVelocity(-ply:GetVelocity())
    ply:SetVelocity(dir * speed)

    if ARK_ANIM then ARK_ANIM:Play(ply, "ark_bogoss_dive") end

    -- L'impact part au contact du sol. Backstop : si le joueur n'a rien touche
    -- (bord de map, vol au-dessus du vide), on declenche quand meme.
    local landID = TID("Land", ply)
    local started = CurTime()
    local deadline = started + diveTime + 2

    timer.Create(landID, 0.05, 0, function()
        if not IsValid(ply) or not ply:Alive() then
            timer.Remove(landID)
            if IsValid(ply) then Cleanup(ply) end
            return
        end

        -- Sans ce delai de grace, un joueur qui plonge a l'horizontale en partant
        -- du sol declencherait l'impact des le premier tick, a ses pieds.
        if CurTime() - started < 0.15 then return end

        -- 19/12 : un lanceur assomme ou tenu par le Hakke a l'atterrissage ne frappe pas ; on le nettoie une
        -- fois au sol (pas en l'air : bPreventFallDamage le protege jusque-la).
        if ply:IsOnGround() or CurTime() >= deadline then
            timer.Remove(landID)
            if ARK_CC and ARK_CC.LanceurTenu and ARK_CC.LanceurTenu(ply) then Cleanup(ply) return end
            DoImpact(ply, cfg, ply:GetPos())
        end
    end)
end

local function StartDescent(ply, cfg)
    if not IsValid(ply) or not ply:Alive() then Cleanup(ply) return end

    -- ark_jawa2 : l'impact doit tomber a fall_lead_duration secondes apres ce point.
    ply:EmitSound(SND_FALL, 140, 100, 1)

    -- Fin du moment etoile : on rend la vue de jeu pour la descente et le plongeon.
    -- Sans ca la camera resterait reculee jusqu'a la fin de la technique, et viser
    -- sa cible depuis 900 unites de recul est injouable.
    SetStarCamera(ply, false)

    -- descente lente : le joueur garde la main sur la visee pendant le build-up
    ply:SetMoveType(MOVETYPE_WALK)
    ply:SetGravity(cfg.descent_gravity or 0.06)
    ply:SetVelocity(-ply:GetVelocity())

    local fallLead = cfg.fall_lead_duration or 7
    local diveTime = math.max(0.2, cfg.dive_duration or 0.9)
    local wait     = math.max(0.1, fallLead - diveTime)

    -- Sur une map basse de plafond, l'apex peut etre proche du sol : le joueur
    -- toucherait terre en pleine descente lente et raterait son plongeon. Des
    -- qu'il touche le sol on le refige, le plongeon le relancera.
    local guardID = TID("Guard", ply)
    timer.Create(guardID, 0.1, 0, function()
        if not IsValid(ply) or not ply:Alive() then
            timer.Remove(guardID)
            return
        end
        if ply:IsOnGround() then
            timer.Remove(guardID)
            ply:SetMoveType(MOVETYPE_NONE)
        end
    end)

    timer.Create(TID("Descent", ply), wait, 1, function()
        timer.Remove(guardID)
        if IsValid(ply) then StartDive(ply, cfg) end
    end)
end

local function StartHover(ply, cfg)
    if not IsValid(ply) or not ply:Alive() then Cleanup(ply) return end

    timer.Remove(TID("Rise", ply))

    -- fige en l'air : le joueur ne bouge plus mais garde la visee libre
    ply:SetVelocity(-ply:GetVelocity())
    ply:SetMoveType(MOVETYPE_NONE)

    ply:EmitSound(SND_APEX, 135, 100, 1)
    -- Ni anim ni particule ici : la pose en boucle et l'etoile sur la main sont
    -- posees au decollage et tiennent jusqu'a la descente. Les rejouer ferait
    -- repartir l'animation a zero en plein vol.

    -- La camera etoile est deja posee au cast (l'orbite s'y fond en arrivant),
    -- inutile de la reposer ici. Elle est rendue au debut de la descente.

    SendAim(ply, true, cfg.range or 4000, cfg.radius or 700)

    timer.Create(TID("Hover", ply), cfg.hover_duration or 1, 1, function()
        if IsValid(ply) then StartDescent(ply, cfg) end
    end)
end

ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if ply.Ark_BogossImpact_Active then return end

    local level = ARK_GetSubJutsuLevel(ply, JID) or 1
    local _, cfg = ClampLevelToGrade(ply, level)
    if not cfg then return end

    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JID) then return end
    if not ARK_TryConsumeChakra(ply, cfg.chakra_cost or 0) then return end
    ARK_SetJutsuCooldown(ply, JID, cfg.cooldown)

    ply.Ark_BogossImpact_Active = true
    ply.Ark_CombatFrozen = true
    ply.bPreventFallDamage = true

    if ARK_StartDuration then
        local total = (cfg.rise_max_duration or 2.5) + (cfg.hover_duration or 1) + (cfg.fall_lead_duration or 7)
        ARK_StartDuration(ply, JID, "Bogoss Impact", total, Color(190, 60, 255))
    end

    -- Decollage sonore : l'impact du saut, puis le souffle de chakra pendant la
    -- montee. Sans ca toute l'ascension etait silencieuse.
    ply:EmitSound(SND_JUMP, 115, 95, 1)
    ply:EmitSound(SND_CHARGE, 115, 100, 1)

    -- Pose tenue EN BOUCLE des le decollage : c'est la meme animation pendant
    -- toute la montee et toute la pause, elle ne repart pas a zero a l'apex.
    if ARK_ANIM then ARK_ANIM:Play(ply, "ark_bogoss_hover", true) end

    -- Etoile BIEN au-dessus du joueur. Un attachment de main plaque la particule
    -- sur le modele : trop bas et trop pres. On passe donc par une ancre
    -- info_particle_system parentee, posee a star_height (600u par defaut) au-dessus de lui — elle
    -- suit le joueur pendant toute la montee tout en gardant la hauteur.
    if IsValid(ply.Ark_BogossStarFX) then ply.Ark_BogossStarFX:Remove() end
    local starFX = ents.Create("info_particle_system")
    if IsValid(starFX) then
        starFX:SetKeyValue("effect_name", FX_HOVER)
        -- Position MONDE avant le parentage : l'offset devient l'offset local.
        starFX:SetPos(ply:GetPos() + Vector(0, 0, cfg.star_height or 600))
        starFX:SetParent(ply)
        starFX:Spawn()
        starFX:Activate()
        starFX:Fire("Start")
        ply.Ark_BogossStarFX = starFX
    end

    -- La rotation demarre DES LE LANCEMENT et court sur la montee ET la pause :
    -- etalee sur les deux, elle est bien plus lente que sur la seule montee.
    -- Elle se fond sur la vue "bogoss_etoile" qui prend le relais ensuite.
    SetStarCamera(ply, true)
    SendCine(ply, (cfg.rise_max_duration or 2.5) + (cfg.hover_duration or 1))

    ply:SetGravity(cfg.jump_gravity or 0.9)
    -- SetVelocity ADDITIONNE sur un joueur : on remet a zero avant, sinon un
    -- joueur deja en train de tomber saute nettement moins haut.
    ply:SetVelocity(-ply:GetVelocity())
    ply:SetVelocity(Vector(0, 0, cfg.jump_velocity or 1150))

    -- On bascule en hover des que la montee s'arrete (sommet atteint, ou plafond
    -- de la map touche). rise_max_duration n'est qu'un garde-fou.
    local riseID = TID("Rise", ply)
    local deadline = CurTime() + (cfg.rise_max_duration or 2.5)
    local launched = CurTime()

    timer.Create(riseID, 0.05, 0, function()
        if not IsValid(ply) or not ply:Alive() then
            timer.Remove(riseID)
            if IsValid(ply) then Cleanup(ply) end
            return
        end

        -- petite garde : au premier tick la vitesse n'est pas encore appliquee
        if CurTime() - launched < 0.15 then return end

        if ply:GetVelocity().z <= 0 or CurTime() >= deadline then
            timer.Remove(riseID)
            StartHover(ply, cfg)
        end
    end)
end

hook.Add("PlayerDeath", "BogossImpact_Death", function(ply)
    if IsValid(ply) and ply.Ark_BogossImpact_Active then Cleanup(ply) end
end)

hook.Add("PlayerDisconnected", "BogossImpact_Disconnect", function(ply)
    if IsValid(ply) and ply.Ark_BogossImpact_Active then Cleanup(ply) end
end)

hook.Add("PlayerSpawn", "BogossImpact_Spawn", function(ply)
    if IsValid(ply) and ply.Ark_BogossImpact_Active then Cleanup(ply) end
end)


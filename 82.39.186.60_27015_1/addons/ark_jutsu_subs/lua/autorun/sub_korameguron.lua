-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_korameguron.lua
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

local JID = "sub_korameguron"
local MDL_SHARK = "models/fire_model/arkaia/carmel/carmel_shark.mdl"

local SHARK_LOCAL_Z = -35
local RIDER_UP = 50

local SND_MUDRA = "ark_sound/ark_fast_mudras.wav"

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local function resolveSharkSequence(ent, moving)
    if not IsValid(ent) then return -1 end

    local candidates
    if moving then
        candidates = { "carmel_shark_swim", "swim", "carmel_shark_idle", "idle", "carmel_shark_attack" }
    else
        candidates = { "carmel_shark_idle", "idle", "carmel_shark_swim", "swim" }
    end

    for _, name in ipairs(candidates) do
        local seq = ent:LookupSequence(name)
        if seq and seq >= 0 then return seq end
    end

    return -1
end

-- ─────────────────────────────────────────────────────────────
-- SetupMove — SHARED (avance auto dans la direction de la vue)
-- ─────────────────────────────────────────────────────────────
-- On laisse l'ENGINE piloter le deplacement (MOVETYPE_WALK) : il gere le sol, les
-- pentes, les marches et le step-up tout seul -> mouvement fluide, et surtout le joueur
-- reste TOUJOURS pose sur le monde (impossible de finir sous la map comme avant avec le
-- MOVETYPE_FLY + SetPos par frame). On force juste une avance continue vers l'avant.
hook.Add("SetupMove", "Ark_Korameguron_SetupMove", function(ply, mv, cmd)
    if not ply:GetNWBool("Ark_Korameguron_Active", false) then return end

    local speed = ply:GetNWFloat("Ark_Korameguron_Speed", 720)

    -- Avance auto : wishmove vers l'avant a vitesse fixe, pas de strafe. WalkMove aplatit
    -- deja le vecteur avant sur l'horizontale, donc regarder en haut/bas ne fait pas
    -- decoller. On steer uniquement avec la souris (yaw de la vue).
    mv:SetForwardSpeed(speed)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetMaxSpeed(speed)
    mv:SetMaxClientSpeed(speed)
end)

-- ─────────────────────────────────────────────────────────────
-- CLIENT
-- ─────────────────────────────────────────────────────────────
if CLIENT then

    hook.Add("CalcView", "Ark_Korameguron_Camera", function(ply, pos, angles, fov)
        if ply ~= LocalPlayer() then return end
        if not ply:GetNWBool("Ark_Korameguron_Active", false) then return end

        -- Caméra au centre du requin
        local view = {}
        view.origin = pos - angles:Forward() * 260 + Vector(0, 0, 70)
        view.angles = angles
        view.fov = (ARK_CamFov and ARK_CamFov(fov) or fov)

        local tr = util.TraceLine({
            start = pos + Vector(0, 0, 40),
            endpos = view.origin,
            filter = ply,
        })
        if tr.Hit then view.origin = tr.HitPos + tr.HitNormal * 8 end

        return view
    end)


    return
end

-- ─────────────────────────────────────────────────────────────
-- SERVER
-- ─────────────────────────────────────────────────────────────
if not SERVER then return end

AddCSLuaFile()

util.PrecacheModel(MDL_SHARK)
util.PrecacheSound(SND_MUDRA)


-- Un joueur est prisonnier tant que Ark_Kora_Captor est pose : capturePrisoner l'arme,
-- releasePrisoner est le SEUL a le retirer.

-- Sources du verrou d'actions (compteur de references ARK_BlockActions de ark_core).
-- Deux roles distincts = deux sources distinctes : la fin de la chevauchee ne doit pas
-- liberer un prisonnier, et la sortie de gueule ne doit pas rendre ses coups a un
-- chevaucheur. Deux chevaucheurs peuvent se capturer l'un l'autre : chacun porte alors
-- les deux sources, et chacune n'est levee que par son proprietaire.
local SRC_RIDE    = "sub_korameguron_ride"
local SRC_CAPTURE = "sub_korameguron_capture"

-- Tag de l'exclusivite (ARK_DEGATS_EXCLUSIFS) posee sur le prisonnier.
local TAG_EXCLU = "korameguron"

-- Allie : memes aides que le tir ami de sv_damage.lua (escouade de qui decide,
-- lien de telepathie, interaction interdite). Copie de sv_miroir.lua.
local function Allie(auteur, cible)
    if not IsValid(auteur) or not IsValid(cible) or auteur == cible then return false end
    if ARK_InteractionInterdite and ARK_InteractionInterdite(auteur, cible) then return true end
    if not auteur:IsPlayer() or not cible:IsPlayer() then return false end
    if ARK_TelepathieProtege and ARK_TelepathieProtege(auteur, cible) then return true end
    local find = ARK_FindPlayerSquad
    local sq = find and find(ARK_AttaquantReel and ARK_AttaquantReel(auteur) or auteur)
    return sq ~= nil and sq == find(cible)
end

-- Libere une victime capturee : detache, restaure son etat, la repose au sol proprement.
local function releasePrisoner(ent)
    if not IsValid(ent) then return end

    local captor = ent.Ark_Kora_Captor
    ent.Ark_Kora_Captor = nil
    if IsValid(captor) and captor.Ark_Korameguron_Prisoners then
        captor.Ark_Korameguron_Prisoners[ent] = nil
    end

    local wpos = ent:GetPos()
    -- Encore dans la gueule a l'instant du lacher (et pas deja ailleurs : respawn, mort).
    local tenu = IsValid(captor) and ent:GetParent() == captor
    ent:SetParent(nil)

    ent:SetMoveType(ent.Ark_Kora_OldMoveType or MOVETYPE_WALK)
    ent:SetCollisionGroup(ent.Ark_Kora_OldCollision or COLLISION_GROUP_PLAYER)
    ent:SetNotSolid(false)
    ent:SetSolid(SOLID_BBOX)
    ent.Ark_Kora_OldMoveType = nil
    ent.Ark_Kora_OldCollision = nil

    -- Nos propres CC, et eux seuls (19/12) : ARK_CC.Clear retirait aussi le silence et la racine qu'une autre technique
    -- avait poses. Le retrait est synchrone et remet Ark_TaijutsuLocked a false quand plus rien ne le tient.
    if ARK_CC and ARK_CC.Remove then
        ARK_CC.Remove(ent, "silence", "sub_korameguron")
        ARK_CC.Remove(ent, "root", "sub_korameguron")
        -- 19/12 : un prisonnier sous Eveil de la Terre renvoie la capture a son cavalier (30 s) ; elle tombe avec elle.
        if IsValid(captor) then
            ARK_CC.Remove(captor, "silence", "sub_korameguron_repost_eveil")
            ARK_CC.Remove(captor, "root", "sub_korameguron_repost_eveil")
        end
    end
    -- Le gel de combat ne tombe que si aucun autre controle ne le tient (etourdissement d'un tiers...).
    if not ((ARK_CC and ARK_CC.Gele and ARK_CC.Gele(ent)) or ent.Ark_Stunned) then ent.Ark_CombatFrozen = false end
    -- Il redevient atteignable par tout le monde. Tag oblige : on ne libere pas un
    -- joueur qu'une autre technique tiendrait.
    if ARK_DEGATS_EXCLUSIFS then ARK_DEGATS_EXCLUSIFS.Lever(ent, TAG_EXCLU) end

    -- Debloque : rejutsu, deplacement, melee de nouveau autorises. On ne retire QUE notre
    -- source de capture : si le joueur libere est tenu par autre chose au meme instant
    -- (sa propre chevauchee, une prison de lave, une prise kenjutsu, un KO...), le
    -- compteur de references garde le NWBool a true et il reste bloque comme voulu.
    ARK_BlockActions.Remove(ent, SRC_CAPTURE)

    -- Repose au sol sous la position actuelle (anti-chute sous la map / anti-stuck).
    if ent:IsPlayer() and ent:Alive() then
        -- Tenu sans collision a 70 u devant le cavalier, le prisonnier peut etre dans un
        -- mur ou derriere au moment du lacher : on le ramene du cote du requin.
        if tenu then
            local retour = util.TraceHull({
                start  = captor:GetPos(),
                endpos = wpos,
                filter = { ent, captor },
                mins   = ent:OBBMins(),
                maxs   = ent:OBBMaxs(),
                mask   = MASK_PLAYERSOLID,
            })
            if not retour.StartSolid then wpos = retour.HitPos end
        end
        local down = util.TraceLine({
            start  = wpos + Vector(0, 0, 16),
            endpos = wpos - Vector(0, 0, 400),
            filter = ent,
            mask   = MASK_PLAYERSOLID,
        })
        local dest = down.Hit and (down.HitPos + Vector(0, 0, 4)) or wpos
        local hull = util.TraceHull({
            start  = dest + Vector(0, 0, 8),
            endpos = dest,
            filter = ent,
            mins   = ent:OBBMins(),
            maxs   = ent:OBBMaxs(),
            mask   = MASK_PLAYERSOLID,
        })
        if not hull.StartSolid then ent:SetPos(dest) end
        ent:SetLocalVelocity(vector_origin)
    end
end

-- Capture une victime : gele total facon prison de lave (ni deplacement, ni jutsu, ni
-- melee) + accrochage dans la gueule du requin (parent au caster).
local function capturePrisoner(ply, ent)
    if not IsValid(ply) or not IsValid(ent) or not ent:IsPlayer() then return end
    if ent.Ark_Kora_Captor then return end  -- deja pris
    -- 19/12 : la gueule ne prend que ce qu'un controle commun peut tenir. Ni un joueur invisible, ni un joueur tenu par
    -- les Poings du Hakke, ni celui dont la racine est refusee (mode staff, immunite, equipement, technique qui le tient
    -- seule, refus des autres systemes) : le passage du requin l'a frappe, il n'est pas emporte.
    if ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(ent) then return end
    if ARK_HakkeTient and ARK_HakkeTient(ent) then return end
    if ARK_CC and ARK_CC.Add and not ARK_CC.Add(ent, "root", "sub_korameguron", 30, ply) then return end

    ent.Ark_Kora_Captor = ply
    ply.Ark_Korameguron_Prisoners[ent] = true

    ent.Ark_Kora_OldMoveType  = (ent:IsPlayer() and ent:GetMoveType() == MOVETYPE_NONE) and MOVETYPE_WALK or ent:GetMoveType()
    ent.Ark_Kora_OldCollision = ent:GetCollisionGroup()

    ent:SetLocalVelocity(vector_origin)
    ent:SetMoveType(MOVETYPE_NONE)               -- gele : plus aucun mouvement propre
    ent:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    ent:SetNotSolid(true)                        -- traverse le monde -> ne clip pas sous la map

    ent:SetParent(ply)
    ent:SetLocalPos(Vector(70, 0, 20))           -- devant + au-dessus des pieds (jamais sous le sol)
    ent:SetLocalAngles(Angle(0, 0, 0))

    -- Blocage total (comme la prison de lave) : le flag coupe jutsu/melee/kunai/kenjutsu,
    -- le CC "silence" coupe le cast, "root" coupe le deplacement si le movetype revient.
    ARK_BlockActions.Add(ent, SRC_CAPTURE)
    ent.Ark_CombatFrozen = true
    if ARK_CC and ARK_CC.Add then
        ARK_CC.Add(ent, "silence", "sub_korameguron", 30, ply)   -- la racine est posee en tete, elle decide la capture
    end

    -- DANS LA GUEULE, ON NE SUBIT QUE LE REQUIN (05/12/2026, decision Toshi ;
    -- le 12/09 Slayn l'avait retire). Degats, controles, poussees,
    -- ralentissements, statuts : tout est refuse hors de la fenetre que la boucle
    -- d'impact ouvre le temps du passage (ARK_DEGATS_EXCLUSIFS, option
    -- controles), meme venant du lanceur par une autre technique. Posee APRES nos
    -- propres CC ci-dessus. Echeance = fin de la chevauchee + 1 s : un oubli ne
    -- rend personne intouchable. Un joueur deja tenu en exclusivite par une autre
    -- technique (Samehada, prison aqueuse) garde la sienne.
    if ARK_DEGATS_EXCLUSIFS then
        local e = ARK_DEGATS_EXCLUSIFS.Etat(ent)
        if e == nil or e.tag == TAG_EXCLU then
            local reste = (ply.Ark_Korameguron_Fin or CurTime()) - CurTime() + 1
            ARK_DEGATS_EXCLUSIFS.Poser(ent, ply, TAG_EXCLU, reste, { controles = true })
        end
    end
end

-- ─────────────────────────────────────────────────────────────
-- Verrou d'actions du CHEVAUCHEUR
-- ─────────────────────────────────────────────────────────────
-- Le NWBool "Ark_BlockActions" est partage par des dizaines de techniques et n'avait aucun
-- proprietaire : la fin de n'importe laquelle d'entre elles rendait ses coups a un joueur
-- encore tenu par une autre. Tout ce fichier contenait donc une machinerie de devinette
-- (instantane du verrou au montage, liste de marqueurs "un tiers me tient", re-pose du
-- verrou chaque frame, controle differe avec delai d'attente) qui rate forcement un
-- detenteur des qu'une technique nouvelle apparait.
--
-- Cette machinerie est SUPPRIMEE : ark_core compte desormais les references
-- (ARK_BlockActions.Add / .Remove). Le NWBool passe a true a la premiere source et ne
-- retombe a false qu'a la derniere. Consequences directes ici :
--   - plus besoin de deviner qui tenait le verrou avant nous ;
--   - plus besoin de le re-poser en boucle contre les timers des autres ;
--   - la fin de la chevauchee ne libere que SA source : un chevaucheur qui est en meme
--     temps prisonnier d'un autre requin (ou KO, ou en prison de lave) reste bloque.

-- Pose le verrou du chevaucheur.
local function applyCasterLock(ply)
    if not IsValid(ply) then return end
    ARK_BlockActions.Add(ply, SRC_RIDE)
end

-- Retire le verrou d'actions pose sur le CHEVAUCHEUR (fin de chevauchee). Remove sur une
-- source absente est un no-op silencieux : appelable sur tous les chemins de sortie sans
-- garde prealable.
local function clearCasterLock(ply)
    if not IsValid(ply) then return end
    ARK_BlockActions.Remove(ply, SRC_RIDE)
end

local function stopKorameguron(ply)
    if not IsValid(ply) then return end

    -- Deverrouillage AVANT le garde sur Ark_Korameguron_Active : si un chemin exotique a
    -- deja remis Active a false, le joueur ne doit surtout pas rester bloque a vie.
    clearCasterLock(ply)

    if not ply.Ark_Korameguron_Active then return end

    local sid = ply:SteamID64() or ("e" .. ply:EntIndex())
    local idx = ply:EntIndex()

    ply.Ark_Korameguron_Active = false
    ply:SetNWBool("Ark_Korameguron_Active", false)

    timer.Remove("Korameguron_End_" .. idx)
    timer.Remove("Korameguron_Impact_" .. idx)
    hook.Remove("Think", "Korameguron_Follow_" .. sid)

    -- 19/12 : plus de StopParticles() ici : le requin est un prop_dynamic a part et rien n'est pose sur le joueur ;
    -- l'arret general effacait les auras des autres techniques.

    -- Libérer les prisonniers (detache + restaure leur etat + repose au sol)
    if ply.Ark_Korameguron_Prisoners then
        for ent, _ in pairs(ply.Ark_Korameguron_Prisoners) do
            releasePrisoner(ent)
        end
    end
    ply.Ark_Korameguron_Prisoners = nil

    -- Restaurer le modèle du joueur
    if ply.Ark_Korameguron_OldModel then
        ply:SetModel(ply.Ark_Korameguron_OldModel)
    end
    ply.Ark_Korameguron_OldModel = nil

    if ply.Ark_Korameguron_OldModelScale then
        ply:SetModelScale(ply.Ark_Korameguron_OldModelScale, 0)
    end
    ply.Ark_Korameguron_OldModelScale = nil

    if ply.Ark_Korameguron_OldCollision then
        ply:SetCollisionGroup(ply.Ark_Korameguron_OldCollision)
        ply:SetNotSolid(false)
        ply:SetSolid(SOLID_BBOX)
    end
    ply.Ark_Korameguron_OldCollision = nil

    if ply.Ark_Korameguron_OldMoveType then
        ply:SetMoveType(ply.Ark_Korameguron_OldMoveType)
    else
        ply:SetMoveType(MOVETYPE_WALK)
    end
    ply.Ark_Korameguron_OldMoveType = nil

    if ply.Ark_Korameguron_OldGravity ~= nil then
        ply:SetGravity(ply.Ark_Korameguron_OldGravity)
    else
        ply:SetGravity(1)
    end
    ply.Ark_Korameguron_OldGravity = nil
    -- report-bug #6 (Kanban absent), 22/12 : la chevauchee a tenu la gravite a 1 contre la zone d'eau ; si une zone
    -- suiton le tient encore, son cache de gravite (0,08 deja posee) l'empecherait de la reposer : on l'invalide, son
    -- prochain Think remet l'eau (meme geste que jutsu_hoshigaki_prison, RestoreMovement). La prison, elle, la repose seule.
    if ply._ark_water_walk ~= nil then
        ply._ark_water_grav = nil
        ply._ark_water_jump = nil
    end

    if ply.Ark_Korameguron_OldStepSize then
        ply:SetStepSize(ply.Ark_Korameguron_OldStepSize)
    end
    ply.Ark_Korameguron_OldStepSize = nil

    ply.Ark_Korameguron_HitCD = nil
    ply.Ark_Korameguron_Fin = nil

    -- Rendre le joueur visible
    ply:SetNoDraw(false)

    -- Retirer le requin
    if IsValid(ply.Ark_Korameguron_Shark) then
        ply.Ark_Korameguron_Shark:Remove()
    end
    ply.Ark_Korameguron_Shark = nil

    if ARK_StopDuration then
        ARK_StopDuration(ply, JID)
    end

end

local function startKorameguron(ply, cfg)
    if not IsValid(ply) or not ply:Alive() then return end
    if ply.Ark_Korameguron_Active then return end

    -- Créer le requin
    local shark = ents.Create("prop_dynamic")
    if not IsValid(shark) then return end

    shark:SetModel(MDL_SHARK)
    shark:SetPos(ply:GetPos())
    shark:SetAngles(ply:GetAngles())
    shark:SetMoveType(MOVETYPE_NONE)
    shark:SetSolid(SOLID_NONE)
    shark:SetNotSolid(true)
    shark:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    shark:SetOwner(ply)
    shark:Spawn()
    shark:Activate()

    local scale = (tonumber(cfg.shark_scale) or 1) * 2
    if scale ~= 1 and shark.SetModelScale then
        shark:SetModelScale(scale, 0)
    end

    local seq = resolveSharkSequence(shark, false)
    if seq >= 0 then
        shark:ResetSequence(seq)
        shark:SetCycle(0)
        shark:SetPlaybackRate(1)
    end

    local speed = tonumber(cfg.speed) or 720
    local floatHeight = tonumber(cfg.float_height) or 25
    local duration = tonumber(cfg.duration) or 8
    local impactDamage = tonumber(cfg.impact_damage) or 85
    local impactRadius = tonumber(cfg.impact_radius) or 120
    local passageCD = tonumber(cfg.passage_hit_cooldown) or 0.55

    local sid = ply:SteamID64() or ("e" .. ply:EntIndex())
    local idx = ply:EntIndex()

    ply.Ark_Korameguron_Active = true
    ply.Ark_Korameguron_Shark = shark
    ply.Ark_Korameguron_HitCD = {}
    ply.Ark_Korameguron_Prisoners = {}
    ply.Ark_Korameguron_Fin = CurTime() + duration

    -- Sauvegarder état du joueur
    if ARK_VolApparence_AvantForme then ARK_VolApparence_AvantForme(ply) end   -- deguise : son vrai corps d'abord
    ply.Ark_Korameguron_OldModel = ply:GetModel()
    ply.Ark_Korameguron_OldModelScale = ply:GetModelScale()
    ply.Ark_Korameguron_OldCollision = ply:GetCollisionGroup()
    ply.Ark_Korameguron_OldMoveType = ply:GetMoveType()
    -- report-bug #6 (Kanban absent), 22/12 : gravite d'eau jamais retenue (lancee dans une zone d'eau, la fin de
    -- chevauchee reposait 0,08 hors de toute zone : le joueur flottait). Meme garde que l'oiseau et le corbeau.
    ply.Ark_Korameguron_OldGravity = ARK_GraviteHorsEau and ARK_GraviteHorsEau(ply:GetGravity()) or ply:GetGravity()
    ply.Ark_Korameguron_OldStepSize = ply:GetStepSize()

    ply:SetNWBool("Ark_Korameguron_Active", true)
    ply:SetNWFloat("Ark_Korameguron_Speed", speed)

    -- Le joueur devient invisible mais reste SOLIDE AU MONDE et pilote en MOVETYPE_WALK :
    -- l'engine gere sol/pentes/marches -> deplacement fluide et impossible de finir sous
    -- la map (fini le MOVETYPE_FLY + snap SetPos par frame qui saccadait et glitchait).
    -- COLLISION_GROUP_WEAPON = traverse les autres joueurs mais garde la collision monde.
    -- Gros step size pour grimper les rebords/pentes consequentes.
    ply:SetNoDraw(true)
    ply:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    ply:SetMoveType(MOVETYPE_WALK)
    ply:SetGravity(1)
    ply:SetStepSize(96)

    if ARK_CC then
        ARK_CC.Clear(ply, "stun")
        ARK_CC.Clear(ply, "sleep")
        ARK_CC.Clear(ply, "root")
    end

    -- Le chevaucheur est monte sur le requin : il ne peut plus attaquer pendant la
    -- chevauchee. Ark_BlockActions est le flag central deja lu par tous les points d'entree
    -- d'attaque (melee M1/M2 et M3, kunai, SWEP kenjutsu, capacite d'epee, lancement de
    -- jutsu) et le client retire aussi IN_ATTACK / IN_ATTACK2.
    -- On n'utilise PAS ARK_CC.Add(ply, "suppress") : ARK_CC.Add sort en echec net si le
    -- joueur est CC-immune, or la cle panel anti_cc accorde justement cette immunite au
    -- caster au moment du cast -> le verrou serait un no-op silencieux.
    applyCasterLock(ply)

    ply:SetLocalVelocity(vector_origin)

    -- Requin : on pose sa position/son cap nous-memes chaque frame. Le joueur bouge
    -- maintenant de façon fluide (engine) donc le suivre est lisse, et on garde le
    -- controle total du cap (le prop s'interpole cote client -> pas de saccade).
    shark:SetPos(ply:GetPos() + Vector(0, 0, floatHeight + SHARK_LOCAL_Z))
    shark:SetAngles(Angle(0, ply:EyeAngles().y, 0))

    if ARK_StartDuration then
        ARK_StartDuration(ply, JID, "Korameguron", duration, Color(40, 140, 220))
    end

    timer.Create("Korameguron_Impact_" .. idx, 0.08, 0, function()
        if not IsValid(ply) or not ply.Ark_Korameguron_Active then
            timer.Remove("Korameguron_Impact_" .. idx)
            return
        end

        -- Filet anti-desynchronisation, pas une re-pose de verrou : Refresh reecrit
        -- simplement le NWBool a partir des sources actives. Tant que la chevauchee dure,
        -- notre source est presente -> il ne peut ecrire que true, donc il ne peut jamais
        -- voler le verrou de quelqu'un d'autre. Utile tant qu'il reste du code qui ecrit
        -- encore le booleen en direct au lieu de passer par ARK_BlockActions.
        ARK_BlockActions.Refresh(ply)

        local now = CurTime()
        local center = ply:WorldSpaceCenter()
        for _, ent in ipairs(ents.FindInSphere(center, impactRadius)) do
            -- Joueur ou mannequin d'entrainement : le passage le frappe ; la
            -- capture dans la gueule (accrochage au lanceur) reste aux joueurs.
            if not ARK_EstCibleCombat(ent) or ent == ply or not ent:Alive() then continue end
            -- Ni allie, ni cible derriere un mur ou un plancher (report du 28/11) : la sphere
            -- traversait le decor et le requin emportait des joueurs qu'il ne touchait pas.
            if Allie(ply, ent) then continue end

            local nextAllowed = ply.Ark_Korameguron_HitCD[ent] or 0
            if now < nextAllowed then continue end
            if util.TraceLine({ start = center, endpos = ent:WorldSpaceCenter(), filter = ply,
                mask = MASK_SOLID_BRUSHONLY }).Hit then continue end
            ply.Ark_Korameguron_HitCD[ent] = now + passageCD

            -- Le passage du requin est la fenetre de la technique : pour un
            -- prisonnier deja tenu, c'est le seul moment ou quelque chose l'atteint.
            -- Avant la capture, la fenetre laisse simplement passer le coup.
            local function Passage()
                if CombatDamage and CombatDamage.ApplyJutsu then
                    CombatDamage:ApplyJutsu(ply, ent, impactDamage)
                else
                    ent:TakeDamage(impactDamage, ply, shark)
                end
            end
            if ARK_DEGATS_EXCLUSIFS then
                ARK_DEGATS_EXCLUSIFS.Appliquer(ent, TAG_EXCLU, Passage)
            else
                Passage()
            end

            -- Enfermer l'ennemi dans la gueule : capture = gel total (deplacement + jutsu
            -- + melee) facon prison de lave, accrochage propre au-dessus du sol.
            capturePrisoner(ply, ent)
        end
    end)

    local lastAnimTick = 0
    hook.Add("Think", "Korameguron_Follow_" .. sid, function()
        if not IsValid(ply) or not ply.Ark_Korameguron_Active then
            hook.Remove("Think", "Korameguron_Follow_" .. sid)
            return
        end

        -- report-bug #6 (Kanban absent), 22/12 : « le gars s'envole » (Korameguron + zone d'eau). La zone d'eau suiton et
        -- la prison du requin posent une gravite de 0,08 a qui y entre ; le requin, lui, garde sa vitesse (720 a 1 360 u/s
        -- au panel, SetupMove plus haut) : la moindre pente le decollait et il planait au-dessus du terrain. Le requin reste
        -- au sol : gravite normale tant que dure la chevauchee (le reste de l'eau, degats et siphon, s'applique toujours).
        -- Seule la gravite d'EAU est retiree : celle d'une autre technique (hamecon, fleche...) reste la sienne.
        local g = ply:GetGravity()
        if ARK_GraviteHorsEau and ARK_GraviteHorsEau(g) ~= g then ply:SetGravity(1) end

        -- Plus de re-pose du verrou ici : le compteur de references le tient jusqu'au
        -- Remove de fin de chevauchee, meme si le requin disparait entre-temps.
        if not IsValid(shark) then return end

        local dt = FrameTime()

        -- Le requin tourne doucement vers la direction de deplacement (sinon vers la vue).
        -- On ne touche PAS aux angles du joueur (eviter tout fight avec l'anim joueur) :
        -- le requin suit sa position + un cap lisse qu'on pilote nous-memes.
        local vel = ply:GetVelocity()
        local vel2D = Vector(vel.x, vel.y, 0)
        if vel2D:LengthSqr() > 100 then
            ply._KoraTargetYaw = vel2D:Angle().y
        end
        local targetYaw = ply._KoraTargetYaw or ply:EyeAngles().y
        local curYaw = shark:GetAngles().y
        local newYaw = LerpAngle(math.Clamp(dt * 10, 0, 1), Angle(0, curYaw, 0), Angle(0, targetYaw, 0)).y

        shark:SetPos(ply:GetPos() + Vector(0, 0, floatHeight + SHARK_LOCAL_Z))
        shark:SetAngles(Angle(0, newYaw, 0))

        shark:FrameAdvance(dt)

        local now = CurTime()
        if now - lastAnimTick >= 0.05 then
            lastAnimTick = now
            local moving = vel:Length2D() > 30
            local seq = resolveSharkSequence(shark, moving)
            if seq >= 0 and shark:GetSequence() ~= seq then
                shark:ResetSequence(seq)
                shark:SetCycle(0)
                shark:SetPlaybackRate(moving and 1.2 or 1)
            end
        end
    end)

    timer.Create("Korameguron_End_" .. idx, duration, 1, function()
        if IsValid(ply) and ply.Ark_Korameguron_Active then
            stopKorameguron(ply)
        end
    end)
end

ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if ply.Ark_Korameguron_Active then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JID) or 0
    if lvl < 1 then return end

    local cfg = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig and ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
    if not cfg then return end

    if ARK_IsOnCooldown(ply, JID) then return end
    if not ARK_TryConsumeChakra(ply, tonumber(cfg.chakra_cost) or 70) then return end

    ARK_SetJutsuCooldown(ply, JID, tonumber(cfg.cooldown) or 45)

    local mudraDur = 0.8
    if ARK_ANIM and ARK_ANIM.Play then
        mudraDur = ARK_ANIM:Play(ply, "ark_jutsus_mudras") or mudraDur
    end
    ply.Ark_AnimLocked = CurTime() + mudraDur
    ply:EmitSound(SND_MUDRA, 75, 100)

    timer.Simple(mudraDur, function()
        if not IsValid(ply) or not ply:Alive() then return end
        if ply.Ark_Korameguron_Active then return end
        if ARK_MudrasCoupees and ARK_MudrasCoupees(ply) then return end
        startKorameguron(ply, cfg)
    end)
end

hook.Add("PlayerDeath", "Korameguron_Death_" .. JID, function(ply)
    if not IsValid(ply) then return end
    if ply.Ark_Korameguron_Active then
        stopKorameguron(ply)
    else
        clearCasterLock(ply)
    end
end)

hook.Add("PlayerDisconnected", "Korameguron_DC_" .. JID, function(ply)
    if not IsValid(ply) then return end
    if ply.Ark_Korameguron_Active then
        stopKorameguron(ply)
    else
        clearCasterLock(ply)
    end
end)

-- Filet de securite : si un chemin exotique (autre systeme qui coupe la technique, respawn
-- force, cleanup externe) a laisse une source armee, le spawn la retire. Un joueur qui
-- garde Ark_BlockActions actif ne peut plus jamais attaquer.
hook.Add("PlayerSpawn", "Korameguron_SpawnUnlock_" .. JID, function(ply)
    if not IsValid(ply) then return end

    local riding    = ply.Ark_Korameguron_Active
    local lockedSrc = ARK_BlockActions.HasSource(ply, SRC_RIDE) or ARK_BlockActions.HasSource(ply, SRC_CAPTURE)
    if not riding and not lockedSrc and not ply.Ark_Kora_Captor then return end

    -- Le respawn sort forcement de la gueule du requin : on detache proprement (parentage,
    -- movetype, collisions) avant de toucher au verrou.
    if ply.Ark_Kora_Captor then releasePrisoner(ply) end

    if riding then
        stopKorameguron(ply)
    else
        clearCasterLock(ply)
    end

    -- Purge TOTALE (et pas seulement de nos deux sources) : un respawn efface tout etat de
    -- prise, donc aucune source residuelle laissee par une technique tierce ne doit
    -- survivre. C'est le filet ultime contre le bug inverse -- un joueur bloque a vie.
    ARK_BlockActions.Clear(ply)
end)

-- Changement de personnage : la chevauchee et la capture ne survivent pas au swap, sinon
-- le nouveau perso herite d'un verrou d'actions qui ne se levera jamais.
hook.Add("ARK_OnCharacterSelected", "Korameguron_CharSwap_" .. JID, function(ply)
    if not IsValid(ply) then return end

    if ply.Ark_Kora_Captor then releasePrisoner(ply) end

    if ply.Ark_Korameguron_Active then
        stopKorameguron(ply)
    else
        clearCasterLock(ply)
    end

    -- Meme purge totale qu'au respawn : le nouveau perso ne doit heriter d'aucune source.
    -- (ark_core purge deja sur ce hook, on reste redondant volontairement.)
    ARK_BlockActions.Clear(ply)
end)

-- Si un PRISONNIER meurt ou se deco pendant qu'il est dans la gueule : le detacher
-- proprement (sinon son ragdoll/respawn reste parente au caster = glitch).
hook.Add("PlayerDeath", "Korameguron_PrisonerDeath_" .. JID, function(victim)
    if IsValid(victim) and victim.Ark_Kora_Captor then
        releasePrisoner(victim)
    end
end)

hook.Add("PlayerDisconnected", "Korameguron_PrisonerDC_" .. JID, function(victim)
    if IsValid(victim) and victim.Ark_Kora_Captor then
        releasePrisoner(victim)
    end
end)

print("[ARK SUBJUTSU] sub_korameguron loaded")


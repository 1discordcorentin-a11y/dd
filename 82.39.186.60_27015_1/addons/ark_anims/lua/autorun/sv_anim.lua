-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/sv_anim.lua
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
    ARK_ANIM = ARK_ANIM or {}
    util.AddNetworkString("ARK_PlayAnimation")
    util.AddNetworkString("ARK_StopAnimation")

    -- ── LES ANIMATIONS QUI COUPENT LE MODE COMBAT ───────────────────────────
    --
    --  Liste FERMEE, et elle doit le rester. Une posture d'incantation jouee en
    --  garde haute ne ressemble a rien : on efface le mode le temps du geste,
    --  puis on le rend. Toute autre animation le garde.
    --
    --  Ne jamais y remettre un critere de duree : c'est ce qui a casse le combat
    --  le 22/08 (frapper ou dasher rangeait le mode combat et l'epee avec).
    --  Une animation de COMBAT n'a rien a faire ici.
    --
    --  ELLE EST VIDE, ET C'EST VOULU. Elle a d'abord contenu les postures
    --  d'incantation (ark_jutsus_mudras et ses variantes), au motif que des
    --  mudras joues en garde haute sont laids. Mais lancer un jutsu, c'est jouer
    --  ces mudras : le mode combat tombait donc a chaque incantation, en plein
    --  echange. Le defaut cosmetique coute infiniment moins cher que perdre son
    --  mode combat au milieu d'un combat — signale en jeu le 22/08, juste apres
    --  la correction du meme symptome sur la melee et le kenjutsu.
    --
    --  Le mecanisme reste en place pour une VRAIE cinematique. Mais une
    --  cinematique n'a pas besoin de passer par ici : l'eveil du Mangekyou pose
    --  son propre ARK_TransformLockCombat dans sub_sharingan.lua, avec son
    --  minuteur de fin. C'est la bonne facon de faire — explicite, sur un seul
    --  site, sans embarquer toutes les animations du jeu au passage.
    ARK_ANIM_COUPE_COMBAT = {}

    -- Killswitch de session. Pas de FCVAR_ARCHIVE (voir la note plus bas).
    local cvAnimCoupeCombat = CreateConVar("ark_anim_coupe_combat", "1", FCVAR_NONE,
        "1 = les postures d'incantation effacent le mode combat le temps du geste")

    -- Fondus de geste tunables live (lus cote client, repliques).
    CreateConVar("ark_anim_blend_time", "0.22", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
        "Duree du fondu d'entree/sortie des gestes d'anim (s)", 0.02, 0.6)
    CreateConVar("ark_anim_chain_blend", "0.10", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
        "Duree du cross-fade entre deux gestes enchaines / combo (s)", 0.02, 0.4)

    -- ST1 : renvoyer une activite VALIDE (au lieu de ACT_INVALID/-1) sur les
    -- etats de locomotion permet au moteur de cross-fader idle<->walk<->run
    -- (au lieu de hard-cut la sequence brute). Actif par defaut ; mettre a 0
    -- pour revenir au comportement precedent si un etat blend mal.
    --
    -- PAS DE FCVAR_ARCHIVE — troisieme fois que ce piege coute cher. Une valeur
    -- archivee ecrase le defaut du code : `ark_loco_engine_blend` etait a 0
    -- dans cfg/server.vdf (mis a l'epoque ou le defaut valait 0, ou pendant un
    -- test), le defaut est passe a 1 ensuite, et le serveur rechargeait son 0 a
    -- chaque demarrage. Le cross-fade des transitions de locomotion etait donc
    -- ETEINT en silence, pendant que le code annoncait « actif par defaut » —
    -- exactement ce qui etait arrive a ark_anim_seqcache (472c091a).
    --
    -- Un reglage de RENDU doit se decider dans le code, pas dans un fichier
    -- d'archive que personne ne relit. Les deux restent modifiables en console
    -- pour la session en cours, et se relevent au redemarrage suivant.
    CreateConVar("ark_loco_engine_blend", "1", FCVAR_REPLICATED,
        "1 = blend moteur des transitions de locomotion (idle/walk/run)", 0, 1)
    CreateConVar("ark_attack_engine_blend", "1", FCVAR_REPLICATED,
        "1 = blend moteur entre anims d'attaque (combo melee/kenjutsu)", 0, 1)

    -- Etat annonce au demarrage : un fondu eteint ne doit plus etre invisible.
    hook.Add("InitPostEntity", "ARK_AnimBlend_Announce", function()
        timer.Simple(10, function()
            local l = GetConVar("ark_loco_engine_blend")
            local a = GetConVar("ark_attack_engine_blend")
            print(string.format("[ARK ANIM] fondus moteur : locomotion %s | attaques %s",
                (l and l:GetBool()) and "ACTIF" or "ETEINT",
                (a and a:GetBool()) and "ACTIF" or "ETEINT"))
        end)
    end)

    local ARK_PAIN_ANIM_KEY = "ark_ko_loop"

    -- ── LA TECHNIQUE PART PENDANT LES MUDRAS (21/11/2026) ───────────────────
    --
    --  Les mudras durent 1,1 s et ~150 techniques lancent leur effet dans
    --  `timer.Simple(<duree rendue par Play>, ...)` : l'effet arrivait 1,1 s
    --  apres l'appui, et l'enchainement ne se sentait pas. Ici, Play rend une
    --  PART de la duree (la moitie par defaut) : l'effet part pendant les
    --  mudras, l'animation, elle, va au bout (le client recoit la duree
    --  entiere). Un seul reglage pour toutes les techniques qui lisent la duree.
    --
    --  Meme fenetre : dash, double saut et saut chakra restent permis pendant
    --  les mudras (`ARK_MudrasMobiles`, lu par sv_dash, sv_jump_server et
    --  sv_saut_chakra). Une echeance, pas un booleen : oubliee, elle s'eteint.
    --
    --  Pas de FCVAR_ARCHIVE (voir plus bas) : modifiables en console pour la
    --  session, ark_mudras_depart 1 + ark_mudras_mobiles 0 = comportement d'avant.
    local cvMudrasDepart = CreateConVar("ark_mudras_depart", "0.5", FCVAR_NONE,
        "Part des mudras apres laquelle la technique part (1 = a la fin, comme avant)", 0.2, 1)
    local cvMudrasMobiles = CreateConVar("ark_mudras_mobiles", "1", FCVAR_NONE,
        "1 = dash, double saut et saut chakra permis pendant les mudras", 0, 1)
    local MUDRAS_DEPART = { ark_jutsus_mudras = true, ark_yoton_mudras = true }

    function ARK_MudrasMobiles(ply)
        return cvMudrasMobiles:GetBool()
            and (ply.Ark_MudrasMobilesJusqua or 0) > CurTime()
            and ply:GetNWBool("IsMudrasActive", false)
    end

    function ARK_ANIM:Play(ply, animName, bLoop, playbackRate, startCycle)
        if not IsValid(ply) or not ply:IsPlayer() then return end

        if ply:GetNWBool("Ark_KO", false) and animName ~= ARK_PAIN_ANIM_KEY then
            return
        end

        if ply.Ark_AnimLocked and ply.Ark_AnimLocked > CurTime() and animName == "ark_combatant" then
            return
        end

        -- SIGNES (06/12/2026) : les mudras qu'une technique joue a son depart deviennent ses signes, plus lents, et la duree
        -- rendue est celle des signes entiers (ark_natures_v2/lua/ark_mudras/sv_signes_partout.lua). nil : comme avant.
        if MUDRAS_DEPART[animName] and not bLoop and playbackRate == nil and ARK_SIGNES_MUDRAS then
            local d = ARK_SIGNES_MUDRAS(ply, animName)
            if d then
                if ARK_SignesSurveiller then ARK_SignesSurveiller(ply, d) end   -- un controle subi les coupe (sh_ark_cc.lua)
                return d
            end
        end

        local seq = self:ResolveSequence(ply, animName)
        if not seq then return end

        local vitesseDonnee = playbackRate ~= nil
        playbackRate = tonumber(playbackRate) or 1
        if playbackRate <= 0 or playbackRate ~= playbackRate then playbackRate = 1 end

        if animName == "ark_jutsus_mudras" and ply.GetNWFloat then
            local mudSp = ply:GetNWFloat("Ark_JutsuMudraSpeedMult", 1) or 1
            if mudSp > 1 and mudSp == mudSp then
                playbackRate = playbackRate * mudSp
            end
        end

        -- 14/12 (collier d'incantation) : mudras d'une technique jouees sans vitesse donnee (pas des signes : ceux-la ont deja leur
        -- vitesse) : collier, malus de mutilation et signes ralentis = ARK_GetCastTime (ark_core/speed). La duree rendue au
        -- handler, donc son depart, suit.
        if MUDRAS_DEPART[animName] and not bLoop and not vitesseDonnee and ARK_GetCastTime then
            local c = tonumber(ARK_GetCastTime(ply, 1))
            if c and c > 0 and c == c and c ~= 1 then playbackRate = playbackRate / c end
        end

        startCycle = tonumber(startCycle) or 0
        if startCycle ~= startCycle or startCycle < 0 then startCycle = 0 end
        startCycle = math.Clamp(startCycle, 0, 0.999)

        -- Resolution robuste : si le nom exact n'est pas sur le model, essaie variantes/equivalences
        -- 18/12 : LookupBest essaie deja le nom exact en premier ; un nom absent n'est plus cherche deux fois.
        local seqid
        if self.LookupBest then
            local rid, resolved = self:LookupBest(ply, seq)
            seqid = rid
            if rid and rid >= 0 then seq = resolved end
        else
            seqid = ply:LookupSequence(seq)
        end
        local dur = 1

        if not seqid or seqid < 0 then

            ARK_ANIM._WarnedMissing = ARK_ANIM._WarnedMissing or {}
            if not ARK_ANIM._WarnedMissing[seq] then
                ARK_ANIM._WarnedMissing[seq] = true
                print("[ARK ANIM] Sequence not found on server: " .. seq .. " — broadcasting for client retry (warned once)")
            end
        else
            dur = ply:SequenceDuration(seqid)
            if not dur or dur <= 0 then
                dur = 1
            end
        end

        dur = dur * (1 - startCycle) / playbackRate

        -- Numero du geste en cours : ARK_ANIM:StopSi n'arrete que LE sien.
        ply.Ark_GesteNo = (ply.Ark_GesteNo or 0) + 1

        net.Start("ARK_PlayAnimation")
            net.WriteEntity(ply)
            net.WriteString(seq)
            net.WriteBool(bLoop or false)
            net.WriteFloat(playbackRate)
            net.WriteFloat(startCycle)
            net.WriteFloat(dur)             -- QW4 : duree restante -> fondu adaptatif client
        net.SendPVS(ply:GetPos())

        -- NW vars sync UNIQUEMENT pour les anims looping. Pour les
        -- one-shots (jutsu cast, gestures courts), l'anim finit avant
        -- qu'un nouveau joueur entre dans le PVS, donc le NW de sync
        -- est inutile. Gain : ~95/s en war (3 NW vars x 32/s chacune).
        if bLoop then
            ply:SetNWString("Ark_GestureAnimCurrent", seq)
            ply:SetNWBool("Ark_GestureAnimLoop", true)
            ply:SetNWFloat("Ark_GestureAnimPBRate", playbackRate)
            -- QW6 : timestamp de depart -> a la re-entree PVS, le client
            -- recalcule la phase du loop (au lieu de repartir a cycle 0).
            ply:SetNWFloat("Ark_GestureAnimStart", CurTime())
        else
            -- Si on avait une anim looping en cours, on la clear
            if ply:GetNWString("Ark_GestureAnimCurrent", "") ~= "" then
                ply:SetNWString("Ark_GestureAnimCurrent", "")
            end
        end

        -- ── LE MODE COMBAT S'EFFACE PENDANT L'ANIMATION ────────────────────
        --
        --  UNE ANIMATION JOUEE EN MODE COMBAT NE RESSEMBLE A RIEN. Le mode
        --  combat impose sa propre posture (garde haute, arme tenue) : elle se
        --  melange a la sequence jouee, et on obtient un personnage qui fait
        --  ses mudras en position de garde, bras a moitie leves.
        --
        --  On coupe donc le mode le temps de la sequence, et on le REND a la
        --  fin. Par `ARK_TransformLockCombat` / `Unlock` — le couple qui sert
        --  deja aux metamorphoses et aux menottes : il est IDEMPOTENT et il
        --  memorise l'etat d'avant, donc deux etats bloquants qui se chevauchent
        --  (une anim pendant une transformation) ne se volent pas la restitution.
        --
        --  SEULEMENT LES ONE-SHOTS. Une boucle n'a pas de fin connue : lui
        --  appliquer ce traitement, ce serait couper le mode combat pour une
        --  duree indeterminee, et un joueur en course chakra ne pourrait plus
        --  frapper. Les boucles gardent donc le mode.
        --
        --  ET SEULEMENT SUR UNE LISTE EXPLICITE — corrige le 22/08.
        --
        --  Le filtre d'origine etait « one-shot de plus de 0,35 s ». Il visait
        --  juste, mais il attrapait aussi les animations de COMBAT, qui durent
        --  toutes plus que ca : ark_katana_dash, ark_katana_aerial_combo,
        --  ark_katana_aerial_finish, le dash... Resultat en jeu : frapper,
        --  dasher ou lancer un coup special coupait le mode combat, et la
        --  coupure rangeait l'epee dans la foulee (ARK_DisableKenjutsuOnCombatOff
        --  ecoute ARK_OnCombatModeDisabled). Trace relevee sur le serveur ouvert :
        --      PerformDash -> ARK_ANIM:Play -> ARK_TransformLockCombat
        --                  -> ARK_ApplyCombatModeState(ply, false)
        --
        --  Le probleme reel n'a jamais concerne que les postures d'incantation :
        --  des mudras joues en garde haute, bras a moitie leves. On les nomme
        --  donc au lieu de deviner a la duree. Une animation absente de cette
        --  liste garde le mode combat, ce qui est le comportement d'avant le
        --  22/08 — et le seul sur lequel le combat repose.
        if not bLoop and dur >= 0.35
            and cvAnimCoupeCombat:GetBool()
            and ARK_ANIM_COUPE_COMBAT[animName]
            and ARK_TransformLockCombat and ARK_TransformUnlockCombat
        then
            local cle = "ARK_AnimCombat_" .. ply:EntIndex()

            -- Une anim qui en remplace une autre : on ne verrouille qu'une
            -- fois, et c'est la DERNIERE qui decide de la fin.
            if not ply.Ark_AnimCombatOff then
                ply.Ark_AnimCombatOff = true
                ARK_TransformLockCombat(ply)
            end

            timer.Create(cle, dur + 0.05, 1, function()
                if not IsValid(ply) then return end
                ply.Ark_AnimCombatOff = nil
                ARK_TransformUnlockCombat(ply)
            end)
        end

        -- Mudras : la technique part a une part de l'animation (voir plus haut).
        if MUDRAS_DEPART[animName] and not bLoop then
            local part = cvMudrasDepart:GetFloat()
            if part > 0 and part < 1 then
                dur = math.max(dur * part, 0.15)
            end
            ply.Ark_MudrasMobilesJusqua = CurTime() + dur + 0.05
            if ARK_SignesSurveiller then ARK_SignesSurveiller(ply, dur) end     -- un controle subi les coupe (sh_ark_cc.lua)
        end

        return dur
    end

    function ARK_ANIM:PlayOverride(ply, anim)
        if not IsValid(ply) or not ply:IsPlayer() then return 0.7 end

        if ply:GetNWBool("Ark_KO", false) then
            return 0.7
        end

        local seqName = self.Sequences[anim]
        if not seqName then return 0.7 end

        self:Stop(ply)

        local seqId = ply:LookupSequence(seqName)
        if seqId and seqId >= 0 then
            ply:SetSequence(seqId)
            ply:SetCycle(0)
            ply:SetPlaybackRate(1)
            ply.Ark_GesteNo = (ply.Ark_GesteNo or 0) + 1

            net.Start("ARK_PlayAnimation")
                net.WriteEntity(ply)
                net.WriteString(seqName)
                net.WriteBool(false)
                net.WriteFloat(1)
                net.WriteFloat(0)
                net.WriteFloat(ply:SequenceDuration(seqId) or 1)
            net.SendPVS(ply:GetPos())

            return ply:SequenceDuration(seqId)
        end

        return 0.7
    end

    -- bForce : ignore le garde KO. Un NETTOYAGE (mort, sortie de l'eau, fin de
    -- technique) doit aboutir meme sur un joueur KO, sinon l'anim reste jouee
    -- pour toujours : le garde annulait le Stop mais l'appelant, lui, effacait
    -- son etat local et ne retentait jamais. Le garde reste pour les Stop
    -- "normaux", qui ne doivent pas interrompre l'anim de KO.
    function ARK_ANIM:Stop(ply, bForce)
        if not IsValid(ply) then return end

        -- L'animation s'arrete avant terme : on rend le mode combat tout de
        -- suite, sans attendre la fin qui n'aura pas lieu.
        if ply.Ark_AnimCombatOff then
            timer.Remove("ARK_AnimCombat_" .. ply:EntIndex())
            ply.Ark_AnimCombatOff = nil
            if ARK_TransformUnlockCombat then ARK_TransformUnlockCombat(ply) end
        end

        if not bForce and ply:IsPlayer() and ply:GetNWBool("Ark_KO", false) then
            return
        end

        ply:AnimResetGestureSlot(GESTURE_SLOT_ATTACK_AND_RELOAD)
        ply:AnimResetGestureSlot(GESTURE_SLOT_GRENADE)
        ply:AnimResetGestureSlot(GESTURE_SLOT_JUMP)

        local wasLoop = ply:GetNWString("Ark_GestureAnimCurrent", "") ~= ""
        ply:SetNWString("Ark_GestureAnimCurrent", "")

        -- Boucle -> Broadcast ; one-shot -> SendPVS (comportement historique).
        --
        -- Seule une anim en BOUCLE peut rester collee chez un client : un
        -- one-shot s'auto-tue en fin de sequence cote client (bAutoKill), donc
        -- un client qui rate son Stop ne voit rien d'anormal. Une boucle, elle,
        -- tourne indefiniment — et le Stop partait en SendPVS, donc il ratait
        -- tout client qui avait recu le Play puis s'etait eloigne : symptome
        -- "seul moi vois ce joueur bloque dans l'animation de nage" (le geste de
        -- nage est justement une boucle). Meme raisonnement que
        -- sv_emote_system.lua:39-42.
        --
        -- Restreindre le Broadcast aux boucles evite d'amplifier x40 les Stop
        -- one-shot, qui sont bien plus frequents et declenchables depuis le
        -- client (ARK_ChakraChargeStop -> Chakra_Stop -> Stop).
        net.Start("ARK_StopAnimation")
            net.WriteEntity(ply)
            net.WriteBool(bForce or false)   -- cf. le garde KO cote client
        if wasLoop then
            net.Broadcast()
        else
            net.SendPVS(ply:GetPos())
        end
    end

    -- Arrete le geste `no` (ply.Ark_GesteNo releve juste apres son Play) s'il
    -- est encore le dernier joue. Une autre animation l'a deja remplace : rien,
    -- le client les a fondues l'une dans l'autre (cl_fondu.lua).
    function ARK_ANIM:StopSi(ply, no)
        if not IsValid(ply) or no == nil or ply.Ark_GesteNo ~= no then return false end
        self:Stop(ply)
        return true
    end

    local function AllowAnimationCommand(ply, testing)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        if testing and not ply:IsSuperAdmin() then return false end
        local now = CurTime()
        if (ply.Ark_AnimCommandNext or 0) > now then return false end
        ply.Ark_AnimCommandNext = now + 0.25
        return true
    end

    concommand.Add("ark_playanim", function(ply, cmd, args)
        if not AllowAnimationCommand(ply, true) then return end
        if not args[1] then return end

        local animKey = args[1]
        if not ARK_ANIM or not ARK_ANIM.Sequences[animKey] then return end

        ARK_ANIM:Play(ply, animKey)
    end)

    concommand.Add("ark_stopanim", function(ply)
        if not AllowAnimationCommand(ply, false) then return end
        -- La touche sert a sortir d'une animation restee coincee, pas a effacer
        -- celles que le serveur impose : les mudras qui annoncent un jutsu, la
        -- reaction d'un etourdissement ou d'un controle, une animation de
        -- technique encore verrouillee. Dans ces etats, refus muet.
        if ply.Ark_IsCasting or ply:GetNWBool("IsMudrasActive", false) then return end
        if ply:GetNWBool("IsStunned", false) then return end
        if ply.Ark_AnimLocked and ply.Ark_AnimLocked > CurTime() then return end
        if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "move") then return end
        ARK_ANIM:Stop(ply)
    end)

    local function GetTargetPlayer(ply, maxDist)
        local tr = ply:GetEyeTrace()
        if not tr.Hit or not IsValid(tr.Entity) then return nil end
        if not tr.Entity:IsPlayer() then return nil end
        if maxDist and tr.HitPos:DistToSqr(ply:GetShootPos()) > maxDist * maxDist then
            return nil
        end
        return tr.Entity
    end

    concommand.Add("ark_playanim_target", function(ply, cmd, args)
        if not AllowAnimationCommand(ply, true) then return end
        if not args[1] then return end

        local animKey = args[1]
        if not ARK_ANIM or not ARK_ANIM.Sequences[animKey] then return end

        local target = GetTargetPlayer(ply, 200)
        if not IsValid(target) then return end

        ARK_ANIM:Play(target, animKey)
    end)

    hook.Add("SetupMove", "ARK_SyncSprintState", function(ply, mv, cmd)
        if not IsValid(ply) or not ply:Alive() then return end

        local inSpeed = cmd:KeyDown(IN_SPEED)
        local fwdMove = cmd:GetForwardMove()

        -- onGround RETIRE de la condition : chaque saut togglait la var
        -- (false->true) = 2 flushes x destinataires PVS par bond — les
        -- sprinteurs sautillent en continu, IsSprinting etait la var la plus
        -- flushee du serveur (115k sets / 1.4 MB par session, 0 dedup
        -- possible car vraies transitions). TOUS les lecteurs (branches
        -- sprint de sh_movement_anims) re-verifient OnGround eux-memes :
        -- la semantique visuelle est inchangee.
        local isSprintingForward = inSpeed and fwdMove > 0

        if (ply._ark_sprint_fwd or false) ~= isSprintingForward then
            ply._ark_sprint_fwd = isSprintingForward
            ply:SetNWBool("IsSprinting", isSprintingForward)
        end

        -- IsSprintingBackward et Ark_IsWalkingBackward retires : syncs
        -- NW supprimees (etaient a 5-9/s en war). Calcules maintenant
        -- client-side dans sh_movement_anims.lua via velocity dot facing
        -- + comparaison vs walk_speed pour distinguer walk/sprint.
    end)
end


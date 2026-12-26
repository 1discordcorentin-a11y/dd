-- oink.industries
-- lua source: addons/lbdh_reanimation/lua/lbdh_reanimation/sh_core.lua
-- ============================================================
-- LBDH Réanimation - Partagé
-- État des joueurs (NW2), détection des médecins, animations,
-- déplacement et touches pendant la mise à terre.
-- ============================================================

LBDH_REA = LBDH_REA or {}

local cfg = LBDH_REA.Config
local A = LBDH_REA.Anims
local PLAYER = FindMetaTable("Player")

-- Variables réseau (NW2 : envoyées seulement quand elles changent, à tous)
--   LBDH_Rea_AuSol     bool    le joueur est à terre
--   LBDH_Rea_Fin       float   CurTime() où il succombe (pause pendant la réanimation)
--   LBDH_Rea_Sauveteur entity  médecin en train de le réanimer
--   LBDH_Rea_Debut     float   CurTime() du début de la réanimation en cours
--   LBDH_Rea_Cible     entity  (sur le médecin) joueur qu'il réanime
--   LBDH_Rea_Anim      string  séquence imposée par le serveur ("" = aucune)
--   LBDH_Rea_AnimT     float   CurTime() du début de cette séquence
--   LBDH_Rea_AnimDuree float   durée de cette séquence (0 = boucle)

-- ------------------------------------------------------------
-- État
-- ------------------------------------------------------------

function PLAYER:LBDH_ReaAuSol()
    return self:GetNW2Bool("LBDH_Rea_AuSol", false)
end

function LBDH_REA.EstAuSol(ent)
    return IsValid(ent) and ent:IsPlayer() and ent:GetNW2Bool("LBDH_Rea_AuSol", false)
end

-- Le médecin est-il en pleine réanimation ?
function LBDH_REA.EnTrainDeReanimer(ply)
    return IsValid(ply) and ply:GetNW2String("LBDH_Rea_Anim", "") == A.reanimer
end

-- La touche E appartient à la réanimation : les autres addons qui ouvrent
-- quelque chose sur E maintenu en visant un joueur (menu rapide du Soldbuch)
-- s'abstiennent quand `ply` est à terre ou en train de soigner, ou quand la
-- `cible` visée est à terre. Consulté des deux côtés (dépendance souple).
function LBDH_REA.BloqueUtiliser(ply, cible)
    if not IsValid(ply) then return false end
    if LBDH_REA.EstAuSol(ply) or LBDH_REA.EnTrainDeReanimer(ply) then return true end
    if IsValid(ply:GetNW2Entity("LBDH_Rea_Cible", NULL)) then return true end

    return LBDH_REA.EstAuSol(cible)
end

-- ------------------------------------------------------------
-- Médecins (même logique que le PNJ poste de secours)
-- ------------------------------------------------------------

local MOTS_MEDICAUX = {
    "medic", "médec", "medec", "sanit", "brancard", "infirm",
    "kranken", "doktor", "doctor", "litter bearer",
}

function LBDH_REA.JobDe(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end

    if ply.getJobTable then
        local ok, job = pcall(ply.getJobTable, ply)
        if ok and job then return job end
    end

    if RPExtraTeams then return RPExtraTeams[ply:Team()] end
    return nil
end

function LBDH_REA.EstMedecin(ply)
    local job = LBDH_REA.JobDe(ply)

    -- Pas de DarkRP (bac à sable, essais en solo) : tout le monde peut réanimer.
    if not job then return true end

    local cmd = string.lower(tostring(job.command or ""))

    if cfg.JobsNonMedicaux[cmd] then return false end
    if cfg.JobsMedicaux[cmd] then return true end

    if string.find(string.lower(tostring(job.specialityGroup or "")), "medical", 1, true) then
        return true
    end

    if WW2_SB and WW2_SB.IsMedic and WW2_SB.IsMedic(ply) then return true end

    local nom = string.lower(tostring(job.name or team.GetName(ply:Team()) or ""))
    for _, mot in ipairs(MOTS_MEDICAUX) do
        if string.find(nom, mot, 1, true) then return true end
    end

    return false
end

-- Ce joueur peut-il réanimer quelqu'un en ce moment ? (résultat mis en
-- cache tant que le job ne change pas : appelé chaque image par le HUD)
function LBDH_REA.PeutReanimer(ply)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return false end
    if ply:GetNW2Bool("LBDH_Rea_AuSol", false) then return false end

    local avis = hook.Run("LBDH_Rea_PeutReanimer", ply)
    if avis ~= nil then return avis end

    if not cfg.ReserveAuxMedecins then return true end

    if ply.LBDH_Rea_JobTeam ~= ply:Team() then
        ply.LBDH_Rea_JobTeam = ply:Team()
        ply.LBDH_Rea_Medecin = LBDH_REA.EstMedecin(ply)
    end

    return ply.LBDH_Rea_Medecin == true
end

function LBDH_REA.MemeCamp(a, b)
    if LBDH_ChatFactions and LBDH_ChatFactions.GetFaction then
        local fa, fb = LBDH_ChatFactions.GetFaction(a), LBDH_ChatFactions.GetFaction(b)
        if fa and fb then return fa == fb end
    end

    return a:Team() == b:Team()
end

-- `cible` peut-elle être réanimée par `ply` ? (sans tenir compte de la distance)
function LBDH_REA.PeutEtreReanimePar(cible, ply)
    if not IsValid(cible) or not IsValid(ply) or cible == ply then return false end
    if not cible:IsPlayer() or not cible:Alive() then return false end
    if not cible:GetNW2Bool("LBDH_Rea_AuSol", false) then return false end
    if not cfg.ReanimerEnnemi and not LBDH_REA.MemeCamp(cible, ply) then return false end

    return true
end

-- Joueur à terre visé par `ply`, à portée ; nil sinon.
function LBDH_REA.CibleVisee(ply)
    local tr = ply:GetEyeTrace()
    local ent = tr.Entity

    if not LBDH_REA.PeutEtreReanimePar(ent, ply) then return nil end
    if ply:EyePos():DistToSqr(tr.HitPos) > cfg.Portee * cfg.Portee then return nil end

    return ent
end

-- ------------------------------------------------------------
-- Animations
-- ------------------------------------------------------------

-- LookupSequence parcourt toutes les séquences du modèle (plusieurs
-- centaines avec les inclusions wOS) : on mémorise par modèle.
local sequences = {}

function LBDH_REA.Sequence(ent, nom)
    local modele = ent:GetModel() or ""
    local parModele = sequences[modele]

    if not parModele then
        parModele = {}
        sequences[modele] = parModele
    end

    local id = parModele[nom]

    if id == nil then
        id = ent:LookupSequence(nom) or -1

        -- On ne retient QUE les succès (04/10). Un modèle dont les animations ne
        -- sont pas encore chargées rend -1 ; mémoriser ce -1 le figeait pour tout
        -- le processus, et ce modèle ne jouait plus jamais la pose à terre. Côté
        -- serveur, cela veut dire un blessé que le moteur garde DEBOUT pendant que
        -- les clients le dessinent allongé : les balles tirées sur le corps visible
        -- n'entrent dans aucune boîte de collision. Même piège que la bandoulière
        -- (99753d89) : un échec ne se met jamais en cache.
        if id >= 0 then parModele[nom] = id end

        return id
    end

    return id
end

-- Le contenu (anim_extension_mod14) est-il bien monté pour ce modèle ?
function LBDH_REA.AnimsDisponibles(ent)
    return LBDH_REA.Sequence(ent, A.repos) >= 0
end

local angleYaw = Angle(0, 0, 0)

function LBDH_REA.AnimAuSol(ply)
    local v = ply:GetVelocity()
    if v:Length2DSqr() <= 100 then return A.repos end

    angleYaw.y = ply:EyeAngles().y
    local avant = v:Dot(angleYaw:Forward())

    if avant > 8 then return A.avant end
    if avant < -8 then return A.arriere end

    local droite = v:Dot(angleYaw:Right())

    if droite > 8 then return A.droite end
    if droite < -8 then return A.gauche end

    return A.repos
end

-- Phase du soin à l'instant t (s depuis le début) : phase, temps dans la
-- phase, index, début de la phase. Après la dernière : on reste dessus.
local PHASES = LBDH_REA.SoinsDonnees.phases

function LBDH_REA.PhaseSoin(t)
    local debut = 0

    for i, ph in ipairs(PHASES) do
        if t < debut + ph.duree or i == #PHASES then
            return ph, math.Clamp(t - debut, 0, ph.duree), i, debut
        end

        debut = debut + ph.duree
    end
end

-- Le soin : la séquence de la phase courante (mod15, faite dans Blender),
-- cycle calculé depuis l'heure de début, dans les deux réalités. Modèle
-- sans mod15 : repli sur la séquence MW tenue à genoux.
local function SequenceSoin(ply)
    local t = CurTime() - ply:GetNW2Float("LBDH_Rea_AnimT", 0)
    local ph, tPhase = LBDH_REA.PhaseSoin(t)
    local seq = LBDH_REA.Sequence(ply, ph.sequence)

    if seq >= 0 then
        ply:SetCycle(math.Clamp(tPhase / ph.duree, 0, 1))

        return seq
    end

    seq = LBDH_REA.Sequence(ply, A.reanimer)
    if seq < 0 then return -1 end

    local longueur = ply:SequenceDuration(seq)
    if longueur > 0 then
        ply:SetCycle(math.Clamp(t / longueur, 0, LBDH_REA.CycleSoinTenu))
    end

    return seq
end

-- Second filet, pour l'état à terre lui-même. Le serveur tue le blessé quand le
-- compte à rebours atteint Fin ; personne ne peut donc rester à terre longtemps
-- après cette heure, sauf pendant un soin, qui met le compte en pause. Si un
-- client voit Fin dépassée de plusieurs secondes sans médecin, c'est que la mise
-- à jour « il s'est relevé » ne lui est pas parvenue : on cesse de l'afficher
-- allongé plutôt que de le laisser couché à vie.
local function EncoreAuSol(ply)
    if not ply:GetNW2Bool("LBDH_Rea_AuSol", false) then return false end
    if IsValid(ply:GetNW2Entity("LBDH_Rea_Sauveteur", NULL)) then return true end

    local fin = ply:GetNW2Float("LBDH_Rea_Fin", 0)
    if fin > 0 and CurTime() > fin + 5 then return false end

    return true
end

-- Le premier abonné qui rend une séquence l'emporte, et l'ordre des abonnés
-- n'est pas garanti : « assis par terre » (Sit Anywhere), les poses du clergé
-- ou le prone passaient parfois avant nous, et le blessé restait assis ou
-- debout aux yeux de tous. HOOK_HIGH (bibliothèque de Srlion) nous fait passer
-- avant eux ; on ne rend rien hors de la mise à terre, ils gardent la main.
hook.Add("CalcMainActivity", "LBDH_Rea_Animations", function(ply)
    local anim = ply:GetNW2String("LBDH_Rea_Anim", "")

    if anim == A.reanimer then
        local seq = SequenceSoin(ply)
        if seq < 0 then return end

        return -1, seq
    end

    if anim ~= "" then
        local duree = ply:GetNW2Float("LBDH_Rea_AnimDuree", 0)
        local depuis = CurTime() - ply:GetNW2Float("LBDH_Rea_AnimT", 0)

        -- Une animation à durée annoncée est terminée quand cette durée est
        -- passée. Le serveur efface bien la variable à ce moment-là, mais si sa
        -- mise à jour n'atteint pas un client, celui-ci figeait le joueur sur la
        -- dernière image indéfiniment. On cesse d'y croire une seconde après la
        -- fin annoncée : l'état se répare tout seul.
        if duree > 0 and depuis > duree + 1 then
            anim = ""
        else
            local seq = LBDH_REA.Sequence(ply, anim)
            if seq < 0 then return end -- modèle sans les animations : on ne casse rien

            if duree > 0 then
                ply:SetCycle(math.Clamp(depuis / duree, 0, 1))
            end

            return -1, seq
        end
    end

    if EncoreAuSol(ply) then
        -- Pendant qu'on le soigne, le blessé joue sa propre séquence (respiration,
        -- sursaut à la piqûre, regards) calée sur l'heure de début ; modèle sans
        -- mod15 : image fixe sur laquelle les gestes ont été réglés dans Blender.
        if IsValid(ply:GetNW2Entity("LBDH_Rea_Sauveteur", NULL)) then
            local D = LBDH_REA.SoinsDonnees
            local seq = D.blesse and LBDH_REA.Sequence(ply, D.blesse.sequence) or -1

            if seq >= 0 then
                ply:SetCycle(math.Clamp((CurTime() - ply:GetNW2Float("LBDH_Rea_Debut", 0)) / D.blesse.duree, 0, 1))

                return -1, seq
            end

            seq = LBDH_REA.Sequence(ply, A.repos)
            if seq < 0 then return end

            ply:SetCycle(D.cycleBlesse)

            return -1, seq
        end

        local seq = LBDH_REA.Sequence(ply, LBDH_REA.AnimAuSol(ply))
        if seq < 0 then return end

        return -1, seq
    end
end, HOOK_HIGH)

-- ------------------------------------------------------------
-- Déplacement : on rampe à terre, on est immobile pendant qu'on est
-- réanimé ou qu'on réanime. Hook prédit (client + serveur).
-- ------------------------------------------------------------

hook.Add("SetupMove", "LBDH_Rea_Vitesse", function(ply, mv)
    local vitesse

    if ply:GetNW2Bool("LBDH_Rea_AuSol", false) then
        vitesse = IsValid(ply:GetNW2Entity("LBDH_Rea_Sauveteur", NULL)) and 1 or 25

        -- Un joueur couché (mod prone) qui tombe : on le sort du prone,
        -- l'animation à terre prend le relais. prone.Exit est instantané
        -- et appelé ici dans les deux réalités, donc prédit proprement.
        if prone and ply.IsProne and ply:IsProne() and prone.Exit then
            prone.Exit(ply)
        end
    elseif ply:GetNW2String("LBDH_Rea_Anim", "") == A.reanimer then
        vitesse = 1
    end

    if not vitesse then return end

    mv:SetMaxSpeed(vitesse)
    mv:SetMaxClientSpeed(vitesse)
end)

-- Impossible de se coucher (mod prone) tant qu'on est à terre.
hook.Add("prone.CanEnter", "LBDH_Rea_PasDeProne", function(ply)
    if LBDH_REA.EstAuSol(ply) then return false end
end)

-- Plus de tir, de rechargement, de saut ni de sprint ; accroupi forcé à
-- terre pour que la boîte de collision suive le corps allongé.
hook.Add("StartCommand", "LBDH_Rea_Touches", function(ply, cmd)
    local auSol = ply:GetNW2Bool("LBDH_Rea_AuSol", false)
    local soigne = ply:GetNW2String("LBDH_Rea_Anim", "") == A.reanimer

    if not auSol and not soigne then return end

    if soigne then
        -- Le corps suit le cap des yeux : on le tient sur la disposition posée
        -- par le serveur, sinon les gestes ne tombent plus sur le blessé.
        local D = LBDH_REA.SoinsDonnees
        local vue = cmd:GetViewAngles()
        cmd:SetViewAngles(Angle(ply:GetNW2Float("LBDH_Rea_Tangage", D.tangage), ply:GetNW2Float("LBDH_Rea_Yaw", vue.y), 0))
    end

    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_RELOAD)
    cmd:RemoveKey(IN_JUMP)
    cmd:RemoveKey(IN_SPEED)

    if auSol then
        cmd:AddKey(IN_DUCK)

        -- pendant qu'on le soigne, le blessé ne tourne plus (le médecin est
        -- posé par rapport à son cap) ; le tangage reste libre
        if IsValid(ply:GetNW2Entity("LBDH_Rea_Sauveteur", NULL)) then
            local vue = cmd:GetViewAngles()
            cmd:SetViewAngles(Angle(vue.p, ply:GetNW2Float("LBDH_Rea_Yaw", vue.y), 0))
        end
    end
end)


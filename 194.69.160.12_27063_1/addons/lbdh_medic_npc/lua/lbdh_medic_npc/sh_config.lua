-- oink.industries
-- lua source: addons/lbdh_medic_npc/lua/lbdh_medic_npc/sh_config.lua
-- ============================================================
-- LBDH - PNJ Poste de secours : configuration
--
-- Un PNJ par camp (US / Allemand). Il ne soigne QUE si aucun
-- médecin joueur n'est en service dans son camp : dès qu'un
-- medic se connecte et prend son job, le PNJ se ferme et les
-- soins repassent en RP entre joueurs.
-- ============================================================

LBDH_MEDIC = LBDH_MEDIC or {}

LBDH_MEDIC.Config = {

    -- ====================== SOINS ===========================

    -- PV rendus à la fin du soin. 0 = PV max du joueur (100 par défaut).
    -- Le système de blessures repasse tout seul en "stabilisé" dès qu'on
    -- remonte au-dessus de ses seuils (voir lbdh_blessures/sh_config.lua).
    PVApresSoin = 0,

    -- Durée du soin, en secondes. Le joueur doit rester devant le PNJ.
    DureeSoin = 8,

    -- Distance max (unités Source) à laquelle le joueur peut s'éloigner
    -- pendant le soin avant qu'il ne soit interrompu.
    RayonSoin = 150,

    -- Temps d'attente entre deux soins, par joueur, en secondes.
    Cooldown = 180,

    -- Refuse le soin si le joueur a pris des dégâts depuis moins de X
    -- secondes : évite le PNJ-fontaine pendant une attaque de la base.
    -- 0 = désactivé.
    DelaiApresDegats = 10,

    -- Le PNJ peut-il relever un joueur en agonie (< 10 PV, à terre) ?
    -- C'est tout l'intérêt du PNJ quand il n'y a aucun medic connecté.
    SoignerEnAgonie = true,

    -- Le PNJ ne soigne que les joueurs de son propre camp.
    -- Les jobs neutres (Staff, Recrue, Au spawn...) passent toujours.
    ReserveALaFaction = true,

    -- ================== DISPONIBILITÉ =======================

    -- Rayon (unités) autour du PNJ dans lequel on cherche les médecins.
    -- 0 = tout le camp, peu importe où le medic se trouve sur la map
    -- (recommandé : un medic connecté = on joue le RP avec lui).
    -- Ex. 4000 = seuls les médecins physiquement présents sur la base
    -- ferment le PNJ ; un medic parti au front le laisse ouvert.
    RayonCamp = 0,

    -- Un médecin mort / en agonie ne compte pas comme "en service".
    IgnorerMedecinsMorts    = true,
    IgnorerMedecinsEnAgonie = true,

    -- Intervalle (secondes) de rafraîchissement de l'état du PNJ.
    IntervalleVerif = 2,

    -- ============ DÉTECTION DES JOBS MÉDICAUX ===============
    -- Automatique : tout job dont le `specialityGroup` contient "medical"
    -- (us_medical / all_medical dans jobs.lua) est un médecin. Couvre
    -- Litter Bearer, Field Medic, Doctor, Krankenträger, Krankenpfleger
    -- et Doktor sans rien lister ici.
    --
    -- Les deux tables ci-dessous ne servent qu'aux exceptions, et
    -- s'écrivent avec le `command` du job (jobs.lua), en minuscules.

    -- Forcer des jobs comme médecins.
    JobsMedicaux = {
        -- ["dkt"] = true,
    },

    -- Exclure des jobs que la détection auto attraperait à tort.
    JobsNonMedicaux = {
        -- ["staff"] = true,
    },

    -- ==================== MESSAGES ==========================

    MsgIndisponible  = "Un médecin est en service dans le camp : adressez-vous à lui.",
    MsgAutreFaction  = "Ce poste de secours ne soigne pas l'ennemi.",
    MsgDejaEnCours   = "Vous êtes déjà en train d'être soigné.",
    MsgDejaSoigne    = "Vous n'êtes pas blessé.",
    MsgCooldown      = "Le poste de secours est en train de se réapprovisionner (%s).",
    MsgCombat        = "Vous venez d'être touché : impossible de se faire soigner en plein combat.",
    MsgDebut         = "Soins en cours, ne bougez pas...",
    MsgInterrompu    = "Soins interrompus.",
    MsgFin           = "Vous êtes soigné et remis sur pied.",

    -- Titre affiché sur le PNJ.
    Titre        = "Poste de secours",
    ActionOK     = "[E] Se faire soigner",
    ActionKO     = "Médecin en service",
}


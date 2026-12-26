-- oink.industries
-- lua source: addons/lbdh_blessures/lua/lbdh_blessures/sh_config.lua
-- ============================================================
-- LBDH Blessures - Configuration
-- ============================================================

LBDH_BLESSURES = LBDH_BLESSURES or {}
LBDH_BLESSURES.Config = {

    -- ================= RESTRICTIONS D'ARMES =================

    -- En dessous de ce nombre de PV : arme PRINCIPALE inutilisable
    SeuilPrincipale = 30,

    -- En dessous de ce nombre de PV : arme SECONDAIRE inutilisable
    -- (la principale l'est déjà puisque 10 < 30)
    SeuilSecondaire = 10,

    -- ==================== HÉMORRAGIE ========================
    -- Phase 1 : le joueur perd du sang lentement, mais l'hémorragie
    -- seule ne tue JAMAIS : elle s'arrête au plancher (= seuil d'agonie).

    -- En dessous de ce nombre de PV : le joueur saigne
    SeuilSaignement = 30,

    -- Délai de grâce (secondes) après être passé sous le seuil,
    -- avant que le saignement ne commence à faire des dégâts
    DelaiGrace = 15,

    -- PV perdus à chaque tick de saignement
    DegatsSaignement = 1,

    -- Secondes entre chaque tick de saignement
    -- (1 PV / 2 min : ~40 min pour tomber de 30 PV à 10 PV)
    IntervalleSaignement = 120,

    -- Ralentissement progressif sous le seuil d'hémorragie : la vitesse est
    -- multipliée par un facteur qui descend de 1.0 (à 30 PV) jusqu'à cette
    -- valeur (à 10 PV). Sprint compris. 1.0 = aucun ralentissement.
    VitesseMinBlesse = 0.45,

    -- ===================== AGONIE ===========================
    -- Phase 2 : sous ce seuil, les PV sont figés (plus aucune perte)
    -- et un chrono se lance. À zéro, le joueur meurt.

    -- En dessous ou égal à ce nombre de PV : agonie
    SeuilAgonie = 10,

    -- Temps (secondes) pour recevoir des soins avant de mourir
    DureeAgonie = 300, -- 5 minutes

    -- Coucher le joueur à terre pendant l'agonie (via l'addon prone).
    -- Il ne peut plus se relever ni attaquer tant qu'il n'est pas soigné.
    MettreATerre = true,

    -- ================ CLASSIFICATION MANUELLE ================
    -- La détection est automatique via le HoldType (voir sh_classification.lua),
    -- mais tu peux forcer des classes d'armes ici si besoin.

    -- Forcer une arme comme PRINCIPALE
    ArmesPrincipales = {
        -- ["tfa_cso2_m1garand"] = true,
    },

    -- Forcer une arme comme SECONDAIRE
    ArmesSecondaires = {
        -- ["tfa_cod2017_p08"] = true,
    },

    -- Armes JAMAIS restreintes (outils RP, radios, etc.)
    ArmesIgnorees = {
        ["weapon_physgun"] = true,
        ["gmod_tool"]      = true,
        ["gmod_camera"]    = true,
        ["weapon_keys"]    = true,
        ["pocket"]         = true,
        ["keys"]           = true,
        ["weapon_fists"]   = true,
    },

    -- ==================== MESSAGES ==========================

    -- Affichés en pilule de LimuleLib v3 (une seule ligne, coupée par « … » au-delà d'une cinquantaine de
    -- caractères) : les garder courts. Les deux premiers messages d'état ont été raccourcis le 10/11 pour y tenir ;
    -- le cadre du bas de l'écran dit déjà « Hémorragie » ou « Grièvement blessé » au même moment.
    MsgArmeBloquee   = "Vous êtes trop blessé pour utiliser cette arme !",
    MsgSaignement    = "Vous saignez. Faites-vous soigner sans tarder.",
    MsgAgonie        = "Trouvez un médecin, il vous reste 5 minutes.",
    MsgStabilise     = "Vous êtes stabilisé, le saignement s'est arrêté.",
    MsgSoinAgonie    = "Vos blessures sont pansées, vous ne succomberez pas.",
    MsgMortSaignement = "%s a succombé à ses blessures.",

    -- Annoncer la mort par saignement dans le chat global (true/false)
    AnnoncerMort = true,
}


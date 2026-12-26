-- oink.industries
-- lua source: addons/lbdh_reanimation/lua/lbdh_reanimation/sh_config.lua
-- ============================================================
-- LBDH Réanimation - Configuration
-- ============================================================

LBDH_REA = LBDH_REA or {}

LBDH_REA.Config = {

    -- Interrupteur général.
    Actif = true,

    -- ==================== MISE À TERRE ======================

    -- Secondes au sol avant de succomber (le chrono est mis en pause
    -- pendant qu'un médecin réanime).
    DureeAuSol = 60,

    -- Réserve de sang du blessé : ses points de vie au moment où il tombe.
    -- Avec PerteDeVieAuSol, elle descend jusqu'à zéro en DureeAuSol secondes,
    -- et c'est elle, et non un chrono caché, qui décide du moment où il meurt.
    PVAuSol = 100,

    -- Les PV du blessé baissent tout du long au lieu de rester figés : on voit
    -- le sang partir (choisi le 24/09, repris de la version de Limule).
    PerteDeVieAuSol = true,

    -- À terre, le moindre coup encaissé achève, quels que soient les PV qui
    -- restent (choix du 22/09 : une seule balle suffit pour finir un homme à
    -- terre). La demi-seconde d'invulnérabilité de la mise à terre protège
    -- quand même de la rafale qui vient de le coucher.
    AcheverAuMoindreCoup = true,

    -- Une seule mise à terre par vie : le coup fatal suivant tue.
    UneSeuleFoisParVie = true,

    -- Chance (0 à 100) qu'un coup fatal mette à terre plutôt que tuer, quand
    -- il dépasse à peine les points de vie (excédent <= ExcedentMin).
    ChanceMiseAuSol = 100,

    -- Excédent = dégâts du coup mortel − (PV + armure), cumulé pour un même
    -- tireur sur le même tick (les plombs d'un fusil à pompe arrivent un par un).
    -- En dessous de ExcedentMin la chance ci-dessus s'applique entière ; au-dessus
    -- de ExcedentMax c'est la mort à coup sûr ; entre les deux elle baisse en
    -- ligne droite. Un obus ou une rafale tuent donc net, une balle de trop couche.
    -- Réglage « équilibré » choisi le 24/09 : une balle qui tue couche presque
    -- toujours (81 % sur un homme déjà touché), un très gros coup tue net.
    ExcedentMin = 40,
    ExcedentMax = 200,

    -- Une balle mortelle dans la tête tue net, sans mise à terre.
    TeteTue = true,

    -- Une explosion (grenade, obus, mine) tue net, sans mise à terre.
    ExplosionsTuent = true,

    -- Mourir assis dans un véhicule (char, camion, pièce d'artillerie, avion)
    -- tue net : on ne rampe pas hors d'un siège.
    VehiculeTue = true,

    -- Sensibilité de la souris au sol (1 = normale, 0.5 = engourdi).
    SensibiliteAuSol = 1,

    -- Masquer le nom / métier au-dessus de la tête d'un joueur au sol.
    MasquerNomAuSol = true,

    -- Montrer son propre corps allongé en vue à la première personne.
    MontrerCorps = true,

    -- ===================== RÉANIMATION ======================

    -- Secondes de E maintenu pour réanimer (le chrono du blessé est en pause).
    DureeReanimation = 35,

    -- Points de vie du joueur réanimé (fixés à cette valeur, quels que soient
    -- ses PV au sol : il se relève affaibli).
    PVApresReanimation = 30,

    -- Si le médecin lâche E (il se fait tirer dessus, il recule), l'avancement
    -- est gardé ce nombre de secondes : reprendre dans la foulée repart d'où
    -- on en était. Passé ce délai, le prochain soin repart de zéro. 0 = jamais.
    MemoireReanimation = 10,

    -- Portée de la réanimation (unités ; 70 ≈ 1,8 m).
    Portee = 70,

    -- Seuls les jobs médicaux peuvent réanimer (false = tout le monde).
    ReserveAuxMedecins = true,

    -- Un médecin peut réanimer un soldat du camp adverse.
    ReanimerEnnemi = true,

    -- ================ DÉTECTION DES MÉDECINS ================
    -- Automatique : tout job dont le `specialityGroup` contient "medical"
    -- (us_medical / all_medical dans jobs.lua) est un médecin, comme pour
    -- le PNJ poste de secours. Les deux tables ne servent qu'aux
    -- exceptions, avec le `command` du job en minuscules.

    JobsMedicaux = {
        -- ["dkt"] = true,
    },

    JobsNonMedicaux = {
        -- ["staff"] = true,
    },

    -- ==================== MESSAGES ==========================

    MsgAuSol           = "Vous êtes à terre. Un médecin peut vous réanimer.",
    MsgReanimePar      = "%s vous a réanimé.",
    MsgAReanime        = "Vous avez réanimé %s.",
    MsgSuccombe        = "%s a succombé à ses blessures.",
    MsgPasMedecin      = "Seul un médecin peut réanimer.",
    AnnoncerMort       = false, -- annonce dans le chat global quand un joueur succombe

    -- Textes de l'affichage en jeu (côté médecin, sous le réticule)
    -- (10/11 : TexteOnVousReanime, TexteAuSol et TexteSousTitre retirés. Plus rien ne les lisait depuis le
    --  passage à « la lumière qui baisse » le 24/09 : à terre, l'écran n'affiche que le nom du médecin.)
    TexteAide          = "Maintenez E pour réanimer",
    TexteEnCours       = "Réanimation en cours",
}

-- Contenu (livré par Military Stuff 1, cf. revive-fushaa/contenu)
LBDH_REA.ModeleSeringue = "models/lbdh/medical/w_seringue_ww2.mdl"
LBDH_REA.SonSeringue    = "lbdh/reanimation/seringue_sortie.ogg"
LBDH_REA.SonRangee      = "lbdh/reanimation/seringue_rangee.ogg"
-- (10/11 : plus de MateriauSang. Le voile de sang est dessiné en Lua dans cl_hud.lua ; sa texture n'a jamais été
--  livrée aux clients.)

-- Séquences (anim_extension_mod14.mdl, incluses dans tous les playermodels
-- par la base wOS de Military Stuff 1)
-- Instant (0 à 1) où la séquence de soin se fige : le médecin reste à genoux,
-- la fin de la séquence MW le remet debout. Les gestes (cl_soins) prennent le relais.
LBDH_REA.CycleSoinTenu = 0.5

LBDH_REA.Anims = {
    tomber   = "laststand_down",
    relever  = "laststand_standup",
    reanimer = "laststand_startrevive",
    repos    = "laststand_idle",
    avant    = "laststand_crawl_forward",
    arriere  = "laststand_crawl_backward",
    gauche   = "laststand_crawl_left",
    droite   = "laststand_crawl_right",
}

-- ============================================================
-- Réglages en jeu (menu LimuleLib > Réglages LBDH > Réanimation)
--
-- Les valeurs ci-dessus sont les défauts ; ce que l'admin enregistre les
-- remplace DANS LA MÊME TABLE (le reste du code garde `local cfg =
-- LBDH_REA.Config`, on ne doit donc jamais la remplacer par une neuve).
-- ============================================================

local C = LBDH_REA.Config

local CHAMPS = {
    { key = "Actif", name = "Système activé", type = "bool", header = "Général",
      help = "Coupé : plus personne ne tombe à terre, les coups mortels tuent directement." },

    { key = "DureeAuSol", name = "Temps au sol avant de mourir (s)", type = "int", min = 10, max = 300,
      header = "Mise à terre",
      help = "Sans médecin, le blessé meurt au bout de ce temps. Le compte est en pause pendant un soin." },
    { key = "PVAuSol", name = "Réserve de sang au sol (PV)", type = "int", min = 1, max = 200,
      help = "Points de vie au moment de tomber. Avec la perte de vie ci-dessous, ils descendent jusqu'à "
          .. "zéro sur la durée ci-dessus." },
    { key = "PerteDeVieAuSol", name = "Perte de vie progressive", type = "bool",
      help = "Les PV du blessé baissent tout du long au lieu de rester figés : on voit le sang partir." },
    { key = "AcheverAuMoindreCoup", name = "Le moindre coup achève", type = "bool",
      help = "À terre, n'importe quel dégât tue, même une égratignure. Décoché : il faut lui enlever ses "
          .. "PV restants comme à un joueur debout." },
    { key = "UneSeuleFoisParVie", name = "Une seule mise à terre par vie", type = "bool",
      help = "Un joueur déjà tombé (réanimé ou non) meurt directement au prochain coup mortel." },

    { key = "ChanceMiseAuSol", name = "Chance maximale d'aller à terre (%)", type = "int", min = 0, max = 100,
      header = "Probabilité de ne pas mourir",
      help = "Chance d'aller à terre quand le coup dépasse à peine les PV. Elle baisse ensuite jusqu'au seuil haut." },
    { key = "ExcedentMin", name = "Seuil bas d'excédent", type = "int", min = 0, max = 500,
      help = "Excédent = dégâts du coup mortel − (PV + armure). En dessous de ce seuil, la chance est au maximum. "
          .. "Les dégâts d'un même tireur sur le même tick sont cumulés (plombs de fusil à pompe)." },
    { key = "ExcedentMax", name = "Seuil haut d'excédent", type = "int", min = 0, max = 500,
      help = "Au-dessus, mort directe. Entre les deux seuils, la chance baisse en ligne droite." },
    { key = "TeteTue", name = "Balle dans la tête = mort directe", type = "bool",
      help = "Un tir mortel à la tête tue net, sans passer par la mise à terre." },
    { key = "ExplosionsTuent", name = "Explosion = mort directe", type = "bool",
      help = "Grenades, obus et mines tuent net : on ne ramasse pas un homme soufflé par un obus." },
    { key = "VehiculeTue", name = "Mort en véhicule = mort directe", type = "bool",
      help = "Tué assis dans un char, un camion ou un avion : mort nette, on ne rampe pas hors d'un siège." },

    { key = "DureeReanimation", name = "Durée du soin (s)", type = "int", min = 3, max = 180,
      header = "Réanimation",
      help = "Secondes de E maintenu pour remettre un homme debout." },
    { key = "MemoireReanimation", name = "Avancement gardé (s)", type = "int", min = 0, max = 120,
      help = "Si le médecin lâche E, l'avancement est conservé ce temps-là : reprendre dans la foulée repart "
          .. "d'où on en était. 0 = on repart toujours de zéro." },
    { key = "PVApresReanimation", name = "Vie après réanimation (PV)", type = "int", min = 1, max = 100,
      help = "Points de vie du réanimé : il se relève affaibli." },
    { key = "Portee", name = "Portée du soin (unités)", type = "int", min = 40, max = 200,
      help = "Distance maximale entre le médecin et le blessé (70 ≈ 1,8 m)." },
    { key = "ReserveAuxMedecins", name = "Réservé aux médecins", type = "bool",
      help = "Décoché : n'importe quel joueur peut réanimer." },
    { key = "ReanimerEnnemi", name = "Réanimer un ennemi", type = "bool",
      help = "Un médecin peut relever un soldat du camp adverse." },
}

local function register()
    if not (LimuleLib and LimuleLib.ServerConfig and LimuleLib.ServerConfig.Register) then return false end

    local champs = {}

    for i, f in ipairs(CHAMPS) do
        local copie = table.Copy(f)
        copie.default = C[f.key]
        champs[i] = copie
    end

    LimuleLib.ServerConfig.Register({
        id = "reanimation",
        name = "Réanimation",
        group = "reglages_lbdh",
        groupName = "Réglages LBDH",
        order = 4,
        fields = champs,
        onApply = function(valeurs)
            for _, f in ipairs(CHAMPS) do
                local v = valeurs[f.key]
                if v ~= nil then C[f.key] = v end
            end
        end,
    })

    return true
end

if not register() then
    -- Jamais `register` branché directement : il renvoie true, et hook.Call
    -- s'arrête au premier abonné qui renvoie non-nil (piège connu du dépôt).
    hook.Add("Initialize", "lbdh_reanimation_config_register", function()
        register()
    end)
end


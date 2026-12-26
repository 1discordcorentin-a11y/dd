-- oink.industries
-- lua source: addons/lbdh_specialites/lua/lbdh_specialites/sh_reglement.lua
--[[---------------------------------------------------------------------------
    LBDH - Maîtrise des Spécialités
    RÈGLEMENT DES SPÉCIALITÉS (section 9 du règlement serveur)

    Texte affiché dans le F4 (mojito_f4) au moment où le joueur clique sur un
    palier de spécialité OU sur une spécialité d'escouade. Source unique : ce
    fichier. Le F4 lit LBDH_SPEC via LBDH_SPEC.GetReglementForJob(jobData).

    Deux façons de rattacher un job à un règlement :
      - ReglementGroupMap   : par `specialityGroup` (spécialités à progression :
                              Engineer/Pionnier, Recon, Artillerie, Flamethrower) ;
      - ReglementCommandMap : par `command` du job (spécialités d'ESCOUADE :
                              MG, Funker/Radioman, Sturmtrupp/Assault,
                              Sturmtruppe/Grenadier, Anti-Tank/Panzerjäger).
                              Ces jobs n'ont volontairement ni `level` ni
                              `specialityGroup` dans jobs.lua (ce sont des rôles
                              attribués en escouade, pas une progression), d'où
                              la clé par `command`.

    Ajouter/modifier un règlement :
      1. éditer/ajouter une entrée dans LBDH_SPEC.ReglementByType (par TYPE) ;
      2. rattacher le(s) specialityGroup(s) dans ReglementGroupMap, et/ou la ou
         les `command` de job dans ReglementCommandMap.

    US et ALL d'un même type de spécialité partagent volontairement le texte :
    on mappe donc les deux specialityGroup / les deux command vers le même type.
-----------------------------------------------------------------------------]]

LBDH_SPEC = LBDH_SPEC or {}

-- Un bloc = un paragraphe. `bullet = true` -> ligne de liste (puce + retrait).
LBDH_SPEC.ReglementByType = {

    -- [9:1] Sapeur
    sapeur = {
        title = "Sapeur",
        ref   = "9:1",
        blocks = {
            { text = "Vous êtes autorisés à utiliser un maximum de 4 mines de chaque type." },
            { text = "Vous êtes également autorisés à déployer des équipements spécifiques tels que des échelles de bunker ainsi que d'autres constructions ou dispositifs de défense antichar." },
        },
    },

    -- [9:2] Troupes de reconnaissance (Observateur + Tireur de précision)
    recon = {
        title = "Troupes de reconnaissance",
        ref   = "9:2",
        blocks = {
            { text = "Vous n'avez pas de limite de secteur, votre objectif est de vous infiltrer dans les lignes ennemies sans vous faire repérer afin d'obtenir des renseignements et d'indiquer des positions (exemple : signaler une position pour l'artillerie)." },
            { text = "Vous ne pouvez utiliser vos armes que pour vous défendre. Vous ne devez pas vous faire repérer." },
            { text = "Vous ne pouvez abattre que 3 types de cibles via un tir de précision validé par le commandement via radio :" },
            { text = "Les officiers", bullet = true },
            { text = "Les soldats ayant un lance-roquettes antichar", bullet = true },
            { text = "Les opérateurs radio", bullet = true },
        },
    },

    -- [9:3] Anti Tank — spécialité d'ESCOUADE : rattachée par `command`
    -- (us_antitank_0 / all_panzerjager_0), ces jobs n'ayant plus de
    -- specialityGroup depuis la suppression de leurs paliers.
    antitank = {
        title = "Anti Tank",
        ref   = "9:3",
        blocks = {
            { text = "Vous devez être obligatoirement accompagné d'une personne pour aller dans le secteur suivant dans l'optique de détruire le char ennemi." },
            { text = "Vous devez tirer en étant accroupi." },
            { text = "Vous avez droit à un maximum de 5 charges antichar." },
            { text = "Il est interdit de saisir son lance roquette pour tirer sur l'infanterie. Hors si vous l'avez déjà en main vous pouvez l'utiliser en situation d'extrême urgence." },
        },
    },

    -- [9:4] Artilleurs
    artillerie = {
        title = "Artilleurs",
        ref   = "9:4",
        blocks = {
            { text = "Un délai minimum de 3 minutes doit être respecté entre chaque bombardement." },
            { text = "Les canons d'artillerie doivent être positionnés au maximum un secteur en arrière du secteur actuellement contrôlé par votre équipe." },
            { text = "Il est interdit aux artilleurs d'utiliser leurs canons d'artillerie pour effectuer des tirs directs contre des chars ennemis. Cette règle ne s'applique qu'en cas de défense rapprochée, lorsque le char ennemi engage directement votre position." },
            { text = "L'utilisation d'obus au phosphore est strictement interdite." },
            { text = "Chaque bombardement est limité à une salve de 10 obus maximum." },
            { text = "Les tirs de fumigènes (Smoke) peuvent être effectués jusqu'à expiration de leur temps de recharge. Le temps de recharge des fumigènes est indépendant de celui des obus explosifs (HE)." },
        },
    },

    -- [9:5] Flamethrower
    flamme = {
        title = "Flamethrower",
        ref   = "9:5",
        blocks = {
            { text = "L'utilisation d'un lance-flammes est strictement interdite à l'intérieur d'un bâtiment ou d'une structure fermée." },
            { text = "Le lance-flammes peut uniquement être utilisé : en extérieur ; depuis l'extérieur vers l'intérieur d'un bâtiment ou d'une structure." },
            { text = "Il est donc interdit de se trouver à l'intérieur d'un bâtiment pour utiliser un lance-flammes, même si la cible se situe à l'extérieur." },
        },
    },

    --=========================================================================
    -- SPÉCIALITÉS D'ESCOUADE
    -------------------------------------------------------------------------
    -- Ces rôles n'ont PAS d'article dédié en section 9 du règlement (seul
    -- l'Anti-Tank en a un, [9:3] ci-dessus). Les blocs ci-dessous ne citent donc
    -- que des articles EXISTANTS du règlement qui s'appliquent au rôle. Si un
    -- article dédié est écrit un jour, remplacer le contenu par ce texte et
    -- renseigner `ref`.
    --=========================================================================

    -- Mitrailleur (Specialite US - Machine Gunner / Specialite ALL - MG)
    mitrailleur = {
        title = "Mitrailleur",
        ref   = "rôle d'escouade",
        blocks = {
            { text = "Le mitrailleur est un rôle d'escouade : il est attribué au sein d'une escouade et ne suit aucune progression de spécialité." },
            { text = "Aucun article dédié en section 9. Les articles suivants s'appliquent directement à ce rôle :" },
            { text = "[5:8] Armement — il est interdit de donner ou de déposer une arme à un joueur qui n'est pas autorisé à l'utiliser, et interdit de transférer une arme pour créer un double kit.", bullet = true },
            { text = "[1:9] Pain RP — sous 30 PV vous ne pouvez plus tenir qu'une arme de poing, sous 15 PV uniquement votre couteau/pelle, sous 10 PV vous ne pouvez que ramper.", bullet = true },
            { text = "[1:20] Solo Raid — interdiction de sortir de votre base seul : au minimum 3 personnes, dont un sous-officier / officier subalterne ou caporal.", bullet = true },
        },
    },

    -- Opérateur radio (Specialite US - Radioman / Specialite ALL - Funker)
    radio = {
        title = "Opérateur radio",
        ref   = "rôle d'escouade",
        blocks = {
            { text = "L'opérateur radio est un rôle d'escouade : votre objectif est de relayer les informations entre les chefs d'escouade et le commandement." },
            { text = "Aucun article dédié en section 9. Les articles suivants s'appliquent directement à ce rôle :" },
            { text = "[9:2] Troupes de reconnaissance — les opérateurs radio font partie des 3 seules cibles que les tireurs de précision ennemis sont autorisés à abattre, sur validation du commandement.", bullet = true },
            { text = "[5:8] Armement — il est interdit de donner ou de déposer une arme à un joueur qui n'est pas autorisé à l'utiliser, et interdit de transférer une arme pour créer un double kit.", bullet = true },
            { text = "[1:9] Pain RP — sous 30 PV vous ne pouvez plus tenir qu'une arme de poing, sous 15 PV uniquement votre couteau/pelle, sous 10 PV vous ne pouvez que ramper.", bullet = true },
        },
    },

    -- Assaut parachutiste (Specialite US - Assault / Specialite ALL - Sturmtrupp)
    assaut = {
        title = "Assaut parachutiste",
        ref   = "rôle d'escouade",
        blocks = {
            { text = "Rôle d'escouade réservé aux parachutistes : votre objectif est de percer les défenses ennemies pour votre escouade lors des incursions." },
            { text = "Aucun article dédié en section 9. La section 8 (Parachutistes) s'applique intégralement :" },
            { text = "[8:1] Déploiement — vous pouvez vous déplacer librement jusqu'à un secteur en avance sur le reste de l'armée pour vos opérations de reconnaissance, de sabotage ou de préparation d'assaut.", bullet = true },
            { text = "[8:2] Parachutage — interdit directement sur une base ennemie, sauf attaque de base officielle. Un parachutage toutes les 10 minutes, minimum 3 parachutistes.", bullet = true },
            { text = "[8:3] Déplacement — libre dans le secteur suivant celui occupé par votre armée. Vous pouvez engager les positions défensives ennemies mais il est interdit d'entrer dans la zone de capture.", bullet = true },
            { text = "[8:4] Harcèlement — autorisé toutes les 20 minutes, par un groupe d'au minimum 3 parachutistes, sans jamais entrer dans la zone de capture ni tenter de la capturer.", bullet = true },
            { text = "[5:8] Armement — il est interdit de donner ou de déposer une arme à un joueur qui n'est pas autorisé à l'utiliser, et interdit de transférer une arme pour créer un double kit.", bullet = true },
        },
    },

    -- Assaut de ligne (Specialite US - Grenadier / Specialite ALL - Sturmtruppe)
    grenadier = {
        title = "Grenadier d'assaut",
        ref   = "rôle d'escouade",
        blocks = {
            { text = "Rôle d'escouade de l'infanterie de ligne : votre objectif est de percer les défenses ennemies pour votre escouade lors des incursions." },
            { text = "Aucun article dédié en section 9. Les articles suivants s'appliquent directement à ce rôle :" },
            { text = "[5:8] Armement — il est interdit de donner ou de déposer une arme à un joueur qui n'est pas autorisé à l'utiliser, et interdit de transférer une arme pour créer un double kit.", bullet = true },
            { text = "[1:9] Pain RP — sous 30 PV vous ne pouvez plus tenir qu'une arme de poing, sous 15 PV uniquement votre couteau/pelle, sous 10 PV vous ne pouvez que ramper.", bullet = true },
            { text = "[1:20] Solo Raid — interdiction de sortir de votre base seul : au minimum 3 personnes, dont un sous-officier / officier subalterne ou caporal.", bullet = true },
        },
    },
}

-- specialityGroup (jobs.lua) -> type de règlement ci-dessus.
LBDH_SPEC.ReglementGroupMap = {
    us_engineer       = "sapeur",
    all_pionnier      = "sapeur",

    us_recon          = "recon",
    all_recon         = "recon",

    us_artillery      = "artillerie",
    all_artillerie    = "artillerie",

    us_flamethrower   = "flamme",
    all_flammenwerfer = "flamme",

    -- Anti-Tank : voir ReglementCommandMap ci-dessous. Ses jobs n'ont plus de
    -- specialityGroup (ce sont devenus des rôles d'escouade), le rattachement
    -- se fait donc par `command` et non ici.
}

-- `command` du job (jobs.lua) -> type de règlement ci-dessus.
--
-- Réservé aux SPÉCIALITÉS D'ESCOUADE : ces jobs portent `squadSpeciality = true`
-- et n'ont volontairement ni `level` ni `specialityGroup`, sinon lbdh_specialites
-- les reprendrait comme spécialités à paliers. Sans cette table, cliquer dessus
-- dans le F4 n'affichait aucun règlement.
LBDH_SPEC.ReglementCommandMap = {
    ["us_antitank_0"]              = "antitank",
    ["all_panzerjager_0"]          = "antitank",

    ["specialite_us_mg"]           = "mitrailleur",
    ["specialite_all_mg"]          = "mitrailleur",

    ["specialite_us_radio"]        = "radio",
    ["specialite_all_funker"]      = "radio",

    ["specialite_us_assault"]      = "assaut",
    ["specialite_all_sturm"]       = "assaut",

    ["specialite_us_grenadier"]    = "grenadier",
    ["specialite_all_sturmtruppe"] = "grenadier",
}

--- Règlement d'une spécialité à partir de son specialityGroup (ou nil).
--- Retourne { title, ref, blocks = { { text, bullet? }, ... } }.
function LBDH_SPEC.GetReglement(group)
    if not isstring(group) then return nil end

    local typ = LBDH_SPEC.ReglementGroupMap[group]
    return typ and LBDH_SPEC.ReglementByType[typ] or nil
end

--- Règlement d'une spécialité d'escouade à partir du `command` du job (ou nil).
function LBDH_SPEC.GetReglementByCommand(cmd)
    if not isstring(cmd) then return nil end

    local typ = LBDH_SPEC.ReglementCommandMap[cmd]
    return typ and LBDH_SPEC.ReglementByType[typ] or nil
end

--- Règlement applicable à un job DarkRP, quel que soit son type : spécialité à
--- progression (specialityGroup) d'abord, puis spécialité d'escouade (command).
--- C'est ce que le F4 appelle au clic sur un job.
function LBDH_SPEC.GetReglementForJob(jobData)
    if not istable(jobData) then return nil end

    return LBDH_SPEC.GetReglement(jobData.specialityGroup)
        or LBDH_SPEC.GetReglementByCommand(jobData.command)
end


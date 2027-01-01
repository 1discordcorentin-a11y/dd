-- oink.industries
-- lua source: addons/lp_pompiers/lua/lp_pompiers/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_pompiers : configuration (partagée)
    Les noms de métiers doivent être EXACTEMENT ceux de darkrp_customthings/jobs.lua.
---------------------------------------------------------------------------]]
LPPompiers.Config = {
    -- métiers pompiers (en service = avoir l'un de ces métiers)
    Metiers = {
        ["Sapeur Pompier Professionnel WL"] = true,
        ["Chef Sapeur Pompier WL"] = true,
    },
    -- 1.1.0 (03/11) : pompiers volontaires : même service (radio, tablette, interventions) mais SANS fiche ni grade
    Volontaires = {
        ["Sapeur Pompier Volontaire"] = true,
    },
    VolontaireNom = "Sapeur-pompier volontaire",
    VolontaireCourt = "SPV",
    Matricule = "SP-",          -- matricule = préfixe + numéro d'agent sur 4 chiffres
    AccesStaff = "lp_pompiers_gerer",   -- permission ULX (superadmin par défaut) : grade au choix, commandes

    ------------------------------------------------------------ grades (décision du 27/10 : TOUT par promotion)
    -- rang : position dans la hiérarchie commune (droits). Les officiers (rang ≥ RangOfficier) promeuvent,
    -- rétrogradent et mettent à pied les rangs inférieurs au leur, et promeuvent jusqu'au rang juste en dessous.
    Grades = {
        sp = {
            { nom = "Sapeur de 2e classe",   court = "SAP2", rang = 1,  insigne = "sap2" },
            { nom = "Sapeur de 1re classe",  court = "SAP1", rang = 2,  insigne = "sap1" },
            { nom = "Caporal",               court = "CPL",  rang = 3,  insigne = "cpl" },
            { nom = "Caporal-chef",          court = "CPC",  rang = 4,  insigne = "cpc" },
            { nom = "Sergent",               court = "SGT",  rang = 5,  insigne = "sgt" },
            { nom = "Sergent-chef",          court = "SGC",  rang = 6,  insigne = "sgc" },
            { nom = "Adjudant",              court = "ADJ",  rang = 7,  insigne = "adj" },
            { nom = "Adjudant-chef",         court = "ADC",  rang = 8,  insigne = "adc" },
            { nom = "Lieutenant",            court = "LTN",  rang = 9,  insigne = "ltn" },
            { nom = "Capitaine",             court = "CNE",  rang = 10, insigne = "cne" },
            { nom = "Commandant",            court = "CDT",  rang = 11, insigne = "cdt" },
            { nom = "Lieutenant-colonel",    court = "LCL",  rang = 12, insigne = "lcl" },
            { nom = "Colonel",               court = "COL",  rang = 13, insigne = "col" },
        },
        -- 1.2.0 (06/12) : PLUS UTILISÉ. Médecin = spécialité (drapeau), le pompier garde son grade de la liste « sp ».
        -- Liste gardée seulement pour l'ancienne tablette de la préfecture (lp_prefet < 1.3.1) et les anciens insignes.
        med = {
            { nom = "Médecin aspirant",           court = "ASP", rang = 8.5, insigne = "med_asp" },
            { nom = "Médecin lieutenant",         court = "LTN", rang = 9,   insigne = "med_ltn" },
            { nom = "Médecin capitaine",          court = "CNE", rang = 10,  insigne = "med_cne" },
            { nom = "Médecin commandant",         court = "CDT", rang = 11,  insigne = "med_cdt" },
            { nom = "Médecin lieutenant-colonel", court = "LCL", rang = 12,  insigne = "med_lcl" },
            { nom = "Médecin colonel",            court = "COL", rang = 13,  insigne = "med_col" },
        },
    },
    RangOfficier = 9,           -- Lieutenant
    RangBrancheMedecin = 10,    -- donner / retirer la spécialité médecin : à partir de Capitaine
    DureesMiseAPied = { 1, 6, 24, 72 },   -- heures réelles

    TempsIntervalle = 60,       -- comptage du temps de service (un minuteur pour tout le serveur)
    TempsSauvegarde = 300,
    EffectifsMax = 200,

    Carriere = {
        Duree = 6.5,
        Sons = {
            promotion      = { "garrysmod/content_downloaded.wav", "buttons/bell1.wav" },
            retrogradation = { "buttons/combine_button_locked.wav" },
            miseapied      = { "buttons/combine_button_locked.wav" },
            reintegration  = { "garrysmod/content_downloaded.wav" },
            branche        = { "buttons/bell1.wav" },
        },
    },

    ------------------------------------------------------------ radio pompiers (séparée de la police)
    Radio = {
        Min = 2000, Max = 2999,                -- 200.0 → 299.9 MHz
        Defaut = 2200,
        Canaux = {
            { f = 2200, nom = "Générale" },
            { f = 2205, nom = "Opérations" },
            { f = 2210, nom = "Secours" },
            { f = 2230, nom = "Santé", medecin = true },
            { f = 2250, nom = "Officiers", officier = true },
        },
        EmissionMax = 45,
        Bip = "libertyparis/police/radio_bip.wav",   -- même bip que la radio police (pack « Liberty Paris - Police »)
        BipSecours = { "npc/metropolice/vo/on1.wav", "npc/metropolice/vo/off1.wav" },
    },
}


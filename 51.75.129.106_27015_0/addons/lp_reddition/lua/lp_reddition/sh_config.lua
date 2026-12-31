-- oink.industries
-- lua source: addons/lp_reddition/lua/lp_reddition/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_reddition : configuration (partagée client + serveur)
    Distances en unités du jeu (1 unité ≈ 1,9 cm ; 100 ≈ 1,9 m).
---------------------------------------------------------------------------]]
LPReddition.Config = {
    ------------------------------------------------------------ mettre en joue (touche de la lampe, F par défaut)
    Distance       = 180,    -- portée maximale (≈ 3,4 m) — 1.1.1 (28/10) : 350 jugé trop loin
    Cone           = 0.92,   -- il faut viser la personne (cosinus de l'angle : 0.92 ≈ 23°)
    DelaiSommation = 2,      -- secondes entre deux mises en joue du même joueur (anti-spam)

    ------------------------------------------------------------ à genoux, mains en l'air
    TempsRelever    = 2,     -- secondes à maintenir la touche saut pour se relever
    RayonMenace     = 600,   -- impossible de se relever si un joueur armé (arme en main) est à moins de ça (≈ 11 m)
    DureeGenouxMax  = 120,   -- au-delà sans nouvelle mise en joue, on peut se relever même menacé
    SeRendre        = true,  -- Ctrl + Maj + E : se rendre de soi-même

    ------------------------------------------------------------ interaction (E)
    DistanceInteraction = 110, -- distance pour ouvrir le menu (≈ 2 m)
    DureeAttache        = 180, -- attaché au sol : libéré automatiquement au bout de 3 min (1.2.1 : 10 → 3 min)

    ------------------------------------------------------------ neutralisé (taser, addon lp_outils)
    DureeTase   = 6,         -- secondes au sol, face contre terre (si l'appelant ne précise pas de durée)
    -- pendant ce temps : aucun mouvement, mains vides, menottable (menottes ou serflex de lp_police)

    ------------------------------------------------------------ armes
    -- « Arme » = toute arme basée sur une de ces bases, plus la liste Armes. Exclure retire une classe.
    -- Sert à la fois pour : qui peut mettre en joue, et qui ne peut PAS être mis en joue (arme en main).
    -- 1.2.2 (08/12) : + FA:S 2.0 (armes à feu du serveur depuis le 08/12 ; les armes de service lp_fas_* en dérivent)
    Bases  = { "tfa_gun_base", "fas2_base", "fas2_base_shotgun" },
    Armes  = {
        weapon_pistol = true, weapon_357 = true, weapon_smg1 = true, weapon_ar2 = true,
        weapon_shotgun = true, weapon_crossbow = true, weapon_rpg = true,
    },
    -- Armes de mêlée (NMRiH) : ne permettent pas de mettre en joue, et ne protègent pas
    -- (quelqu'un qui tient une batte peut être mis à genoux par une arme à feu).
    Exclure = {
        tfa_nmrih_bcd = true, tfa_nmrih_bat = true, tfa_nmrih_spade = true, tfa_nmrih_wrench = true,
        tfa_nmrih_cleaver = true, tfa_nmrih_fubar = true, tfa_nmrih_fireaxe = true, tfa_nmrih_hatchet = true,
        tfa_nmrih_kknife = true, tfa_nmrih_machete = true, tfa_nmrih_etool = true, tfa_nmrih_crowbar = true,
        tfa_nmrih_pickaxe = true, tfa_nmrih_asaw = true, tfa_nmrih_sledge = true, tfa_nmrih_chainsaw = true,
        tfa_nmrih_lpipe = true,
        -- 1.2.2 : objets du pack FA:S Misc qui ne sont pas des armes à feu (couteau, machette, trousse, caisse de
        -- munitions, grenade) : ne permettent pas de mettre en joue
        fas2_dv2 = true, fas2_machete = true, fas2_ifak = true, fas2_ammobox = true, fas2_m67 = true,
    },
    Mains   = "lp_mains",    -- seule « arme » tenue à genoux ou attaché (mains vides, addon lp_roleplay)

    -- Prendre ses armes : si lp_inventaire est installé, mêmes armes que celles qui se rangent dans le sac
    -- (jamais l'équipement de base : mains, clés, poche, carte, permis, menottes, sac, outils du staff).
    -- 1.2.0 (05/11) : les armes du MÉTIER et de DOTATION (police, RAID…) se prennent aussi, si ce sont de vraies
    -- armes (bases ci-dessus, liste Armes, mêlée Exclure, ou ArmesMetierEnPlus). Les outils du métier
    -- (mégaphone, herse, bélier, radar, bandage, extincteur…) restent au joueur.
    -- Une arme de métier prise est « saisie » : utilisable, mais ni lâchée (/drop), ni mise au coffre, ni
    -- laissée dans le sac de mort ; perdue à la mort ou au changement de métier de celui qui l'a prise
    -- (sinon : un policier complice reprend son service et redonne des armes à volonté).
    ArmesMetier = true,
    -- Armes du métier hors bases TFA comptées comme armes (le taser et la bombe lacrymogène n'en font PAS partie :
    -- décision du 05/11, « que les armes et armes de mêlée »).
    ArmesMetierEnPlus = {
        weapon_lordi_sledgehammer = true,                       -- masse (mêlée)
        fire_molotov = true, fire_incendiary_grenade = true,    -- Molotov, grenade incendiaire
    },

    ------------------------------------------------------------ animation (client)
    Anim = {
        -- Corps à genoux : pose debout, puis jambes repliées par le script (GenouxJambes).
        -- GenouxJambes = false : la séquence est utilisée telle quelle (lp_reddition_sequences pour en choisir une).
        Genoux        = "idle_all_01",
        GenouxJambes  = true,
        GenouxCuisse  = 0.96,  -- cuisse presque verticale (1 = droite)
        GenouxAvance  = 0.25,  -- genou un peu devant la hanche
        GenouxSol     = 3,     -- épaisseur du genou au sol
        GenouxCheville = 2,    -- cheville légèrement levée
        -- Au sol : corps debout couché face contre terre, puis bras dans le dos.
        Sol       = "idle_all_01",
        SolHauteur = 7,      -- remonte le corps (il est à moitié dans le sol sinon)
        SolRecul   = 34,     -- recule le corps pour le centrer sur la position du joueur
        VueSol     = 14,     -- hauteur des yeux de la personne attachée (accroupi normal : 28)
        TaseSecousse = 0.7,  -- amplitude des convulsions du corps neutralisé (0 : aucune)
        -- Mains en l'air : main = épaule + côté × bras + haut × (avant-bras + bras × HautBras) + devant
        MainsCote   = 0.75,
        MainsHaut   = 0.35,
        MainsDevant = 3,
        -- Bras dans le dos (au sol) : mêmes réglages que les menottes de lp_police si elle est installée
        Dos = { hauteur = 3, recul = 8, ecart = 2, coude = 0.6 },
    },
}


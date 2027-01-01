-- oink.industries
-- lua source: addons/lp_masque/lua/lp_masque/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_masque : configuration (partagé)
---------------------------------------------------------------------------]]
LPMasque.Config = {
    -- modèle (pack de contenu « Liberty Paris - Masque à gaz »)
    Modele = "models/libertyparis/masque/lp_masque_gaz.mdl",

    -- touche par défaut (constante KEY_*). Chaque joueur peut la changer : lp_masque_touche <code>
    -- ou lier une autre touche : bind <touche> lp_masque
    Touche = KEY_H,

    -- durée du geste (mettre / enlever), en secondes ; pas de tir pendant le geste
    DureeGeste = 1.4,
    -- délai minimum entre deux demandes
    Delai = 1.0,

    -- accès : agents EN SERVICE de ces corps (LPPolice.Corps) ou ayant une de ces spécialités
    -- 1.0.4 (29/12) : masque à gaz pour tous les agents (police, commissaires, RAID) ; la spécialité CRS n'existe plus.
    Corps = { raid = true, police = true, commissaire = true },
    Specialites = {},

    -- protection : dégâts considérés comme du gaz (bloqués quand le masque est porté)
    Gaz = {
        -- classe de l'inflicteur, ou arme tenue par l'attaquant
        Classes = {
            cse_ent_shortgasgrenade = true,     -- grenade lacrymogène (lanceur de la police)
            swep_spray = true,                  -- Gazeuse
        },
        Types = DMG_NERVEGAS,                   -- types de dégâts « gaz » (bits DMG_*)
        -- Fichiers des addons de gaz (morceau du chemin, en minuscules). Tout ce qu'ils font subir à un
        -- joueur masqué est neutralisé : dégâts, sons, fondu / flou / couleurs à l'écran, secousses,
        -- effet sonore (DSP). Vérifier avec lp_masque_effets (client) : « GAZ » devant leurs hooks.
        Fichiers = {
            "shortgasgrenade", "tear_launcher", "tear_gas", "teargas", "tear_grenade",
            "gasgrenade", "gas_grenade", "swep_spray",
        },
        -- sons de toux / d'étouffement coupés sur un joueur masqué (morceau du nom du son)
        Sons = { "cough", "toux", "choke", "gasp", "breathe_gas" },
    },

    -- vue sous le masque (client)
    Vue = {
        Assombrir = 0.10,       -- assombrissement de l'image (0 à 1)
        Desaturer = 0.12,       -- perte de couleurs (0 à 1)
        Buee = 0.55,            -- opacité maximale de la buée à l'expiration (0 à 1)
        BueeEffort = 0.85,      -- en courant
        Respiration = 0.45,     -- volume de la respiration (0 = coupée)
    },

    Sons = {
        Debut = "npc/combine_soldier/zipline_clothing1.wav",   -- frottement (sons de Half-Life 2)
        Fin = "npc/combine_soldier/zipline_clothing2.wav",
        Contact = "libertyparis/masque/etancheite.wav",        -- le joint se plaque (pack de contenu)
        Respiration = "libertyparis/masque/respiration.wav",   -- un cycle de 3,6 s (pack de contenu)
        DureeCycle = 3.6,
    },

    -- Placement sur la tête, par modèle de joueur (outil : lp_masque_reglage, superadmin).
    -- avant / gauche / haut : correction en unités par rapport à la position automatique
    -- (centre de la tête calculé depuis les yeux du modèle) ; tangage : inclinaison en degrés ;
    -- echelle : taille ; sangles = false pour les modèles casqués (harnais masqué).
    Reglages = {
        ["*"] = { avant = 0, gauche = 0, haut = 0, tangage = 0, echelle = 1, sangles = true },
        -- ["models/slayxi/hyperion/police/raid/raid1_m.mdl"] = { avant = 0.3, gauche = 0, haut = -0.2, tangage = 0, echelle = 1.05, sangles = false },
    },
}


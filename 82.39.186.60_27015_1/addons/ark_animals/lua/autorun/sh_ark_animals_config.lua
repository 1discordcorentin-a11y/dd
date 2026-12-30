-- oink.industries
-- lua source: addons/ark_animals/lua/autorun/sh_ark_animals_config.lua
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

ARK_Animals = ARK_Animals or {}
ARK_Animals.Config = ARK_Animals.Config or {}

ARK_Animals.Config["tAnimals"] = {

    ["models/slayn/arkaia/arkaia_narutocat/arkaia_narutocat.mdl"] = {
        ["name"] = "Chat",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "idle_all_01",
            ["walk"] = "menu_walk",
            ["walk_alt"] = "menu_walk",
            ["run"] = "noclip",
            ["crouch"] = "cwalk_all",
            ["jump"] = "jump",
        },
    },

    ["models/slayn/arkaia/arkaia_chat1/arkaia_chat1.mdl"] = {
        ["name"] = "Chat Ninja",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 25 + angEye:Forward() * -10
        end,
        ["sSequences"] = {
            ["idle"] = "(sumnj13_sitting_loop) sumnj13_sitting_loop.001",
            ["walk"] = "walk",
            ["walk_alt"] = "walk",
            ["run"] = "run",
            ["crouch"] = "(sumnj13_sitting_loop) sumnj13_sitting_loop.001",
            ["jump"] = "(sumnj13_throw_start) sumnj13_throw_start",
        },
    },

    ["models/slayn/arkaia/arkaia_chat2/arkaia_chat2.mdl"] = {
        ["name"] = "Chat Ninja 2",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 25 + angEye:Forward() * -10
        end,
        ["sSequences"] = {
            ["idle"] = "(sumnj13_sitting_loop) sumnj13_sitting_loop.001",
            ["walk"] = "walk",
            ["walk_alt"] = "walk",
            ["run"] = "run",
            ["crouch"] = "(sumnj13_sitting_loop) sumnj13_sitting_loop.001",
            ["jump"] = "(sumnj13_throw_start) sumnj13_throw_start",
        },
    },

    ["models/slayn/arkaia/arkaia_narutodog/arkaia_narutodog.mdl"] = {
        ["name"] = "Chien",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "idle_all_01",
            ["walk"] = "menu_walk",
            ["walk_alt"] = "menu_walk",
            ["run"] = "noclip",
            ["crouch"] = "cwalk_all",
            ["jump"] = "jump",
        },
    },

    ["models/slayn/arkaia/arkaia_narutopig/arkaia_narutopig.mdl"] = {
        ["name"] = "Cochon",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "idle_all_01",
            ["walk"] = "menu_walk",
            ["walk_alt"] = "menu_walk",
            ["run"] = "noclip",
            ["crouch"] = "cwalk_all",
            ["jump"] = "jump",
        },
    },

    ["models/slayn/arkaia/arkaia_ecureus/arkaia_ecureus.mdl"] = {
        ["name"] = "Ecureuil",
        ["iScale"] = 3,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 25 + angEye:Forward() * -10
        end,
        ["sSequences"] = {
            ["idle"] = "stand (id 0 variation 0)_squirrel2_red",
            ["walk"] = "walk (id 4 variation 0)_squirrel2_red",
            ["walk_alt"] = "walk (id 4 variation 0)_squirrel2_red",
            ["run"] = "run (id 5 variation 0)_squirrel2_red",
            ["crouch"] = "stand (id 0 variation 0)_squirrel2_red",
            ["jump"] = "run (id 5 variation 0)_squirrel2_red",
        },
    },

    ["models/slayn/arkaia/arkaia_serpent3/arkaia_serpent3.mdl"] = {
        ["name"] = "Basilik",
        ["iScale"] = 1,
        ["fPlaybackRate"] = 0.6,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 30 + angEye:Forward() * -20
        end,
        ["sSequences"] = {
            ["idle"] = "sumnj11_run_loop",
            ["walk"] = "run",
            ["walk_alt"] = "run",
            ["run"] = "run",
            ["crouch"] = "sumnj11_run_loop",
            ["jump"] = "sumnj11_run_loop",
        },
    },

    ["models/slayn/arkaia/arkaia_serpent1/arkaia_serpent1.mdl"] = {
        ["name"] = "Basilik 2",
        ["iScale"] = 0.7,
        ["fPlaybackRate"] = 0.6,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 50 + angEye:Forward() * -20
        end,
        ["sSequences"] = {
            ["idle"] = "sumnj11_run_loop",
            ["walk"] = "run",
            ["walk_alt"] = "run",
            ["run"] = "run",
            ["crouch"] = "sumnj11_run_loop",
            ["jump"] = "sumnj11_run_loop",
        },
    },

    ["models/slayn/arkaia/arkaia_serpent2/arkaia_serpent2.mdl"] = {
        ["name"] = "Basilik 3",
        ["iScale"] = 1,
        ["fPlaybackRate"] = 0.6,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -5
        end,
        ["sSequences"] = {
            ["idle"] = "sumnj11_run_loop",
            ["walk"] = "run",
            ["walk_alt"] = "run",
            ["run"] = "run",
            ["crouch"] = "sumnj11_run_loop",
            ["jump"] = "sumnj11_run_loop",
        },
    },

    ["models/slayn/arkaia/arkaia_eto_monkey/arkaia_eto_monkey.mdl"] = {
        ["name"] = "Singe",
        ["fPlaybackRate"] = 1,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 20 + angEye:Forward() * -20
        end,
        ["sSequences"] = {
            ["idle"] = "idle2",
            ["walk"] = "run",
            ["walk_alt"] = "walk",
            ["run"] = "run",
            ["crouch"] = "sumnj11_run_loop",
            ["jump"] = "jump",
        },
    },

    ["models/slayn/arkaia/arkaia_katsuyu/arkaia_katsuyu.mdl"] = {
        ["name"] = "Limace",
        ["iScale"] = 0.6,
        ["fPlaybackRate"] = 0.6,
        -- Le modele historique n'a ni Walk ni Run. Son premier clip est une
        -- attaque tournante ; le repli garde un vrai repos avant la mise a jour du pack.
        ["sSequenceFallback"] = "Katsuyu_Idle_Loop.smd",
        ["bNoJumpAnimation"] = true,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * -45 + angEye:Forward() * -20
        end,
        ["sSequences"] = {
            ["idle"] = "repos_calme",
            ["walk"] = "ramper",
            ["walk_alt"] = "ramper",
            ["run"] = "ramper",
            ["crouch"] = "repos_bas",
            ["crouch_walk"] = "ramper_bas",
        },
    },

    ["models/slayn/arkaia/arkaia_scorpion/arkaia_scorpion.mdl"] = {
        ["name"] = "Scorpion",
        ["iScale"] = 0.4,
        ["fPlaybackRate"] = 1,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -10
        end,
        ["sSequences"] = {
            ["idle"] = "scorpionidle",
            ["walk"] = "run",
            ["walk_alt"] = "scorpion_run_base",
            ["run"] = "scorpionrun",
            ["crouch"] = "scorpionidle",
            ["jump"] = "scorpionidle",
        },
    },

    ["models/slayn/arkaia/arkaia_spider/arkaia_spider.mdl"] = {
        ["name"] = "Araignee",
        ["iScale"] = 0.4,
        ["iZOffset"] = 12,
        ["iAngleOffset"] = 3,
        ["fPlaybackRate"] = 0.6,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 60 + angEye:Forward() * -60
        end,
        ["sSequences"] = {
            ["idle"] = "5kdmawsnut0 (5spdbod1)",
            ["walk"] = "5kdmawsrun1 (5spdbod1)",
            ["walk_alt"] = "5kdmawsrun1 (5spdbod1)",
            ["run"] = "5kdmawsrun1 (5spdbod1)",
            ["crouch"] = "5kdmawsnut0 (5spdbod1)",
            ["jump"] = "5kdmawsatk02 (5spdbod1)",
        },
    },

    ["models/slayn/arkaia/arkaia_salamandre/arkaia_salamandre.mdl"] = {
        ["name"] = "Salamandre",
        ["fPlaybackRate"] = 1,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 50 + angEye:Forward() * -20
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "walk",
            ["walk_alt"] = "walk",
            ["run"] = "walk",
            ["crouch"] = "idle",
            ["jump"] = "beaten_front",
        },
    },

    ["models/slayn/arkaia/arkaia_baku/arkaia_baku.mdl"] = {
        ["name"] = "Tapir",
        ["iScale"] = 0.5,
        ["fPlaybackRate"] = 1,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 50 + angEye:Forward() * -20
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "walk",
            ["walk_alt"] = "walk",
            ["run"] = "walk",
            ["crouch"] = "sits",
            ["jump"] = "walk",
        },
    },

    ["models/slayn/arkaia/arkaia_tortue/arkaia_tortue.mdl"] = {
        ["name"] = "Tortue",
        ["fPlaybackRate"] = 1,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 90 + angEye:Forward() * -20
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "walk",
            ["walk_alt"] = "walk",
            ["run"] = "walk",
            ["crouch"] = "idle",
            ["jump"] = "idle",
        },
    },

    ["models/slayn/arkaia/arkaia_hawk_anim/arkaia_hawk_anim.mdl"] = {
        ["name"] = "Aigle",
        ["iScale"] = 0.15,
        ["iZOffset"] = 70,
        ["fPlaybackRate"] = 1.5,
        ["bShoulderPerch"] = true,
        ["iPerchDelay"] = 0.5,
        ["fStationaryThreshold"] = 1,
        ["vecShoulderOffset"] = Vector(3, 1.8, -1),
        ["angShoulderOffset"] = Angle(80, 90, -20),
        ["sShoulderBone"] = "ValveBiped.Bip01_R_Clavicle",
        ["fPerchArrivalDist"] = 4,
        ["fPerchApproachSpeed"] = 1.5,
        ["sPerchApproachSequence"] = "hawk_run_loop00.smd",
        ["sPerchedSequence"] = "idle",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 20 + angEye:Forward() * 0
        end,
        ["sSequences"] = {
            ["idle"] = "hawk_run_loop00.smd",
            ["walk"] = "hawk_run_loop00.smd",
            ["walk_alt"] = "hawk_run_loop00.smd",
            ["run"] = "hawk_wlk00.smd",
            ["crouch"] = "hawk_run_loop00.smd",
            ["jump"] = "hawk_wlk00.smd",
        },
    },

    ["models/slayn/arkaia/arkaia_ghost_no_hat_s/arkaia_ghost_no_hat_s.mdl"] = {
        ["name"] = "Fantome Rose",
        ["iScale"] = 1,
        ["iZOffset"] = -20,
        ["fPlaybackRate"] = 0.7,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * 0
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "idle",
            ["walk_alt"] = "idle",
            ["run"] = "idle",
            ["crouch"] = "idle",
            ["jump"] = "idle",
        },
    },

    -- Fantôme de Noël (Avent 12/2026, 2e vague) : clone du Fantôme (même maillage, même animation), drap rouge
    -- semé de flocons d'or. Mêmes réglages que le Fantôme.
    ["models/slayn/arkaia/arkaia_avent_ghost1/arkaia_avent_ghost1.mdl"] = {
        ["name"] = "Fantome de Noel",
        ["iScale"] = 1,
        ["iZOffset"] = -20,
        ["fPlaybackRate"] = 0.7,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * 0
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "idle",
            ["walk_alt"] = "idle",
            ["run"] = "idle",
            ["crouch"] = "idle",
            ["jump"] = "idle",
        },
    },

    ["models/slayn/arkaia/arkaia_ghost_no_hat/arkaia_ghost_no_hat.mdl"] = {
        ["name"] = "Fantome",
        ["iScale"] = 1,
        ["iZOffset"] = -20,
        ["fPlaybackRate"] = 0.7,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * 0
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "idle",
            ["walk_alt"] = "idle",
            ["run"] = "idle",
            ["crouch"] = "idle",
            ["jump"] = "idle",
        },
    },

    ["models/slayn/arkaia/arkaia_chiken_2/arkaia_chiken_2.mdl"] = {
        ["name"] = "Poulet",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "chicken_idle00.smd",
            ["walk"] = "chicken_wlk00.smd",
            ["walk_alt"] = "chicken_wlk00.smd",
            ["run"] = "chicken_wlk00.smd",
            ["crouch"] = "chicken_idle00.smd",
            ["jump"] = "chicken_idle00.smd",
        },
    },

    ["models/slayn/arkaia/arkaia_rabbit_escape/arkaia_rabbit_escape.mdl"] = {
        ["name"] = "Lapin",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "menu_walk",
            ["walk_alt"] = "menu_walk",
            ["run"] = "courrir",
            ["crouch"] = "cwalk_all",
            ["jump"] = "jump",
        },
    },

    ["models/slayn/arkaia/arkaia_gamaken/arkaia_gamaken.mdl"] = {
        ["name"] = "Crapaud Guerrier",
        ["iScale"] = 0.3,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 60 + angEye:Forward() * -50
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "menu_walk",
            ["walk_alt"] = "menu_walk",
            ["run"] = "courrir",
            ["crouch"] = "cwalk_all",
            ["jump"] = "jump",
        },
    },

    ["models/slayn/arkaia/arkaia_gamaken_noweapons/arkaia_gamaken_noweapons.mdl"] = {
        ["name"] = "Crapaud Normal",
        ["iScale"] = 0.3,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 60 + angEye:Forward() * -50
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "menu_walk",
            ["walk_alt"] = "menu_walk",
            ["run"] = "jump",
            ["crouch"] = "cwalk_all",
            ["jump"] = "jump",
        },
    },

    ["models/arkaia/slayn/1/gamabunta/gamabunta.mdl"] = {
        ["name"] = "Gamabunta",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "run",
            ["walk_alt"] = "run",
            ["run"] = "run",
            ["crouch"] = "idle",
            ["jump"] = "jump",
        },
    },

    ["models/slayn/arkaia/arkaia_aoda_white/arkaia_aoda_white.mdl"] = {
        ["name"] = "Serpent Ermite",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "aoda_idle_loop.smd",
            ["walk"] = "aoda_run_loop.smd",
            ["walk_alt"] = "aoda_run_loop.smd",
            ["run"] = "aoda_run_loop.smd",
            ["crouch"] = "aoda_idle_loop.smd",
            ["jump"] = "aoda_attack_cmb_00.smd",
        },
    },

    ["models/slayn/arkaia/arkaia_aoda2/arkaia_aoda2.mdl"] = {
        ["name"] = "Serpent Ermite 2",
        ["fPlaybackRate"] = 0.6,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "aoda_idle_loop.smd",
            ["walk"] = "run",
            ["walk_alt"] = "run",
            ["run"] = "run",
            ["crouch"] = "aoda_handseal_recoverychakra_loop.smd",
            ["jump"] = "aoda_etc_appearance.smd",
        },
    },

    ["models/slayn/arkaia/arkaia_frog2/arkaia_frog2.mdl"] = {
        ["name"] = "Petit Crapaud",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "ragdoll",
            ["walk"] = "ragdoll",
            ["walk_alt"] = "ragdoll",
            ["run"] = "ragdoll",
            ["crouch"] = "ragdoll",
            ["jump"] = "ragdoll",
        },
    },

    ["models/slayn/arkaia/arkaia_niingame/arkaia_niingame.mdl"] = {
        ["name"] = "Ningame",
        ["iScale"] = 0.5,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "ragdoll",
            ["walk"] = "walk",
            ["walk_alt"] = "walk",
            ["run"] = "run",
            ["crouch"] = "ragdoll",
            ["jump"] = "ragdoll",
        },
    },

    ["models/slayn/arkaia/arkaia_furet_v2/arkaia_furet_v2.mdl"] = {
        ["name"] = "Furet Ninja",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "walk",
            ["walk_alt"] = "walk",
            ["run"] = "run",
            ["crouch"] = "sit",
            ["jump"] = "jump",
        },
    },

    ["models/slayn/arkaia/arkaia_furetprout2/arkaia_furetprout2.mdl"] = {
        ["name"] = "Furet Ninja Noir",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "walk",
            ["walk_alt"] = "walk",
            ["run"] = "run",
            ["crouch"] = "sit",
            ["jump"] = "jump",
        },
    },

    ["models/slayn/arkaia/arkaia_kakuzumonstre3_fix/arkaia_kakuzumonstre3_fix.mdl"] = {
        ["name"] = "Monstre Kakuzu 1",
        ["iScale"] = 0.15,
        ["iZOffset"] = 64,
        ["fPlaybackRate"] = 0.7,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 30 + angEye:Forward() * 0
        end,
        ["sSequences"] = {
            ["idle"] = "fly",
            ["walk"] = "fly",
            ["walk_alt"] = "fly",
            ["run"] = "fly",
            ["crouch"] = "fly",
            ["jump"] = "fly",
        },
    },

    ["models/slayn/arkaia/arkaia_kakuzumonstre2_fix/arkaia_kakuzumonstre2_fix.mdl"] = {
        ["name"] = "Monstre Kakuzu 2",
        ["iScale"] = 0.7,
        ["fPlaybackRate"] = 1,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 60 + angEye:Forward() * -20
        end,
        ["sSequences"] = {
            ["idle"] = "d92_ninjutsu_d92nj1_idle_d92_zon_1",
            ["walk"] = "walk",
            ["walk_alt"] = "walk",
            ["run"] = "run",
            ["crouch"] = "d92_ninjutsu_d92nj1_idle_d92_zon_1",
            ["jump"] = "d92_ninjutsu_d92nj1_idle_d92_zon_1",
        },
    },

    ["models/fire_model/arkaia/pet/zero/fire_zero_mokuton_pet.mdl"] = {
        ["name"] = "Golem de Mokuton",
        ["iScale"] = 0.5,
        ["fPlaybackRate"] = 1,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "fire_zero_mokuton_pet_idle",
            ["walk"] = "fire_zero_mokuton_pet_walk",
            ["walk_alt"] = "fire_zero_mokuton_pet_walk",
            ["run"] = "fire_zero_mokuton_pet_run",
            ["crouch"] = "fire_zero_mokuton_pet_idle",
            ["jump"] = "fire_zero_mokuton_pet_roar",
        },
    },

    -- Renne de Noël (calendrier de l'Avent, décembre 2026). Modèle « Day 6 - Reindeer » de Lilly!
    -- (LillyanneTr), Sketchfab, CC BY 4.0. Séquences compilées pour Arkaïa : idle (celle du modèle),
    -- walk, run et jump (faites sur son squelette).
    ["models/slayn/arkaia/arkaia_avent_renne/arkaia_avent_renne.mdl"] = {
        ["name"] = "Renne de Noël",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "idle",
            ["walk"] = "walk",
            ["walk_alt"] = "walk",
            ["run"] = "run",
            ["crouch"] = "idle",
            ["jump"] = "jump",
        },
    },

    -- Harfang des Neiges (décembre 2026). Modèle « Day 20 - Snowy Owl » de Lilly! (LillyanneTr), Sketchfab,
    -- CC BY 4.0. Séquences : « vol » (celle du modèle) et « perche » (ailes repliées, tête qui tourne, faite pour
    -- Arkaïa). Il vole à côté de son maître et se pose sur l'épaule droite dès qu'il s'arrête, comme l'Aigle.
    -- Décalages d'épaule mesurés au banc (os de la clavicule droite) : origine du modèle = sous ses serres.
    ["models/slayn/arkaia/arkaia_avent_harfang/arkaia_avent_harfang.mdl"] = {
        ["name"] = "Harfang des Neiges",
        ["iZOffset"] = 55,
        ["bShoulderPerch"] = true,
        ["iPerchDelay"] = 1,
        ["fStationaryThreshold"] = 1,
        -- calculés au banc le 02/12 (WorldToLocal du point entre clavicule et bras, 3 u plus haut, debout et
        -- tourné comme le joueur) : posé droit, cap à 4° de celui du joueur
        ["vecShoulderOffset"] = Vector(2.83, 2.85, 0.93),
        ["angShoulderOffset"] = Angle(54.2, 156.9, 58.1),
        ["sShoulderBone"] = "ValveBiped.Bip01_R_Clavicle",
        ["fPerchArrivalDist"] = 4,
        ["fPerchApproachSpeed"] = 1.5,
        ["sPerchApproachSequence"] = "vol",
        ["sPerchedSequence"] = "perche",
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 30 + angEye:Forward() * -10
        end,
        ["sSequences"] = {
            ["idle"] = "vol",
            ["walk"] = "vol",
            ["walk_alt"] = "vol",
            ["run"] = "vol",
            ["crouch"] = "vol",
            ["jump"] = "vol",
        },
    },

    -- Husky de Noël (calendrier de l'Avent, case 24, décembre 2026). Fait pour Arkaïa à partir du Chien du jeu
    -- (arkaia_narutodog) : même squelette, ses animations sont reprises par $includemodel ; pelage de husky,
    -- oreilles droites, écharpe tricotée, grelot doré et paquets-cadeaux modelés. Un peu plus petit que le Chien.
    ["models/slayn/arkaia/arkaia_avent_husky/arkaia_avent_husky.mdl"] = {
        ["name"] = "Husky de Noël",
        ["iScale"] = 0.8,
        ["fnPosOffset"] = function(pPlayer)
            local angEye = pPlayer:EyeAngles()
            angEye.x = 0
            return angEye:Right() * 40 + angEye:Forward() * -40
        end,
        ["sSequences"] = {
            ["idle"] = "idle_all_01",
            ["walk"] = "menu_walk",
            ["walk_alt"] = "menu_walk",
            ["run"] = "noclip",
            ["crouch"] = "cwalk_all",
            ["jump"] = "jump",
        },
    },
}


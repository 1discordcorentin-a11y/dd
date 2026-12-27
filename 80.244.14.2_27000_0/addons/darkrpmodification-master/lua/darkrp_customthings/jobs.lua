-- oink.industries
-- lua source: addons/darkrpmodification-master/lua/darkrp_customthings/jobs.lua
--[[---------------------------------------------------------------------------
DarkRP custom jobs
---------------------------------------------------------------------------
This file contains your custom jobs.
This file should also contain jobs from DarkRP that you edited.

Note: If you want to edit a default DarkRP job, first disable it in darkrp_config/disabled_defaults.lua
      Once you've done that, copy and paste the job to this file and edit it.

The default jobs can be found here:
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/jobrelated.lua

For examples and explanation please visit this wiki page:
https://darkrp.miraheze.org/wiki/DarkRP:CustomJobFields

Add your custom jobs under the following line:
---------------------------------------------------------------------------]]

TEAM_HABITANT = DarkRP.createJob("Habitant", {
    color = Color(50, 180, 50, 255),
    model = {
        "models/player/Group01/male_01.mdl",
        "models/player/Group01/male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/male_04.mdl",
        "models/player/Group01/male_05.mdl",
        "models/player/Group01/male_06.mdl",
        "models/player/Group01/male_07.mdl",
        "models/player/Group01/male_08.mdl",
        "models/player/Group01/male_09.mdl",
        "models/player/Group01/female_01.mdl",
        "models/player/Group01/female_02.mdl",
        "models/player/Group01/female_03.mdl",
        "models/player/Group01/female_04.mdl",
        "models/player/Group01/female_06.mdl"
    },
    description = [[
        Habitant de la ville, libre de mener une vie
        legale ou illegale dans le respect du reglement RP.
    ]],
    weapons = {
        "weapon_fists",
        "idcard",
        "weapon_empty_hands"
    },
    command = "habitant",
    max = 0,
    salary = 25,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citoyens",
})

TEAM_ASVP = DarkRP.createJob("ASVP", {
    color = Color(80, 120, 180),
    model = {
        "models/player/bankguard/male_01.mdl",
        "models/player/bankguard/male_06.mdl",
        "models/player/bankguard/male_08.mdl",
        "models/player/bankguard/male_07.mdl",
    },
    description = [[
        Vous êtes un agent de surveillance de la voie publique.
        Vous surveillez la voie publique et verbalisez les
        infractions, notamment celles liées au stationnement.
        Toute interpellation directe est interdite.
        Vous devez contacter la police en cas de danger.
    ]],
    weapons = {
        "weapon_fists",
        "weapon_empty_hands",
        "weapon_rpt_finebook",
        "idcard",
        "aradio"
    },
    command = "asvp",
    max = 4,
    salary = 600,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Forces de l'ordre"
})

TEAM_POLICEMUNICIPALE = DarkRP.createJob("Police Municipale", {
    color = Color(30, 100, 180, 255),
    model = {
        "models/player/dpd/municipal_v2/male/male_01.mdl",
        "models/player/dpd/municipal_v2/male/male_02.mdl",
        "models/player/dpd/municipal_v2/male/male_03.mdl",
        "models/player/dpd/municipal_v2/male/male_04.mdl",
        "models/player/dpd/municipal_v2/male/male_05.mdl",
        "models/player/dpd/municipal_v2/male/male_06.mdl",
        "models/player/dpd/municipal_v2/male/male_09.mdl"
    },
    description = [[Vous assurez la sécurité des habitants, veillez au respect du code de la route, effectuez des patrouilles et intervenez en cas de troubles à l'ordre public.]],
    weapons = {
        "weapon_rpt_handcuff",
        "weapon_rpt_stungun",
        "weapon_rpt_finebook",
        "weapon_rpt_wrench",
        "idcard",
        "weaponchecker",
        "aradio"
    },
    command = "policemunicipale",
    max = 6,
    salary = 150,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Forces de l'ordre"
})

TEAM_POLICENATIONALE = DarkRP.createJob("Police Nationale", {
    color = Color(20, 50, 130, 255),
    model = {
        "models/player/portal/f_police.mdl",
        "models/player/portal/f_police2.mdl",
        "models/player/portal/f_police3_armor.mdl",
        "models/player/portal/f_police4_armor.mdl",
        "models/fear/player/portal/male_6.mdl",
        "models/fear/player/portal/male_1.mdl"
    },
    description = [[Vous assurez la protection des habitants, luttez contre la criminalite, effectuez des patrouilles, des controles d'identite et procedez aux arrestations dans le respect des lois.]],
    weapons = {
        "weapon_rpt_handcuff",
        "weapon_rpt_stungun",
        "weapon_rpt_finebook",
        "vc_spikestrip_wep",
        "m9k_glock",
        "pass_police_nationale",
        "weaponchecker",
        "aradio"
    },
    command = "policenationale",
    max = 8,
    salary = 250,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Forces de l'ordre",
    customCheck = function(ply)
        return ply:IsAdmin()
            or ply:GetNWInt("ParisRP_Playtime", 0) >= 7200
    end,
    CustomCheckFailMsg = "Vous devez avoir 2 heures de jeu minimum."
})

TEAM_CRS = DarkRP.createJob("CRS", {
    color = Color(35, 45, 65, 255),
    model = {
        "models/bloocobalt/player/l4d/riot_01.mdl",
        "models/bloocobalt/player/l4d/riot_02.mdl",
        "models/bloocobalt/player/l4d/riot_03.mdl",
        "models/bloocobalt/player/l4d/riot_04.mdl",
        "models/bloocobalt/player/l4d/riot_05.mdl",
        "models/bloocobalt/player/l4d/riot_09.mdl"
    },
    description = [[Vous assurez le maintien de l'ordre, la gestion des manifestations, la securisation des evenements et intervenez en renfort de la Police Nationale.]],
    weapons = {
        "weapon_rpt_handcuff",
        "weapon_rpt_stungun",
        "m9k_glock",
        "vc_spikestrip_wep",
        "m9k_mp7",
        "pass_police_nationale",
        "weaponchecker",
        "stunstick",
        "aradio"
    },
    command = "crs",
    max = 6,
    salary = 40000,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Forces de l'ordre",
            customCheck = function(ply)
        return table.HasValue({
            "vip",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier est réservé aux VIP et au staff."
})

TEAM_BAC = DarkRP.createJob("Brigade anticriminalite (BAC)", {
    color = Color(45, 45, 45, 255),
    model = {
        "models/player/Group01/male_01.mdl",
        "models/player/Group01/male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/male_04.mdl",
        "models/player/Group01/male_05.mdl",
        "models/player/Group01/male_06.mdl",
        "models/player/Group01/male_07.mdl",
        "models/player/Group01/male_08.mdl",
        "models/player/Group01/male_09.mdl",
        "models/player/Group01/female_01.mdl",
        "models/player/Group01/female_02.mdl",
        "models/player/Group01/female_03.mdl",
        "models/player/Group01/female_04.mdl",
        "models/player/Group01/female_06.mdl"
    },
    description = [[
        Vous intervenez en civil pour lutter contre
        la criminalite, les trafics et la delinquance.
        Vous effectuez des surveillances, des filatures
        et des interpellations en toute discretion.
    ]],
    weapons = {
        "weapon_rpt_handcuff",
        "weapon_rpt_stungun",
        "pass_police_nationale",
        "weaponchecker",
        "weapon_rpw_binoculars_nvg",
        "m9k_hk45",
        "vc_spikestrip_wep",
        "m9k_honeybadger",
        "m9k_m3",
        "weapon_fists",
        "aradio"
    },
    command = "bac",
    max = 4,
    salary = 40000,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Forces de l'ordre",
            customCheck = function(ply)
        return table.HasValue({
            "vip",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier est réservé aux VIP et au staff."
})

TEAM_BRI = DarkRP.createJob("Brigade de recherche et d'intervention (BRI)", {
    color = Color(25, 25, 25, 255),
    model = {
        "models/furious/player/policeint/policeint_male_01.mdl",
        "models/furious/player/policeint/policeint_male_02.mdl",
        "models/furious/player/policeint/policeint_male_03.mdl",
        "models/furious/player/policeint/policeint_male_04.mdl",
        "models/furious/player/policeint/policeint_male_05.mdl",
        "models/furious/player/policeint/policeint_male_06.mdl",
        "models/furious/player/policeint/policeint_male_07.mdl",
        "models/furious/player/policeint/policeint_male_09.mdl"
    },
    description = [[
        Vous intervenez lors des situations a haut risque,
        des prises d'otages et des arrestations dangereuses.
        Vous luttez contre la criminalite organisee et
        intervenez en renfort des forces de l'ordre.
    ]],
    weapons = {
        "weapon_rpt_handcuff",
        "weapon_rpt_stungun",
        "pass_police_nationale",
        "weaponchecker",
        "weapon_rpw_binoculars_nvg",
        "m9k_hk45",
        "m9k_honeybadger",
        "m9k_m3",
        "weapon_fists",
        "m9k_scar",
        "m9k_m60",
        "aradio"
    },
    command = "bri",
    max = 8,
    salary = 2000,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Forces de l'ordre",
    customCheck = function(ply)
         return ply:IsAdmin()
            or ply:GetNWInt("ParisRP_Playtime", 0) >= 21600
    end,
    CustomCheckFailMsg = "Vous devez avoir 6 heures de jeu minimum."})

TEAM_RESPONSABLEGENERAL = DarkRP.createJob("Responsable general", {
    color = Color(20, 40, 80, 255),
    model = {
        "models/player/police_agent/male_03_agent.mdl",
        "models/player/police_agent/male_04_agent.mdl",
        "models/player/police_agent/male_05_agent.mdl"
    },
    description = [[
        Vous etes le second du commissaire.
        Vous supervisez l'ensemble des forces de l'ordre,
        coordonnez les differentes brigades et veillez
        au respect des procedures policieres.
        Vous assurez le commandement en l'absence du commissaire.
    ]],
    weapons = {
        "weapon_rpt_handcuff",
        "weapon_rpt_stungun",
        "pass_police_nationale",
        "weaponchecker",
        "weapon_rpw_binoculars_nvg",
        "m9k_hk45",
        "vc_spikestrip_wep",
        "m9k_honeybadger",
        "m9k_m3",
        "weapon_fists",
        "aradio"
    },
    command = "responsablegeneral",
    max = 3,
    salary = 40000,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Forces de l'ordre",
            customCheck = function(ply)
        return table.HasValue({
            "vip",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier est réservé aux VIP et au staff."
})

TEAM_COMMISSAIRE = DarkRP.createJob("Commissaire", {
    color = Color(15, 25, 60, 255),
    model = {
        "models/portal2/patrol_08.mdl"
    },
    description = [[
        Vous dirigez l'ensemble des forces de l'ordre.
        Vous supervisez les responsables generaux,
        coordonnez les operations policieres et veillez
        au respect de la hierarchie et des procedures.
        Vous detenez la plus haute autorite policiere.
    ]],
    weapons = {
        "weapon_rpt_handcuff",
        "weapon_rpt_stungun",
        "pass_police_nationale",
        "weaponchecker",
        "vc_spikestrip_wep",
        "weapon_rpw_binoculars_nvg",
        "m9k_hk45",
        "m9k_honeybadger",
        "m9k_m3",
        "weapon_fists",
        "aradio"
    },
    command = "commissaire",
    max = 1,
    salary = 50000,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Forces de l'ordre",
        customCheck = function(ply)
        return table.HasValue({
            "vip",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier est réservé aux VIP et au staff."
})

TEAM_VENDEURARMES = DarkRP.createJob("Vendeur d'armes", {
    color = Color(120, 80, 40, 255),
    model = {
        "models/player/Group01/male_01.mdl",
        "models/player/Group01/male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/male_04.mdl",
        "models/player/Group01/male_05.mdl",
        "models/player/Group01/male_06.mdl",
        "models/player/Group01/male_07.mdl",
        "models/player/Group01/male_08.mdl",
        "models/player/Group01/male_09.mdl",
        "models/player/Group01/female_01.mdl",
        "models/player/Group01/female_02.mdl",
        "models/player/Group01/female_03.mdl",
        "models/player/Group01/female_04.mdl",
        "models/player/Group01/female_06.mdl"
    },
    description = [[
        Vous vendez des armes illégalement c'est interdit en ville sauf pour les forces de l'ordres
        rester discret et ne vous faite pas arreter!
    ]],
    weapons = {"idcard", "weapon_fists"},
    command = "vendeurarmes",
    max = 2,
    salary = 1000,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citoyens",

    customCheck = function(ply)
        return ply:IsAdmin() or
            ply:GetNWInt("ParisRP_Playtime", 0) >= 3600
    end,

    CustomCheckFailMsg = "Vous devez avoir 1 heure de jeu minimum.",
})

TEAM_VOLEUR = DarkRP.createJob("Voleur", {
    color = Color(80, 80, 80, 255),
    model = {
        "models/player/Group01/male_01.mdl",
        "models/player/Group01/male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/male_04.mdl",
        "models/player/Group01/male_05.mdl",
        "models/player/Group01/male_06.mdl",
        "models/player/Group01/male_07.mdl",
        "models/player/Group01/male_08.mdl",
        "models/player/Group01/male_09.mdl",
        "models/player/Group01/female_01.mdl",
        "models/player/Group01/female_02.mdl",
        "models/player/Group01/female_03.mdl",
        "models/player/Group01/female_04.mdl",
        "models/player/Group01/female_06.mdl"
    },
    description = [[
        Vous vivez de vols et de cambriolages.
        Vous devez gagner votre argent par vos propres moyens.
        Attention aux forces de l'ordre !
    ]],
    weapons = {
        "idcard",
        "weapon_fists",
        "lockpick",
        "csgo_bowie_ultraviolet"
    },
    command = "voleur",
    max = 5,
    salary = 0,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citoyens"
})

TEAM_MANIFESTANT = DarkRP.createJob("Manifestant", {
    color = Color(230, 150, 30, 255),
    model = {
        "models/player/Group01/male_01.mdl",
        "models/player/Group01/male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/male_04.mdl",
        "models/player/Group01/male_05.mdl",
        "models/player/Group01/male_06.mdl",
        "models/player/Group01/male_07.mdl",
        "models/player/Group01/male_08.mdl",
        "models/player/Group01/male_09.mdl",
        "models/player/Group01/female_01.mdl",
        "models/player/Group01/female_02.mdl",
        "models/player/Group01/female_03.mdl",
        "models/player/Group01/female_04.mdl",
        "models/player/Group01/female_06.mdl"
    },
    description = [[
        Organisez des manifestations, rassemblez les habitants
        et faites entendre vos revendications.Jetez des saleté sur les CRS
        Respectez les regles RP et assumez les consequences
        de vos actions.
    ]],
    weapons = {
        "idcard",
        "weapon_fists",
        "weapon_bugbait"
    },
    command = "manifestant",
    max = 10,
    salary = 50,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citoyens",
        customCheck = function(ply)
        return table.HasValue({
            "vip",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier est réservé aux VIP et au staff."
})

TEAM_UBER = DarkRP.createJob("Chauffeur Uber", {
    color = Color(60, 60, 60),
    model = {
        "models/player/Group01/male_01.mdl",
        "models/player/Group01/male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/male_04.mdl",
        "models/player/Group01/female_01.mdl",
        "models/player/Group01/female_02.mdl"
    },
    description = [[
        Transportez les habitants de Paris RP.
        Fixez vos tarifs en fonction des trajets.
        Respectez le code de la route et assurez
        la securite de vos clients.
    ]],
    weapons = {
        "weapon_fists",
        "idcard"
    },
    command = "uber",
    max = 4,
    salary = 50,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citizens"
})

TEAM_MAYOR = DarkRP.createJob("Maire", {
    color = Color(80, 40, 130),
    model = {
        "models/suits/male_01_mayor.mdl",
        "models/suits/female_01_mayor.mdl",
        "models/suits/male_07_mayor.mdl"
    },
    description = [[
        Administrez la ville de Paris RP.
        Representez les habitants, prenez des decisions
        pour ameliorer la ville et veillez au bon
        fonctionnement des services publics.
        Si vous instaurez une dictature, vous devez
        obtenir l'accord des forces de l'ordre.
    ]],
    weapons = {
        "weapon_fists",
        "idcard"
    },
    command = "mayor",
    max = 1,
    salary = 10000,
    admin = 0,
    vote = true,
    hasLicense = true,
    mayor = true,
    category = "Citizens"
})

TEAM_ARMURIERPOLICE = DarkRP.createJob("Armurier de la police", {
    color = Color(30, 60, 130),
    model = {
        "models/player/nypd/cop_09.mdl",
        "models/player/femalecop1.mdl"
    },
    description = [[
        Fournissez les armes, les munitions et les
        gilets pare-balles aux forces de l'ordre.
        Assurez la securite du commissariat et des armes.
        Appelez des renforts si necessaire.
        Il est interdit de vendre du materiel aux civils.
    ]],
    weapons = {
        "weapon_rpt_handcuff",
        "weapon_rpt_stungun",
        "weapon_rpt_finebook",
        "m9k_glock",
        "pass_police_nationale",
        "weaponchecker"
    },
    command = "armurierpolice",
    max = 2,
    salary = 40000,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Forces de l'ordre",
    customCheck = function(ply)
        return table.HasValue({
            "vip",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier est réservé aux VIP et au staff."
})

TEAM_SECURITE = DarkRP.createJob("Agent de sécurité", {
    color = Color(50, 50, 50, 255),
    model = {
        "models/armacham/security/guard_1.mdl",
        "models/armacham/security/guard_2.mdl",
        "models/armacham/security/guard_3.mdl",
        "models/armacham/security/guard_4.mdl",
        "models/armacham/security/guard_5.mdl",
        "models/armacham/security/guard_6.mdl",
        "models/armacham/security/guard_7.mdl",
        "models/armacham/security/guard_8.mdl",
        "models/armacham/security/guard_9.mdl"
    },
    description = [[
        Assurez la sécurité des commerces, entreprises
        et propriétés privées. Protégez vos clients,
        surveillez les lieux et contactez les forces
        de l'ordre en cas de danger.
        Sortez votre arme uniquement en cas de danger imminent.
    ]],
    weapons = {
        "weapon_fists",
        "m9k_colt1911",
        "idcard",
        "weaponchecker"
    },
    command = "agentsecurite",
    max = 5,
    salary = 100,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Citizens",
    customCheck = function(ply)
        return ply:GetNWInt("ParisRP_Playtime", 0) >= 2700
    end,
    CustomCheckFailMsg = "Vous devez avoir 45 minutes de jeu."
})

TEAM_BANQUIER = DarkRP.createJob("Banquier", {
    color = Color(180, 150, 50, 255),
    model = {
        "models/sentry/suanro/male_07_openpm.mdl",
        "models/sentry/suanro/male_09_shirt_tiepm.mdl"
    },
    description = [[
        Gérez les finances de vos clients, sécurisez
        les dépôts d'argent et assurez le bon
        fonctionnement de votre banque.
        En cas de braquage, coopérez et contactez
        les forces de l'ordre dès que possible.
    ]],
    weapons = {
        "idcard",
        "weapon_fists"
    },
    command = "banquier",
    max = 2,
    salary = 10000,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citizens"
})

TEAM_AGENTMAIRE = DarkRP.createJob("Agent du maire", {
    color = Color(40, 40, 80, 255),
    model = {
        "models/sentry/suanro/male_01_open_tiepm.mdl",
        "models/sentry/suanro/male_02_closed_coat_tiepm.mdl",
        "models/sentry/suanro/male_03_open_waistcoatpm.mdl"
    },
    description = [[
        Assurez la protection rapprochée du maire.
        Sécurisez son bureau situé au commissariat,
        contrôlez les accès et accompagnez le maire
        lors de ses déplacements.
        Sortez votre arme uniquement en cas de danger imminent.
    ]],
    weapons = {
        "idcard",
        "weapon_fists",
        "m9k_colt1911",
        "weaponchecker"
    },
    command = "agentmaire",
    max = 4,
    salary = 6000,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Citizens",
    customCheck = function(ply)
        return ply:GetNWInt("ParisRP_Playtime", 0) >= 3600
    end,
    CustomCheckFailMsg = "Vous devez avoir 1 heure de jeu."
})

TEAM_DZMAFIA = DarkRP.createJob("DZ Mafia", {
    color = Color(80, 20, 20, 255),
    model = {
        "models/player/phoenix.mdl",
        "models/player/arctic.mdl"
    },
    description = [[
        Vous appartenez a la DZ Mafia, une organisation criminelle.
        Votre clan ennemi est le clan Yoda.
        Vous ne pouvez pas vous promener librement en ville, car les forces de l'ordre vous identifieront immediatement.
        Developpez votre influence tout en respectant les regles du RP.
    ]],
    weapons = {
        "m9k_ak47",
        "m9k_winchester73",
        "m9k_pkm",
        "weapon_fists",
        "m9k_sig_p229r",
        "weapon_rpt_handcuff",
        "weaponchecker"
    },
    command = "dzmafia",
    max = 10,
    salary = 50000,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citizens",
        customCheck = function(ply)
        return table.HasValue({
            "vip",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier est réservé aux VIP et au staff."
})

TEAM_CLANYODA = DarkRP.createJob("Clan Yoda", {
    color = Color(80, 120, 40, 255),
    model = {
        "models/player/guerilla.mdl",
        "models/player/leet.mdl"
    },
    description = [[
        Vous appartenez au clan Yoda, une organisation criminelle.
        Votre clan ennemi est la DZ Mafia.
        Vous ne pouvez pas vous promener librement en ville, car les forces de l'ordre vous identifieront immediatement.
        Developpez votre influence tout en respectant les regles du RP.
    ]],
    weapons = {
        "m9k_ak47",
        "m9k_winchester73",
        "m9k_pkm",
        "weapon_fists",
        "m9k_sig_p229r",
        "weapon_rpt_handcuff",
        "weaponchecker"
    },
    command = "clanyoda",
    max = 10,
    salary = 50000,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citizens",
        customCheck = function(ply)
        return table.HasValue({
            "vip",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier est réservé aux VIP et au staff."
})

TEAM_JUGE = DarkRP.createJob("Juge", {
    color = Color(100, 40, 100, 255),
    model = {
        "models/player/gman_high.mdl"
    },
    description = [[
Vous représentez la justice de Paris RP.
Vous organisez les procès, écoutez les accusés et leurs avocats,
prononcez les condamnations et contrôlez les abus policiers.
Vous devez rester impartial et respecter la hiérarchie du serveur.
    ]],
    weapons = {"weapon_fists", "idcard"},
    command = "juge",
    max = 1,
    salary = 8000,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Forces de l'ordre",
              customCheck = function(ply)
        return table.HasValue({
            "Whitelist",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier nécessite la Whitelist."
})

TEAM_AVOCAT = DarkRP.createJob("Avocat commis d'office", {
    color = Color(80, 80, 140, 255),
    model = {
        "models/sentry/suanro/male_01_open_tiepm.mdl",
        "models/sentry/suanro/male_02_closed_coat_tiepm.mdl",
        "models/sentry/suanro/male_03_open_waistcoatpm.mdl"
    },
    description = [[
Vous êtes avocat commis d'office.
Votre mission est de défendre les personnes arrêtées,
d'assister aux auditions au commissariat et de représenter
vos clients devant le juge.
Vous devez protéger leurs droits et respecter le secret professionnel.
    ]],
    weapons = {"weapon_fists", "idcard"},
    command = "avocat",
    max = 5,
    salary = 5000,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citizens",
    customCheck = function(ply)
        return ply:GetNWInt("ParisRP_Playtime", 0) >= 18000
    end,
    CustomCheckFailMsg = "Vous devez avoir 5 heures de jeu."
})

TEAM_IGPN = DarkRP.createJob("IGPN", {
    color = Color(120, 35, 35, 255),
    model = {
        "models/player/breen.mdl",
        "models/player/magnusson.mdl"
    },
    description = [[
Vous appartenez a l'Inspection generale de la Police nationale.
Vous enquetez sur les policiers ripoux, les abus d'autorite
et les manquements au reglement des forces de l'ordre.
Vous pouvez auditionner tous les policiers, quel que soit leur grade.
Vous devez rester impartial et rendre compte de vos enquetes au juge.
    ]],
    weapons = {
        "weapon_fists",
        "idcard",
        "weaponchecker",
        "weapon_rpt_handcuff",
        "m9k_glock"
    },
    command = "igpn",
    max = 2,
    salary = 7000,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Forces de l'ordre",
              customCheck = function(ply)
        return table.HasValue({
            "Whitelist",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier nécessite la Whitelist."
})

TEAM_ASSUREUR = DarkRP.createJob("Assureur", {
    color = Color(40, 150, 100, 255),
    model = {
        "models/player/kleiner.mdl"
    },
    description = [[
Vous etes charge de rembourser les citoyens ayant subi
des pertes lors de vols ou de braquages.
Vous devez verifier chaque declaration, recueillir les
temoignages et identifier les tentatives de fraude.
Toute fausse declaration doit etre signalee.
Votre salaire vous permet de financer les remboursements.
Il ne doit pas servir a votre enrichissement personnel.
    ]],
    weapons = {"weapon_fists", "idcard"},
    command = "assureur",
    max = 1,
    salary = 100000,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citizens",
                customCheck = function(ply)
        return table.HasValue({
            "Whitelist",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier nécessite la Whitelist."
})

TEAM_TUEURSERIE = DarkRP.createJob("Tueur en serie", {
    color = Color(80, 0, 0, 255),
    model = {
        "models/player/Group01/male_01.mdl",
        "models/player/Group01/male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/male_04.mdl",
        "models/player/Group01/male_05.mdl",
        "models/player/Group01/male_06.mdl",
        "models/player/Group01/male_07.mdl",
        "models/player/Group01/male_08.mdl",
        "models/player/Group01/male_09.mdl"
    },
    description = [[
Vous incarnez un tueur en serie.
Chaque elimination doit respecter un scenario RP
avec une scene isolee.
Il est interdit de tuer au hasard dans la rue.
Ce metier ne vous autorise en aucun cas au FreeKill.
    ]],
    weapons = {"idcard", "csgo_bowie_ultraviolet"},
    command = "tueurserie",
    max = 1,
    salary = 0,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citizens",
    customCheck = function(ply)
        return ply:GetNWInt("ParisRP_Playtime", 0) >= 172800
    end,
    CustomCheckFailMsg = "Vous devez avoir 48 heures de jeu."
})

TEAM_BST = DarkRP.createJob("Brigade specialisee de terrain (BST)", {
    color = Color(15, 35, 90, 255),
    model = {
        "models/player/mouss/pn_01.mdl",
        "models/player/mouss/pn_02.mdl",
        "models/player/mouss/pn_03.mdl"
    },
    description = [[Vous intervenez dans les quartiers sensibles, luttez contre les trafics et la delinquance, renforcez les patrouilles de la Police Nationale et assurez la securite des habitants.]],
    weapons = {
        "weapon_rpt_handcuff",
        "weapon_rpt_stungun",
        "weapon_rpt_finebook",
        "vc_spikestrip_wep",
        "m9k_glock",
        "m9k_mp5sd",
        "pass_police_nationale",
        "weapon_rpw_binoculars_nvg",
        "weaponchecker",
        "aradio"
    },
    command = "bst",
    max = 3,
    salary = 800,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Forces de l'ordre",
        customCheck = function(ply)
        return ply:IsAdmin()
            or ply:GetNWInt("ParisRP_Playtime", 0) >= 14400
    end,
    CustomCheckFailMsg = "Vous devez avoir 4 heures de jeu minimum."
})

TEAM_PENITENTIAIRE = DarkRP.createJob("Agent pénitentiaire", {
    color = Color(45, 65, 100, 255),
    model = {
        "models/armacham/security/guard_1.mdl",
        "models/armacham/security/guard_2.mdl",
        "models/armacham/security/guard_3.mdl",
        "models/armacham/security/guard_4.mdl",
        "models/armacham/security/guard_5.mdl",
        "models/armacham/security/guard_6.mdl",
        "models/armacham/security/guard_7.mdl",
        "models/armacham/security/guard_8.mdl",
        "models/armacham/security/guard_9.mdl"
    },
    description = [[
        Assurez la securite de la prison.
        Surveillez les detenus et effectuez les fouilles.
        Escortez les prisonniers et empechez les evasions.
        Intervenez en cas de mutinerie.
        Respectez les procedures penitentiaires
        et les regles du serveur.
    ]],
    weapons = {
        "idcard",
        "weapon_fists",
        "weapon_rpt_handcuff",
        "weapon_rpt_stungun",
        "weaponchecker",
        "stunstick",
        "aradio"
    },
    command = "penitentiaire",
    max = 6,
    salary = 500,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Forces de l'ordre"
})

TEAM_MIRADOR = DarkRP.createJob("Mirador", {
    color = Color(35, 55, 85, 255),
    model = {
        "models/player/raid/raid_03.mdl",
        "models/player/raid/raid_02.mdl"
    },
    description = [[
        Assurez la surveillance exterieure de la prison
        depuis les miradors.
        Surveillez le perimetre penitentiaire.
        Empechez les tentatives d'evasion.
        Signalez toute activite suspecte aux agents
        penitentiaires par radio.
        Respectez les procedures et les regles RP.
    ]],
    weapons = {
        "idcard",
        "weapon_fists",
        "m9k_contender",
        "m9k_sl8",
        "aradio"
    },
    command = "mirador",
    max = 4,
    salary = 800,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Forces de l'ordre"
})

TEAM_ERIS = DarkRP.createJob("ERIS", {
    color = Color(30, 40, 65, 255),
    model = {
        "models/player/raid/raid_05.mdl",
        "models/player/raid/raid_07.mdl"
    },
    description = [[
        Integrez l'Equipe regionale d'intervention
        et de securite de l'administration penitentiaire.
        Intervenez lors des mutineries et prises d'otages.
        Assurez les transferts de detenus dangereux.
        Retablissez l'ordre au sein de la prison.
        Protegez les agents penitentiaires.
        Respectez les procedures et les regles RP.
    ]],
    weapons = {
        "idcard",
        "weapon_fists",
        "weapon_rpt_handcuff",
        "weapon_rpt_stungun",
        "weaponchecker",
        "stunstick",
        "m9k_glock",
        "m9k_mp5sd",
        "aradio"
    },
    command = "eris",
    max = 4,
    salary = 1500,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Forces de l'ordre",
    customCheck = function(ply)
        return ply:GetNWInt("ParisRP_Playtime", 0) >= 2700
    end,
    CustomCheckFailMsg = "Vous devez avoir 45 minutes de jeu pour acceder aux ERIS."
})

TEAM_EMPLOYE_POLYVALENT = DarkRP.createJob("Employé polyvalent", {
    color = Color(255, 195, 0, 255),
    model = {
        "models/player/guard_pack/ffworker_01.mdl"
    },
    description = [[
        Vous travaillez chez McDonald's.
        Accueillez les clients, préparez les commandes,
        vendez des menus et entretenez le restaurant.
    ]],
    weapons = {"idcard", "weapon_fists"},
    command = "employepolyvalent",
    max = 4,
    salary = 150,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citoyens",
})

TEAM_DIRECTEUR_MCDO = DarkRP.createJob("Directeur McDonald's", {
    color = Color(200, 30, 30, 255),
    model = {
        "models/sentry/suanro/male_01_open_tiepm.mdl",
        "models/sentry/suanro/male_02_closed_coat_tiepm.mdl",
        "models/sentry/suanro/male_03_open_waistcoatpm.mdl"
    },
    description = [[
        Vous dirigez le restaurant McDonald's.
        Gerez les employes, les stocks, les ventes
        et assurez le bon fonctionnement du restaurant.
    ]],
    weapons = {"idcard", "weapon_fists"},
    command = "directeurmcdo",
    max = 1,
    salary = 40000,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citoyens",
    customCheck = function(ply)
        return table.HasValue({
            "vip",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier est réservé aux VIP et au staff."
})

TEAM_POMPISTE = DarkRP.createJob("Pompiste", {
    color = Color(240, 150, 35, 255),
    model = {
        "models/player/Group01/male_07.mdl",
        "models/player/Group01/female_04.mdl"
    },
    description = [[
        Travaillez a la station-service.
        Ravitaillez les vehicules des clients et facturez le carburant.
        Visez une voiture a l'arret et tapez /essence 20 pour proposer 20 litres.
    ]],
    weapons = {"idcard", "weapon_fists", "weapon_floridarp_fuel"},
    command = "pompiste",
    max = 4,
    salary = 250,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citoyens"
})

TEAM_DIRECTEUR_PRISON = DarkRP.createJob("Directeur de la prison", {
    color = Color(40, 50, 90),
    model = {
        "models/suits/male_02_mayor.mdl"
    },
    description = [[Dirige la prison et supervise le personnel pénitentiaire.]],
    weapons = {"weapon_rpt_stungun", "csgo_bowie_ultraviolet", "aradio", "idcard"},
    command = "directeurprison",
    max = 1,
    salary = 40000,
    admin = 0,
    vote = false,
    hasLicense = true,
    category = "Forces de l'ordre",
        customCheck = function(ply)
        return table.HasValue({
            "vip",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier est réservé aux VIP et au staff."
})

TEAM_MERCENAIRE = DarkRP.createJob("Mercenaire (VIP)", {
    color = Color(65, 75, 55, 255),
    model = {
        "models/player/urban.mdl"
    },
    description = [[
        Vous êtes un combattant indépendant.
        Vous réalisez des missions de protection,
        d'escorte et de sécurité contre rémunération.
    ]],
    weapons = {
        "weapon_fists",
        "idcard",
        "m9k_ak47",
        "m9k_glock",
        "m9k_m16a4_acog"
    },
    command = "mercenaire",
    max = 10,
    salary = 50000,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citoyens",
    customCheck = function(ply)
        return table.HasValue({
            "vip",
            "vipwhitelist",
            "modo",
            "moderator",
            "admin",
            "superadmin"
        }, ply:GetUserGroup())
    end,
    CustomCheckFailMsg = "Ce métier est réservé aux VIP et au staff."
})
   
--[[---------------------------------------------------------------------------
Define which team joining players spawn into and what team you change to if demoted
---------------------------------------------------------------------------]]
GAMEMODE.DefaultTeam = TEAM_HABITANT
--[[---------------------------------------------------------------------------
Define which teams belong to civil protection
Civil protection can set warrants, make people wanted and do some other police related things
---------------------------------------------------------------------------]]
GAMEMODE.CivilProtection = {
    [TEAM_ASVP] = true,
    [TEAM_POLICEMUNICIPALE] = true,
    [TEAM_POLICENATIONALE] = true,
    [TEAM_BST] = true,
    [TEAM_CRS] = true,
    [TEAM_BAC] = true,
    [TEAM_BRI] = true,
    [TEAM_RESPONSABLEGENERAL] = true,
    [TEAM_COMMISSAIRE] = true,
}

--[[---------------------------------------------------------------------------
Jobs that are hitmen (enables the hitman menu)
---------------------------------------------------------------------------]]



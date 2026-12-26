-- oink.industries
-- lua source: addons/limule/lua/limule/i18n/lang/fr_admin.lua
-- Textes des admin mods et outils d'admin : sanctions, rangs temporaires, sits, journaux, Santé, réglages.
Limule.Lang("limule", "fr", {
    error = {
        adapters = {
            bad_duration = "Durée invalide : {minutes}.",
            bad_steamid = "SteamID invalide : {text}.",
            no_sits = "bAdminSits n'est pas installé sur ce serveur.",
            sit_failed = "bAdminSits n'a pas pu ouvrir le sit : {reason}",
        },
        cmd = {
            immune = "Tu ne peux pas viser {name} : son rang le protège.",
        },
    },
    adapters = {
        kicked = "Expulsé du serveur.",
        banned = "Banni du serveur.",
        forever = "définitif",
        for_minutes = "{n} min",
        no_reason = "sans raison",
    },
    activity = {
        sanction_kick = "{name} expulsé par {admin} : {reason}",
        sanction_ban = "{name} banni par {admin} ({duration}) : {reason}",
        sanction_mute = "{name} réduit au silence dans le chat par {admin} ({duration}) : {reason}",
        sanction_unmute = "{name} peut de nouveau écrire (par {admin})",
        sanction_gag = "Micro de {name} coupé par {admin} ({duration}) : {reason}",
        sanction_ungag = "Micro de {name} rendu (par {admin})",
        temp_rank = "{name} passe {group} pour {duration} (puis {back})",
        temp_rank_end = "Fin du rang {group} de {name} : retour à {back}",
        sit_started = "{admin} a ouvert un sit",
        sit_ended = "Sit de {admin} terminé",
    },
    doctor = {
        tool_blogs = "bLogs : journal LimuleLib envoyé",
        tool_blogs_detail = "Catégorie LimuleLib > Activity dans le menu de bLogs.",
        tool_mlogs = "mLogs : journal LimuleLib envoyé",
        tool_mlogs_detail = "Catégorie LimuleLib dans mLogs.",
        tool_plogs = "pLogs : journal LimuleLib envoyé",
        tool_plogs_detail = "Catégorie LimuleLib dans pLogs.",
        tool_openperms = "OpenPermissions : perms LimuleLib listées",
        tool_openperms_detail = "Une case cochée ou barrée dans son menu passe avant l'admin mod.",
        tool_sits = "bAdminSits reconnu",
        tool_sits_detail = "Les notifications des addons attendent la fin du sit.",
        logs_off = "Envoi coupé dans la config LimuleLib (Admin mods > Envoyer aux addons de logs).",
        openperms_waiting = "OpenPermissions n'est pas prêt : les perms LimuleLib n'y sont pas.",
        openperms_fix = "Installe son addon de config (OpenPermissions Config), puis change de map.",
    },
    cfg = {
        cat_admin = "Admin mods",
        adminmod_cmds = "Commandes dans les menus des admin mods",
        adminmod_cmds_desc = "Les commandes des addons apparaissent dans les menus de ULX, SAM et sAdmin (prise en compte au prochain changement de map).",
        logs_forward = "Envoyer aux addons de logs",
        logs_forward_desc = "Le journal Activité et les changements de config partent aussi dans bLogs, mLogs ou pLogs.",
        sit_hold = "Pas de notifications pendant un sit",
        sit_hold_desc = "Avec bAdminSits : les notifications des addons attendent la fin du sit (sauf les erreurs).",
    },
})


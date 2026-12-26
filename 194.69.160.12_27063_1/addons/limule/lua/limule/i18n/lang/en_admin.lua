-- oink.industries
-- lua source: addons/limule/lua/limule/i18n/lang/en_admin.lua
-- Admin mods and admin tools: sanctions, temporary ranks, sits, logs, Health, settings.
Limule.Lang("limule", "en", {
    error = {
        adapters = {
            bad_duration = "Invalid duration: {minutes}.",
            bad_steamid = "Invalid SteamID: {text}.",
            no_sits = "bAdminSits is not installed on this server.",
            sit_failed = "bAdminSits could not open the sit: {reason}",
        },
        cmd = {
            immune = "You cannot target {name}: their rank protects them.",
        },
    },
    adapters = {
        kicked = "Kicked from the server.",
        banned = "Banned from the server.",
        forever = "permanent",
        for_minutes = "{n} min",
        no_reason = "no reason",
    },
    activity = {
        sanction_kick = "{name} kicked by {admin}: {reason}",
        sanction_ban = "{name} banned by {admin} ({duration}): {reason}",
        sanction_mute = "{name} muted in chat by {admin} ({duration}): {reason}",
        sanction_unmute = "{name} can chat again (by {admin})",
        sanction_gag = "{name}'s microphone muted by {admin} ({duration}): {reason}",
        sanction_ungag = "{name}'s microphone back (by {admin})",
        temp_rank = "{name} is {group} for {duration} (then {back})",
        temp_rank_end = "{name}'s {group} rank ended: back to {back}",
        sit_started = "{admin} opened a sit",
        sit_ended = "{admin}'s sit ended",
    },
    doctor = {
        tool_blogs = "bLogs: LimuleLib log sent",
        tool_blogs_detail = "LimuleLib > Activity category in the bLogs menu.",
        tool_mlogs = "mLogs: LimuleLib log sent",
        tool_mlogs_detail = "LimuleLib category in mLogs.",
        tool_plogs = "pLogs: LimuleLib log sent",
        tool_plogs_detail = "LimuleLib category in pLogs.",
        tool_openperms = "OpenPermissions: LimuleLib permissions listed",
        tool_openperms_detail = "A ticked or crossed box in its menu wins over the admin mod.",
        tool_sits = "bAdminSits found",
        tool_sits_detail = "Addon notifications wait until the sit is over.",
        logs_off = "Sending is off in the LimuleLib config (Admin mods > Send to log addons).",
        openperms_waiting = "OpenPermissions is not ready: the LimuleLib permissions are not in it.",
        openperms_fix = "Install its config addon (OpenPermissions Config), then change map.",
    },
    cfg = {
        cat_admin = "Admin mods",
        adminmod_cmds = "Commands in the admin mod menus",
        adminmod_cmds_desc = "Addon commands show up in the ULX, SAM and sAdmin menus (applied on the next map change).",
        logs_forward = "Send to log addons",
        logs_forward_desc = "The Activity log and config changes also go to bLogs, mLogs or pLogs.",
        sit_hold = "No notifications during a sit",
        sit_hold_desc = "With bAdminSits: addon notifications wait until the sit is over (except errors).",
    },
})


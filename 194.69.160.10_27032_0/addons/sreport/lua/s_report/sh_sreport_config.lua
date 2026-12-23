-- oink.industries
-- lua source: addons/sreport/lua/s_report/sh_sreport_config.lua
sReport = sReport or {}

sReport.config = sReport.config or {}

sReport.config.reasons = {"Freekill", "NoRP", "NLR", "Troll", "Triche", "Autre"}

sReport.config.no_player_reasons = { -- These reasons wont require a player selected.
    ["Autre"] = true,
}

sReport.config.prefix = "[Report] "  -- This is the prefix, used for notifications and such.

sReport.config.chat_prefix = {Color(0,255,179), "[Report] "} -- This is the chat prefix, will be used when sReport sends a message in the chat.

sReport.config.cooldown = 120 -- You can make a report every 2 minutes.

sReport.config.char_limit = { -- Comment length in bytes. SQLite does not enforce the VARCHAR length.
    min = 5,
    max = 250
}

sReport.config.language = "fr" -- The language you want to use, check the gmodstore page to see which languages are supported.

sReport.config.close_after_report = 5 -- The report menu will auto close after this amount of seconds, make it 0 to instantly close it.

sReport.config.prevent_push_offender = true -- If this is enabled it will not send the popup to the offender if they would normally receive it.

sReport.config.move_popups_to_right = false -- If this is enabled it will move the popups to the right side of the screen.

sReport.config.max_reports = 3 -- Limit how many active reports a person can have at once

sReport.config.disable_rating = false -- Disable rating of reports

sReport.config.reports_ui = {show_scroll_no_cursor = true, show_details_no_cursor = true}
sReport.config.debug = false
sReport.config.sits_enabled = true -- Set false to delegate sit creation to GAS.
sReport.config.use_sit_positions = true
sReport.config.afk_end_seconds = 120
sReport.config.sit_cooldowns = {reload = 3, command = 3, report = 1}
sReport.config.points_cooldowns = {reload = 60, command = 60}
sReport.config.force_movetype = nil
sReport.config.permission_jobs = {} -- privilege -> table keyed by DarkRP job command
-- Set either binding to false to keep just the clickable button.
sReport.config.sit_invite_keys = { -- These keys will be used to accept/decline a sit invite
    ["accepter"] = {"F8", KEY_F8},
    ["refuser"] = {"F7", KEY_F7}
}


sReport.config.chat_commands = { -- General chat commands (key = chat command, first arg is the command it will run on client and the second arg is the permission required)
    ["@%s"] = "sreport_menu",
    ["!report"] = "sreport_menu",
    ["/report"] = "sreport_menu",
    
    ["!reportadmin"] = {"sreport_admin", "sReport_AdminMenu"},
    ["/reportadmin"] = {"sreport_admin", "sReport_AdminMenu"},
    
    ["!sreport"] = {"sreport_admin", "sReport_AdminMenu"},
    ["/sreport"] = {"sreport_admin", "sReport_AdminMenu"},
    
    ["!sreportactive"] = {"sreport_activemenu", "sReport_ActiveMenu"},
    ["/sreportactive"] = {"sreport_activemenu", "sReport_ActiveMenu"},
    ["!activereports"] = {"sreport_activemenu", "sReport_ActiveMenu"},
    ["/activereports"] = {"sreport_activemenu", "sReport_ActiveMenu"},
    ["!activesits"] = {"sreport_activemenu", "sReport_ActiveMenu"},
    ["/activesits"] = {"sreport_activemenu", "sReport_ActiveMenu"},

    ["!sreport_setsitpos"] = "sreport_setsitpos",
    ["!sreport_addsitpos"] = "sreport_addsitpos",
    ["/sreport_setsitpos"] = "sreport_setsitpos",
    ["/sreport_addsitpos"] = "sreport_addsitpos",
}

sReport.config.sits_command = { -- The commands in here will be used to create a sit, so for example !sit player_1 player_2
    ["!sit"] = true,
    ["/sit"] = true,
}

sReport.config.permissions = {
    ["sReport_InspectParticipant"] = {["superadmin"] = true}, -- CAMI/SAM controls access when available. These groups are used without CAMI.
    ["sReport_Popup"] = { -- These people will get a popup if someone makes a report
        ["superadmin"] = true,
        ["owner"] = true
    },
    ["sReport_AdminMenu"] = { -- These people will get access to the admin menu
        ["superadmin"] = true,
        ["owner"] = true
    },
    ["sReport_ActiveMenu"] = { -- These people will get access to the admin menu
        ["superadmin"] = true,
        ["owner"] = true
    },
    ["sReport_Sit"] = { -- These people will be able to manage a sit
        ["superadmin"] = true,
        ["owner"] = true
    },
    ["sReport_CreateReport"] = { -- These people can create reports. (* = Everyone)
        ["*"] = true,
    },
    ["sReport_ManagePos"] = { -- These people can manage the sit position(s)
        ["superadmin"] = true,
        ["owner"] = true
    },
    ["sReport_ForceJoinSit"] = { -- These people can forcibly join any active sit, unless they are in one.
        ["superadmin"] = true,
        ["owner"] = true
    }
}

